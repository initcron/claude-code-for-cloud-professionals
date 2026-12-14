# modules/network/tests/network.tftest.hcl
# Companion repo change: the mock_provider line was added so the tests run with
# no AWS credentials (Terraform 1.7+). Everything below it is as printed in chapter 7.
mock_provider "aws" {}

variables {
  name = "kk-test"
  cidr = "10.40.0.0/16"
  azs  = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  env  = "dev"
}

run "three_private_subnets" {
  command = plan
  assert {
    condition     = length(aws_subnet.private) == 3
    error_message = "Expected one private subnet per AZ."
  }
}

run "no_public_ip_on_private_subnets" {
  command = plan
  assert {
    condition     = alltrue([for s in aws_subnet.private : s.map_public_ip_on_launch == false])
    error_message = "Private subnets must not assign public IPs."
  }
}

run "single_nat_in_dev" {
  command = plan
  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "Dev should use one shared NAT gateway."
  }
}
