---
description: "Test through the app proxy; no trailing slashes in frontend API URLs"
trigger: always_on
---

# Proxy & URL Safety

- Frontend API URLs must not end with `/` — redirects (307/308) can drop the `Authorization` header and produce confusing 401s.
- Test endpoints through the app's real proxy path (e.g. the frontend dev server proxy), not by calling the backend port directly — a response is only a success if the request goes through the same path the UI uses.
