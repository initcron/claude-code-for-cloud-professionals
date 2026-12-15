# Workload assessment: kk-core (SAMPLE)

> Sample written for the companion repo so the chapter 6 prompts have an input.
> It follows the seven-part shape from chapter 5. Every number marked
> "placeholder" is made up for the exercise. Replace this file with the
> assessment your own chapter 5 run produces.

## 1. What it is
kk-core is KiranaKart's order system: a Django codebase of about 90,000 lines on
six hand-built EC2 instances, with a RabbitMQ server and a dozen cron jobs.

## 2. The map
See docs/assessment/map.md (produced in the chapter 5 run). Entry points, external
dependencies and configuration sources, each with a file path and line number.

## 3. Surprises
- A cron job at 3:15 a.m. that reconciles payments; not in the code's README. (checked: ops/app1/crontab)
- An /etc/hosts entry that pins an old IP for the payment gateway. (checked: ops/app1/hosts)
- Two inventory files disagree on the database server's memory. (checked: both files cited in inventory-merged.xlsx)

## 4. Requirements
| Area | Answer | Evidence | Label | Owner if open |
|---|---|---|---|---|
| Availability | Checkout survives one AZ failure | none yet | unverified | Ravi |
| Recovery | RPO and RTO not agreed | none found | unverified | Ravi |
| Performance | Evening peak about 3x daytime; festival peak around 10x (placeholder) | nginx logs, ops/app1/ | inferred | Maya |
| Security | Card data stays with the payments provider | old audit PDF | sourced | Sana |
| Compliance | Indian data protection law, payment card rules | none yet | unverified | Legal |
| Operations | Platform team on call, no runbooks | Slack export | inferred | Maya |
| Cost | Budget per month not set | none found | unverified | Ravi |
| Change | Deploys by hand, about once a week (placeholder) | Slack export | inferred | Arjun |

## 5. Target options
Two or three, without a recommendation. That is chapter 6.

## 6. Evidence register
| Claim | Label | Source | Checked on |
|---|---|---|---|
| Six EC2 instances | checked | ops/ exports | (run date) |
| RabbitMQ used only for order confirmations | inferred | code map | (run date) |

## 7. Open questions
- RTO and RPO for checkout (Ravi).
- Who owns the 3:15 a.m. reconciliation job (Arjun to find out).
