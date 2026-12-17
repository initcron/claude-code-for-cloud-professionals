#!/usr/bin/env bash
# Chapter 8: the headless plan review and its gate. Run from the folder that holds
# plan.json (terraform show -json plan.out > plan.json). --bare needs ANTHROPIC_API_KEY:
# it skips the claude.ai login, the repo's hooks, CLAUDE.md and auto memory.
# Tested with Claude Code 2.1.332 locally and 2.1.346 on a GitHub-hosted runner.
set -uo pipefail

claude -p "Use the plan-review skill on plan.json." \
  --bare \
  --permission-mode dontAsk \
  --allowedTools "Read" \
  --output-format json \
  --json-schema '{
    "type": "object",
    "required": ["risk", "deletes", "iam_changes", "public_exposure", "unexpected"],
    "properties": {
      "risk": {"enum": ["LOW", "MEDIUM", "HIGH"]},
      "deletes": {"type": "array", "items": {"type": "string"}},
      "iam_changes": {"type": "array", "items": {"type": "string"}},
      "public_exposure": {"type": "array", "items": {"type": "string"}},
      "unexpected": {"type": "array", "items": {"type": "string"}},
      "reason": {"type": "string"}
    }
  }' > review.json

jq -e '.structured_output.risk == "LOW" or .structured_output.risk == "MEDIUM"' review.json || { echo "High-risk plan, or no review result: human review required"; exit 1; }
