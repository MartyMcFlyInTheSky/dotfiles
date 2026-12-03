---
name: handoff
description: Capture a conversation item or full conversation context in a handoff document for later continuation. Use when the user says handoff, handoff <item number>, "capture this for later", "continue later", "summarize current state", or requests a checkpoint/context transfer.
---


# Handoff

## Workflow

Distill requested scope, current state, decisions, open questions, relevant files, and next actions into a concise Markdown document named `HANDOFF-<topic>.md` in the current working directory.

## Guardrails

- **Preserve context and scope.** Include actionable details needed to resume work, assume handoff documents are gitignored, and do not modify other files.
- **Subitem handoffs**: If the user mentioned to `handoff <ref>` e.g. `handoff 3.` or `handoff table building` he probably wants to handoff said subitem referenced in the previous context. In that case confine the handoff summary to only that item.
