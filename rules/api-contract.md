---
description: "API contract alignment between backend schemas and frontend types"
trigger: always_on
---

# API Contract Alignment

The backend schema (Pydantic/OpenAPI) is the single source of truth. Frontend TypeScript interfaces must match it exactly. When a contract changes, update both sides in the same change — never let them drift.
