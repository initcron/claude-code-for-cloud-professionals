# Chapter 7: the kk-core network from docs/specs/network.md.
module "network" {
  source              = "./modules/network"
  name                = "kk-${var.env}-aps1"
  cidr                = "10.40.0.0/16"
  azs                 = ["${var.region}a", "${var.region}b", "${var.region}c"]
  env                 = var.env
  flow_log_bucket_arn = module.log_bucket.arn
  tags                = { Owner = "platform", CostCentre = "PLAT", DataClass = "internal" }
}
