# Installing Claude Code (chapter 1)

Use the native installer: it keeps itself updated in the background. Package managers
work too, but then you upgrade Claude Code yourself. Check the official setup page
(https://code.claude.com/docs/en/setup) before you copy these; they were current in
December 2026.

```bash
# macOS, Linux or WSL (native installer, auto-updates)
curl -fsSL https://claude.ai/install.sh | bash
```

```powershell
# Windows PowerShell (native installer, auto-updates)
irm https://claude.ai/install.ps1 | iex
```

```bash
# Package managers (do not update themselves; upgrade them yourself)
brew install --cask claude-code
winget install Anthropic.ClaudeCode
```

Then, in a new terminal:

```bash
claude --version
```
