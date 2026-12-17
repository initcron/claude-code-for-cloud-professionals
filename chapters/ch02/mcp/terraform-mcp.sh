#!/usr/bin/env bash
# Chapter 2: HashiCorp's Terraform MCP server, user scope, as a local Docker container.
# Tested 14 December 2026 with image tag 1.4.1. Check Docker Hub for a newer tag first.
set -euo pipefail
claude mcp add terraform -s user -t stdio -- docker run -i --rm hashicorp/terraform-mcp-server:1.4.1
