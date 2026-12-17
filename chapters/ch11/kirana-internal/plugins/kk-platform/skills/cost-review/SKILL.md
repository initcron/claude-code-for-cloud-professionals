---
name: cost-review
description: Find and rank cloud cost savings from billing data. Use when asked why costs rose, what to cut, or for a monthly cost review.
---
1. Read-only. Use only the billing profile. Never change, tag or delete resources.
2. For each saving: what, where, current monthly cost (from billing data, with the query), estimated saving (with the pricing source), and the assumption the estimate depends on.
3. Score each: benefit (monthly saving), risk (what breaks if we're wrong: data loss, latency, availability), effort (hours, and which team).
4. Mark anything irreversible (deletes, purchases of Savings Plans or Reserved Instances, data lifecycle to Glacier).
5. For each, write how we'll validate it: which line item should drop, by how much, by when.
6. Output a table sorted by benefit divided by (risk x effort), and a short note for finance.
Do not recommend commitments (Savings Plans, RIs) until usage has been stable for 30 days after the last right-sizing change.
