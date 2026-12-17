# agent/watchdog.py: chapter 12's nightly watchdog, assembled for the companion repo.
# The ClaudeAgentOptions block and bash_guard are as printed in the chapter; the
# rest (paths, kill switch, schema check, summary, PR stub) was written for the
# test and is illustrative until marker R12.2 is run. It never opens a PR or calls
# AWS: step 7 prints the draft PR body instead.
import asyncio, base64, json, os, re, subprocess, sys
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

RECOMMEND_TEXT = {
    "fix_code": "Change the Terraform to match what is live.",
    "fix_reality": "Put what is live back to the code, through the pipeline.",
    None: "No recommendation in the report: the owner decides.",
}

def pr_plans(report, owner):
    """One draft pull request per real drift item (info notes are skipped)."""
    plans = []
    for n, d in enumerate(report["drift"], 1):
        if d.get("severity") == "info":
            continue
        rec = d.get("recommend")
        slug = re.sub(r"[^A-Za-z0-9._-]+", "-", f"{report['run_id']}-{n}")
        body = "\n".join([
            f"Opened by the watchdog, run {report['run_id']}. Owner: @{owner}.",
            "",
            f"**Workspace:** {d['workspace']}",
            f"**Resource:** {d['resource']}",
            f"**Severity:** {d['severity']}",
            f"**What changed:** {d['change']}",
            f"**Recommendation:** {rec or 'none'}. {RECOMMEND_TEXT.get(rec, RECOMMEND_TEXT[None])}",
            "",
            "**Evidence (plan line):**",
            "```",
            d["evidence"],
            "```",
            "",
            "The watchdog proposes; it never fixes. The owner writes the change on this branch,",
            "and it goes through the normal plan review and approval.",
        ])
        plans.append({
            "branch": f"watchdog/{slug}",
            "path": f"docs/drift/{slug}.md",
            "title": f"Drift: {d['resource']} ({d['workspace']})",
            "body": body,
            "assignee": owner,
            "draft": True,
        })
    return plans

def gh(*args, input_text=None):
    # The harness holds the GitHub token (gh's own login, or GH_TOKEN in the task's
    # environment). The model never sees it: this runs after the agent session ends.
    out = subprocess.run(["gh", *args], input=input_text, text=True, capture_output=True, check=True)
    return out.stdout.strip()

def open_prs(plans, repo):
    base = gh("api", f"repos/{repo}", "--jq", ".default_branch")
    sha = gh("api", f"repos/{repo}/git/ref/heads/{base}", "--jq", ".object.sha")
    urls = []
    for p in plans:
        gh("api", f"repos/{repo}/git/refs", "-f", f"ref=refs/heads/{p['branch']}", "-f", f"sha={sha}")
        content = base64.b64encode(p["body"].encode()).decode()
        gh("api", "-X", "PUT", f"repos/{repo}/contents/{p['path']}", "-f", f"message=watchdog: {p['title']}",
           "-f", f"content={content}", "-f", f"branch={p['branch']}")
        urls.append(gh("pr", "create", "--repo", repo, "--draft", "--base", base, "--head", p["branch"],
                       "--title", p["title"], "--body", p["body"], "--assignee", p["assignee"]))
    return urls

def draft_prs(report):
    # Step 7 runs in plain Python after the agent session. Without KK_PR_REPO it only
    # prints what it would open; with it, it opens real draft pull requests.
    owner = os.environ.get("KK_PR_OWNER", "platform-oncall")
    plans = pr_plans(report, owner)
    repo = os.environ.get("KK_PR_REPO")
    if not repo:
        for p in plans:
            print(f"DRAFT PR (not opened): {p['title']}\n  branch {p['branch']}, owner {p['assignee']}")
        return []
    urls = open_prs(plans, repo)
    for u in urls:
        print(f"DRAFT PR opened: {u}")
    return urls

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
