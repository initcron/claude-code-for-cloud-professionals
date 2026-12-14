#!/usr/bin/env bash
# Regenerates plan.json offline: v=2 is the risky pull request (a rename that
# replaces the DB subnet group, an IAM policy widened to "*", HTTPS opened to
# 0.0.0.0/0) against state-v1.tfstate (the merged code). No AWS call is made.
set -euo pipefail
cd "$(dirname "$0")"
. "$(dirname "$0")/../../../tools/safe-env.sh"
terraform init -input=false >/dev/null
terraform plan -refresh=false -lock=false -state=state-v1.tfstate -var v=2 -out=tfplan -input=false -no-color | tail -1
terraform show -json tfplan > plan.json
rm -f tfplan
echo "wrote plan.json"
