# Chapter 10 prompts and data

- `../../data/kiranakart-focus-12m.csv`: the synthetic FOCUS file (12 months, Dec 2025 to
  Nov 2026, migration on 6 Oct 2026). Rebuilt 14 Dec 2026 by `../../data/make-focus.py`
  (seeded; rerun it to get the same bytes).
- `focus_totals.py`: reference totals to check a dashboard or workbook against. 12-month total 32,791.58 USD; November 2026 is 3,539.19 USD with 31.4% untagged,
  which matches the chapter's "31% of November's spend had no team or service tag", and is
  38.0% above September (2,565.02). All reference numbers: `reference-totals.md`; `ref.py`
  recomputes them.
- Skills: `cost-review` (new) and `plan-review` (with the Cost section) in the final repo.

R10.1, billing profile, sandbox:
> Using the kk-agent-billing profile, show cost by the team tag for the last 30 days. Report the untagged share and propose tags. Don't apply anything.

R10.2: give Cowork exported Cost Explorer CSVs and ask for a workbook with one sheet per
finding, the source query and visible formulas. Check totals against the export.

R10.4: load the FOCUS CSV into a BigQuery sandbox (dataset kk_focus, table focus_12m,
schema auto-detect), connect it to Claude Data and use Priya's prompt (verbatim from the chapter):
> Monthly cost by service and by team for the last twelve months, untagged spend as its own line, and NAT gateway data processing called out separately.

Check query for the NAT chart (expect Oct 270.36, Nov 250.42, hours plus data processing; add `AND x_UsageType LIKE '%Bytes'` for data processing alone: Oct 235.42, Nov 210.10; the file total is 32,791.58):
```sql
SELECT SUBSTR(CAST(BillingPeriodStart AS STRING),1,7) AS m, ROUND(SUM(BilledCost),2) AS nat_usd
FROM kk_focus.focus_12m WHERE x_UsageType LIKE '%NatGateway%' GROUP BY m ORDER BY m
```

R10.6, read-only, on a sandbox instance with a crontab and a listening service:
> List everything that still depends on this instance: cron jobs, listening services, and connections in the last 30 days. Read only. Don't stop or change anything.

R10.7 weekly cost watch (as printed):
```markdown
Weekly cost watch (read-only, billing profile):
1. Spend last 7 days vs previous 7 days, by service and team tag. Explain any change over 15%.
2. New untagged resources since last week.
3. Status of each saving in the cost note: is the "after" number arriving as expected?
4. Agent cost: Claude usage by team vs budget.
5. Anything in a region or service we don't use: flag to security.
Post a summary of no more than 10 lines to #platform-cost. Link the full table.
```
