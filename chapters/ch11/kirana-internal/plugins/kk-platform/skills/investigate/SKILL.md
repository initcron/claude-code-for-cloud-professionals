---
name: investigate
description: Investigate a production symptom read-only. Use for alerts, outages, errors, latency or "something is wrong".
---
First branch, before anything else: if the evidence suggests intrusion, stop investigating the bug and follow the security incident runbook. Do not clean up, delete or change any suspicious user, key or instance, because that destroys evidence. Read, record the evidence in the incident log, and report. Containment is a human decision made with the security lead.

1. Restate the symptom: what, how much, since when, where. Ask if any is unknown.
2. First check: what changed in the last 2 hours? Deploys, config, feature flags, IAM, scaling events, provider status pages.
3. List 3 to 5 hypotheses, most likely first. Include one "boring" one (a recent change) and one "scary" one (attack, data loss).
4. For each hypothesis, name the one piece of evidence that would confirm or kill it. Fetch only that.
5. Keep a running log in incidents/<date>.md: time, hypothesis, evidence, result. Kill hypotheses explicitly.
6. When one hypothesis survives with evidence, propose a fix and a rollback. Do not apply anything.
7. Never run a command that changes state. If the fix needs one, write it out for a human.
