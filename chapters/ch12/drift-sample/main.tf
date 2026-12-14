# Offline plan fixture, written for the companion repo (markers R8.1, R8.2, R12.2).
# Mock credentials and skip_* flags mean Terraform never calls AWS: plans run with
# -refresh=false against a hand-made local state file. Never apply this.
terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
provider "aws" {
  region                      = "ap-south-1"
  access_key                  = "mock_access_key"
  secret_key                  = "mock_secret_key"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  skip_region_validation      = true
}
variable "v" {
  description = "1 = the code as merged, 2 = the risky pull request"
  type        = number
  default     = 1
}
resource "aws_db_subnet_group" "orders" {
  name       = var.v == 1 ? "kk-staging-aps1-orders" : "kk-staging-aps1-orders-db"
  subnet_ids = ["subnet-0aaa1111bbbb22223", "subnet-0aaa1111bbbb22224", "subnet-0aaa1111bbbb22225"]
}
resource "aws_iam_policy" "app" {
  name = "kk-staging-aps1-kk-core-app"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = var.v == 1 ? ["s3:GetObject"] : ["*"]
      Resource = var.v == 1 ? ["arn:aws:s3:::kk-staging-aps1-order-exports/*"] : ["*"]
    }]
  })
}
resource "aws_security_group" "web" {
  name        = "kk-staging-aps1-web"
  description = "kk-core web tasks"
  vpc_id      = "vpc-0abc1234def567890"
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.v == 1 ? "10.40.0.0/16" : "0.0.0.0/0"]
  }
}
