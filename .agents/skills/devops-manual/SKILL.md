---
name: devops-manual
description: Builds terse production DevOps manuals for SREs and officers on duty, centered on alert-to-action runbook entries. Use when the user asks to create, update, review, or template a DEVOPS.md, runbook, operations manual, Sanesco alert documentation, Nomad production support guide, or incident response entrypoint.
---

# DevOps Manual

## Quick Start

Create or update the local manual at:

```text
./DEVOPS.md
```

If the user specifies another path, use that exact path.

## Goal

Write a terse production entrypoint for SREs/officers on duty who need to fix a live problem fast.

The manual must answer:

- What is this service?
- Where does it run?
- Which alert fired?
- Why does that alert happen?
- What should the officer do next?
- When should the officer escalate?

## Workflow

1. Inspect the repository for existing runbooks, Sanesco calls, alert strings, Nomad jobspecs, deployment config, service entrypoints, env vars, queues, DBs, dashboards, and logs guidance.
2. Extract every possible Sanesco alert that can propagate to the alerting system.
3. Create exactly one manual entry for each distinct Sanesco alert message.
4. Keep alert headings Ctrl+F-able by preserving exact alert text, including placeholders.
5. Add service metadata before alert entries.
6. Put missing facts under `Unknowns`, not guesses.
7. Write or update `./DEVOPS.md` unless instructed otherwise.

## Required Structure

Use the structure in [TEMPLATE.md](TEMPLATE.md) unless the repo strongly suggests a better one.

## Alert Entry Format

Each Sanesco alert gets exactly one entry:

Required fields: exact `Message:`, service, priority, meaning, common causes, actions, escalation threshold, and short background when useful.

## Sanesco Assimilation Rules

- One Sanesco call equals one ticket in the alerting system.
- One possible propagated Sanesco alert equals one `Message:` entry.
- Do not merge distinct alert strings into one entry.
- Do not duplicate an alert string across multiple entries.
- Summary alerts may point to specific alerts, but still need their own entry.
- Preserve placeholders such as `{url}`, `{status}`, `{e}`, `{queue_name}`.

## Nomad Guidance

Assume apps run in a Nomad cluster unless the repo proves otherwise. Include:

- Nomad job names and task names
- periodic batch job vs long-running service
- executable or container entrypoint
- where to inspect allocation stdout/stderr
- restart/rerun guidance
- related RabbitMQ queues, DBs, upstreams, credentials, or secrets by name only

## Style And Review

- Terse, operational, direct; prefer tables and numbered checklists.
- No architecture essay or generic troubleshooting without service-specific anchors.
- No secrets or credential values.
- Mark uncertainty explicitly.
- Keep Confluence copy/paste clean.
- Verify `DEVOPS.md` exists at the requested path.
- Verify every propagated Sanesco alert appears exactly once.
- Verify alert headings are verbatim and searchable.
- Verify Nomad inspection and fix/mitigation steps are concrete.
