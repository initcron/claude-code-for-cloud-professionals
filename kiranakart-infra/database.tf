# Aurora MySQL for kk-core, in the isolated (data) subnets. Encrypted with alias/kk-data.
module "core_db" {
  source = "./modules/aurora"

  name                       = "kk-${var.env}-aps1-core-db"
  vpc_id                     = module.network.vpc_id
  subnet_ids                 = module.network.isolated_subnet_ids
  allowed_security_group_ids = [module.core.task_security_group_id]
  kms_key_alias              = "alias/kk-data"
  instance_count             = var.env == "prod" ? 2 : 1
  tags                       = { Owner = "platform", CostCentre = "PLAT", DataClass = "confidential" }
}
