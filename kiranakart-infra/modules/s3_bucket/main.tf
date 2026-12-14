variable "name" {
  description = "kk-<env>-aps1-<purpose>"
  type        = string
}
variable "kms_key_alias" {
  description = "KMS alias for confidential and restricted data; null keeps SSE-S3"
  type        = string
  default     = null
}
variable "expiration_days" {
  description = "Days before objects expire"
  type        = number
}
variable "log_bucket_id" {
  description = "Central log bucket; null only for the log bucket itself"
  type        = string
  default     = null
}
variable "tags" {
  description = "Owner, CostCentre, DataClass"
  type        = map(string)
}
resource "aws_s3_bucket" "this" {
  bucket = var.name
  tags   = var.tags
}
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  count  = var.kms_key_alias == null ? 0 : 1
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_alias
    }
    bucket_key_enabled = true
  }
}
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    id     = "expire"
    status = "Enabled"
    filter {}
    expiration {
      days = var.expiration_days
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
resource "aws_s3_bucket_logging" "this" {
  count         = var.log_bucket_id == null ? 0 : 1
  bucket        = aws_s3_bucket.this.id
  target_bucket = var.log_bucket_id
  target_prefix = "${var.name}/"
}
# Companion repo fix: return values that are known at plan time. Callers pass
# module.log_bucket.id into log_bucket_id, and count can't depend on a value that
# is unknown until apply (validate passes, the first real plan fails).
output "id" { value = aws_s3_bucket.this.bucket }
output "arn" { value = "arn:aws:s3:::${aws_s3_bucket.this.bucket}" }
