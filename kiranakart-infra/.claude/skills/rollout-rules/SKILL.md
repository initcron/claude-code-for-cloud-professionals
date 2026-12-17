---
name: rollout-rules
description: Rollout rules every pipeline or deployment change must respect. Use when writing or changing a CI/CD pipeline, a deploy script, a feature flag, or any job that deletes, withdraws or drains resources.
---
1. Changes reach dev, then staging, then production. No stage is skipped, ever.
2. Production rolls out by availability zone or by percentage, with health checks between steps.
3. New code paths ship behind a feature flag that defaults off.
4. Any job that deletes, withdraws or drains has a limit: at most N items, or N% of the total, per run. Above that, it stops and asks.
5. A failed health check rolls back automatically.
