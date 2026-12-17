#!/usr/bin/env bash
# Chapter 2: Google's Developer Knowledge MCP server, remote HTTP with an API key header.
# The key comes from a Google Cloud project with the Developer Knowledge API turned on.
# Export it first (never paste it into a file you commit):
#   export GOOGLE_DEV_KNOWLEDGE_KEY=...
set -euo pipefail
: "${GOOGLE_DEV_KNOWLEDGE_KEY:?export GOOGLE_DEV_KNOWLEDGE_KEY first}"
claude mcp add google-developer-knowledge --transport http \
  https://developerknowledge.googleapis.com/mcp \
  --header "X-Goog-Api-Key: ${GOOGLE_DEV_KNOWLEDGE_KEY}"
