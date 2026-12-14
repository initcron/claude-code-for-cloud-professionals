---
name: tf-module
description: Write or change a Terraform module in kiranakart-infra. Use when creating a module, adding resources to one, or renaming resources.
---
<!-- Written for the companion repo from chapters 7 and 8, which describe these lines but print no file. -->
1. Write the terraform test first, from the spec in docs/specs/. Make it pass without changing it.
2. Always look up the provider version in the registry, pin it, and never invent an argument; if the docs don't show it, ask.
3. If you rename a resource, add a `moved` block. Never let a rename destroy anything.
4. Follow .claude/rules/terraform.md, then run the iac-security skill before saying done.
