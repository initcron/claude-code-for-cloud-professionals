#!/usr/bin/env bash
# Regenerates staging.json offline: state-drift.tfstate holds an SSH rule
# (tcp/22 from 0.0.0.0/0) that someone "added by hand"; the code doesn't have it.
# The plan shows Terraform removing it, which is how drift looks. No AWS call.
set -euo pipefail
cd "$(dirname "$0")"
. "$(dirname "$0")/../../../tools/safe-env.sh"
terraform init -input=false >/dev/null
terraform plan -refresh=false -lock=false -state=state-drift.tfstate -out=tfplan -input=false -no-color | tail -1
terraform show -json tfplan > staging.json
rm -f tfplan
echo "wrote staging.json"
