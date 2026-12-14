# kiranakart-infra

Terraform for KiranaKart's AWS platform. Region ap-south-1, three AZs.

## Checks
- Run `terraform fmt -recursive` and `terraform validate` after edits.
- Never run terraform apply, destroy or import. Plans only, and only
  when asked.
