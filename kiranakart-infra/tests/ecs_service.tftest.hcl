# Written for the companion repo: kk-core on Fargate behind an ALB on 443.
mock_provider "aws" {
  mock_data "aws_kms_alias" {
    defaults = {
      target_key_arn = "arn:aws:kms:ap-south-1:111122223333:key/00000000-0000-0000-0000-000000000000"
    }
  }
  # Mock data sources return random strings; IAM wants real JSON.
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"sts:AssumeRole\",\"Resource\":\"*\"}]}"
    }
  }
}

variables {
  name               = "kk-test-aps1-core"
  vpc_id             = "vpc-0123456789abcdef0"
  vpc_cidr           = "10.40.0.0/16"
  public_subnet_ids  = ["subnet-pub-a", "subnet-pub-b", "subnet-pub-c"]
  private_subnet_ids = ["subnet-prv-a", "subnet-prv-b", "subnet-prv-c"]
  certificate_arn    = "arn:aws:acm:ap-south-1:111122223333:certificate/00000000-0000-0000-0000-000000000000"
  image              = "111122223333.dkr.ecr.ap-south-1.amazonaws.com/kk-core:test"
  queue_url          = "https://sqs.ap-south-1.amazonaws.com/111122223333/kk-test-aps1-order-events"
  queue_arn          = "arn:aws:sqs:ap-south-1:111122223333:kk-test-aps1-order-events"
  db_endpoint        = "kk-test-aps1-core-db.cluster-xyz.ap-south-1.rds.amazonaws.com"
  db_name            = "kkcore"
  db_secret_arn      = "arn:aws:secretsmanager:ap-south-1:111122223333:secret:rds-test"
  tags               = { Owner = "platform", CostCentre = "PLAT", DataClass = "confidential" }
}

run "alb_listens_on_443_and_checks_healthz" {
  command = plan
  module {
    source = "./modules/ecs_service"
  }
  assert {
    condition     = module.alb.listeners["https"].port == 443 && module.alb.listeners["https"].protocol == "HTTPS"
    error_message = "The load balancer must listen on HTTPS 443."
  }
  assert {
    condition     = length(module.alb.listeners) == 1
    error_message = "No listener other than 443."
  }
  assert {
    condition     = one(module.alb.target_groups["web"].health_check).path == "/healthz"
    error_message = "The health check path is /healthz (docs/smoke-contract.md)."
  }
  assert {
    condition     = module.alb.target_groups["web"].target_type == "ip"
    error_message = "Fargate tasks register by IP."
  }
}

run "tasks_run_in_private_subnets_without_public_ip" {
  command = plan
  module {
    source = "./modules/ecs_service"
  }
  assert {
    condition     = toset(one(aws_ecs_service.web.network_configuration).subnets) == toset(["subnet-prv-a", "subnet-prv-b", "subnet-prv-c"])
    error_message = "Web tasks must run in the private subnets."
  }
  assert {
    condition     = toset(one(aws_ecs_service.worker.network_configuration).subnets) == toset(["subnet-prv-a", "subnet-prv-b", "subnet-prv-c"])
    error_message = "Worker tasks must run in the private subnets."
  }
  assert {
    condition     = one(aws_ecs_service.web.network_configuration).assign_public_ip == false && one(aws_ecs_service.worker.network_configuration).assign_public_ip == false
    error_message = "No task gets a public IP."
  }
  assert {
    condition     = aws_ecs_service.web.launch_type == "FARGATE" && aws_ecs_service.worker.launch_type == "FARGATE"
    error_message = "Both services run on Fargate."
  }
}

run "worker_reads_the_order_queue_and_web_only_sends" {
  command = plan
  module {
    source = "./modules/ecs_service"
  }
  assert {
    condition     = strcontains(aws_ecs_task_definition.worker.container_definitions, "ORDER_QUEUE_URL") && strcontains(aws_ecs_task_definition.worker.container_definitions, "kk-test-aps1-order-events")
    error_message = "The worker needs the order queue URL."
  }
  assert {
    condition     = contains(data.aws_iam_policy_document.worker.statement[0].actions, "sqs:ReceiveMessage") && !contains(data.aws_iam_policy_document.worker.statement[0].actions, "sqs:SendMessage")
    error_message = "The worker receives and deletes, it does not send."
  }
  assert {
    condition     = data.aws_iam_policy_document.web.statement[0].actions == toset(["sqs:SendMessage", "sqs:GetQueueAttributes"])
    error_message = "The web task only sends."
  }
}
