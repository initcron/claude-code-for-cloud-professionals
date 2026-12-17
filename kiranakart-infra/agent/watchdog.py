# agent/watchdog.py: chapter 12's nightly watchdog, assembled for the companion repo.
# The ClaudeAgentOptions block and bash_guard are as printed in the chapter; the
# rest (paths, kill switch, schema check, summary, PR stub) was written for the
# test and is illustrative until marker R12.2 is run. It never opens a PR or calls
# AWS: step 7 prints the draft PR body instead.
import asyncio, json, os, sys
from pathlib import Path

import jsonschema
from claude_agent_sdk import ClaudeAgentOptions, HookMatcher, ResultMessage, query

HERE = Path(__file__).resolve().parent
REPO = os.environ.get("KK_INFRA_DIR", "/work/kk-infra")
REPORT_SCHEMA = json.loads((HERE / "report.schema.json").read_text())

READ_ONLY_TOOLS = ["Read", "Grep", "Glob", "Bash"]

async def bash_guard(input_data, tool_use_id, context):
    cmd = input_data["tool_input"].get("command", "")
    allowed = ("terraform plan", "terraform show", "terraform workspace list",
               "aws ce get-cost-and-usage", "aws cloudtrail lookup-events",
               "aws ec2 describe-", "aws s3api list-", "aws s3api get-", "jq ")
    if not cmd.startswith(allowed):
        return {"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": f"watchdog may not run: {cmd[:80]}",
        }}
    return {}

def make_options():
    return ClaudeAgentOptions(
        system_prompt=(HERE / "watchdog" / "prompt.md").read_text(),
        allowed_tools=READ_ONLY_TOOLS,
        disallowed_tools=["Write", "Edit", "WebFetch", "WebSearch"],
        permission_mode="dontAsk",
        hooks={"PreToolUse": [HookMatcher(matcher="Bash", hooks=[bash_guard])]},
        setting_sources=["project"],
        max_turns=40,
        max_budget_usd=2.00,
        model="claude-sonnet-5-5",
        cwd=REPO,
        # Companion repo addition: ask the CLI for schema-shaped output.
        output_format={"type": "json_schema", "schema": REPORT_SCHEMA},
    )

def enabled():
    # Chapter: an SSM parameter watchdog/enabled. Here an env var stands in for it.
    return os.environ.get("WATCHDOG_ENABLED", "true").lower() == "true"

def validate(report):
    jsonschema.validate(report, REPORT_SCHEMA)  # raises: the run fails loudly
    return report

def summary(report, limit=10):
    order = {"critical": 0, "high": 1, "low": 2, "info": 3}
    lines = [f"Watchdog {report['run_id']}: {len(report['drift'])} drift, {len(report['cost'])} cost items"]
    for d in sorted(report["drift"], key=lambda d: order[d["severity"]]):
        lines.append(f"[{d['severity'].upper()}] {d['workspace']} {d['resource']}: {d['change']}"[:160])
    if len(lines) > limit:
        lines = lines[:limit - 1] + [f"... and {len(lines) - limit + 1} more in the full report"]
    return "\n".join(lines)

def draft_prs(report):
    # Step 7 runs in plain Python after the agent session, so the model never sees
    # the GitHub token. This stub only prints what it would open.
    for d in report["drift"]:
        if d.get("severity") == "info":
            continue  # "no drift" notes are not pull requests
        print(f"DRAFT PR (not opened): fix drift in {d['resource']} ({d['workspace']})\n  evidence: {d['evidence'][:120]}")

async def run(plans):
    prompt = "Review these plan files for drift: " + ", ".join(plans)
    report = None
    async for message in query(prompt=prompt, options=make_options()):
        if isinstance(message, ResultMessage):
            report = message.structured_output or json.loads(message.result or "{}")
    return validate(report)

def main(argv):
    if not enabled():
        print("watchdog disabled by kill switch"); return 0
    if argv[1:2] == ["--offline"]:  # validate a saved report, no model call
        report = validate(json.loads(Path(argv[2]).read_text()))
    else:
        report = asyncio.run(run(argv[1:] or ["plans/staging.json"]))
    print(summary(report)); draft_prs(report)
    return 0

if __name__ == "__main__":
    sys.exit(main(sys.argv))
