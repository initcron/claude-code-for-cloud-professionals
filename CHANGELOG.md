# Changelog

All notable changes to this repository are recorded here. Versions follow semantic versioning.

## [0.1.0] - 2026-12-14

First public version. Chapter 2 is verified against Claude Code 2.1.332 (claude-sonnet-5-5);
the other chapters are built and statically checked, with Claude runs pending.

### Added
- KiranaKart final repo, chapter states, prompts, fixtures, harness and the synthetic FOCUS file.
- `LICENSE` (MIT), `CHANGELOG.md`, root `.gitignore`, a verification status table in the README.
- `tools/cc.sh`: `CCBOOK_IL_LOG` records every instruction file a nested session loads.

### Fixed
- `kk-new-bucket` skill: `allowed-tools: Bash(terraform version)`. Without it the skill
  failed to load in a headless run.
- `tools/cc.sh`: nested runs no longer load user settings, plugins or the user CLAUDE.md,
  and the Skill tool is pre-approved for headless runs.
- `tools/x.py`: no longer crashes when a stream message is a string.
- README: the `chmod` line now covers `chapters/ch04/as-printed/*.sh`.
