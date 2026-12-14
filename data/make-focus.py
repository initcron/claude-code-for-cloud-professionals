#!/usr/bin/env python3
"""make-focus.py: builds kiranakart-focus-12m.csv, the synthetic FOCUS billing file for Chapter 10.

Seeded and standard library only: the same run always writes the same bytes.
Usage: python3 make-focus.py [output.csv]   (default: kiranakart-focus-12m.csv next to this script)

The file tells the chapter's story (Dec 2025 to Nov 2026, ap-south-1, USD):
  * Dec 2025 to 5 Oct 2026: the "box" estate, six EC2 instances, steady cost.
  * 6 Oct 2026: migration to Fargate + Aurora. Five boxes stop; i-0kkold-app1 stays on as the
    "just in case" rollback target ($12.10 a day, about $363 a month).
  * Nov 2026, the first full month on the platform, is 38% above Sep 2026 (last full old month).
    Causes are separate line items: NAT gateway hours (0.056 USD/h) and NAT data processing,
    CloudWatch Logs ingestion (more than doubled), Fargate (about what the six boxes cost),
    and the rollback box.
  * The file ends on 30 Nov 2026. The fixes (old box off, NAT data processing cut, log level and
    retention, Fargate right-sized) are NOT in the file; chapters/ch10/reference-totals.md
    computes the post-fix run rate from the November lines and shows it is 6% below Sep 2026.
Tags: team, service, env. Untagged on purpose: ci-runners, the hand-made NAT gateway, the
auto-created Lambda log group, and data transfer (which cannot be tagged).
"""
import csv, json, os, random, sys
from datetime import date, timedelta

SEED = 20261130
START, END, MIGRATION = date(2025, 12, 1), date(2026, 11, 30), date(2026, 10, 6)
EC2, FARGATE, AURORA = "Amazon Elastic Compute Cloud", "AWS Fargate", "Amazon Aurora"
VPC, CW, S3 = "Amazon Virtual Private Cloud", "Amazon CloudWatch", "Amazon Simple Storage Service"
ELB, DT = "Elastic Load Balancing", "AWS Data Transfer"
CAT = {EC2: "Compute", FARGATE: "Compute", AURORA: "Databases", VPC: "Networking",
       CW: "Management and Governance", S3: "Storage", ELB: "Networking", DT: "Networking"}
FIELDS = ["BillingPeriodStart", "ChargePeriodStart", "ChargePeriodEnd", "ProviderName", "ServiceName",
          "ServiceCategory", "ResourceId", "RegionId", "ChargeCategory", "x_UsageType", "ConsumedUnit",
          "BilledCost", "EffectiveCost", "BillingCurrency", "Tags"]


def tag(team):
    return json.dumps({"team": team, "service": "kiranakart", "env": "prod"}) if team else "{}"


def ramp(d, days=10, start=0.45):
    """0 before migration, then climbs from `start` to 1 over `days` days."""
    if d < MIGRATION:
        return 0.0
    return min(1.0, start + (1 - start) * (d - MIGRATION).days / days)


def build(rng):
    """Returns a list of (service, resource, usage_type, unit, team, daily_fn(d) -> cost or None)."""
    n = lambda pct: 1 + rng.uniform(-pct, pct)   # noise factor
    old = lambda last_day=MIGRATION - timedelta(days=1): (lambda d: d <= last_day)
    items = []

    # The six EC2 boxes: fixed hourly price x 24, so the monthly cost only moves with the day count.
    boxes = [  # id, instance type, USD/hour (ap-south-1 on demand, rounded), team, still running after migration?
        ("i-0kkold-web1", "m5.2xlarge", 0.404, "core", False),
        ("i-0kkold-web2", "m5.2xlarge", 0.404, "core", False),
        ("i-0kkold-app1", "r5.2xlarge", 0.504, "core", True),    # the rollback target: 12.096 a day
        ("i-0kkold-app2", "m5.2xlarge", 0.404, "core", False),
        ("i-0kkold-worker", "m5.xlarge", 0.202, "core", False),
        ("i-0kkold-db", "r5.xlarge", 0.296, "data", False),
    ]
    for rid, itype, rate, team, stays in boxes:
        alive = (lambda d: True) if stays else old()
        items.append((EC2, rid, f"APS3-BoxUsage:{itype}", "Hours", team,
                      lambda d, rate=rate, alive=alive: rate * 24 if alive(d) else None))

    # Platform (from 6 Oct). Fargate costs about what the six boxes did, at low CPU use.
    items.append((FARGATE, "kk-prod-core-web", "APS3-Fargate-vCPU-Hours:perCPU", "Hours", "core",
                  lambda d: 36.6 * ramp(d) * n(0.02) if d >= MIGRATION else None))
    items.append((FARGATE, "kk-prod-core-worker", "APS3-Fargate-vCPU-Hours:perCPU", "Hours", "core",
                  lambda d: 15.7 * ramp(d) * n(0.025) if d >= MIGRATION else None))
    items.append((AURORA, "kk-prod-orders", "APS3-Aurora:ServerlessV2Usage", "ACU-Hr", "data",
                  lambda d: 8.4 * ramp(d, 4, 0.8) * n(0.03) if d >= MIGRATION else None))

    # NAT gateway added by hand during the cutover: hours at 0.056 USD/h, data processing per GB.
    items.append((VPC, "nat-0kkprod-a", "APS3-NatGateway-Hours", "Hours", None,
                  lambda d: 0.056 * 24 if d >= MIGRATION else None))
    items.append((VPC, "nat-0kkprod-a", "APS3-NatGateway-Bytes", "GB", None,
                  lambda d: (6.98 * (1.35 if d < MIGRATION + timedelta(days=26) else 1.0)
                             * ramp(d, 6, 0.6) * n(0.07)) if d >= MIGRATION else None))

    # CloudWatch Logs: the platform logs at debug level and nothing expires.
    def ingest(d):
        base = 1.75 if d < MIGRATION else 1.75 + (4.4 - 1.75) * ramp(d, 14, 0.3) * 1.0
        return base * n(0.04)
    items.append((CW, "kk-prod-logs", "APS3-DataProcessing-Bytes", "GB", "platform", ingest))
    items.append((CW, "kk-prod-logs", "APS3-TimedStorage-ByteHrs", "GB-Mo", "platform",
                  lambda d: (0.20 + (0.20 if d < MIGRATION else 0.20 + 0.007 * (d - MIGRATION).days)) * n(0.01)))
    items.append((CW, "kk-lambda-autolog", "APS3-DataProcessing-Bytes", "GB", None,
                  lambda d: 0.75 * ramp(d, 14, 0.3) * n(0.06) if d >= MIGRATION else None))

    # Steady supporting lines.
    items.append((ELB, "kk-prod-alb", "APS3-LoadBalancerUsage", "LCU-Hrs", "platform",
                  lambda d: (0.75 if d < MIGRATION else 0.95) * (1.1 if d.weekday() >= 5 else 1.0) * n(0.04)))
    items.append((S3, "kk-prod-assets", "APS3-TimedStorage-ByteHrs", "GB-Mo", "platform",
                  lambda d: 1.9 * (1 + 0.004 * (d - START).days / 30 * 3) * n(0.01)))
    items.append((DT, "data-transfer", "APS3-DataTransfer-Out-Bytes", "GB", None,
                  lambda d: (23.8 if d < MIGRATION else 24.3) * (1.12 if d.weekday() >= 5 else 1.0) * n(0.06)))
    items.append((EC2, "ci-runners", "APS3-SpotUsage:c6i.large", "Hours", None,
                  lambda d: 3.45 * n(0.15) if d.weekday() < 5 else None))
    return items


def main(out):
    rng = random.Random(SEED)
    items = build(rng)
    rows, d = [], START
    while d <= END:
        for svc, rid, usage, unit, team, fn in items:
            c = fn(d)
            if c is None:
                continue
            c = f"{c:.4f}"
            rows.append([d.replace(day=1).isoformat(), d.isoformat(), (d + timedelta(days=1)).isoformat(),
                         "AWS", svc, CAT[svc], rid, "ap-south-1", "Usage", usage, unit, c, c, "USD", tag(team)])
        d += timedelta(days=1)
    with open(out, "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(FIELDS)
        w.writerows(rows)
    print(f"wrote {len(rows)} rows to {out}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "kiranakart-focus-12m.csv"))
