---
paths:
  - "**/*.tf"
---

# Terraform style for kiranakart-infra

- One resource type per file inside modules; callers group by service.
- Variables need a description and a type. No default for env or region.
- Use for_each over count when items have names.
- Lifecycle rules: every bucket module call sets expiration_days.
  Finance (CostCentre = FIN) keeps 2555 days (seven years).
- S3 encryption: SSE-S3 is the AWS default since 2023. Only set
  encryption explicitly for KMS (confidential and restricted data).
  Always set bucket_key_enabled = true with KMS.
- Access logs: every bucket logs to module.log_bucket.
