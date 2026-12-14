# Written for the companion repo: the root plans with no AWS credentials.
mock_provider "aws" {
  mock_data "aws_kms_alias" {
    defaults = {
      target_key_arn = "arn:aws:kms:ap-south-1:111122223333:key/00000000-0000-0000-0000-000000000000"
    }
  }
  # Mock data sources return random strings; IAM wants real JSON.
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"sts:AssumeRole\",\"Resource\":\"*\"}]}"
    }
  }
}

variables {
  region          = "ap-south-1"
  env             = "dev"
  certificate_arn = "arn:aws:acm:ap-south-1:111122223333:certificate/00000000-0000-0000-0000-000000000000"
  core_image      = "111122223333.dkr.ecr.ap-south-1.amazonaws.com/kk-core:test"
}

run "root_plans_offline" {
  command = plan
  assert {
    condition     = length(module.network.private_subnet_ids) == 3
    error_message = "Expected three private subnets."
  }
}
