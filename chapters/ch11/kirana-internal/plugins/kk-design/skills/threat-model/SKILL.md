---
name: threat-model
description: Threat-model an architecture diagram and ADR with STRIDE. Use before a design review or when a design adds a new trust boundary.
---
1. List every trust boundary in the design and every data flow that crosses one.
2. For each flow, list plausible threats by STRIDE category. Skip categories that don't apply; say why.
3. For each threat: likelihood and impact (high, medium, low), an existing control if the design has one, and a proposed control if not.
4. Include the AI agent's own identity and tools as a component. How could it be misused, tricked or over-privileged?
5. Mark every threat you think is unlikely but would be severe. Those go to a human first.
Return a table. Do not decide which risks to accept.
