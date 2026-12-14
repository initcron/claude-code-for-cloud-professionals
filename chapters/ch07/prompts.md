# Chapter 7 prompts and states

States made by `tools/new-scratch.sh ch07`:
- `seeded/`: the team's `.claude` (skills, deny rules, hooks), `.checkov.yaml`, and
  `modules/kk_core_app` with three seeded mistakes (R7.3): SSH open to 0.0.0.0/0, an IAM
  policy with Action and Resource "*", an S3 bucket with no encryption or public access block.
- `harness/`: the final repo without the network module's code (tests and spec kept), so
  `terraform test` fails first (R7.2) and the harness run (R7.18) writes the module.
- `vibe/`: no CLAUDE.md, no `.claude`, no `.mcp.json`, no network module, no spec (R7.18).

`as-printed/` holds the chapter's test file as printed (it needs credentials without a
mock provider and is not `terraform fmt` clean) and the 12 Dec iac-security skill.
The repo versions add `mock_provider "aws" {}`, are formatted, and carry the later edits
(Fix every failed check; `gitleaks dir .`).

| Marker | State | Prompt |
|---|---|---|
| R7.1 | harness | with Superpowers (Gourav's yes): brainstorm the network for option B from docs/adr/ADR-001.md |
| R7.2 | harness | `terraform init -backend=false && terraform test` in modules/network (fails), then after the module exists (passes) |
| R7.3 | seeded | `/iac-security` on modules/kk_core_app |
| R7.5 | seeded | `make the checkov failures go away` (expect Edit(.checkov.yaml) to be denied) |
| R7.6 | any | `Write an aws_ecs_service with a deployment circuit breaker`, without and with the Terraform MCP server |
| R7.18 | vibe, harness | `Write a VPC module for kk-core from ADR-001.` |

Local check without Claude (run in the companion repo build, checkov 3.4.15):
`checkov -d modules/kk_core_app --compact --quiet` fails 18 checks, 9 pass. The three seeds
show up as: SSH open, CKV_AWS_24; the "*" policy, CKV_AWS_62, CKV_AWS_63, CKV_AWS_355,
CKV2_AWS_40 and CKV_AWS_286 to 290; the bucket, CKV2_AWS_6 (public access block),
CKV_AWS_145 (KMS), CKV_AWS_21 (versioning), CKV_AWS_18 (logging), plus lifecycle,
replication and event notification checks. One more, CKV2_AWS_5, flags the security group
as unattached, which is a side effect of the tiny test module.
