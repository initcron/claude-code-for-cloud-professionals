# modules/aurora: Aurora MySQL for kk-core (ADR-001 option B), in the data subnets.
# Plain resources on purpose. terraform-aws-modules/rds-aurora/aws (9.16.1 works with
# provider 5.x) does not output deletion_protection or storage_encrypted, so a
# mock_provider test could not assert the two settings the team cares about most.
data "aws_kms_alias" "data" {
  name = var.kms_key_alias
}

resource "aws_db_subnet_group" "this" {
  name       = var.name
  subnet_ids = var.subnet_ids
  tags       = merge(var.tags, { Name = var.name })
}

resource "aws_security_group" "this" {
  name        = var.name
  description = "Aurora MySQL for ${var.name}: 3306 from the ECS tasks only"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = var.name })
}

resource "aws_vpc_security_group_ingress_rule" "mysql" {
  count                        = length(var.allowed_security_group_ids)
  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = var.allowed_security_group_ids[count.index]
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
  description                  = "MySQL from the ECS tasks"
  tags                         = var.tags
}

resource "aws_rds_cluster_parameter_group" "this" {
  name        = var.name
  family      = "aurora-mysql8.0"
  description = "kk-core Aurora MySQL: TLS required, audit off by default"
  parameter {
    name  = "require_secure_transport"
    value = "ON"
  }
  tags = var.tags
}

resource "aws_iam_role" "monitoring" {
  name = "${var.name}-monitoring"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "monitoring.rds.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "monitoring" {
  role       = aws_iam_role.monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_rds_cluster" "this" {
  cluster_identifier = var.name
  engine             = "aurora-mysql"
  engine_version     = var.engine_version
  database_name      = var.database_name
  master_username    = "kkadmin"

  # RDS creates the master password in Secrets Manager; no password in code or state.
  manage_master_user_password   = true
  master_user_secret_kms_key_id = data.aws_kms_alias.data.target_key_arn

  storage_encrypted                   = true
  kms_key_id                          = data.aws_kms_alias.data.target_key_arn
  deletion_protection                 = var.deletion_protection
  iam_database_authentication_enabled = true
  copy_tags_to_snapshot               = true
  backtrack_window                    = var.backtrack_window_seconds
  backup_retention_period             = var.backup_retention_days
  skip_final_snapshot                 = false
  final_snapshot_identifier           = "${var.name}-final"

  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = [aws_security_group.this.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this.name
  enabled_cloudwatch_logs_exports = ["audit", "error", "slowquery"]

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_rds_cluster_instance" "this" {
  count                      = var.instance_count
  identifier                 = "${var.name}-${count.index + 1}"
  cluster_identifier         = aws_rds_cluster.this.id
  engine                     = aws_rds_cluster.this.engine
  engine_version             = aws_rds_cluster.this.engine_version
  instance_class             = var.instance_class
  db_subnet_group_name       = aws_db_subnet_group.this.name
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  monitoring_interval        = 60
  monitoring_role_arn        = aws_iam_role.monitoring.arn

  performance_insights_enabled    = true
  performance_insights_kms_key_id = data.aws_kms_alias.data.target_key_arn

  tags = merge(var.tags, { Name = "${var.name}-${count.index + 1}" })
}

# Daily backups in AWS Backup on top of the cluster's own automated backups.
resource "aws_backup_vault" "this" {
  name        = var.name
  kms_key_arn = data.aws_kms_alias.data.target_key_arn
  tags        = var.tags
}

resource "aws_backup_plan" "this" {
  name = var.name
  rule {
    rule_name         = "daily"
    target_vault_name = aws_backup_vault.this.name
    schedule          = "cron(30 20 * * ? *)" # 02:00 IST
    lifecycle {
      delete_after = var.backup_retention_days
    }
  }
  tags = var.tags
}

resource "aws_iam_role" "backup" {
  name = "${var.name}-backup"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "backup.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_backup_selection" "this" {
  name         = var.name
  plan_id      = aws_backup_plan.this.id
  iam_role_arn = aws_iam_role.backup.arn
  resources    = [aws_rds_cluster.this.arn]
}
