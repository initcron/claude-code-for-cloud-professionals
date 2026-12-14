# Chapter 11 files

- `managed-settings.json` (R11.1): the chapter's file, verbatim and illustrative (V11
  marker still open). Known gap to check: current docs describe `strictKnownMarketplaces`
  entries as marketplace source objects, not bare names; the chapter prints a name.
  Place it only on a TEST Mac: `/Library/Application Support/ClaudeCode/managed-settings.json`
  (needs admin rights; ask first). Then `/status`, try a user-level allow against a managed
  deny, try `--permission-mode bypassPermissions`.
- `kirana-internal/` (R11.2): a minimal private marketplace with one plugin, `kk-baseline`,
  holding the evidence skill, the chapter 4 apply hook and a test audit hook.
- `other-marketplace/`: a second marketplace that `strictKnownMarketplaces` should block.
- `pull_request_template.md`: the chapter's three evidence questions.

R11.2 on a test machine (each step changes Claude config; ask first):
```bash
claude plugin marketplace add ./kirana-internal
claude plugin install kk-baseline@kirana-internal
claude plugin marketplace add ./other-marketplace   # expect: blocked under managed settings
```

Source-object variants (added in the verification pass, current docs checked 14 Dec 2026):
- `managed-settings.sources.json`: the test file with `strictKnownMarketplaces` as a `directory`
  source object pointing at `/Users/Shared/ccbook-ch11/kirana-internal` (use for a scratch-user test).
- `managed-settings.book.json`: the chapter's JSON with the github source object and two extra deny rules.
- The audit hook logs to `$KK_AUDIT_LOG`, else `<project>/.kk-audit/audit.jsonl`. It never writes to `~/.claude`.
- Hook scripts must be executable (`chmod +x`); a hook that can't run is skipped, not a block.
