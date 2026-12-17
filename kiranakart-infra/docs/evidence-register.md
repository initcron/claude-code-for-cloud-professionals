# Evidence register

What Claude claimed, how sure anyone is, and where each claim was used (Table 2.4, first entries).

| Claim | Label | Source | Checked on | Used in |
|---|---|---|---|---|
| New S3 objects get SSE-S3 by default | Sourced | AWS What's New, Jan 2023 | 12 Dec 2026 | Terraform rule, encryption line |
| Bucket keys cut KMS request costs by up to 99% | Sourced | S3 User Guide, bucket keys | 12 Dec 2026 | Finance bucket PR |
| Finance retention is seven years | Checked | docs/retention.md | 12 Dec 2026 | kk-new-bucket skill |
| AWS provider 5.x supports bucket_key_enabled | Unverified | | | Waiting on Terraform MCP lookup |
