# Optional: the /teach skill (chapter 5)

The learning section uses the `teach` skill from Matt Pocock's skills collection
(https://github.com/mattpocock/skills). It installs through npx, so it runs code from
the npm registry on your machine: read the repository first and install into a
scratch project, not your home folder.

```bash
# From an empty project folder: installs only the teach skill, for Claude Code,
# at project scope, without prompts or telemetry
npx -y skills@latest add mattpocock/skills -s teach -a claude-code -p -y --no-telemetry
```

Without `-s teach`, `npx skills@latest add mattpocock/skills` lists about forty skills
and asks which to install. Then run `/teach` inside Claude Code from that folder.

Tested 14 December 2026 on macOS with Claude Code 2.1.332.
