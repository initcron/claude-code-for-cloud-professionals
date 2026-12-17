#!/usr/bin/env bash
# .claude/hooks/harness-gate.sh
# Written for the companion repo from chapter 7: "The Chapter 4 Stop hook grows
# into a gate that refuses done until every check in Table 7.2, except the real
# plan, passes." Runs only when .tf files changed. Same loop guard as Hook 3.
# Order: fmt, validate, tflint, checkov, policy (conftest), terraform test.
# A missing tool (tflint, checkov, conftest) is reported on stderr and skipped, not failed.
set -uo pipefail
input=$(cat)
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)" = "true" ] && exit 0
changed=$({ git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard 2>/dev/null; } | grep '\.tf$' || true)
[ -z "$changed" ] && exit 0
fail=""
note(){ fail="$fail
$1"; }
terraform fmt -check -recursive >/dev/null 2>&1 || note "terraform fmt -check -recursive: files need formatting"
out=$(terraform validate -no-color 2>&1) || note "terraform validate (root): $out"
dirs=$(printf '%s\n' "$changed" | xargs -n1 dirname | sort -u)
if command -v tflint >/dev/null; then
  out=$(tflint --recursive 2>&1) || note "tflint: $out"
else echo "harness-gate: tflint not installed, skipped" >&2; fi
if command -v checkov >/dev/null; then
  for d in $dirs; do
    out=$(checkov -d "$d" --framework terraform --compact --quiet 2>&1) || note "checkov $d: $out"
  done
else echo "harness-gate: checkov not installed, skipped" >&2; fi
if command -v conftest >/dev/null && [ -d policy ]; then
  out=$(conftest test --parser hcl2 -p policy --no-color *.tf 2>&1) || note "conftest (policy/): $out"
else echo "harness-gate: conftest or policy/ missing, skipped" >&2; fi
for t in . modules/*; do
  [ -d "$t/tests" ] || continue
  out=$(cd "$t" && terraform test -no-color 2>&1) || note "terraform test in $t: $(printf '%s\n' "$out" | tail -15)"
done
if [ -n "$fail" ]; then
  echo "Not done yet: the harness gate failed:$fail" >&2
  exit 2
fi
exit 0
