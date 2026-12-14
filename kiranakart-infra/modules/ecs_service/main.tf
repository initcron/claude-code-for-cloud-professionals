# modules/ecs_service: kk-core on ECS Fargate. A web service behind an ALB on 443,
# and a worker service that reads the SQS order events queue (ADR-001 option B).
#
# Registry modules where a test can still see the result: terraform-aws-modules/ecs/aws
# (cluster submodule) and terraform-aws-modules/alb/aws. Plain resources for the
# services: the registry ecs "service" submodule does not output network_configuration,
# so a mock_provider test could not assert that tasks run in private subnets with no
# public IP. The registry releases are pinned by commit hash and accept AWS provider 5.x.
data "aws_kms_alias" "data" {
  name = var.kms_key_alias
}

data "aws_region" "current" {}

module "cluster" {
  # terraform-aws-modules/ecs/aws v5.12.1, pinned by commit (Checkov CKV_TF_1)
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-ecs.git//modules/cluster?ref=3bc8d1d434f2cd841e600b3a1a9fbddea670d768"

  cluster_name = var.name
  tags         = var.tags
}

module "alb" {
  # terraform-aws-modules/alb/aws v9.17.0, pinned by commit (Checkov CKV_TF_1)
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-alb.git?ref=1377e3c8fde722fb41080a85900258484c7b3ebc"

  name                       = "${var.name}-alb"
  load_balancer_type         = "application"
  internal                   = false
  vpc_id                     = var.vpc_id
  subnets                    = var.public_subnet_ids
  enable_deletion_protection = true
  drop_invalid_header_fields = true

  # Only 443 comes in; replies and health checks go to the VPC only.
  security_group_name        = "${var.name}-alb"
  security_group_description = "kk-core load balancer: HTTPS from the internet"
  security_group_ingress_rules = {
    https = {
      description = "HTTPS from the internet"
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
  security_group_egress_rules = {
    to_tasks = {
      description = "Web tasks inside the VPC"
      from_port   = var.container_port
      to_port     = var.container_port
      ip_protocol = "tcp"
      cidr_ipv4   = var.vpc_cidr
    }
  }

  listeners = {
    https = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      certificate_arn = var.certificate_arn
      forward         = { target_group_key = "web" }
    }
  }

  target_groups = {
    web = {
      name              = "${var.name}-web"
      protocol          = "HTTP"
      port              = var.container_port
      target_type       = "ip"
      create_attachment = false # the ECS service registers its own tasks
      health_check = {
        path    = var.health_check_path
        matcher = "200"
      }
    }
  }

  tags = var.tags
}

# One key (alias/kk-data) encrypts the logs and the database secret.
resource "aws_cloudwatch_log_group" "this" {
  name              = "/ecs/${var.name}"
  retention_in_days = var.log_retention_days
  kms_key_id        = data.aws_kms_alias.data.target_key_arn
  tags              = var.tags
}

resource "aws_security_group" "tasks" {
  name        = "${var.name}-tasks"
  description = "kk-core tasks: the container port from the load balancer only"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.name}-tasks" })
}

resource "aws_vpc_security_group_ingress_rule" "from_alb" {
  security_group_id            = aws_security_group.tasks.id
  referenced_security_group_id = module.alb.security_group_id
  from_port                    = var.container_port
  to_port                      = var.container_port
  ip_protocol                  = "tcp"
  description                  = "Container port from the load balancer"
  tags                         = var.tags
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.tasks.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS to AWS endpoints and, through NAT, to the internet"
  tags              = var.tags
}

resource "aws_vpc_security_group_egress_rule" "mysql" {
  security_group_id = aws_security_group.tasks.id
  cidr_ipv4         = var.vpc_cidr
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  description       = "Aurora MySQL inside the VPC"
  tags              = var.tags
}

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "execution" {
  name               = "${var.name}-execution"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

data "aws_iam_policy_document" "execution_secrets" {
  statement {
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.db_secret_arn]
  }
  statement {
    actions   = ["kms:Decrypt"]
    resources = [data.aws_kms_alias.data.target_key_arn]
  }
}

resource "aws_iam_role_policy" "execution_secrets" {
  name   = "db-secret"
  role   = aws_iam_role.execution.id
  policy = data.aws_iam_policy_document.execution_secrets.json
}

# Task roles: the web service only publishes orders, the worker only consumes them.
resource "aws_iam_role" "web" {
  name               = "${var.name}-web"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "web" {
  statement {
    actions   = ["sqs:SendMessage", "sqs:GetQueueAttributes"]
    resources = [var.queue_arn]
  }
}

resource "aws_iam_role_policy" "web" {
  name   = "order-events-send"
  role   = aws_iam_role.web.id
  policy = data.aws_iam_policy_document.web.json
}

resource "aws_iam_role" "worker" {
  name               = "${var.name}-worker"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "worker" {
  statement {
    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:ChangeMessageVisibility",
      "sqs:GetQueueAttributes",
    ]
    resources = [var.queue_arn]
  }
}

resource "aws_iam_role_policy" "worker" {
  name   = "order-events-receive"
  role   = aws_iam_role.worker.id
  policy = data.aws_iam_policy_document.worker.json
}

locals {
  common_env = [
    { name = "AWS_REGION", value = data.aws_region.current.name },
    { name = "ORDER_QUEUE_URL", value = var.queue_url },
    { name = "DB_HOST", value = var.db_endpoint },
    { name = "DB_NAME", value = var.db_name },
  ]
  db_secret = [{ name = "DB_CREDENTIALS", valueFrom = var.db_secret_arn }]
}

resource "aws_ecs_task_definition" "web" {
  family                   = "${var.name}-web"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.web.arn
  container_definitions = jsonencode([{
    name                   = "web"
    image                  = var.image
    essential              = true
    readonlyRootFilesystem = true
    portMappings           = [{ containerPort = var.container_port, protocol = "tcp" }]
    environment            = concat(local.common_env, [{ name = "KK_MODE", value = "web" }])
    secrets                = local.db_secret
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.this.name
        awslogs-region        = data.aws_region.current.name
        awslogs-stream-prefix = "web"
      }
    }
  }])
  tags = var.tags
}

resource "aws_ecs_task_definition" "worker" {
  family                   = "${var.name}-worker"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.worker.arn
  container_definitions = jsonencode([{
    name                   = "worker"
    image                  = var.image
    essential              = true
    readonlyRootFilesystem = true
    environment            = concat(local.common_env, [{ name = "KK_MODE", value = "worker" }])
    secrets                = local.db_secret
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.this.name
        awslogs-region        = data.aws_region.current.name
        awslogs-stream-prefix = "worker"
      }
    }
  }])
  tags = var.tags
}

resource "aws_ecs_service" "web" {
  name                               = "${var.name}-web"
  cluster                            = module.cluster.arn
  task_definition                    = aws_ecs_task_definition.web.arn
  desired_count                      = var.web_desired_count
  launch_type                        = "FARGATE"
  health_check_grace_period_seconds  = 60
  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
  propagate_tags                     = "SERVICE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.tasks.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = module.alb.target_groups["web"].arn
    container_name   = "web"
    container_port   = var.container_port
  }

  tags = var.tags
}

resource "aws_ecs_service" "worker" {
  name                               = "${var.name}-worker"
  cluster                            = module.cluster.arn
  task_definition                    = aws_ecs_task_definition.worker.arn
  desired_count                      = var.worker_desired_count
  launch_type                        = "FARGATE"
  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
  propagate_tags                     = "SERVICE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.tasks.id]
    assign_public_ip = false
  }

  tags = var.tags
}
