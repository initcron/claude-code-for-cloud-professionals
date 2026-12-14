# Chapter 5 prompts and states

States made by `tools/new-scratch.sh ch05` (all written for the test):
- `kk-core/`: a tiny Django stand-in with `ops/` exports from app1 and db1. Seeded:
  orphan cron job at 3:15 calling `/opt/kk/bin/reconcile_payments.sh` (not in the code);
  `/etc/hosts` pin for `api.payments.example` (203.0.113.47, a documentation address);
  a FAKE AWS key in `ops/app1/kk-core.env` (R5.7).
- `cowork-sample/`: three CSVs and one text file standing in for a PDF (R5.8). Seeded
  contradiction: db1 is `r5.xlarge` (32 GiB) in `infra_FINAL_v3.csv` but `r5.2xlarge`
  in `vendor_invoice_export.csv`. `kk-core/ops/db1/my.cnf` (24G buffer pool) fits the first.
- `slack-export-platform.json` (next to the states): the sample Slack export for R5.10.

Map prompt (R5.5), plan mode, in kk-core/:
```text
Read kk-core and the ops/ folder. Don't summarise yet.
Build a map in docs/assessment/map.md:
- entry points (web routes, management commands, cron jobs, queue consumers)
- external dependencies (databases, queues, caches, third-party APIs, email, SMS)
- configuration sources (env files, settings modules, nginx, systemd units, crontabs)
For every item, give the file path and line number where you found it.
Mark anything you guessed as [GUESS].
```

Compare prompt (R5.6):
```text
Compare what the code expects with what the servers run.
List every mismatch: a cron job in the crontab that isn't in the code, a port open that
nothing in the code listens on, a hostname in /etc/hosts the code doesn't mention,
a service in systemd with no matching code.
For each, give both file paths and say what you think it means, marked [GUESS].
```
Note: `api.payments.example` appears in both the code (settings.py default) and the
hosts file; the mismatch Claude should find is that the hosts file pins it to an old IP.

Secret scan (R5.7), outside Claude: `gitleaks dir ops/` (needs gitleaks; ask first).
The seeded key deliberately does not end in EXAMPLE: some scanners allowlist AWS's
documentation key `AKIAIOSFODNN7EXAMPLE`.

Research (R5.3, R5.4): the `cloud-research` skill is in the final repo. Table 5.1 questions:
1. Which RabbitMQ versions does Amazon MQ support today?
2. What are SQS FIFO throughput limits, with and without high-throughput mode?
3. Which of these services run in ap-south-1 and ap-south-2?
4. What does Amazon MQ cost for a small RabbitMQ broker, single instance or cluster?

/teach (R5.1) mission, after Gourav's yes for the npx install:
> I need to decide whether KiranaKart's RabbitMQ workload can move to SQS, and what we would lose
