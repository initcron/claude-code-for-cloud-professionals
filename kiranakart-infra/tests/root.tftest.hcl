# Written for the companion repo: the root plans with no AWS credentials.
mock_provider "aws" {}

variables {
  region = "ap-south-1"
  env    = "dev"
}

run "root_plans_offline" {
  command = plan
  assert {
    condition     = length(module.network.private_subnet_ids) == 3
    error_message = "Expected three private subnets."
  }
}
