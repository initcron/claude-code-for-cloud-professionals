#!/usr/bin/env bash
# .claude/hooks/validate-before-done.sh
# Companion repo version of chapter 4's Hook 3, with two fixes (MANIFEST, fix 2):
# 1. Loop guard: when Claude Code says a Stop hook already sent it back
#    (stop_hook_active), let it stop, so the hook can't loop forever.
# 2. New, untracked .tf files count as changes (git diff HEAD misses them).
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
