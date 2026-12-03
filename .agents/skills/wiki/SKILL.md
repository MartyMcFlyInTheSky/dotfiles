---
name: wiki
description: Add, remove, modify, and search entries in private, shared, or repository wikis. Use when the users asks to capture, update, delete, find, or organize wiki entries, knowledge, notes, concepts, or project documentation.
---

# Wiki

Describes how to interact with a wiki bundle.

## General Workflow

1. Select wiki scope before reading or writing:
   - **Private**, default: `./tmp/wiki-<sessionID>/`
   - **Shared**: `./tmp/wiki-shared/`, only when explicitly requested
   - **Repo**: version-controlled bundle discovered under `./wiki/`, `./okf/`, or another repository directory
2. Inspect selected wiki structure and existing format before changing it.
3. If no wiki exists, use `scripts/scaffold_wiki.py` to create one.
4. Preserve the selected wiki's format, naming, indexes, logs, and metadata conventions.
5. After every change, use validation script `scripts/validate_wiki.py` to ensure wiki conforms to standard.
6. Report selected scope, affected paths, and validation result.

## Guardrails

- **Wiki scope**: Ask the user when wiki scope cannot be inferred.
- **sessionID**: If `sessionID` is not known, abort and surface this to the user.
- **Unrelated changes**: Preserve unrelated user changes.

## Search Wiki

Just use ripgrep (`rg`). Scream if not installed.

## Add to wiki

1. Find the existing entry when user clearly intends enrichment; otherwise choose a new stable kebab-case filename.
2. Update relevant `index.md` and `log.md` files when present.
3. Validate frontmatter, links, indexes, and log ordering.

### Add Guardrails

- **Unknown keys**: Preserve unknown frontmatter keys.

## Remove from wiki

1. Locate exact entry and remove it.
2. Update indices and logs, search for inbound links and report broken references or update them when clearly appropriate.

### Remove Guardrails

- **Ambiguous entry**: If multiple matches remain, ask the user to disambiguate.
- **Concept entries**: Never delete `index.md` or `log.md`.

## Modify wiki

1. Locate exact entry.
2. Read the complete entry and relevant index/log files.
3. Apply the smallest change matching the request.
4. Update `generated`, `verified`, `status`, `stale_after`, `sources`, or log history only when justified by the change.

### Modify Guardrails

- **Unrelated stuff**: Preserve unrelated prose, links, metadata, and local formatting.


## Format refresher

When in doubt read the full okf spec [here](https://raw.githubusercontent.com/GoogleCloudPlatform/open-knowledge-format/main/SPEC.md).

### Bundle Structure

```
<bundle>/                         # OKF bundle root
├── index.md                    # Optional directory listing; root may declare okf_version
├── log.md                      # Optional newest-first change history
├── concept.md                  # Concept document with YAML frontmatter
└── concepts/                   # Optional grouping directory
    ├── index.md                # Listing for this directory
    ├── service.md              # One concept per Markdown file
    └── nested/                 # Further optional grouping
        └── database.md         # Another concept document
```

### Concept format

```
---
type: Reference
title: Human-readable title
description: One specific retrieval summary.
resource: https://example.com
tags: [topic, subsystem]
generated:
  by: human:person-id
  at: 2026-09-17T00:00:00Z
status: stable
sources:
  - id: source-id
    resource: https://example.com/source
---

# Definition

Structured Markdown content.
```

### Required and recommended fields

- Required: non-empty type.
- Recommended: title, description, resource, tags.
- Optional trust/lifecycle fields: generated, verified, status, stale_after.
- Optional provenance: sources, usage_window.
- Producers may add fields; consumers must preserve unknown fields.
- Use generated.at for v0.2 content-change time.
- Legacy timestamp and body # Citations are v0.1 forms; preserve them when maintaining legacy entries, but prefer v0.2 fields for new entries.

### Reserved files

- index.md contains directory listings and normally has no frontmatter.
- A bundle-root index.md may declare okf_version: "0.2".
- log.md contains newest-first entries under ## YYYY-MM-DD headings.
- Neither reserved filename may be used for a concept.

#### Conformance

A conformant OKF v0.2 bundle has:

1. Parseable YAML frontmatter on every non-reserved .md file.
2. A non-empty type in every concept frontmatter block.
3. Correct structure for present index.md and log.md files.

Consumers tolerate missing optional fields, unknown types, unknown fields, broken links, and missing indexes.


## Associated scripts

### Create scaffold

Use when selected wiki directory does not exist or is empty:

```sh
uv run scripts/scaffold_wiki.py <wiki-directory>
```

Creates an OKF v0.2 scaffold containing `index.md`, `log.md`, and `concepts/`.
Refuses non-empty directories and exits with status `2` to prevent overwriting an existing wiki.

### Validate wiki

Run after every wiki change:

```sh
uv run scripts/validate_wiki.py <wiki-directory>
```

Validates OKF v0.2 frontmatter, required `type`, reserved `index.md` rules, and `log.md` date ordering. Missing optional files, unknown fields/types, and broken links remain permitted by the standard.


Exit status `0` means valid; `1` means conformance errors; `2` means usage or dependency error.
