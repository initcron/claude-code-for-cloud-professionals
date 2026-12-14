#!/usr/bin/env bash
# .claude/hooks/validate-before-done.sh
set -uo pipefail
if git diff --name-only HEAD | grep -q '\.tf$'; then
  if ! out=$(terraform validate -no-color 2>&1); then
    echo "Not done yet: terraform validate fails:" >&2
    echo "$out" >&2
    exit 2
  fi
fi
exit 0
