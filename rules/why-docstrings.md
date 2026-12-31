---
description: "Document why, not what — preserve explanatory comments"
trigger: always_on
---

# Why Over What

Docstrings and comments for public functions and non-obvious business rules should explain *why* the behavior exists, not restate the code. Never delete an explanatory comment during refactoring without understanding its purpose — if you can't tell why it exists, ask before removing.
