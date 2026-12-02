---
description: Agentically rebase current branch onto a target branch
agent: build
subtask: false
---

# Workflow

1. If `$ARGUMENTS` is provided, run `git rebase` using the arguments exactly as provided. If empty, determine the MR target branch as described below and run `git rebase <target>`.

Accept only these forms:
- `<upstream>` → `git rebase <upstream>`
- `<upstream> <branch>` → `git rebase <upstream> <branch>`
- `--onto <newbase> <upstream> <branch>` → `git rebase --onto <newbase> <upstream> <branch>`

2. Proceed automatically between conflicts, but stop for every merge conflict. Present resolution choices side by side with concise snippets, consequences, and your recommendation. Wait for my explicit approval before continuing.

## Determine target branch

If `$ARGUMENTS` is empty, use the available VCS provider CLI (such as `gh` or `glab`) to retrieve the current MR's target branch. Proceed only if the CLI is available and returns a target branch; otherwise stop and tell me whether the CLI was unavailable or target retrieval failed. Do not guess or fall back to another branch.

## Guardrails

- Before starting, report the current branch and resolved target branch.
- **Fetch first**: Never assume the target branch is up to date. Always run `git fetch origin` first. If the command fails, abort and surface the error.
- **No squash**: Preserve commit provenance and never squash them.
- **Fix fallout**: Even if rebase is succesfull, always assume repo is in broken state. Run the full test suite to surface potential bugs but fix only bugs provably caused by the rebase itself.
- Never reset, abort, continue, or force-push without approval.
- Keep prose terse. Present critical choices side by side with concise snippets, consequences, and recommendation.
- Preserve branch names exactly as supplied.
- If the target cannot be resolved unambiguously, stop and ask.
