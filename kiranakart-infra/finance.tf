# Added in chapter 2 by the "after" run (the chapter's second answer, verbatim).
module "finance_reports_bucket" {
  source = "./modules/s3_bucket"

  name            = "kk-${var.env}-aps1-finance-reports"
  kms_key_alias   = "alias/kk-data"
  expiration_days = 2555
  log_bucket_id   = module.log_bucket.id

  tags = {
    Owner      = "finance-platform"
    CostCentre = "FIN"
    DataClass  = "confidential"
  }
}
