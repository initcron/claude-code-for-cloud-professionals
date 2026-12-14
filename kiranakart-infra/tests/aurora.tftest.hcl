# Written for the companion repo: the Aurora settings the team never trades away.
mock_provider "aws" {
  mock_data "aws_kms_alias" {
    defaults = {
      target_key_arn = "arn:aws:kms:ap-south-1:111122223333:key/00000000-0000-0000-0000-000000000000"
    }
  }
}

run "aurora_is_encrypted_protected_and_in_data_subnets" {
  command = plan
  module {
    source = "./modules/aurora"
  }
  variables {
    name                       = "kk-test-aps1-core-db"
    vpc_id                     = "vpc-0123456789abcdef0"
    subnet_ids                 = ["subnet-a", "subnet-b", "subnet-c"]
    allowed_security_group_ids = ["sg-0123456789abcdef0"]
    tags                       = { Owner = "platform", CostCentre = "PLAT", DataClass = "confidential" }
  }
  assert {
    condition     = aws_rds_cluster.this.storage_encrypted == true
    error_message = "Aurora storage must be encrypted."
  }
  assert {
    condition     = aws_rds_cluster.this.deletion_protection == true
    error_message = "Deletion protection must be on by default."
  }
  assert {
    condition     = aws_rds_cluster.this.engine == "aurora-mysql"
    error_message = "ADR-001 option B is Aurora MySQL."
  }
  assert {
    condition     = toset(aws_db_subnet_group.this.subnet_ids) == toset(["subnet-a", "subnet-b", "subnet-c"])
    error_message = "The cluster must sit in the data subnets it was given."
  }
  assert {
    condition     = aws_rds_cluster.this.manage_master_user_password == true
    error_message = "The master password lives in Secrets Manager, not in code."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.mysql[0].from_port == 3306
    error_message = "Only 3306 from the task security group."
  }
}

run "kms_alias_defaults_to_kk_data" {
  command = plan
  module {
    source = "./modules/aurora"
  }
  variables {
    name                       = "kk-test-aps1-core-db"
    vpc_id                     = "vpc-0123456789abcdef0"
    subnet_ids                 = ["subnet-a", "subnet-b", "subnet-c"]
    allowed_security_group_ids = []
    tags                       = { Owner = "platform", CostCentre = "PLAT", DataClass = "confidential" }
  }
  assert {
    condition     = data.aws_kms_alias.data.name == "alias/kk-data"
    error_message = "Confidential data uses alias/kk-data."
  }
}
