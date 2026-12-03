---
name: okf
description: >
  Create and maintain Open Knowledge Format (OKF) bundles: directories of typed, cross-linked markdown concepts with YAML frontmatter. Use when building AI agent knowledge bases, organizing catalog metadata as code, or structuring domain knowledge.
---

# Open Knowledge Format (OKF)

OKF is a portable specification (v0.1, Google Cloud) for markdown-based knowledge bundles that agents read and maintain like code.

## Bundle structure

```
okf/
├── index.md              # Root listing (optional okf_version: "0.1")
├── log.md                # Change history, newest-first ISO dates
└── concepts/
    ├── concept-a.md      # One concept = one file
    └── concept-b.md
```

## Concept file shape

```yaml
---
type: ConceptType          # REQUIRED. Not registered; make it descriptive.
title: Human Name          # Recommended
description: One sharp line.  # What agents read to decide if file is relevant
resource: https://...      # URI of real asset (optional)
tags: [keyword, keyword]   # Semantic labels (not keyword dump)
timestamp: 2026-07-16T00:00:00Z  # ISO 8601, last meaningful change
---

# Prose heading (optional)
Body: structural markdown — headings, lists, tables, code blocks beat prose.

## Schema
[Column definitions if applicable]

## Citations
[1] https://source.url — claim backing
```

## Guidelines

- **One concept per file.** Don't bundle unrelated ideas.
- **Type + description are load signals.** Agents read these to filter. Vague descriptions kill retrieval.
- **Identity = path.** Rename a file, links break. Choose stable kebab-case names.
- **Use relative or bundle-root links** (`[name](/path/to/file.md)`). Express relationship in prose, not link syntax.
- **Frontmatter stays semantic.** No noise. Only fields agents or humans need to filter/index.
- **Structure beats prose.** Favor headings, bullets, tables. Agents parse structure reliably; dense paragraphs fail.
- **Timestamp from git or metadata, never guessed.** A confident wrong date is worse than none.
- **Broken links OK.** They mark not-yet-written knowledge. Don't fabricate files to satisfy them.
- **Reserve index.md and log.md.** Never use those names for concept files.
- **No trust model built in.** Use git review workflow as trust layer.
- **No temporal validity.** Timestamp ≠ when knowledge becomes true. Add valid_from/valid_to if time-dependent.
- **No contradiction resolution.** If two docs disagree, agents don't know which wins. Supersede explicitly in prose.
- **Validate early.** Run conformance checker before sharing: `okf-validate ./bundle`.

## Conformance (three rules)

1. Every concept file has parseable YAML frontmatter block.
2. Every frontmatter has non-empty `type` field.
3. Reserved files (`index.md`, `log.md`) follow spec structure.

Unknown types, broken links, missing optional fields, missing index.md are **tolerated** per spec (not errors).
