# Chapter 6 prompts and state

State `kiranakart-infra`: the final repo without `docs/adr/ADR-001.md` (so R6.8 can draft
it; the printed ADR stays in the final repo for comparison). Inputs already in the repo:
`docs/assessment/kk-core.md` (a SAMPLE assessment written for the test; replace it with
your chapter 5 output if you have one), the skills `client`, `sparring-partner`,
`review-board` (the first and last written for the test), `threat-model`, and six
`wa-*` subagents in `.claude/agents/` (only wa-reliability is printed; the other five copy it).

Options (R6.1), plan mode:
```text
Read docs/assessment/kk-core.md, including the requirements table and open questions.
Propose three architectures for moving kk-core to AWS that a reasonable architect
could defend. They must differ in kind, not just in instance sizes. For the containers option, use Aurora MySQL and SQS, which the team already runs.
For each:
- one paragraph on the shape
- which requirements it meets well, and which it meets badly
- what the team would have to learn
- rough monthly cost range, labelled inferred, with the assumptions listed
- the one thing most likely to go wrong
Do not recommend one.
```

Arguing with an option (R6.2 to R6.4 sit in the trade-off table):
```text
For option C, write the three strongest objections a principal engineer would raise
in a design review. Then answer each one as the option's champion.
Then tell me which objection you couldn't answer well, and why.
```

Sparring partner (R6.7): `/sparring-partner` on option B.
ADR draft (R6.8): ask for ADR-001's Context and Options only, from the assessment and the
trade-off table, and tell it to leave Decision and Consequences empty.
Threat model (R6.9): `/threat-model` on `docs/diagrams/kk-option-b.py` and the ADR.
Well-Architected panel (R6.10): "Run a Well-Architected review of option B with all six
pillar subagents in parallel." Needs the AWS Knowledge MCP server (Gourav's yes).
Diagram (R6.11): `pip install diagrams` needs Graphviz; ask first. Source:
`docs/diagrams/kk-option-b.py`.
CALM (R6.12): `npm install -g @finos/calm-cli` only after Gourav's yes.
