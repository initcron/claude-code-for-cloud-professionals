# kiranakart-infra

Terraform for KiranaKart's AWS platform. Region ap-south-1, three AZs.
Environments: dev, staging, prod (var.env). Never hard-code region or env.

## Before you write Terraform
- Look in modules/ first. If a module exists for the resource, use it.
  Raw aws_s3_bucket, aws_instance or aws_db_instance resources are
  only allowed inside modules/.
- Read one existing caller of the module before writing a new one.

## Conventions
- Names: kk-<env>-aps1-<purpose>, lowercase, hyphens.
- Tags on every resource: Owner, CostCentre, DataClass.
  Environment and ManagedBy come from provider default_tags.
- DataClass values: public, internal, confidential, restricted.
  confidential and restricted data use KMS key alias/kk-data.

## Checks
- Run `terraform fmt -recursive` and `terraform validate` after edits.
- Never run terraform apply, destroy or import. Plans only, and only
  when asked.

## Facts that change
- For any price, quota, limit or provider version, give the source URL
  and the date you checked it. If you are going from memory, say so.

## People
- Security review: Sana. Cost questions: Vikram.
