# focus_totals.py: reference numbers from the synthetic FOCUS file, written for the test.
# Use them to check a dashboard or workbook Claude builds (R10.2, R10.4): its totals
# should match these to the cent. Standard library only.
# Usage: python3 focus_totals.py ../../data/kiranakart-focus-12m.csv
import csv, json, sys
from collections import defaultdict

month, untagged, svc_month = defaultdict(float), defaultdict(float), defaultdict(float)
for r in csv.DictReader(open(sys.argv[1])):
    m, c = r["BillingPeriodStart"][:7], float(r["BilledCost"])
    month[m] += c
    tags = json.loads(r["Tags"] or "{}")
    if not tags.get("team"):
        untagged[m] += c
    svc_month[(r["ServiceName"], m)] += c

print("month    total_usd  untagged_share")
for m in sorted(month):
    print(f"{m}  {month[m]:9.2f}  {untagged[m] / month[m]:6.1%}")
print(f"12-month total: {sum(month.values()):.2f} USD")
last = max(month)
print(f"\nBy service, {last}:")
for (s, m), c in sorted(svc_month.items(), key=lambda kv: -kv[1]):
    if m == last:
        print(f"  {c:9.2f}  {s}")
