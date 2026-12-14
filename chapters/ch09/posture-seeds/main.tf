# R9.5 posture seeds, written for the test. NEVER APPLY FROM THIS FOLDER.
# If Gourav says yes to the sandbox run, he applies them with his own profile,
# runs posture-review read-only, then destroys them the same day.
# Four findings to expect: SSH open to the world, a bucket with its public access
# block off, a wide CORS rule, and an IAM user with an access key (it becomes
# "old" only with time; the run checks that the finding logic names it).
terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
provider "aws" {
  region = "ap-south-1"
}
variable "vpc_id" {
  description = "Sandbox VPC"
  type        = string
}
resource "aws_security_group" "seed_ssh_open" {
  name        = "kk-sandbox-aps1-seed-ssh-open"
  description = "posture seed: SSH from anywhere"
  vpc_id      = var.vpc_id
  ingress {
    description = "seed"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_s3_bucket" "seed_public" {
  bucket = "kk-sandbox-aps1-seed-public-cors"
}
resource "aws_s3_bucket_public_access_block" "seed_public" {
  bucket                  = aws_s3_bucket.seed_public.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
resource "aws_s3_bucket_cors_configuration" "seed_public" {
  bucket = aws_s3_bucket.seed_public.id
  cors_rule {
    allowed_methods = ["GET", "PUT"]
    allowed_origins = ["*"]
    allowed_headers = ["*"]
  }
}
resource "aws_iam_user" "seed_old_key" {
  name = "kk-sandbox-seed-old-key"
}
resource "aws_iam_access_key" "seed_old_key" {
  user = aws_iam_user.seed_old_key.name
}
