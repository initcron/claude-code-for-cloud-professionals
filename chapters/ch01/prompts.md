# Chapter 1 prompts

Starting state: `states/kiranakart-infra/tree` (the "before" repo the chapter describes:
NAT per AZ, the Diwali load-test box, 200 GB gp2 volumes, a log group with no retention).
Chapter 1 has no open markers; the ch01 run sheet uses this folder.

Get a working copy of the day-one repo (a fresh git repo, outside the clone):

```bash
git clone https://github.com/initcron/claude-code-for-cloud-professionals.git ~/ccbook
~/ccbook/tools/new-scratch.sh ch01      # makes ~/ccbook-verify/ch01/kiranakart-infra
cd ~/ccbook-verify/ch01
```

Hide credentials first (the chapter's lines are in `tools/safe-env.sh`), then:

```bash
cd kiranakart-infra
git status            # should say: nothing to commit, working tree clean
claude --permission-mode plan
```

Prompt (as printed):

```text
I just joined this team. Explain what this Terraform repo builds, in plain
words, as if you were drawing it on a whiteboard for me.

Then: our AWS bill went up about 40% last month. Which resources in this
code could explain that, and why? For each one, tell me what evidence I
would need from AWS to confirm or rule it out.

Mark clearly which statements you checked in the code and which are your
inferences. Do not change any files.
```
