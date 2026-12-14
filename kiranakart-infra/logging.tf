module "log_bucket" {
  source          = "./modules/s3_bucket"
  name            = "kk-${var.env}-aps1-central-logs"
  expiration_days = 365
  tags            = { Owner = "platform", CostCentre = "PLAT", DataClass = "internal" }
}
