# Incident 2026-10-12 checkout 502s
02:47 Symptom: ALB 5xx ~20% on checkout, intermittent, since 02:41.
02:49 Recent changes: deploy kk-core v1.14.2 at 02:38 (task definition rev 31). No IAM, flag or infra changes.
02:50 H1 recent deploy bad everywhere | H2 one bad task | H3 Aurora saturated | H4 attack
02:52 H3 killed: Aurora CPU 22%, connections normal.
02:53 H4 killed: request rate flat, no new source IPs, WAF quiet.
02:56 H1 weakened: 4 of 5 tasks healthy; task 5 runs rev 31.
03:01 H2 confirmed: task 5 passing health checks but failing at payment calls; logs show missing PAYMENT_GATEWAY_URL; env var absent in rev 31 for one container definition.
03:03 Proposed fix: roll back service to rev 30 (one command, below). Rollback of the rollback: redeploy rev 31 after fixing the env var.
