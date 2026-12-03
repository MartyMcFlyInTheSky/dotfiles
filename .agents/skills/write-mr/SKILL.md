---
name: write-mr
description: Creates terse merge/pull request titles and descriptions from branch diffs. Use when creating or updating merge requests, drafting MR/PR descriptions, or preparing MR/PR titles.
---

# Write MR

Write an MR description for a branch and persist it in the wiki. 

**Required dependency:** Before any MR work, load the `wiki` skill and follow
its workflow. Do not create or update the remote MR until the wiki entry exists
and passes wiki validation.

(Note: MR is used generically for both merge requests and pull requests. Normalize provider data as: provider, change-request ID, target branch, source branch, title, body.)

## Workflow

1. Load the `wiki` skill. Select the wiki scope, inspect its structure, and use it for the MR description throughout this workflow.
2. Detect the Git forge from repository remotes and contact it with its provider CLI. Check if an MR is already open. Retrieve at the same time (if possible): provider, change-request ID, target branch, source branch, title and body.
    - **case MR already open**: -> [Go update the MR description](#update-mr-description)
    - **case no MR**: -> [Write MR description from scratch](#write-mr-description)
3. In case it was explicitly asked for, extract the change-request title and Markdown body from the written/updated offline wiki entry, validate the upload payload, then use the Git forge CLI to create/update the change request online.

## Guardrails

- **Wiki**: Write/update the MR description in private wiki under `<bundle>/MR-descriptions/` if not otherwise specified.
- **Provider**: Detect the Git forge from repository remotes before remote operations. Use the provider CLI, e.g. `gh` for GitHub, `glab` for GitLab, or the equivalent CLI for another provider. If the provider or CLI is ambiguous, unavailable, or unsupported, stop and ask the user.
- **Tool**: For remote repository operations, use the provider’s CLI to interact with the code-hosting platform.
- **Upload format**: The wiki entry’s YAML frontmatter is private metadata, never part of the remote MR description. Extract the MR title from the frontmatter and upload only the Markdown body after its closing `---`; never pass the file or its full contents directly to the provider CLI.
- **Pre-upload validation**: Before every create/update, inspect the exact body string that will be sent. Confirm it contains no opening/closing frontmatter delimiters or YAML metadata such as `type`, `mr-title`, `mr-target-branch`, or `generated`, and begins with the first Markdown body section. If extraction is ambiguous or validation fails, stop and fix the payload before any remote mutation.

## Write MR Description

1. Resolve the target branch from the existing change request. For a new change request, use the provider-reported default branch; if it cannot be resolved, stop and ask the user. Synthesize the critical changes as reported by `git diff --merge-base <mr-target-branch> HEAD` into an MR description wiki entry using the provided [MR template](#mr-template).

### Writing Guardrails

- **Target branch**: Never assume `origin/master`. Resolve the target branch from change-request metadata, provider default-branch metadata, or explicit user input, in that order.

## Update MR Description

1. Fetch both the source and target refs from the configured remote before comparing them. Check source divergence explicitly with `git rev-list --left-right --count HEAD...<source-ref>`; the output is `local-only remote-only`. If the remote-only count is nonzero, halt immediately and surface this to the user. Do not use `git status` as the remote-divergence check.
2. If not already done, retrieve the original change request's target branch, body and title from the Git forge and distill them into the wiki entry.
3. Execute `git diff --merge-base <mr-target-branch> HEAD` after confirming both refs exist, then synthesize critical changes that are not yet described by the original change request. Update the wiki entry accordingly, minimizing the diff and retaining its structure.

### Update Guardrails

- **Stay close to original MR**: Assume the original MR was written by a different team with different standards. Therefore, do not restructure the original MR according to our template, instead fit our changes into the existing structure (except if explicitly advised otherwise).


## MR Template

The MR description is persisted locally as a wiki bundle entry of the following shape:

```
---
type: MR Description
mr-title: <MR-Title>
mr-target-branch: <mr-target-branch>
generated:
  by: human:person-id
  at: 2026-09-17T00:00:00Z
---

# Summary

<Net behavior delivered by this MR, 2-3 sentences.>

# Why

<Problem or evidenced intent, 1-3 sentences.>

# Changes

- **<scope>**: <meaningful change and resulting behavior>
- **<scope>**: <meaningful change and resulting behavior>
- ...

# Validation

- ... <validation measure>
- ...
```

### MR-Title Guidelines

- **Title format**: Derive a human-readable title from branch name. Get branch with `git branch --show-current`, then use a generic Jira-key pattern such as `rg -o -m1 '[A-Z][A-Z0-9]+-[0-9]+'` to find the first issue key. If branch contains a Jira issue key, prefix title with it. Example: `fix/CPP-24067.fix-sanesco-groups` -> `CPP-24067: Fix Sanesco groups`.

### Description Guidelines

- **graph artifacts and formatter-only changes**: Do not mention since those are supporting maintenance commits, not reviewer-facing changes.
- **Final diff only**: Describe reviewer-relevant behavior present in the final diff against the MR target. Do not include provenance, discussion history, abandoned approaches, or changes introduced and later reverted. State the resulting behavior directly; avoid contrasts with discarded behavior unless essential to explain the final design.
- **Jira issue footer**: If Jira issue key exists and the upstream is GitLab, append footer `Closes CPP-24067` at the end. GitLab's Jira integration uses this syntax to transition the Jira ticket automatically.
- **For non-GitLab upstreams (GitHub, Codeberg, etc):** Jira linking is not integrated at the platform level. Omit the auto-transition footer; the issue key in the title is sufficient for manual tracking.
