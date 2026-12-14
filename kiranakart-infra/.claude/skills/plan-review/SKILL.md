---
name: plan-review
description: Review a Terraform plan JSON for risk before apply. Use whenever a plan is about to be approved.
---
Read plan.json. Report in this order:
1. Every delete and every replace (delete then create), with the resource address and the attribute that forces replacement. A rename shows up here.
2. Changes to IAM policies, roles, trust relationships and security groups: show before and after for each.
3. Changes to anything holding data (databases, buckets, volumes, queues): note deletion protection and backups.
4. Anything public: new public IPs, 0.0.0.0/0 rules, bucket policies, public access blocks removed.
5. Resources changed that are not mentioned in the PR description or the spec.
Then a one-line verdict: LOW, MEDIUM or HIGH risk, with the reason.
Never recommend applying. That is a human decision.

<!-- Added in chapter 10. The chapter describes this section and prints only its
     example output (below); the wording of the instruction was written for the
     companion repo. -->
## Cost (estimate)
For each resource the plan creates or changes, estimate the monthly cost difference
using the pricing source, and flag anything over $50 a month. Cite a pricing source
for every number and label it an estimate. Usage-based costs (data transfer,
requests, log ingestion) can't be known from a plan: write "depends on traffic".
Example output:

| Resource | Change | Monthly delta | Source |
|---|---|---|---|
| aws_nat_gateway.private_b | create | +$32 + data processing | AWS Pricing API, ap-south-1 |
| aws_cloudwatch_log_group.orders | retention 0 -> 30 days | storage saving, size-dependent | AWS Pricing API |
Flag: new NAT gateway. Check whether a VPC endpoint covers this traffic.
