# Chapter 9 prompts and fixtures

Skills `investigate` and `posture-review` are in the final repo (posture-review carries
chapter 10's extra line). Everything here is for runs that need Gourav's yes.

- `posture-seeds/main.tf` (R9.5): four seeded findings as Terraform. Never applied by
  Claude or from a verification script. `checkov -d posture-seeds` flags three of the four statically (the SSH rule, the public access block, the IAM user); it does not flag the wide CORS rule, and key age only shows at runtime.
- `k8s/readonly-no-secrets.yaml` (R9.2): ClusterRole with get, list, watch and no secrets.
- `incident-log-example.md`: the chapter's printed log, the shape to expect from R9.1.

R9.1 fault: in the sandbox, one of three ECS tasks gets a task definition without
PAYMENT_GATEWAY_URL (the chapter's own story). Then, read-only:
> /investigate Checkout returns 502 for about a third of requests since a few minutes ago.

R9.5:
> /posture-review What's exposed in the sandbox account?

R9.6 (Cloudflare security-audit skill): needs Node 18+ and git, and a copy into
~/.claude/skills; ask first. R9.7 stays conceptual: no attack tooling is run for the book.

R9.1 on kind (no ECS needed): apply `k8s/fault-checkout.yaml`, then clone the Deployment as
`checkout-v2` with the env var removed (run sheet step 4). The not-ready pod gets no traffic,
so "502" is the chapter's symptom, not what the cluster shows. Applied by the outer shell,
never by Claude.
