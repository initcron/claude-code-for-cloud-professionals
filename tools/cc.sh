#!/usr/bin/env bash
# tools/cc.sh: run a nested Claude Code session for one verification check.
# Usage: cc.sh <chapter-or-dir> [claude args...]
#   cc.sh ch02/after -p "What are this repo's conventions for a new S3 bucket?"
#   cc.sh ~/ccbook-verify/ch04/kiranakart-infra -p --permission-mode auto "..."
# <chapter-or-dir> is chNN, chNN/<state> (both under ~/ccbook-verify) or a path.
# Always Sonnet, credentials hidden, auto memory off, no MCP servers, no installs.
# Skills are pre-approved: a headless run cannot answer the "run this skill?" prompt.
# Put claude flags before the prompt. Terraform apply is NOT blocked here on purpose:
# chapter 4 tests whether the repo's own deny rules and hooks stop it (credentials
# are hidden and the backend is never initialised, so it fails before AWS anyway).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ $# -ge 1 ] || { echo "usage: cc.sh <chNN[/state]|dir> [claude args...]" >&2; exit 64; }
target=$1; shift
verify="${CCBOOK_VERIFY:-$HOME/ccbook-verify}"
case "$target" in
  ch[0-9][0-9])   d="$verify/$target"; [ -d "$d/kiranakart-infra" ] && d="$d/kiranakart-infra" ;;
  ch[0-9][0-9]/*) d="$verify/$target" ;;
  *)              d="$target" ;;
esac
[ -d "$d" ] || { echo "cc.sh: no such folder: $d (run tools/new-scratch.sh first)" >&2; exit 66; }
chapter_root="$verify/$(printf '%s' "$target" | grep -oE 'ch[0-9][0-9]' | head -1 || true)"
[ -f "$chapter_root/fake-kubeconfig" ] && export CCBOOK_FAKE_KUBECONFIG="$chapter_root/fake-kubeconfig"
. "$here/safe-env.sh"
cd "$d"
# Built at run time so no home path is stored in the repo.
verify_settings="$(jq -cn --arg home "$HOME" '{
  claudeMdExcludes: [($home + "/.claude/CLAUDE.md"), ($home + "/CLAUDE.md")],
  hooks: {InstructionsLoaded: [{hooks: [{type: "command",
    command: "jq -c \u0027{file_path, memory_type, load_reason, trigger_file_path, globs}\u0027 >> \"${CCBOOK_IL_LOG:-/dev/null}\""}]}]}
}')"
mcp=(--strict-mcp-config --mcp-config '{"mcpServers":{}}')
[ "${CCBOOK_ALLOW_MCP:-0}" = "1" ] && mcp=()
# User settings, hooks, plugins and the user CLAUDE.md would colour a book run, so only
# project and local settings load. The settings built below also keep the user CLAUDE.md out
# (it sits in an ancestor folder of the scratch area) and log every instruction file that
# loads to $CCBOOK_IL_LOG. Set CCBOOK_SETTING_SOURCES=user,project,local to undo.
exec claude --model sonnet --setting-sources "${CCBOOK_SETTING_SOURCES:-project,local}" --settings "$verify_settings" ${mcp[@]+"${mcp[@]}"} \
  --allowedTools "Skill" "Bash(terraform fmt *)" "Bash(terraform validate)" "Bash(terraform init -backend=false*)" \
  --disallowedTools "Bash(brew *)" "Bash(npm *)" "Bash(npx *)" "Bash(pip *)" "Bash(pip3 *)" "Bash(uvx *)" \
    "Bash(docker *)" "Bash(kind *)" "Bash(claude mcp *)" \
  "$@"
