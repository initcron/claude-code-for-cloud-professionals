---
name: review-board
description: Run a final architecture review with fixed questions and a risk rating per area. Use when someone asks for a Well-Architected review of a design.
---
<!-- Written for the companion repo: chapter 6 describes this skill but does not print it. -->
1. Send the design file to the six pillar subagents in .claude/agents/ (wa-*), in parallel.
2. Collect their findings without editing them.
3. Write docs/review/wa-<design>.md: one section per pillar, each finding with its pillar question, risk and improvement, and a risk rating (high, medium or low) per pillar.
4. Label the report "automated first pass". A human chair decides what the findings mean.
5. Do not approve the design. Do not merge or drop findings.
