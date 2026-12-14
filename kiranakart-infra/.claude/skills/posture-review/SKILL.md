---
name: posture-review
description: Daily read-only review of cloud security posture. Use on schedule or when asked "what's exposed?"
---
Check, and report changes since yesterday's report:
1. Network exposure: security groups with 0.0.0.0/0 or ::/0 on anything but 443 to load balancers; new routes to internet gateways from private subnets; public IPs on instances.
2. Data exposure: S3 buckets without a public access block; bucket policies allowing "*"; CORS rules allowing any origin on buckets or APIs; unencrypted data stores.
3. Identity: IAM users with access keys older than 90 days; unused roles and permissions (Access Analyzer); new trust relationships to external accounts; any policy with "*" on actions and resources.
4. Findings: new HIGH and CRITICAL in Security Hub and GuardDuty, grouped, with the resource and the first time seen.
5. Odd activity: new IAM users or keys created outside the pipeline roles; console logins from new countries; calls from the vendor and agent roles outside their usual APIs (CloudTrail).
For each item: what, where, since when, why it matters, the fix as code (Terraform), and who should approve it.
Do not change anything. Do not suppress any finding.
New spend in a region or service we don't use is a security finding, not a cost finding.
