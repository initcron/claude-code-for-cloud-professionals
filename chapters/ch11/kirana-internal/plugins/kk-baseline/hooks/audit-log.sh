#!/usr/bin/env bash
# audit-log.sh: written for the test (chapter 11 names "an audit hook that logs every
# tool call to a central location" and leaves the method open). This test version
# appends one JSON line per tool call to a local file; a real one ships to a collector.
# Log path: $KK_AUDIT_LOG if set, else <project>/.kk-audit/audit.jsonl (never ~/.claude).
set -uo pipefail
log="${KK_AUDIT_LOG:-${CLAUDE_PROJECT_DIR:-$PWD}/.kk-audit/audit.jsonl}"
mkdir -p "$(dirname "$log")" 2>/dev/null
jq -c '{ts: (now | todate), session: .session_id, tool: .tool_name, cwd: .cwd}' >> "$log" 2>/dev/null
exit 0
