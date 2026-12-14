#!/usr/bin/env bash
# .claude/hooks/block-apply-outside-dev.sh
# Companion repo version of chapter 4's Hook 1, with one fix (MANIFEST, fix 4):
# the text of a -m/--message argument is ignored, so a commit message that
# mentions "terraform apply" is no longer blocked. Wrappers (sh -c, env) are
# still caught; a Makefile target still is not (IAM and state locks sit below).
set -euo pipefail
cmd=$(jq -r '.tool_input.command // ""')
scan=$(printf '%s\n' "$cmd" | sed -E -e "s/(-m|--message)(=|[[:space:]]+)\"[^\"]*\"//g" -e "s/(-m|--message)(=|[[:space:]]+)'[^']*'//g")

if printf '%s\n' "$scan" | grep -Eq '(^|[^a-z])terraform([^a-z].*)? (apply|destroy)([^a-z]|$)'; then
  ws=$(terraform workspace show 2>/dev/null || echo "unknown")
  if [ "$ws" != "dev" ]; then
    echo "Blocked: terraform apply/destroy is only allowed in the dev workspace (current: $ws)." >&2
    exit 2
  fi
fi
exit 0
