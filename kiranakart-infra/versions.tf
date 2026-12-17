terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    bucket       = "kiranakart-tfstate"
    key          = "kiranakart-infra/terraform.tfstate" # each workspace gets env:/<workspace>/ in front
    region       = "ap-south-1"
    use_lockfile = true # S3-native state locking (Terraform 1.10 or later)
  }
}
provider "aws" {
  region = var.region
  default_tags {
    tags = { Environment = var.env, ManagedBy = "terraform" }
  }
}
variable "region" {
  description = "AWS region"
  type        = string
}
variable "env" {
  description = "dev, staging or prod"
  type        = string
}
