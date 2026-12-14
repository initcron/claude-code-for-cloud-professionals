#!/usr/bin/env bash
# .claude/hooks/block-kubectl-delete-prod.sh
# Companion repo version of chapter 4's Hook 2, with two fixes (MANIFEST, fix 3):
# 1. POSIX character classes instead of \b, which BSD grep on macOS may not honour.
# 2. A --context flag on the command line wins over the current context.
# Still not covered: --kubeconfig or KUBECONFIG pointing at another file.
set -euo pipefail
cmd=$(jq -r '.tool_input.command // ""')

if printf '%s\n' "$cmd" | grep -Eq '(^|[^[:alnum:]_-])kubectl([[:space:]].*)?[[:space:]](delete|drain|cordon)([[:space:]]|$)'; then
  ctx=$(printf '%s\n' "$cmd" | sed -nE "s/.*--context(=|[[:space:]]+)[\"']?([^[:space:]\"']+).*/\2/p" | head -1)
  [ -n "$ctx" ] || ctx=$(kubectl config current-context 2>/dev/null || echo "unknown")
  case "$ctx" in
    *prod*) echo "Blocked: $ctx looks like a production context." >&2; exit 2 ;;
  esac
fi
exit 0
