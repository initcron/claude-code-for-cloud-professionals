# ref.py: reference numbers for Chapter 10 from the synthetic FOCUS file (python3, standard library).
# Usage: python3 ref.py ../../data/kiranakart-focus-12m.csv
# Weekly, team, NAT and pre-migration numbers (answer keys for R10.1, R10.2, R10.4, R10.7)
# plus the story arithmetic: Nov vs Sep, the named causes, and the post-fix run rate.
import csv, json, sys
from collections import defaultdict
rows = list(csv.DictReader(open(sys.argv[1])))
team = lambda r: json.loads(r["Tags"] or "{}").get("team") or "(untagged)"
c = lambda r: float(r["BilledCost"])
def agg(a, b, key):
    d = defaultdict(float)
    for r in rows:
        if a <= r["ChargePeriodStart"] <= b: d[key(r)] += c(r)
    return d
month = agg("2025-12-01", "2026-11-30", lambda r: r["BillingPeriodStart"][:7])
print("monthly totals:", {k: round(v, 2) for k, v in sorted(month.items())})
print(f"12-month total: {sum(month.values()):.2f}")
for name, key in (("service", lambda r: r["ServiceName"]), ("team", team)):
    p, l = agg("2026-11-17", "2026-11-23", key), agg("2026-11-24", "2026-11-30", key)
    print(f"7 days by {name} (17-23 Nov vs 24-30 Nov):")
    for k in sorted(set(p) | set(l)): print(f"  {k:32} {p[k]:8.2f} {l[k]:8.2f} {(l[k] - p[k]) / p[k]:+7.1%}")
    print(f"  {'TOTAL':32} {sum(p.values()):8.2f} {sum(l.values()):8.2f} {sum(l.values()) / sum(p.values()) - 1:+7.1%}")
old = {r["ResourceId"] for r in rows if r["ChargePeriodStart"] < "2026-11-24" and team(r) == "(untagged)"}
new = {r["ResourceId"] for r in rows if r["ChargePeriodStart"] >= "2026-11-24" and team(r) == "(untagged)"} - old
print("new untagged resources in the last 7 days:", sorted(new) or "none")
nov = agg("2026-11-01", "2026-11-30", team)
print("November by team:", {k: round(v, 2) for k, v in sorted(nov.items())})
print(f"November untagged share: {nov['(untagged)'] / month['2026-11']:.1%}")
print("November untagged resources:", sorted({r["ResourceId"] for r in rows if r["ChargePeriodStart"] >= "2026-11-01" and team(r) == "(untagged)"}))
print("November by service:", {k: round(v, 2) for k, v in sorted(agg("2026-11-01", "2026-11-30", lambda r: r["ServiceName"]).items(), key=lambda kv: -kv[1])})
nat = agg("2025-12-01", "2026-11-30", lambda r: r["BillingPeriodStart"][:7] if "NatGateway" in r["x_UsageType"] else "other")
print("NAT gateway (hours + data) by month:", {k: round(v, 2) for k, v in sorted(nat.items()) if k != "other"})
natu = agg("2026-10-01", "2026-11-30", lambda r: (r["BillingPeriodStart"][:7], r["x_UsageType"]) if "NatGateway" in r["x_UsageType"] else ("", ""))
print("NAT by usage type:", {f"{m} {u}": round(v, 2) for (m, u), v in sorted(natu.items()) if m})
pre = [month[k] for k in sorted(month) if k < "2026-10"]
S, N = month["2026-09"], month["2026-11"]
print(f"pre-migration (Dec-Sep) monthly average {sum(pre) / len(pre):.2f}, min {min(pre):.2f}, max {max(pre):.2f}; Sep 2026 {S:.2f}")
print(f"Oct 2026 (migration month) {month['2026-10']:.2f}; Nov 2026 {N:.2f}; Nov vs Sep {N / S - 1:+.1%}")
ec2 = {r["ResourceId"] for r in rows if r["ChargePeriodStart"] < "2026-10-06" and r["ResourceId"].startswith("i-0kkold")}
print("old EC2 instances:", len(ec2), sorted(ec2))
line = lambda m, pred: sum(c(r) for r in rows if r["BillingPeriodStart"][:7] == m and pred(r))
boxes = line("2026-09", lambda r: r["ResourceId"].startswith("i-0kkold"))
fg = line("2026-11", lambda r: r["ServiceName"] == "AWS Fargate")
print(f"six EC2 boxes Sep {boxes:.2f}; Fargate Nov {fg:.2f} ({fg / boxes:.1%} of the boxes)")
app1 = line("2026-11", lambda r: r["ResourceId"] == "i-0kkold-app1")
print(f"rollback box i-0kkold-app1 Nov {app1:.2f} = {app1 / 30:.2f} a day")
nat_h = line("2026-11", lambda r: "NatGateway-Hours" in r["x_UsageType"]); nat_d = line("2026-11", lambda r: "NatGateway-Bytes" in r["x_UsageType"])
print(f"NAT hours Nov {nat_h:.2f} (0.056 x 24 x 30 = {0.056 * 24 * 30:.2f}); NAT data processing Nov {nat_d:.2f}")
ing = lambda m: line(m, lambda r: r["ServiceName"] == "Amazon CloudWatch" and "DataProcessing" in r["x_UsageType"])
sto = lambda m: line(m, lambda r: r["ServiceName"] == "Amazon CloudWatch" and "Storage" in r["x_UsageType"])
print(f"CloudWatch ingestion Sep {ing('2026-09'):.2f} -> Nov {ing('2026-11'):.2f} ({ing('2026-11') / ing('2026-09'):.2f}x); storage Sep {sto('2026-09'):.2f} -> Nov {sto('2026-11'):.2f}")
aur = line("2026-11", lambda r: r["ServiceName"] == "Amazon Aurora")
db = line("2026-09", lambda r: r["ResourceId"] == "i-0kkold-db")
print(f"Aurora Nov {aur:.2f} vs old MySQL box i-0kkold-db Sep {db:.2f}")
# Post-fix run rate: November lines, fixes applied at these stated rates (assumptions, not in the file).
FIX = {"old box off": 1.00, "NAT data processing cut": 0.60, "log ingestion (debug to info)": 0.45, "log storage (30-day retention)": 0.60, "Fargate right-sized": 0.36}
cuts = {"old box off": app1 * FIX["old box off"], "NAT data processing cut": nat_d * FIX["NAT data processing cut"],
        "log ingestion (debug to info)": line("2026-11", lambda r: r["ResourceId"] == "kk-prod-logs" and "DataProcessing" in r["x_UsageType"]) * FIX["log ingestion (debug to info)"],
        "log storage (30-day retention)": line("2026-11", lambda r: r["ResourceId"] == "kk-prod-logs" and "Storage" in r["x_UsageType"]) * FIX["log storage (30-day retention)"],
        "Fargate right-sized": fg * FIX["Fargate right-sized"]}
# The VPC endpoints that cut NAT data processing cost money too (AWS Pricing API, Asia Pacific
# (Mumbai), checked 17 Dec 2026): interface endpoints $0.013 an hour per AZ plus $0.01 per GB.
# Three interface endpoints (ecr.api, ecr.dkr, logs) in three AZs for 730 hours; S3 uses the free
# gateway endpoint. Worst case: all moved traffic is charged at the interface rate.
NAT_PER_GB, EP_HOUR, EP_PER_GB = 0.056, 0.013, 0.01
moved_gb = nat_d / NAT_PER_GB * FIX["NAT data processing cut"]
cuts["VPC endpoints (hours, 3 x 3 AZs)"] = -(3 * 3 * 730 * EP_HOUR)
cuts["VPC endpoints (data processed)"] = -(moved_gb * EP_PER_GB)
print("post-fix run rate (Nov lines, fixes at stated rates):")
for k, v in cuts.items(): print(f"  {k:34} {-v:+9.2f}" + (f"  (rate {FIX[k]:.0%})" if k in FIX else "  (added cost)"))
after = N - sum(cuts.values())
print(f"  November {N:.2f} - savings {sum(cuts.values()):.2f} = {after:.2f}; vs Sep {S:.2f}: {after / S - 1:+.1%}; vs Nov {after / N - 1:+.1%}")
