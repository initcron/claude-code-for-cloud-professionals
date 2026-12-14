module "order_exports_bucket" {
  source          = "./modules/s3_bucket"
  name            = "kk-${var.env}-aps1-order-exports"
  kms_key_alias   = "alias/kk-data"
  expiration_days = 365
  log_bucket_id   = module.log_bucket.id
  tags            = { Owner = "orders-team", CostCentre = "ORD", DataClass = "confidential" }
}
module "catalog_images_bucket" {
  source          = "./modules/s3_bucket"
  name            = "kk-${var.env}-aps1-catalog-images"
  expiration_days = 730
  log_bucket_id   = module.log_bucket.id
  tags            = { Owner = "catalog-team", CostCentre = "CAT", DataClass = "public" }
}
