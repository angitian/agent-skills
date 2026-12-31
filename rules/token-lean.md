---
description: "Token-efficient workflow — search before read, targeted tests"
trigger: always_on
---

# Token-Lean Workflow

- Search (grep/glob) before opening files; read large files in targeted ranges, not whole.
- While iterating, run only the tests affected by your change; let CI or the final check run the full suite once.
- Keep one task per session; keep tool output small.
