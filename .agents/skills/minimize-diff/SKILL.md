---
name: minimize-diff
description: Minimal-diff implementation, invoked only by explicit skill-name or slash-command request
---

# Minimize Diff

- Change only what is necessary to implement the explicitly requested item.
- Do not alter nearby code merely because it is non-idiomatic, or inelegant unless that alteration is necessary to implement the request and build a working application.
- Preserve unrelated code and behavior, and report out-of-scope issues separately rather than fixing them.
