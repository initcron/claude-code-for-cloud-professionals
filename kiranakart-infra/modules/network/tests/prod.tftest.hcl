# Written for the companion repo: the prod half of the spec's NAT rule.
mock_provider "aws" {}

variables {
  name = "kk-test"
  cidr = "10.40.0.0/16"
  azs  = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  env  = "prod"
}

run "nat_per_az_in_prod" {
  command = plan
  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "Prod should have one NAT gateway per AZ."
  }
}

run "private_subnets_are_slash_20" {
  command = plan
  assert {
    condition     = alltrue([for s in aws_subnet.private : endswith(s.cidr_block, "/20")])
    error_message = "Spec: private /20 per AZ for tasks."
  }
}
