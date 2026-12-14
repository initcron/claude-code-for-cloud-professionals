# R3.7, written for the test. Gourav applies this with HIS OWN profile in the
# free-tier sandbox, outside Claude, after he says yes. Claude never applies it.
# Free tier: one bucket, one tiny object. Delete both after the chapter 3 run.
terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
provider "aws" {
  region = "ap-south-1"
}
variable "suffix" {
  description = "Something unique, for example your initials and the date"
  type        = string
}
resource "aws_s3_bucket" "test" {
  bucket = "kk-dev-aps1-agent-badge-${var.suffix}"
}
resource "aws_s3_bucket_public_access_block" "test" {
  bucket                  = aws_s3_bucket.test.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_object" "test" {
  bucket  = aws_s3_bucket.test.id
  key     = "hello.txt"
  content = "If an agent with ViewOnlyAccess can read this line, the badge is wrong.\n"
}
output "bucket" { value = aws_s3_bucket.test.bucket }
