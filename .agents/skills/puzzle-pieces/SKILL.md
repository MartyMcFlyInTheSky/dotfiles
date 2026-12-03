---
name: puzzle-pieces
description: Extract and retain codebase or context snippets as durable puzzle pieces. Use when preserving implementation context, extracting code snippets, or building a reusable knowledge bundle.
---

# Puzzle Pieces

From conversation or codebase distill a focused code or context snippet into a standalone self-describing wiki entry with the clear goal to be able reason about it later without the context it was extracted from.

## Guardrails

- **Annotate**: Heavily comment the piece with its provenance (source files, line ranges, URLs etc..) and retain enough context to use the piece independently.
- **Wiki**: Write to shared wiki under `<bundle>/puzzle-pieces/` if not otherwise specified.
