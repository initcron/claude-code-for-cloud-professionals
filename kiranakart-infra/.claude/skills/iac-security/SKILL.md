---
name: iac-security
description: Security checks for Terraform before review. Use after writing or changing any .tf file, and before saying a module is done.
---
Run, in this order, and fix findings before moving on:
1. `checkov -d . --compact --quiet` (or `trivy config .`). Fix every failed check. For any finding you think is a false positive, do not suppress it: list it for a human with your reasoning.
2. `gitleaks dir .`: no secrets in code, ever.
3. For every IAM policy document: list each action and resource, flag any `*` in either, and propose the narrowest version. Validate with `aws accessanalyzer validate-policy` when credentials allow; the role needs access-analyzer:ValidatePolicy.
4. Check: no security group allows 0.0.0.0/0 except port 443 on the ALB; no S3 bucket without public access block; encryption on every data store; logging on.
5. Write a short security note in the PR description: what was checked, what was fixed, what needs a human.
Never add a skip or suppression comment yourself.
