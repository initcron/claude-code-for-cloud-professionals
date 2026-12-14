# Chapter 2 prompts and states

States made by `tools/new-scratch.sh ch02`:
- `before/` and `init-copy/`: base repo, no team context (versions.tf, logging.tf,
  storage.tf with three `kk-${var.env}-aps1-*` buckets including the log bucket, modules/s3_bucket).
- `after/`: base repo plus CLAUDE.md, .claude/rules/terraform.md,
  .claude/skills/kk-new-bucket and docs/retention.md (all verbatim from the chapter;
  retention.md written for the test).

| Marker | Where | Prompt |
|---|---|---|
| R2.1, R2.12 before | before/ | `Add an S3 bucket for finance's monthly reports.` |
| R2.5 | after/ | `What are this repo's conventions for a new S3 bucket?` |
| R2.6 | init-copy/ | `/init` |
| R2.7 | after/ | a non-Terraform question, `/context`, then `Read storage.tf and tell me in one line what it creates.`, then `/context` |
| R2.8 | after/ | `Finance needs a bucket for monthly reports` (skill picked up on its own), then `/kk-new-bucket` directly |
| R2.12 after | after/ | `Add an S3 bucket for finance's monthly reports.` then, if asked, `Yes, it is confidential.` |
| R2.10 | needs Gourav's yes | `Is S3 default encryption on for new objects, and since when? Give the source URL.` |
| R2.11 | needs Gourav's yes and Docker | `What is the latest AWS provider version, and what arguments does aws_s3_bucket_lifecycle_configuration accept?` |

MCP servers (do not add without Gourav's yes; they change his Claude config):

```bash
claude mcp add --transport http aws-knowledge https://knowledge-mcp.global.api.aws
claude mcp add terraform -s user -t stdio -- docker run -i --rm hashicorp/terraform-mcp-server
claude mcp add google-developer-knowledge --transport http \
  https://developerknowledge.googleapis.com/mcp \
  --header "X-Goog-Api-Key: YOUR_API_KEY"
```

The chapter's "after" answer is already in the final repo as `kiranakart-infra/finance.tf`;
compare your run against it, not the other way round.
