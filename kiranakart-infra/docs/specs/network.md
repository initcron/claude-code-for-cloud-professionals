# Spec: kk-core network (from ADR-001)
- Region ap-south-1, three AZs.
- VPC 10.40.0.0/16. Public /24 per AZ for load balancers only. Private /20 per AZ for tasks. Isolated /24 per AZ for Aurora.
- One NAT gateway per AZ in prod; one shared in dev (cost).
- VPC flow logs to the central log bucket, 90 days.
- Endpoints for S3, ECR, CloudWatch Logs, Secrets Manager (avoid NAT for AWS traffic).
- No resource in a public subnet except the ALB.
- Tags: team, service, env, cost-centre on everything.
