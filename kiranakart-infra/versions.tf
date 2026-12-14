terraform {
  required_version = ">= 1.7"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    bucket = "kiranakart-tfstate"
    key    = "prod/terraform.tfstate"
    region = "ap-south-1"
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
