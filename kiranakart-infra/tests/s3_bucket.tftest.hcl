# Written for the companion repo (marker V2.13): modules/s3_bucket keeps the
# team's rules inside the module, so callers can't forget them.
mock_provider "aws" {}

run "confidential_bucket_uses_kms_with_bucket_keys" {
  command = plan
  module {
    source = "./modules/s3_bucket"
  }
  variables {
    name            = "kk-test-aps1-finance-reports"
    kms_key_alias   = "alias/kk-data"
    expiration_days = 2555
    log_bucket_id   = "kk-test-aps1-central-logs"
    tags            = { Owner = "finance-platform", CostCentre = "FIN", DataClass = "confidential" }
  }
  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.this[0].rule).bucket_key_enabled == true
    error_message = "KMS buckets must set bucket_key_enabled = true."
  }
  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.this[0].rule).apply_server_side_encryption_by_default).kms_master_key_id == "alias/kk-data"
    error_message = "Confidential data must use alias/kk-data."
  }
  assert {
    condition     = one(aws_s3_bucket_versioning.this.versioning_configuration).status == "Enabled"
    error_message = "Versioning must be on."
  }
  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls && aws_s3_bucket_public_access_block.this.block_public_policy && aws_s3_bucket_public_access_block.this.ignore_public_acls && aws_s3_bucket_public_access_block.this.restrict_public_buckets
    error_message = "All four public access block settings must be true."
  }
  assert {
    condition     = one(one(aws_s3_bucket_lifecycle_configuration.this.rule).expiration).days == 2555
    error_message = "Finance keeps seven years (2555 days)."
  }
  assert {
    condition     = length(aws_s3_bucket_logging.this) == 1
    error_message = "Every bucket except the log bucket logs to the central log bucket."
  }
}

run "public_bucket_keeps_sse_s3_default" {
  command = plan
  module {
    source = "./modules/s3_bucket"
  }
  variables {
    name            = "kk-test-aps1-catalog-images"
    expiration_days = 730
    log_bucket_id   = "kk-test-aps1-central-logs"
    tags            = { Owner = "catalog-team", CostCentre = "CAT", DataClass = "public" }
  }
  assert {
    condition     = length(aws_s3_bucket_server_side_encryption_configuration.this) == 0
    error_message = "Non-KMS buckets rely on the SSE-S3 default; no explicit encryption block."
  }
}
