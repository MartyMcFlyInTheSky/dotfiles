---
name: repo-podcast
description: Creates a NotebookLM-ready source bundle explaining the current repository's origins, evolution, architecture, runtime flows, and maintainer entrypoints. Use when the user wants an audio podcast, repository documentary, maintainer orientation, or narrative analysis of the current repo for NotebookLM.
---

# Repository Podcast

## Workflow

1. Identify the repository name, remotes, forge, website, package metadata, and likely upstream; distinguish forks from their origins.
2. Create an aptly named directory under `~/tmp/`, normally `~/tmp/repo-podcast-<repo-name>/`. Put every generated file there, never in the analyzed repository.
3. Research online before analyzing local code. Inspect the issue tracker, open and merged pull/merge requests, releases, commit activity, maintainer announcements, project blog posts, talks, and referenced academic papers. Prefer primary and firsthand sources; follow useful citations.
4. Establish who started the project and why, the original problem and constraints, major turning points, failures or controversies, and notable uses. Assess current momentum and focus using dated evidence: releases, commits, contributor concentration, responsiveness, roadmap, subsystem churn, and maintenance notices.
5. Write every non-redundant external source actually used to `LINKS.md`, one bare URL per line with no title, bullet, or commentary.
6. Select 5-8 distinct anecdotal stories and synthesize each from multiple fragments such as issues, comments, maintainer remarks, commits, and documentation. Write each as a standalone, lowercase kebab-case Markdown file such as `01-origin-story.md` in the output directory, covering setup, people and problem, turning point, technical consequence, and why future maintainers should care.
7. Before deep-reading implementation, inspect filesystem and module hierarchy, manifests, build/release config, tests, examples, generated-code boundaries, comments, README, contributor guides, ADRs, changelogs, and all relevant repository-level docs. Note the development stack where it shapes maintenance: languages, build system, test and benchmark tools, sanitizers or profilers, CI, and supported runtime targets.
8. Write `repo-overview.md` as a prose guided tour with aptly named sections: how the repository is partitioned, which directories carry architectural meaning, how build/test/release pieces fit, where common changes begin, and a brief orientation to the development toolchain. Separate documented intent from inference; do not dump a directory tree.
9. Deep-read representative runtime paths. Find real entrypoints and follow data and control end to end along call trees through parsing, validation, domain logic, state, persistence or external calls, and outputs. Include async boundaries, lifecycle, ownership, extension points, and error paths where relevant.
10. Reveal API seams and module crossings: public interfaces, dependency direction, adapters, registries, callbacks, protocols, serialization boundaries, and leaking abstractions. Use tests to validate contracts and history/blame only when current code cannot explain a decision.
11. Compare code with README claims, diagrams, examples, comments, ADRs, and generated docs. Classify consequential mismatches as stale docs, implementation drift, undocumented behavior, or ambiguous intent.
12. Write several prose reports directly in the output directory: `architecture-and-data-flow.md` for architecture and end-to-end traces, `documentation-drift.md` for discrepancies and impact, and `maintainer-entrypoints.md` for changing, debugging, testing, extending, risky hotspots, and current focus.
13. Write `NARRATOR-ARC.md` as a comprehensive, ordered walkdown to copy into NotebookLM's audio overview instructions. String together the strongest findings from all generated material into a compelling progression through origins and motivation, project history, repository organization, development stack, architecture and runtime flows, maintainer entrypoints, war stories and tensions, current health and focus, and an evidence-based outlook. Mention tooling only where it reveals how the project is built, tested, debugged, or kept fast. Include named incidents and memorable details, smooth transitions, suggested emphasis, and open questions; do not merely concatenate report summaries.
14. Verify every output file is directly inside the output directory, story count is 5-8, `LINKS.md` contains only unique bare URLs, reports cite concrete code evidence, `NARRATOR-ARC.md` covers the full repository walkdown, and no generated file landed in the repository. Report the output directory, source coverage, and unresolved evidence gaps.

## Guidelines

- Write for technically capable future maintainers unfamiliar with the project and for downstream LLM ingestion.
- Keep a flat output hierarchy. Use lowercase kebab-case names for files to upload as NotebookLM sources; reserve uppercase names for files whose contents should be copied or used as reference, specifically `NARRATOR-ARC.md` and `LINKS.md`.
- Keep `NARRATOR-ARC.md` under 5,000 characters.
- Use prose and aptly named sections. Prefer anecdotal narrative, named actors, causal explanations, and memorable incidents over mechanical lists.
- Make stories original syntheses. Do not reproduce, closely paraphrase, or merely recap existing podcasts, talks, blog posts, or other narrative sources; use them only as evidence alongside primary project material.
- Ground claims in external sources or repository paths and symbols. Preserve dates, versions, issue/PR numbers, and names when known.
- Never invent history, motivation, usage, momentum, or architectural intent. State uncertainty and competing interpretations explicitly.
- Do not label a project abandoned from low activity alone; require dated, multi-signal evidence and distinguish stable maintenance from inactivity.
- Explain why facts connect and why seams exist rather than cataloging files and functions.
- Keep each document independently useful without repeating whole passages across files. Define project-specific vocabulary on first use.
- Optimize prose for spoken synthesis: clear transitions, varied pacing, and pronounceable language. Avoid tables, giant code excerpts, raw search logs, and exhaustive symbol inventories.
- Cite file paths and symbols in technical reports; use line numbers only when stable and useful.
- Do not modify the analyzed repository. Keep temporary research artifacts under `~/tmp/` and outside the final flat output directory.
