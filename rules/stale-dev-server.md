---
description: "Before debugging stale data, verify the running process serves current code"
trigger: model_decision
---

# Stale Dev Server Check

When data looks stale or "leaked," first verify which process is serving the port — duplicate dev servers are a common cause. Hit a health/openapi endpoint and confirm the running build matches the code you expect before blaming the code.
