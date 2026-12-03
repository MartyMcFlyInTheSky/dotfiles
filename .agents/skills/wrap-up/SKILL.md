---
name: wrap-up
description: Wraps up the current work items into an MR, implementing the plan as stated, committing the result, and creating or updating the MR. Use when the user says "take it from here", "wrap this up", "finish the MR", "create/update the MR", or asks to turn the current planned changes into an MR.
---

# Wrap Up

Autonomously wrap up the current work items into a merge request.

## Workflow

1. [Discover changes](#discovery) — `git status`, `git diff`, `git log master..HEAD`, todos, conversation context.
2. Before doing any work, estimate plan vagueness:
    - **none**: no clear goal or change list -> refuse to continue and notify user.
    - **vague**: goal exists but files/behaviors/tests are unclear -> refuse to continue and notify user.
    - **viable**: commits or concrete changes, expected behavior, and validation are clear -> proceed.
    - **precise**: atomic commits, files, tests, and MR intent are clear -> proceed.
3. For each uncommitted work item: implement, test/lint, commit.
4. Push the MR source branch to its verified remote and set local upstream tracking.
5. Delegate MR creation/update to the GitLab subagent, explicitly requiring it to load `write-mr`; `write-mr` must load and follow `wiki` before any remote MR operation.

## Discovery

Before evaluating viability, build the change inventory:

1. Run `git status` and `git diff` (staged + unstaged) to identify uncommitted changes.
2. Run `git log master..HEAD` to identify already-committed-but-not-pushed work.
3. Cross-reference with existing todos and conversation context to confirm intent.

Treat these separately:
- **Committed, not pushed** → include in MR scope as-is, no re-implementation needed.
- **Uncommitted** → these are the work items to implement, test, and commit.

If unrelated uncommitted changes are present (not covered by the plan/todos), surface them to the user and ask whether to stash or leave them — do not proceed with them silently in scope.

## Additional Guidance

- Synthesize a todolist first (`todowrite`) to keep yourself and the user aligned with the progress, tick off items as you go.
- One work item at a time: implement, test, commit. No batch-then-split later.
- Never proceed without at least `viable` plan clarity.
- Re-read plan, todos, repo guidance first; preserve intent, ask before scope/architecture changes.
- Do not revert or stash unrelated worktree changes without asking the user first.
- MR target branch is `master` unless a preexisting MR already declares a different target — use that instead.
- MR scope = all commits from merge-base against target + your new commits. Preexisting commits are included verbatim; do not reorder, reword, or clean them up — that is the user's responsibility.
- Before pushing, check if an MR already exists. If its declared scope, target, or base differs from the above, surface the conflict to the user and ask how to proceed — do not silently override.
- MR creation, title, description, and structure are handled by the GitLab subagent — delegate fully and let it apply repo/project conventions.
- The GitLab subagent prompt must explicitly require `write-mr` and its `wiki` dependency, including wiki-scope selection, MR-description persistence, wiki validation, and using the validated wiki entry for the remote MR body.
- Validation per commit: run tests and linter at minimum; otherwise follow repo guidance (Makefile, CI scripts, README).
- Scope lint/format runs to the commit's own changed files only (derive the list via `git diff --name-only`, staged or `HEAD^..HEAD`) — never a directory or package-level glob. After running, re-check `git status --short` and revert any file outside that list before staging.
- Never bundle unrelated style-only changes into a functional commit. If validation surfaces style debt in files the current work item didn't touch, leave it out of scope entirely unless the user asks.
- For every authorized MR source-branch push, use `git push --set-upstream <source-remote> <source-branch>`, whether or not the remote branch already exists. Verify that `@{upstream}` resolves to `<source-remote>/<source-branch>` afterward. If delegating the push, pass these requirements to the subagent.
- Verify the source remote and same-named destination before pushing; never push to the MR target. If the intended push destination differs from the verified MR source or is ambiguous, stop and ask. Existing tracking of the MR target does not prevent setting upstream to the verified source.
- Keep validation details in the final response, not the MR description unless required by project template.
- Do not amend, force-push, or skip hooks unless explicitly requested.
- Return MR URL, commits made, validation run per commit, and any remaining risks.
