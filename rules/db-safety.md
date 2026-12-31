---
description: "Database safety — backups, migrations, soft deletes, UUID handling"
trigger: always_on
---

# Database Safety

- Back up before any schema change. Evolve schema through migrations only — never `create_all`, drop/recreate tables, or ad-hoc destructive scripts against non-test databases.
- Never edit an already-released migration — add a new one.
- Every query on soft-deletable data filters the active flag and scopes to the owner/tenant. Never deactivate by a parent id alone — include the full scope key.
- If the DB stores UUIDs as text (e.g. SQLite), normalize input with the UUID type and query both hyphenated and non-hyphenated forms.
