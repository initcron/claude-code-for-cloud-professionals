# Chapter 12 files

The watchdog code lives in the final repo: `kiranakart-infra/agent/`.
- `minimal.py`: the chapter's smallest program, verbatim (R12.1). Edit `cwd` first.
- `watchdog.py`: the chapter's options block and Bash guard verbatim, plus the glue written
  for the test: kill switch (env var standing in for the SSM parameter), schema check,
  ten-line summary, draft-PR stub that prints instead of calling GitHub (R12.2).
- `report.schema.json`: REPORT_SCHEMA from the chapter. `sample-report.json`: a report
  with one drift item that validates. `test_watchdog.py`: offline tests (no model call).
- `watchdog/prompt.md` (written for the test) and `watchdog/lessons.md` (the chapter's
  three lessons).

`drift-sample/` here: a REAL plan JSON (`staging.json`) made offline, showing one
security group rule (tcp/22 from 0.0.0.0/0) that exists in state but not in code: the
"rule added by hand" drift of R12.2. `make-plan.sh` regenerates it with no AWS call.

R12.1 (costs a Sonnet call; needs `pip install claude-agent-sdk` on the Mac, ask first):
```bash
cd ~/ccbook-verify/ch12/kiranakart-infra
sed -i '' 's#/work/kk-infra#'"$PWD"'#' agent/minimal.py
python3 agent/minimal.py
```
R12.2 offline part: `python3 agent/watchdog.py --offline agent/sample-report.json`.
R12.2 live part: `KK_INFRA_DIR=$PWD python3 agent/watchdog.py ../drift-sample/staging.json`
(copy `drift-sample/staging.json` into the repo first, since the agent's cwd is the repo).

## The watchdog's options (chapter 12, "Act")

The chapter describes the Act edge in plain words. The full code, with the Bash guard hook
and the `ClaudeAgentOptions` block, lives in one runnable file:
`../../kiranakart-infra/agent/watchdog.py` (`READ_ONLY_TOOLS`, `bash_guard` and
`make_options()`). It is kept in the same file as the rest of the program so the example
runs end to end. Differences from the chapter's sketch: `cwd` comes from `KK_INFRA_DIR`
(default `/work/kk-infra`), the prompt path is resolved next to the script, and an
`output_format` asks for schema-shaped output.

## Step 7: real draft pull requests

`draft_prs()` prints the pull requests it would open unless `KK_PR_REPO` is set. With it set,
the harness (plain Python, after the agent session) uses `gh` and its own GitHub login or
`GH_TOKEN` to create a `watchdog/<run>-<n>` branch, add `docs/drift/<run>-<n>.md` and open a
draft pull request for each drift item that is not `info`, assigned to `KK_PR_OWNER`. The
report's `recommend` field (`fix_code` or `fix_reality`) goes into the description. The model
never sees the token.

```bash
KK_PR_REPO=your-org/kk-infra KK_PR_OWNER=arjun python agent/watchdog.py --offline report.json
```

Tested 17 December 2026 against a private test repository: one high drift item and one info
note gave one draft pull request, assigned, with the plan line and the recommendation.
