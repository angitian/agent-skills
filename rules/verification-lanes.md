---
description: "Pick verification steps by change type"
trigger: always_on
---

# Verification Lanes

Match verification to what changed: UI-only → typecheck + targeted component/E2E; library → unit tests for the touched code; backend → endpoint/service tests; API contract → backend tests + typecheck + frontend tests; schema/migration → migration workflow + integration tests. End with one full-suite pass plus affected E2E.
