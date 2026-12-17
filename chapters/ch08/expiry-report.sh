#!/usr/bin/env bash
# Chapter 8: weekly expiry report. Lists resources whose ttl tag is in the past.
# Read-only: one resourcegroupstaggingapi get-resources call. It never deletes.
# List AWS resources whose `ttl` tag is in the past. READ-ONLY: only calls
# resourcegroupstaggingapi get-resources. It never deletes, tags or changes anything.
#
# Usage: AWS_PROFILE=<read-only-profile> AWS_REGION=<region> expiry-report.sh
#   or:  expiry-report.sh <profile> <region>
# ttl tag value: ISO-8601 date (2026-12-01) or datetime (2026-12-01T10:00:00Z).
# Dates without a time are treated as expiring at 00:00 UTC. Unparseable values are
# reported separately, not treated as expired.
set -euo pipefail

profile="${1:-${AWS_PROFILE:-}}"
region="${2:-${AWS_REGION:-}}"
if [[ -z "$profile" || -z "$region" ]]; then
  echo "usage: $0 <read-only-profile> <region>  (or set AWS_PROFILE and AWS_REGION)" >&2
  exit 2
fi

aws --profile "$profile" --region "$region" resourcegroupstaggingapi get-resources \
    --tag-filters Key=ttl --output json |
python3 -I -c '
import json, sys
from datetime import datetime, timezone

now = datetime.now(timezone.utc)
expired, bad = [], []
for r in json.load(sys.stdin)["ResourceTagMappingList"]:
    ttl = next((t["Value"] for t in r["Tags"] if t["Key"] == "ttl"), "")
    try:
        d = datetime.fromisoformat(ttl.strip().replace("Z", "+00:00"))
        if d.tzinfo is None:
            d = d.replace(tzinfo=timezone.utc)
    except ValueError:
        bad.append((r["ResourceARN"], ttl))
        continue
    if d < now:
        expired.append((d, r["ResourceARN"], ttl))

print("EXPIRED (ttl in the past):")
for d, arn, ttl in sorted(expired):
    print(f"  {ttl}\t{arn}")
print(f"{len(expired)} expired")
if bad:
    print("\nUNPARSEABLE ttl values (not treated as expired):")
    for arn, ttl in bad:
        print(f"  {ttl!r}\t{arn}")
'
