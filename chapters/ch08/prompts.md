# Chapter 8 prompts and fixtures

- `sample-plan/`: a REAL Terraform plan JSON made offline (R8.1). `main.tf` with `v=2`
  is the risky pull request: renaming the DB subnet group (forces replacement, shows as
  delete then create with `replace_paths [["name"]]`), widening an IAM policy to
  Action "*" on Resource "*", and opening 443 to 0.0.0.0/0. `state-v1.tfstate` is a
  hand-made state for the merged code (fake IDs, account 111122223333). `make-plan.sh`
  regenerates `plan.json` with `-refresh=false` and mock credentials: no AWS call.
- `review.schema.json`: the `--json-schema` from the chapter as a file.
- `sample-review-envelope.json`: written for the test, the shape the CLI is expected to
  return with `--output-format json --json-schema` (schema output under
  `structured_output`, the field name the Agent SDK's ResultMessage uses). Confirm in R8.2.
- The workflow is `kiranakart-infra/.github/workflows/plan-review.yml` (written for the test).

plan-review in a session (R8.1), in `sample-plan/`:
> Use the plan-review skill on plan.json.
Expected: the replace, the IAM wildcard and the 0.0.0.0/0 rule first, verdict HIGH.

Typed step (R8.2), in `sample-plan/` (costs a Sonnet call; needs the plan-review skill, so
copy `kiranakart-infra/.claude/skills/plan-review` next to plan.json first):
```bash
claude -p "Use the plan-review skill on plan.json." \
  --bare \
  --permission-mode dontAsk \
  --allowedTools "Read" \
  --output-format json \
  --json-schema "$(cat ../review.schema.json)" > review.json
jq -e '.structured_output.risk == "LOW" or .structured_output.risk == "MEDIUM"' review.json || { echo "High-risk plan, or no review result: human review required"; exit 1; }
```
Then check where the schema output sits (`.risk` or `.structured_output.risk`) and fix
the chapter's jq path. Note: `--bare` skips the repo's skills too, which may stop the skill
from loading; record what happens.

Smoke tests (R8.3):
> Write smoke tests for the kk-core stack from docs/specs/network.md and docs/adr/ADR-001.md. Test behaviour: a request through the load balancer, an order through the queue to the worker, a database write. Don't just check that resources exist.

Expiry report (R8.4), needs the read-only profile and the sandbox:
> Write a script that lists resources whose ttl tag is in the past, using the read-only profile. It must not delete anything.
