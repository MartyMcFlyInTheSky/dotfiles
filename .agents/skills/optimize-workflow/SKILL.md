---
name: optimize-workflow
description: >
  Analyzes current session for hiccups, traps, and friction, then distills
  learnings into candidate AGENTS.md bullet points. Use when user says
  "optimize workflow", "what did we learn", "update agents.md", or wants
  session friction turned into durable agent instructions.
---

Scan session for hiccups/traps/wasted turns -> distill each into one terse actionable bullet, tag repo-local (./AGENTS.md), global (~/.config/opencode/AGENTS.md or ~/.agents/AGENTS.md, whichever exists), or -- if a loaded skill's own unclear/missing instructions caused the friction -- that skill's SKILL.md, as target files.
Show proposed bullets grouped by target file, ask user to confirm/edit/reject each group.
On confirmation only, append accepted bullets to the matching file under a fitting heading (create heading if missing); skip anything rejected.
