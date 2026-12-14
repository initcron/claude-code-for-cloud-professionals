---
name: kk-new-bucket
description: Add a new S3 bucket to kiranakart-infra using the team's
  module, naming, tagging, encryption, retention and logging rules.
  Use when someone asks for a new bucket or storage location.
allowed-tools: Bash(terraform version)
---

# Add a KiranaKart S3 bucket

Current Terraform: !`terraform version`

1. Ask for purpose, owner and data class if the request doesn't say.
2. Name it kk-${var.env}-aps1-<purpose>.
3. Call modules/s3_bucket. Copy the shape from storage.tf.
4. Set tags Owner, CostCentre, DataClass.
5. confidential or restricted: kms_key_alias = "alias/kk-data".
6. Set expiration_days from the retention table in
   docs/retention.md. If the data type isn't listed, stop and ask.
7. Run terraform fmt -recursive and terraform validate.
8. Draft a PR description with a table: name, data class, KMS,
   retention, owner. End with "Needs security review: Sana".
