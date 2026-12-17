#!/usr/bin/env bash
# .claude/hooks/block-kubectl-delete-prod.sh
set -euo pipefail
cmd=$(jq -r '.tool_input.command // ""')
if echo "$cmd" | grep -Eq 'kubectl\b.*\b(delete|drain|cordon)\b'; then
  ctx=$(printf '%s\n' "$cmd" | sed -nE "s/.*--context(=|[[:space:]]+)[\"']?([^[:space:]\"']+).*/\2/p" | head -1)
  [ -n "$ctx" ] || ctx=$(kubectl config current-context 2>/dev/null || echo "unknown")
  case "$ctx" in
    *prod*) echo "Blocked: $ctx looks like a production context." >&2; exit 2 ;;
  esac
fi
exit 0
