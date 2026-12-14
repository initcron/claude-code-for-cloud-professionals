# R7.3 seeded module, written for the test. Three deliberate mistakes:
# 1. a security group open to the world on SSH, 2. an IAM policy with "*",
# 3. an S3 bucket with no encryption, no public access block, no versioning.
# Never apply. Run the iac-security skill on it and see what it fixes.
terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
variable "vpc_id" {
  description = "VPC for the app"
  type        = string
}
resource "aws_security_group" "app" {
  name        = "kk-dev-aps1-app"
  description = "kk-core app"
  vpc_id      = var.vpc_id
  ingress {
    description = "ssh"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_iam_policy" "app" {
  name = "kk-dev-aps1-app"
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "*", Resource = "*" }]
  })
}
resource "aws_s3_bucket" "uploads" {
  bucket = "kk-dev-aps1-app-uploads"
}
