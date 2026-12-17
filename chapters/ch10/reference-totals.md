# Chapter 10 reference totals (answer keys)

Source: `data/kiranakart-focus-12m.csv`, rebuilt on 14 Dec 2026 by `data/make-focus.py` (seeded, standard library;
same bytes every run). 4,332 rows, 927 KB, Dec 2025 to Nov 2026, ap-south-1, USD, tags team/service/env.
Every number below comes from `python3 chapters/ch10/ref.py data/kiranakart-focus-12m.csv` and
`python3 chapters/ch10/focus_totals.py data/kiranakart-focus-12m.csv`. These replace the old numbers
(12-month 15,336.52; Nov 2,577.73; untagged 808.48; NAT Oct 636.80, Nov 573.90; pre-migration 991.67).

## Totals (R10.2 workbook, R10.4 dashboard)

| Month | Total | Untagged share |
|---|---|---|
| 2025-12 | 2,639.84 | 31.9% |
| 2026-01 | 2,627.56 | 31.6% |
| 2026-02 | 2,380.70 | 31.8% |
| 2026-03 | 2,639.81 | 31.8% |
| 2026-04 | 2,554.24 | 31.8% |
| 2026-05 | 2,640.75 | 31.8% |
| 2026-06 | 2,547.56 | 31.6% |
| 2026-07 | 2,648.20 | 32.0% |
| 2026-08 | 2,648.44 | 31.9% |
| 2026-09 | 2,565.02 | 32.0% |
| 2026-10 (migration 6 Oct) | 3,360.26 | 34.0% |
| 2026-11 | 3,539.19 | 31.4% |

12-month total: 32,791.58. Pre-migration (Dec to Sep) monthly average 2,589.21 (min 2,380.70 in February, max 2,648.44);
the dips and bumps are day counts, the EC2 boxes bill a fixed hourly price.

November by service: Fargate 1,567.70; Data Transfer 764.07; EC2 435.66 (rollback box 362.88 + CI runners 72.78);
Aurora 251.52; VPC (NAT) 250.42; CloudWatch 175.42; S3 65.07; Load Balancing 29.33.

## R10.1 cost by tag (last 30 days = November)

By team: core 1,930.58; data 251.52; platform 247.30; untagged 1,109.79. Untagged share 31.4% (1,109.79 of 3,539.19).
Untagged resources: ci-runners, data-transfer, kk-lambda-autolog, nat-0kkprod-a (the NAT gateway, hours and data
processing both). Data transfer cannot be tagged.

## R10.7 weekly watch (17 to 23 Nov vs 24 to 30 Nov, "today" = 30 Nov)

Total 827.89 to 825.47 (-0.3%). No service moves more than 15%; largest are CloudWatch +2.5% and Load Balancing +2.0%.

| Service | 17-23 Nov | 24-30 Nov | Change |
|---|---|---|---|
| AWS Data Transfer | 179.04 | 176.74 | -1.3% |
| AWS Fargate | 365.87 | 365.83 | 0.0% |
| Amazon Aurora | 59.41 | 59.20 | -0.3% |
| Amazon CloudWatch | 40.85 | 41.88 | +2.5% |
| Amazon Elastic Compute Cloud | 101.94 | 101.24 | -0.7% |
| Amazon Simple Storage Service | 15.21 | 15.22 | +0.1% |
| Amazon Virtual Private Cloud | 58.87 | 58.52 | -0.6% |
| Elastic Load Balancing | 6.71 | 6.84 | +2.0% |

| Team | 17-23 Nov | 24-30 Nov | Change |
|---|---|---|---|
| (untagged) | 260.35 | 257.20 | -1.2% |
| core | 450.54 | 450.51 | 0.0% |
| data | 59.41 | 59.20 | -0.3% |
| platform | 57.60 | 58.57 | +1.7% |

New untagged resources in the last 7 days: none. Everything is in ap-south-1. Items 3 and 4 of the watch have no data in the file.

## R10.4 NAT gateway chart

| Month | Hours (0.056 USD/h) | Data processing (`NatGateway-Bytes`) | Both |
|---|---|---|---|
| 2026-10 (from 6 Oct) | 34.94 | 235.42 | 270.36 |
| 2026-11 | 40.32 | 210.10 | 250.42 |

The check query in prompts.md filters on `%NatGateway%`, so it returns the "Both" column. Filter on `NatGateway-Bytes` for the data processing line alone.

## The story the file tells (chapter claims)

| Claim | Computed |
|---|---|
| Six EC2 boxes before the move | 6 instances: i-0kkold-web1, web2, app1, app2, worker, db. September: 1,594.08 together |
| First full month is 38% above the last month on the box | Nov 3,539.19 vs Sep 2,565.02 = +38.0% |
| NAT gateway about $41 a month for hours | 0.056 x 24 x 30 = 40.32 in November (40.88 at 730 h, 41.66 in a 31-day month) |
| NAT data processing is the surprise | 210.10 in November, 5.2 times the hourly line |
| CloudWatch Logs ingestion more than doubled | 52.34 (Sep) to 154.93 (Nov), 2.96x; the platform log group alone 52.34 to 132.42, 2.53x |
| Fargate costs about what the six boxes did | 1,567.70 vs 1,594.08 (98%) |
| Aurora costs more than the old MySQL box | 251.52 vs 213.12 (i-0kkold-db) |
| Old box still running as rollback target; "This saves $12 a day" | i-0kkold-app1: 12.096 a day, 362.88 in November |
| 31% of November's spend untagged | 31.4% |

## R10.9 "about the same as the box did": arithmetic (option chosen: no December rows)

The file stops on 30 Nov 2026, so the fixes are not in it. The post-fix run rate is computed from the November lines,
each fix applied at a stated rate (the rates are assumptions, written in `ref.py`), and the VPC endpoints' own cost
added back (AWS Pricing API, Asia Pacific (Mumbai), 17 Dec 2026: $0.013 an hour per endpoint per AZ, $0.01 per GB):

| Fix | November line | Rate | Saving |
|---|---|---|---|
| Old box off (i-0kkold-app1) | 362.88 | 100% | 362.88 |
| NAT data processing cut (VPC endpoints) | 210.10 | 60% | 126.06 |
| Log level to info (kk-prod-logs ingestion) | 132.42 | 45% | 59.59 |
| Log retention 30 days (kk-prod-logs storage) | 20.49 | 60% | 12.29 |
| Fargate right-sized | 1,567.70 | 36% | 564.37 |
| VPC endpoints, hours (ecr.api, ecr.dkr, logs; 3 AZs; 730 h) | | | -85.41 |
| VPC endpoints, data (2,251 GB moved; worst case all interface) | | | -22.51 |
| Total | | | 1,017.27 |

3,539.19 - 1,017.27 = 2,521.92 a month. Against September (2,565.02): -1.7%, so "about the same as the box did".
Against November: -28.7%. NAT data processing is "down by more than half" (60%), but the endpoints take back
$107.92 of the $126.06, a net $18.14. The 36% Fargate cut is what the chapter's 25% average CPU supports.
