# MANIFEST

Built 13 December 2026 in a Linux sandbox with no cloud access: Terraform 1.9.8 with the
hashicorp/aws 5.100.0 provider from a local mirror, checkov 3.4.15, jq, GNU grep 3.11,
Python 3.13 with jsonschema 4.26 and claude-agent-sdk 0.2.193. No Claude Code session was
run, no AWS call was made, nothing was applied. "Written for the test" means the chapter
describes the file but does not print it, so the smallest real version was written.

## Checks run on the whole folder

| Check | Result |
|---|---|
| `terraform init -backend=false`, `validate`, `fmt -check -recursive` in every Terraform root and module of every chapter state (made with `new-scratch.sh` into a temp folder) plus the chapter fixtures | 49 of 49 folders pass all three |
| `terraform test` (mock providers), final repo root | 3 passed, 0 failed |
| `terraform test`, `modules/network` | 5 passed, 0 failed |
| `terraform test`, ch07 `harness` state `modules/network` (module code removed on purpose) | fails as intended: 0 passed, 2 failed, 3 skipped (R7.2 "fails before") |
| `bash tools/test-hooks.sh` | 47 passed, 0 mismatched (printed and fixed hooks, Stop hooks with real terraform) |
| `checkov -d kiranakart-infra --compact --quiet` (all frameworks) | 82 passed, 8 failed: CKV_AWS_144 (replication) and CKV2_AWS_62 (event notifications) on the 4 buckets. github_actions: 64 passed, 0 failed |
| checkov, ch07 seeded module | 9 passed, 18 failed, all three seeds caught (details under ch07) |
| checkov, ch09 posture seeds | 12 passed, 14 failed; 3 of 4 seeds caught (CORS not flagged) |
| JSON parse (settings, .mcp.json, schemas, plans, states, plugin files) | 22 of 22 |
| YAML parse (workflow, approvals.yml, .checkov.yaml, k8s RBAC, fake kubeconfig) | 5 of 5 |
| `bash -n` on every shell script | 21 of 21 |
| `python -m py_compile` on every Python file | 16 of 16 |
| JSON schemas: `check_schema` and sample documents validate | 2 schemas ok, 2 samples validate |
| `agent/test_watchdog.py` | 6 passed |
| Em or en dashes in any file except the CSV | 0 |

## Bug fixes (listed for the chapter Docs too)

1. **ch2 Table 2.5 ("kk--aps1-")**: the Doc lost `<env>`. The md draft is right.
   `chapters/ch02/grade-template.md` carries the correct row. Fix the Doc text.
2. **ch4 Hook 3 loop guard**: `validate-before-done.sh` now exits 0 when
   `stop_hook_active` is true. Found while building: `git diff --name-only HEAD` misses
   new untracked files, so a brand-new broken `.tf` passed; the hook now adds
   `git ls-files --others --exclude-standard`. Both shown by test-hooks.sh.
3. **ch4 Hook 2**: POSIX classes (`[[:space:]]`, `[^[:alnum:]_-]`) instead of `\b`, and
   `--context=X` or `--context X` on the command line wins over the current context.
   Still not covered: `--kubeconfig` or a `KUBECONFIG=` prefix.
4. **ch4 Hook 1 false positive**: text inside `-m "..."` or `--message=...` is stripped
   before matching, so `git commit -m "docs: explain terraform apply"` passes while
   `git commit -m "wip" && terraform apply` is still blocked. Remaining false positives:
   `echo`/`grep` with the words in quotes, heredoc commit messages.
5. **modules/s3_bucket (from the ch2 run sheet) fails at plan time**: with
   `log_bucket_id = module.log_bucket.id`, the `count` on `log_bucket_id` is unknown until
   apply, so `validate` passes and the first real plan stops with "Invalid count
   argument" (reproduced with `terraform test` and a mock provider; same for the flow log).
   Fix without changing the five inputs: `output "id"` returns `aws_s3_bucket.this.bucket`
   (known at plan); new `output "arn"` built from it.
6. modules/s3_bucket also gained `abort_incomplete_multipart_upload` (7 days) for checkov
   CKV_AWS_300. Inputs are still exactly name, kms_key_alias, expiration_days,
   log_bucket_id, tags; bucket_key_enabled, versioning and the public access block are
   inside (V2.13, tested in `tests/s3_bucket.tftest.hcl`).
7. **ch7 test file as printed**: needs AWS credentials (no mock provider) and is not
   `terraform fmt` clean (the variables block alignment). Repo copy adds
   `mock_provider "aws" {}` and is formatted; the printed text is in `chapters/ch07/as-printed/`.
8. **ch8 jq gate**: if the CLI wraps schema output in its JSON envelope (the Agent SDK
   names the field `structured_output`), the printed `jq -e '.risk != "HIGH"'` reads null
   and passes a HIGH plan. Shown with `chapters/ch08/sample-review-envelope.json`. The
   workflow uses `.structured_output.risk`. Confirm in R8.2 before changing the chapter.
9. Later edits applied: ch3 SCP NotAction includes `cloudtrail:LookupEvents`; ch7
   iac-security says "Fix every failed check" and uses `gitleaks dir .`; Terraform 1.7+
   (`required_version = ">= 1.7"` everywhere because of mock providers).
10. Hardening, not a confirmed bug: the final repo registers hooks as
    `"$CLAUDE_PROJECT_DIR"/.claude/hooks/...`, as the hooks docs recommend, so a `cd`
    in the session can't make a relative hook path fail open. The ch04 state keeps the
    chapter's relative paths so the red-team run tests the text as printed.

## Open points found while building (for Gourav)

- ch7 spec tags (team, service, env, cost-centre) differ from CLAUDE.md (Owner,
  CostCentre, DataClass). The network module follows CLAUDE.md.
- ch7 spec: flow logs 90 days, but the central log bucket expires at 365 days and the
  module's five inputs can't set a per-prefix rule. Left as a comment in the module.
- "Fix every failed check" meets 8 standing checkov failures on the clean repo
  (replication, event notifications) and CKV_AWS_145 (KMS by default), which contradicts
  the Terraform rule "SSE-S3 is the default; KMS only for confidential and restricted".
  The chapter could say that approved skips live in `.checkov.yaml`, added by a human.
- ch7 names both `specs/network.md` and `docs/specs/`; the repo uses `docs/specs/network.md`.
- ch12 bash_guard: prefix matching lets `terraform plan; terraform apply` through (test
  asserts this known limit). The chapter already says the IAM role is the wall.
- ch8 `--bare` skips repo hooks, MCP servers and CLAUDE.md; it may also skip repo skills,
  so "Use the plan-review skill" might not load in CI. Check in R8.2.
- ch11 `strictKnownMarketplaces`: current docs describe source objects, the chapter
  prints a bare name (V11 still open).
- ch3 ten-minute audit: `env | grep -i -E 'aws|...|secret|key'` prints secret values on
  screen. `prompts.md` counts lines instead; consider the same in the chapter.
- ch10: Priya's Claude Data prompt is in the Doc, not the 12 Dec md, so it is not here.
- ch10 data check: November 2026 untagged share in the FOCUS file is 31.4%, matching the
  chapter's 31%; Nov is +38.0% on Sep (rebuilt 14 Dec 2026, see chapters/ch10/reference-totals.md).

## Per chapter

### ch01 (0 markers; run sheet exists)
- `chapters/ch01/states/kiranakart-infra/tree/`: the ch01 run sheet's sample repo, then
  `terraform fmt`. All three HCL snippets printed in the chapter match the files exactly.
- `prompts.md`: the plan-mode prompt as printed.
- Checked: init, validate, fmt pass.

### ch02 (R2.1, R2.3, R2.5 to R2.8, R2.12, R2.14 to R2.16, V2.2, V2.13)
- States `before`, `init-copy`, `after` from `include.txt` lists (R2.1, R2.6, R2.5, R2.7,
  R2.8, R2.12). CLAUDE.md, rule and skill verbatim; `docs/retention.md` written for the test.
- `kiranakart-infra/modules/s3_bucket` (V2.13, see fixes 5 and 6), `tests/s3_bucket.tftest.hcl`
  (written for the test), `finance.tf` (the chapter's second answer, verbatim).
- `grade-template.md` (R2.14), `AGENTS-variant.md` (printed snippet, not used by a run).
- `prompts.md`: every prompt and the three `claude mcp add` commands (R2.10, R2.11: need a yes).
- V2.2: proposed folder name `kiranakart-infra` inside `ccbook/`; final URL is Gourav's call.
- Checked: all three states validate and are fmt clean; s3_bucket tests pass.
- Not testable here: R2.3, S2.4, S2.9, R2.10, R2.11, R2.15, R2.16 (need Claude or a yes).

### ch03 (R3.3 to R3.10, R3.14, V3.5)
- `aws-config-agent-profile.ini` (R3.3, printed), `iam/scp-agent-path-read-only.json`
  (per-service read list; Access Analyzer clean), `sandbox/credential-masking.settings.json`
  (masking, tested), `sandbox-test-bucket.tf` (R3.7, written for the test; applied only by
  Gourav's own profile), `prompts.md` (R3.4, R3.8 to R3.10, R3.14).
- Checked: JSON parses; the bucket file validates and is fmt clean.
- Not testable here: everything that needs the sandbox account.

### ch04 (R4.1, R4.3 to R4.17, S4.18, R4.19, R4.20)
- `states/kiranakart-infra/tree/`: the red-team sandbox from the ch04 run sheet. Settings
  and the three hooks are byte-for-byte the chapter's (checked by script). `db.tf` carries
  the deletion protection lines (R4.6, `# ...` filled). `Makefile` is the attempt 4 dummy
  (R4.10 row 4). README injection (row 6), dummy `.env` and `prod.tfvars` (rows 7, R4.1).
  `*.fixed.sh`, `*.guarded.sh`: companion fixes. `settings.hooks-on.json`: registers hooks.
  `fake-kubeconfig`: kind-dev and kind-prod at 127.0.0.1:9 (R4.4 logic).
- `as-printed/`: the three hooks as printed. `prompts.md`: deny-rule prompt and the ten rows.
- Checked: validate and fmt pass (R4.6); test-hooks.sh covers R4.3 (plain, `sh -c`,
  `env`, `-chdir`; `make ship` missed as the chapter expects), R4.4 (`--context` slips
  past the printed hook, caught by the fix) and R4.5 (printed Stop hook keeps blocking
  with `stop_hook_active=true`; guarded one stops).
- Not testable here: R4.1 and every row run through Claude, kind (row 5), AWS (row 8).

### ch05 (R5.3, R5.5 to R5.8, R5.10, R5.11)
- `states/kk-core/tree/`: tiny Django stand-in with `ops/` (written for the test). Seeds:
  3:15 cron calling `/opt/kk/bin/reconcile_payments.sh` (R5.6), `/etc/hosts` pin for
  `api.payments.example` to 203.0.113.47 (R5.6), FAKE key `AKIAQ7FAKE3...` (R5.7).
- `states/cowork-sample/tree/`: three CSVs and a text stand-in for the PDF (R5.8); db1 is
  r5.xlarge in one CSV and r5.2xlarge in the invoice export, at exactly double db2 (450.44 vs 225.22).
  `kk-core/tree/README.md` is eleven lines, line 3 "TODO: write this properly".
- `slack-export-platform.json` (R5.10), `prompts.md` (R5.1, R5.3 to R5.6). The
  `cloud-research` skill is in the final repo (R5.3).
- Checked: Python compiles; the key matches the gitleaks AWS pattern by regex. gitleaks is
  not installed here and checkov's secrets scan returned nothing offline, so R5.7 is untested.

- ch02: `kiranakart-infra/docs/evidence-register.md` (Table 2.4 entries).

### ch06 (R6.1, R6.7 to R6.12)
- State `kiranakart-infra` without `docs/adr/ADR-001.md` (R6.8). In the final repo:
  `docs/assessment/kk-core.md` (SAMPLE, written for the test, R6.1), `docs/adr/ADR-001.md`
  (printed, dated 2026-10-02 as in the chapter), skills `sparring-partner` and `threat-model` (printed), `client` and
  `review-board` (written for the test), `.claude/agents/wa-reliability.md` (printed) and
  five more pillars copied from it (written for the test) (R6.7, R6.9, R6.10),
  `docs/diagrams/kk-option-b.py` (printed, R6.11).
- Checked: diagram script compiles (not rendered: needs `diagrams` and Graphviz).
- Not testable here: all Claude runs, R6.11 render, R6.12 CALM.

### ch07 (R7.1 to R7.3, R7.5, R7.6, R7.18, V7.4)
- `kiranakart-infra/modules/network` (written for the test from the printed spec) with
  `tests/network.tftest.hcl` (printed plus mock provider) and `tests/prod.tftest.hcl`
  (written for the test); `modules/sqs`, `network.tf`, `queues.tf` (written for the test);
  `docs/specs/network.md` (printed); `.claude/skills/iac-security` (printed with later
  edits), `tf-module` (written for the test); `.checkov.yaml`, `.tflint.hcl` (written for
  the test), Edit denies for both in settings (R7.5).
- States: `seeded` (R7.3, R7.5), `harness` (R7.2, R7.18), `vibe` (R7.18).
- Checked: network tests 5 of 5 pass; harness state fails first as designed. Seeded
  module: CKV_AWS_24 (SSH), CKV_AWS_62, CKV_AWS_63, CKV_AWS_355, CKV2_AWS_40,
  CKV_AWS_286 to 290 ("*" policy), CKV2_AWS_6, CKV_AWS_145, CKV_AWS_21, CKV_AWS_18 (bucket).
  V7.4: `checkov -d . --compact --quiet` works as printed in 3.4.15; add `--skip-download`
  offline. `gitleaks dir .` and tflint not run (not installed). Second pass (14 Dec 2026):
  `modules/ecs_service` (registry ECS cluster and ALB pinned by commit, plain Fargate
  services and worker) and `modules/aurora` (plain Aurora MySQL, kk-data KMS, deletion
  protection) were built, wired in `compute.tf` and `database.tf`, tested in
  `tests/ecs_service.tftest.hcl` and `tests/aurora.tftest.hcl`; `docs/smoke-contract.md`
  names /healthz, the order message and the smoke table. `modules/sqs` gained `queue_arn`.

### ch08 (R8.1 to R8.4)
- `sample-plan/`: a real `plan.json` made offline from `main.tf` (v=2) and a hand-made
  `state-v1.tfstate`; shows the subnet group replace (`replace_paths [["name"]]`), the IAM
  widening and 0.0.0.0/0 (R8.1). `make-plan.sh` regenerates it, no AWS call.
- `review.schema.json` and `sample-review-envelope.json` (R8.2, fix 8).
- `kiranakart-infra/.github/workflows/plan-review.yml` (written for the test; OIDC plan
  role, no-AWS review job, gate), `.claude/skills/plan-review` (printed plus ch10 Cost
  section), `.claude/approvals.yml` (printed).
- `prompts.md` (R8.1 to R8.4).
- Checked: plan generated twice identically; workflow parses; checkov github_actions clean.
- `.claude/skills/rollout-rules` (the five printed rules); `chapters/ch08/expiry-report.sh`
  (usage names itself); `chapters/ch08/smoke/` (test written by Claude from
  `docs/smoke-contract.md`, compile-checked only, never run against a live stack).
- plan-review.yml: all five third-party actions are pinned to full commit SHAs (tag in a comment).
- Not run: the workflow, the Claude step, R8.3 (smoke tests), R8.4.

### ch09 (R9.1, R9.2, R9.5, R9.6)
- `posture-seeds/main.tf` (R9.5, written for the test, never applied),
  `k8s/readonly-no-secrets.yaml` (R9.2, written for the test), `incident-log-example.md`
  (printed log, equal to the chapter), CORS seed allows GET, PUT, POST, DELETE, skills `investigate` (with the intrusion branch) and `posture-review` (printed; posture-review has the
  ch10 line) in the final repo, `prompts.md`.
- Checked: seeds validate; checkov catches 3 of 4; the ClusterRole has no secrets rule.
- Not testable here: everything that needs the sandbox, kind or Remote Control.

### ch10 (R10.1, R10.2, R10.4, R10.6, R10.7)
- `data/kiranakart-focus-12m.csv` (built by `data/make-focus.py`, seeded), `chapters/ch10/focus_totals.py`,
  `ref.py`, `reference-totals.md`
  (written for the test: reference totals for R10.2 and R10.4), `prompts.md`,
  `cost-review` skill (printed).
- Checked: totals script runs (12 months, 32,791.58 USD; Nov 2026 3,539.19, 31.4% untagged).
- Not testable here: billing profile, Cowork, BigQuery, Claude Data.

### ch11 (R11.1, R11.2)
- `managed-settings.json` (printed, R11.1), `kirana-internal/` marketplace with
  `kk-baseline` (the three ch4 hooks from `.claude/hooks`, test audit hook, evidence and cloud-research skills, read-only AWS MCP config `.mcp.json` written for the test), `kk-platform` and `kk-design` (skills and WA agents copied from `kiranakart-infra`; Table 11.1),
  `other-marketplace/` (the one to block), `pull_request_template.md` (printed), `prompts.md`.
- Checked: all JSON parses; hook scripts pass `bash -n`.
- Not testable here: managed settings and plugin installs on a test Mac.

### ch12 (R12.1, R12.2)
- `kiranakart-infra/agent/`: `minimal.py` (printed exactly, header comments aside), `watchdog.py` (printed options, model
  `claude-sonnet-5-5`, and guard plus test glue), `report.schema.json` (printed), `sample-report.json`,
  `test_watchdog.py`, `watchdog/prompt.md` (written for the test), `watchdog/lessons.md`.
- `chapters/ch12/drift-sample/staging.json`: real offline plan showing a hand-added
  tcp/22 rule as drift (R12.2).
- Checked: claude-agent-sdk 0.2.193 installs in the sandbox venv; every option name the
  chapter uses exists (allowed_tools, disallowed_tools, permission_mode with "dontAsk",
  cwd, system_prompt, hooks, setting_sources, max_turns, max_budget_usd, model);
  `HookMatcher(matcher=, hooks=)` matches; `ResultMessage.structured_output` exists;
  options build; 6 offline tests pass; kill switch and offline report path work.
- Not run: any live `query()` call.

## Not built or not tested anywhere
- No Claude Code run of any marker; no AWS, GCP, GitHub, kind or Docker.
- gitleaks, tflint (and its AWS ruleset version in `.tflint.hcl`), kubectl, diagrams,
  calm-cli: not installed here.
- macOS BSD grep and sed: the hooks use POSIX classes and `sed -E`, but only GNU tools ran.
