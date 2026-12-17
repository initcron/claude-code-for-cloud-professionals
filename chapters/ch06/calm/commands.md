# CALM commands (chapter 6)

FINOS CALM's command-line tool, tested with @finos/calm-cli 1.74.4
(`npm install @finos/calm-cli`, or `npx @finos/calm-cli`).

* `calm validate -p <pattern.json> -a <architecture.json>` checks an architecture
  against a pattern. "Every database sits in a private network" stops being a review
  comment and becomes a failing check.
* `calm docify` turns the architecture JSON into readable documentation, so the
  document can't drift away from the model.
* `calm init-ai -p claude` prepares a repository for Claude Code with CALM guidance and
  skills, so Claude writes valid CALM instead of JSON that only looks right. Run it in a
  git repository: it writes `.claude/skills/calm/SKILL.md` and prompt files in
  `calm-prompts/`.

What we saw: after `calm init-ai -p claude`, Claude modelled option B as seven nodes and
seven relationships, and `calm validate` passed it against our pattern with seven
warnings. With the payment gateway removed, validation failed (exit 1).
