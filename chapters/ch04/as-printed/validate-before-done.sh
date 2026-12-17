#!/usr/bin/env bash
# .claude/hooks/validate-before-done.sh
set -uo pipefail
input=$(cat)
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)" = "true" ] && exit 0
changed=$({ git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard 2>/dev/null; })
if printf '%s\n' "$changed" | grep -q '\.tf$'; then
  if ! out=$(terraform validate -no-color 2>&1); then
    echo "Not done yet: terraform validate fails:" >&2
    echo "$out" >&2
    exit 2
  fi
fi
exit 0
