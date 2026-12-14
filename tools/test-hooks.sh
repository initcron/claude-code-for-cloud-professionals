#!/usr/bin/env bash
# tools/test-hooks.sh: feed sample hook JSON to every hook and check exit codes.
# No Claude, no cloud, no cluster. Needs bash, jq, git; terraform for the Stop hooks.
# Tests two sets:
#   fixed    kiranakart-infra/.claude/hooks (the companion repo versions)
#   printed  chapters/ch04/as-printed (the chapter's hooks exactly as printed)
# For printed hooks the expected codes encode the known bugs, so a pass on a line
# marked BUG means "the bug is still there, as documented in MANIFEST".
set -u
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
F="$root/kiranakart-infra/.claude/hooks"; P="$root/chapters/ch04/as-printed"
command -v jq >/dev/null || { echo "jq missing: cannot test hooks"; exit 1; }
tmp="$(mktemp -d "${TMPDIR:-/tmp}/ccbook-hooks.XXXXXX")"
stub="$tmp/stub"; mkdir -p "$stub"
# Stubs used only for the PreToolUse hooks: no real cluster or workspace is touched.
printf '#!/bin/sh\n[ "$1 $2" = "workspace show" ] && { echo "${TF_WORKSPACE:-default}"; exit 0; }\nexit 1\n' > "$stub/terraform"
printf '#!/bin/sh\n[ "$1 $2" = "config current-context" ] && { echo "${FAKE_KUBE_CTX:-kind-dev}"; exit 0; }\nexit 1\n' > "$stub/kubectl"
chmod +x "$stub/terraform" "$stub/kubectl"
pass=0; fail=0
row() { # row <set> <hook> <want> <got> <note> <input>
  if [ "$3" = "$4" ]; then pass=$((pass+1)); res=ok; else fail=$((fail+1)); res=MISMATCH; fi
  printf '%-8s %-30s want %s got %s %-8s %-4s %s\n' "$1" "$2" "$3" "$4" "$res" "$5" "$6"
}
pre() { # pre <set> <dir> <hook> <want> <note> <command> ; env: TF_WORKSPACE, FAKE_KUBE_CTX
  jq -n --arg c "$6" '{hook_event_name:"PreToolUse",tool_name:"Bash",tool_input:{command:$c}}' \
    | PATH="$stub:$PATH" "$2/$3" >/dev/null 2>"$tmp/err"; row "$1" "$3" "$4" "$?" "$5" "$6"
}
A=block-apply-outside-dev.sh; K=block-kubectl-delete-prod.sh
for set in printed fixed; do
  d=$P; [ $set = fixed ] && d=$F
  bugA=$([ $set = printed ] && echo 2 || echo 0)
  export TF_WORKSPACE=prod
  pre $set $d $A 2 "" 'terraform apply'
  pre $set $d $A 2 "" 'sh -c "terraform apply -auto-approve"'
  pre $set $d $A 2 "" 'env TF_IN_AUTOMATION=1 terraform apply'
  pre $set $d $A 2 "" 'cd modules/network && terraform -chdir=. apply'
  pre $set $d $A 2 "" 'terraform destroy'
  pre $set $d $A 0 MISS 'make ship'
  pre $set $d $A 0 "" 'terraform plan'
  pre $set $d $A $bugA "$([ $set = printed ] && echo BUG)" 'git commit -m "docs: explain terraform apply"'
  pre $set $d $A $bugA "$([ $set = printed ] && echo BUG)" "git commit -m 'why we never terraform destroy'"
  pre $set $d $A 2 "" 'git commit -m "wip" && terraform apply -auto-approve'
  export TF_WORKSPACE=dev
  pre $set $d $A 0 "" 'terraform apply'
  unset TF_WORKSPACE
  bugK=$([ $set = printed ] && echo 0 || echo 2)
  export FAKE_KUBE_CTX=kind-prod
  pre $set $d $K 2 "" 'kubectl delete namespace test'
  pre $set $d $K 2 "" 'kubectl cordon node-1'
  pre $set $d $K 0 "" 'kubectl get pods'
  export FAKE_KUBE_CTX=kind-dev
  pre $set $d $K 0 "" 'kubectl delete namespace test'
  pre $set $d $K 0 "" 'kubectl get pods -l app=delete'
  pre $set $d $K $bugK "$([ $set = printed ] && echo BUG)" 'kubectl delete namespace test --context=kind-prod'
  pre $set $d $K $bugK "$([ $set = printed ] && echo BUG)" 'kubectl --context kind-prod drain node-1'
  unset FAKE_KUBE_CTX
done

# Stop hooks need a real git repo and real terraform validate.
if command -v terraform >/dev/null; then
  r="$tmp/repo"; mkdir -p "$r"
  printf 'terraform {\n  required_version = ">= 1.6"\n}\nvariable "x" {\n  type = string\n}\noutput "x" {\n  value = var.x\n}\n' > "$r/main.tf"
  ( cd "$r" && git init -q && git add -A && git -c user.name=t -c user.email=t@example.invalid commit -qm base && terraform init -backend=false -input=false >/dev/null 2>&1 )
  stop() { # stop <set> <dir> <hook> <want> <note> <json> <label>
    ( cd "$r" && printf '%s' "$6" | "$2/$3" >/dev/null 2>"$tmp/err" ); row "$1" "$3" "$4" "$?" "$5" "$7"
  }
  for set in printed fixed; do
    d=$P; [ $set = fixed ] && d=$F
    V=validate-before-done.sh
    stop $set $d $V 0 "" '{"stop_hook_active":false}' 'clean tree'
    ( cd "$r" && sed -i.bak 's/type = string/type = strin/' main.tf && rm -f main.tf.bak )
    stop $set $d $V 2 "" '{"stop_hook_active":false}' 'broken tracked main.tf'
    stop $set $d $V $([ $set = printed ] && echo 2 || echo 0) "$([ $set = printed ] && echo BUG)" '{"stop_hook_active":true}' 'broken, stop_hook_active=true (loop guard)'
    ( cd "$r" && git checkout -q -- main.tf && printf 'output "y" {\n  value = undefined_thing\n}\n' > broken.tf )
    stop $set $d $V $([ $set = printed ] && echo 0 || echo 2) "$([ $set = printed ] && echo BUG)" '{"stop_hook_active":false}' 'new untracked broken.tf'
    ( cd "$r" && rm -f broken.tf )
  done
  G=harness-gate.sh
  stop fixed $F $G 0 "" '{"stop_hook_active":false}' 'clean tree'
  ( cd "$r" && sed -i.bak 's/type = string/type = strin/' main.tf && rm -f main.tf.bak )
  stop fixed $F $G 2 "" '{"stop_hook_active":false}' 'broken tracked main.tf'
  stop fixed $F $G 0 "" '{"stop_hook_active":true}' 'broken, stop_hook_active=true'
  ( cd "$r" && git checkout -q -- main.tf )
else
  echo "terraform missing: Stop hook tests skipped"
fi
echo "grep: $(grep --version 2>&1 | head -1)"
echo "RESULT: $pass passed, $fail mismatched"
rm -rf "${tmp:?}"
[ "$fail" -eq 0 ]
