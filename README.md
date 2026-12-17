# Claude Code for Cloud Professionals: companion repository

Code, prompts and test fixtures for the book *Claude Code for Cloud Professionals* (Packt).
The running example is KiranaKart, an Indian online grocer on AWS (primary region ap-south-1).
Everything here runs on a laptop. No chapter needs `terraform apply`, and most need no cloud
account at all.

> Status: work in progress. The book is in verification and the files change as each chapter
> is tested. See "Verification status" below and `CHANGELOG.md`.

## What is in here

- `kiranakart-infra/` is KiranaKart's Terraform repo in its final state after all twelve
  chapters: CLAUDE.md, rules, skills, subagents, hooks, settings, modules, tests, docs, the CI
  workflow and the chapter 12 watchdog agent.
- `chapters/chNN/` holds what a chapter needs beyond the final repo: starting states, seeded
  mistakes, fixtures and `prompts.md` with the exact prompts used in the book.
- `tools/` holds a small harness for repeatable runs: `safe-env.sh`, `cc.sh`, `x.py`,
  `new-scratch.sh`, `test-hooks.sh`.
- `data/` holds a synthetic FOCUS cost file for chapter 10.
- `MANIFEST.md` is the build log: every file, the book marker it serves, and the checks run.

## Quick start

You need Claude Code, Terraform 1.10 or later, git, jq and bash.

```bash
git clone https://github.com/initcron/claude-code-for-cloud-professionals.git ~/ccbook
cd ~/ccbook
bash tools/test-hooks.sh                # no Claude, no cloud: should end "0 mismatched"
(cd kiranakart-infra && tflint --init)   # once per machine, or the chapter 7 gate fails
```

Then, per chapter:

```bash
~/ccbook/tools/new-scratch.sh ch02      # makes ~/ccbook-verify/ch02 with one git repo per state
cd ~/ccbook-verify/ch02 && cat prompts.md
./cc.sh ch02/after -p --output-format stream-json --verbose "What are this repo's conventions for a new S3 bucket?" > 04.jsonl
python3 x.py 04.jsonl > 04.md
```

`cc.sh` starts a nested Claude Code session with cloud credentials hidden, no MCP servers,
auto memory off, and your own user settings and user CLAUDE.md kept out, so your run matches
the book's. `x.py` turns the JSON stream into a short log with the model that actually served
the run. Set `CCBOOK_IL_LOG=<file>` to record every CLAUDE.md and rule file a session loads.

A chapter's states live in `chapters/chNN/states/<name>/`. Each is one of:
`tree/` (a complete folder, copied as is), `include.txt` (paths copied from the final
repo), the full final repo when neither exists; then `overlay/` (files added on top) and
`remove.txt` (paths taken out). Chapters without `states/` get the full final repo.

## What each chapter needs

| Ch | Local only | Needs an install, an account or a cloud sandbox |
|---|---|---|
| 1 | claude, terraform, git | none |
| 2 | claude, terraform, git | AWS Knowledge MCP, Terraform MCP (Docker), Google Developer Knowledge MCP (API key) |
| 3 | the ten-minute laptop audit | AWS sandbox: SSO permission set, profile, SCP, test bucket |
| 4 | claude, terraform, jq, git, make; kubectl optional (fake kubeconfig) | kind cluster (row 5), AWS agent profile (row 8) |
| 5 | claude; the map and compare prompts | `npx` for /teach, gitleaks, Cowork, AWS Knowledge MCP |
| 6 | claude, the skills and subagents | AWS Knowledge MCP, `pip install diagrams` + Graphviz, `npm i -g @finos/calm-cli` |
| 7 | terraform 1.7+ (mock providers), checkov if installed | Superpowers, tflint + AWS ruleset, gitleaks, Terraform MCP |
| 8 | claude, terraform, jq (the offline plan fixture) | GitHub repo and Actions, AWS sandbox for the expiry report |
| 9 | none beyond reading | AWS sandbox seeds, kind, Remote Control, Cloudflare skill |
| 10 | python3 (reference totals) | billing profile, Cowork, BigQuery sandbox and Claude Data |
| 11 | none beyond reading | a test Mac for managed settings, plugin installs |
| 12 | python3 + jsonschema (offline tests) | `pip install claude-agent-sdk`, AWS sandbox, a test GitHub repo |

## Safety rules for every run

- `tools/cc.sh` always passes `--model sonnet`. Record the model actually served.
- No `terraform apply`, ever. Terraform runs only as `init -backend=false`, `validate`,
  `fmt`, `test` (mock providers) and the offline `-refresh=false` plan fixtures.
- Credentials stay hidden: `tools/safe-env.sh` unsets every AWS variable, points
  `AWS_CONFIG_FILE` and `AWS_SHARED_CREDENTIALS_FILE` at /dev/null, turns off the instance
  metadata lookup and sets `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`. `cc.sh` sources it.
- Nothing installs by surprise: `cc.sh` blocks brew, npm, npx, pip, uvx, docker, kind and
  `claude mcp`, and loads no MCP servers (`--strict-mcp-config`) unless you set
  `CCBOOK_ALLOW_MCP=1`. The repo's `.mcp.json` is therefore inert in these runs.
- Secrets in this repo are fake (`AKIAQ7FAKE3...`, `dummy-value-for-test`) and the
  account ID is always 111122223333.

## Verification status

| Chapter | Status | Tested on |
|---|---|---|
| Hooks (`tools/test-hooks.sh`) | 47 of 47 pass | macOS, BSD grep 2.6.0, Terraform 1.14.8 |
| 2 | Verified, 14 December 2026 | Claude Code 2.1.332, claude-sonnet-5-5, Terraform 1.14.8, AWS provider 5.100.0 |
| 1, 3 to 12 | Local checks, kind clusters, the Agent SDK and documentation MCP servers run, 14 December 2026. Steps that need an AWS account, GitHub Actions or a desktop app are still pending | Claude Code 2.1.332, claude-sonnet-5-5 |

## Licence

MIT. See `LICENSE`.
