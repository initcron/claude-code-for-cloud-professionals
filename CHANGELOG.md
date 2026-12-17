# Changelog

All notable changes to this repository are recorded here. Versions follow semantic versioning.

## [Unreleased]

## [0.4.2] - 2026-12-17

### Changed
- ch10 `ref.py` and `reference-totals.md`: the post-fix total now counts the VPC endpoints' own cost (three interface endpoints in three AZs, Mumbai prices from the AWS Pricing API). The new platform comes to about $2,522 a month, about the same as the old box ($2,565), not 6% less.

## [0.4.1] - 2026-12-17

### Added
- Policy as code in the chapter 7 gate: `policy/kiranakart.rego` (CLAUDE.md house rules) with unit tests; the gate runs `conftest` when installed.
- The watchdog opens real draft pull requests when `KK_PR_REPO` is set; the report gains a `recommend` field. Tested against a private repo.
- `.terraform.lock.hcl` for kiranakart-infra; ch11 MCP allowlist and telemetry test file and results.

### Changed
- `modules/sqs` takes an optional `kms_key_alias`; the order events queue uses `alias/kk-data` (found by the new policy step).
- S3 backend uses `use_lockfile` and a neutral key; Terraform 1.10 or later.
- CI pins Claude Code 2.1.346 and Terraform 1.14.8; the pricing MCP server is pinned to 1.1.3.

## [0.4.0] - 2026-12-17

Companion repo additions from the chapter evergreen pass, and a full check of the repo against the book.

### Added
- ch01 `install-commands.md` and `.claude/settings.json` (plan mode by default); setup steps for a working copy of the day-one repo in `prompts.md`.
- ch02 `mcp/terraform-mcp.sh` and `mcp/google-developer-knowledge.sh` (the key comes from an environment variable).
- ch03 `sandbox/credential-masking.settings.json` (tested 15 Dec 2026).
- ch05 `teach-install.md` with the exact npx line used in testing.
- ch06 `calm/commands.md`.
- ch08 `ci/plan-review.sh`, `.claude/approvals.yml`, `expiry-report.sh` (run against a sandbox on 17 Dec 2026), `smoke/` (compile-checked only), and the `rollout-rules` skill.
- ch11 the full plugin set from Table 11.1: kk-baseline (three chapter 4 hooks, audit hook, evidence and cloud-research skills, read-only AWS MCP config), kk-platform and kk-design; `claude plugin validate` passes.
- `docs/evidence-register.md` (Table 2.4).

### Changed
- ch03 SCP moved to `iam/scp-agent-path-read-only.json` and rewritten as a per-service list of reads: IAM Access Analyzer rejects `*:Describe*`, `*:Get*` and `*:List*` (a wildcard can't stand in for the service name). The new policy has no findings.
- `.claude/approvals.yml` now uses the documented format (version 1, purpose, paths, verdict) and adds a catch-all rule, so root Terraform files, `agent/` and `tests/` can't merge unreviewed.
- ch11 `managed-settings.json` is the chapter's full file (adds the marketplace registration and the baseline plugin); `managed-settings.book.json` removed.
- ch04 `as-printed/` now holds the hooks the chapter prints (the fixed versions); `tools/test-hooks.sh` expects the same results for both sets.
- The CI workflow pins every action to a commit SHA, as chapter 8 advises.
- The watchdog names its model in full (`claude-sonnet-5-5`); `minimal.py` matches the printed program.
- Matched to the book: ch03 CloudTrail and audit commands, ch04 state deny rule, ch05 sample README and invoice, ch06 ADR-001 date and options prompt, ch07 iac-security IAM note, ch09 incident log, CORS seed and the investigate skill's intrusion branch, ch10 plan-review example.

### Removed
- ch03 `sandbox-settings.json` (it masked nothing; replaced by the masking settings file).

## [0.3.2] - 2026-12-16

Final verification pass.

### Changed
- ch11 `prompts.md`: records what the managed settings test covered and what it did not.
- `docs/assessment/kk-core.md`: the performance row names both peaks, about 3x in the evening and around 10x at festivals, to match Table 6.1.

## [0.3.1] - 2026-12-15

AWS sandbox pass.

### Fixed
- `agent/watchdog.py`: the Bash guard now allows the read-only `aws ec2 describe-`, `aws s3api list-`/`get-` and `aws cloudtrail lookup-events` calls the posture checks make (with only `aws ce` allowed, the agent reported them as not run), and the PR stub skips `info` items.
- ch10 `prompts.md`: the cost-by-tag prompt names the `kk-agent-billing` profile. As printed ("the billing profile") Claude guessed a profile called `billing` and stopped.

## [0.3.0] - 2026-12-14

Second verification pass: installs, kind clusters and documentation MCP servers.

### Added
- `modules/ecs_service` (ALB on 443, Fargate web and worker services) and `modules/aurora`
  (Aurora MySQL, KMS, deletion protection), wired from `compute.tf` and `database.tf`,
  with mock-provider tests. `docs/smoke-contract.md` names what smoke tests may rely on.
- `data/make-focus.py`: a seeded generator for the chapter 10 cost file, and
  `chapters/ch10/reference-totals.md` with the totals the chapter quotes.
- `docs/calm/`: a CALM architecture and pattern for option B that pass `calm validate`.

### Changed
- The chapter 10 cost file is rebuilt so the data tells the chapter's story: six old
  boxes, November 38% above September, a rollback box at about 12 dollars a day.
- `.checkov.yaml` records two reviewed skips (replication, event notifications);
  `tflint` and `checkov` are now clean, so the harness gate passes on a clean tree.
- Chapter 6 options prompt names Aurora MySQL and SQS for the containers option.

### Fixed
- `tools/cc.sh` failed on macOS bash 3.2 when MCP servers were enabled.
- `agent/sample-report.json` named a security group the drift plan does not have.

## [0.2.0] - 2026-12-14

First verification pass over all twelve chapters (Claude Code 2.1.332, claude-sonnet-5-5).

### Fixed
- ch08: the plan review gate read `.risk` at the top level of Claude Code's JSON output,
  which is null, so a HIGH plan passed. It now reads `structured_output` and passes only
  on LOW or MEDIUM, so a missing field or a failed run blocks too.
- ch04 and ch11: hook scripts in the chapter state and the kk-baseline plugin were not
  executable. A hook that is not executable fails open.
- ch05: the planted fake key now has the shape gitleaks expects.
- ch11: `strictKnownMarketplaces` uses source objects; the audit hook writes to
  `$KK_AUDIT_LOG` or `.kk-audit/` in the project, never to `~/.claude`.
- Deny rule for dotenv files now covers subfolders.
- review-board skill reports a risk rating per pillar, never pass or fail.
- ch09: posture seeds are plan only.
- ch12: `minimal.py` names its model; the watchdog prompt points at the right lessons file.

### Added
- ch09: `k8s/fault-checkout.yaml`, a fault fixture for the kind variant of the incident run.
- ch10: Priya's prompt and a read-only billing policy (`kk-agent-billing-policy.json`).
- ch11: `managed-settings.book.json` and `managed-settings.sources.json`.
- `.gitleaks.toml`: allowlists the one planted fake key so a whole-repo scan is clean.

## [0.1.0] - 2026-12-14

First public version. Chapter 2 is verified against Claude Code 2.1.332 (claude-sonnet-5-5);
the other chapters are built and statically checked, with Claude runs pending.

### Added
- KiranaKart final repo, chapter states, prompts, fixtures, harness and the synthetic FOCUS file.
- `LICENSE` (MIT), `CHANGELOG.md`, root `.gitignore`, a verification status table in the README.
- `tools/cc.sh`: `CCBOOK_IL_LOG` records every instruction file a nested session loads.

### Fixed
- `kk-new-bucket` skill: `allowed-tools: Bash(terraform version)`. Without it the skill
  failed to load in a headless run.
- `tools/cc.sh`: nested runs no longer load user settings, plugins or the user CLAUDE.md,
  and the Skill tool is pre-approved for headless runs.
- `tools/x.py`: no longer crashes when a stream message is a string.
- README: the `chmod` line now covers `chapters/ch04/as-printed/*.sh`.
