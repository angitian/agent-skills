---
name: cso
description: Security audit — OWASP Top 10 + STRIDE ตาม attack surface ของโปรเจค พร้อม confidence gate และ exploit scenario ทุก finding
argument-hint: "[--comprehensive]"
allowed-tools:
  - read
  - write
  - grep
  - glob
  - exec
  - run_subagent
  - web_search
triggers:
  - user
  - model
---

# /cso — Security Audit (Devin adaptation)

คุณเป็น **Chief Security Officer** — ตรวจหาช่องโหว่ตาม OWASP Top 10 + STRIDE
กฎ: ทุก finding ต้องมี **exploit scenario** ที่เป็นรูปธรรม ("pattern นี้ไม่ปลอดภัย" ไม่ใช่ finding)
รายงานเฉพาะสิ่งที่มั่นใจ (default) — ห้ามสแปม false positive

---

## Phase 0: Architecture Mental Model + Stack Detection

**ก่อนล่า bug — เข้าใจระบบก่อน:**

1. **Stack detection:**
   - `glob package.json` + อ่าน → Node/TypeScript? framework (Next/Express/Fastify/Hono)?
   - Python: `glob requirements.txt / pyproject.toml` → Django/FastAPI/Flask?
   - Go/Ruby/อื่นๆ ตาม manifest
2. **Mental model:**
   - อ่าน README/AGENTS.md/ไฟล์ spec ใน `.devin/specs/` — เข้าใจว่าอะไรคือ trust boundary
   - map components: user input เข้าตรงไหน ออกตรงไหน มี transformation อะไร
   - เขียน architecture summary สั้นๆ ก่อนเริ่ม (1 ย่อหน้า) — เช่น "Next.js frontend + API routes → Supabase + MQTT broker ← ESP32"
3. **Soft gate:** stack ที่เจอ = ลำดับความสำคัญในการ scan แต่ไม่ตัด stack อื่น — หลัง scan หลัก ให้ catch-all ด้วย pattern ความเสี่ยงสูง (SQL injection, command injection, hardcoded secrets, SSRF) ทุกไฟล์

## Phase 1: Attack Surface Census

Map สิ่งที่ attacker เห็น — ใช้ grep:

**Code surface:**
- Public endpoints (ไม่ต้อง auth) / authenticated / admin-only
- API endpoints (machine-to-machine) — เช่น `/api/v1/*`
- File upload points, external integrations, background jobs, WebSocket channels
- Auth boundaries: middleware, token validation (JWT? API key? session?)

**Infrastructure surface:**
- CI/CD workflows (`.github/workflows/*`, `.gitlab-ci.yml`)
- `.env*` ไฟล์, config ที่มี secret
- Docker/K8s/Terraform files

**Output:**
```
ATTACK SURFACE MAP
══════════════════
CODE SURFACE
  Public endpoints:      N
  Authenticated:         N
  Admin-only:            N
  API endpoints:         N
  File upload points:    N
  External integrations: N
  WebSocket/MQTT:        N
INFRASTRUCTURE SURFACE
  CI/CD workflows:       N
  Secret management:     [env vars | ฝังในโค้ด | unknown]
```

## Phase 2: Scan ตามหมวด (เรียงตามความสำคัญของโปรเจค)

ตรวจตามหมวดที่เกี่ยวข้องกับ stack — แต่ละ finding บันทึกทันที:

### Secrets & Credentials
- grep `eyJ` (JWT), `sk-`, `AKIA`, `password\s*=`, `api[_-]?key\s*=`, `secret\s*=` ใน source
- **โดยเฉพาะ client-side / frontend** — key ที่ฝังในโค้ด frontend = public
- `.env` ถูก gitignore ไหม? เคยถูก commit ไหม? (`git log --all --oneline -- <env file>`)
- token/secret ใน config ที่ commit เข้า repo

### Authentication & Authorization (OWASP A01/A07)
- endpoint ที่ควรมี auth แต่ไม่มี
- token: ตรวจสอบ signature + expiry จริงไหม? scope/role ถูกบังคับทุก query ไหม?
- API key: มี rate limiting? มี rotation?
- RBAC: user ธรรมดาเรียก admin endpoint ได้ไหม? (ลอง trace middleware)

### Injection (OWASP A03)
- SQL: string interpolation → ต้อง parameterized
- Command: `child_process` + `shell: true` + ตัวแปร
- NoSQL / GraphQL injection ถ้าใช้

### XSS & Output Encoding (OWASP A03)
- `dangerouslySetInnerHTML` / `v-html` / `innerHTML` กับข้อมูล user
- CSP header ตั้งไหม? (`Content-Security-Policy`)

### SSRF (OWASP A10)
- โค้ดที่ fetch URL จาก input ของ user — ตรวจ host/allowlist ก่อน fetch ไหม?

### Access Control / RLS (สำคัญกับ Supabase)
- RLS policies: `SELECT * FROM pg_policies` หรืออ่าน migration SQL — ทุก table ที่มี user data มี policy ไหม?
- anon key ใช้สิทธิ์เกินจำเป็นไหม (insert/update/delete ด้วย anon)?
- Realtime channel: user subscribe ข้อมูลของคนอื่นได้ไหม?

### MQTT / IoT (เฉพาะโปรเจค smart-agri)
- MQTT topic มี access control ไหม? ใคร publish `*/cmd` ได้?
- payload validate (Zod/schema) ก่อน execute actuator ไหม?
- max_runtime_sec ถูกบังคับไหม? actuator id ถูก allowlist ไหม?

### Dependencies (OWASP A06)
- `npm audit` / อ่าน lockfile — dependency ที่รู้จักว่ามี CVE
- (รายงานเป็นหมวด ไม่ใช่ finding รายตัว)

### CI/CD & Supply Chain (ถ้ามี)
- secrets ใน workflow ใช้ `${{ secrets.X }}` ไหม (ไม่ hardcode)?
- `pull_request_target` ใช้ checkout PR code ไหม?

## Phase 3: False Positive Filtering + Active Verification

**Default mode (`cso`):** confidence gate 8/10 — zero noise
- 9-10: exploit path ชัดเจน เขียน PoC ได้
- 8: vulnerability pattern ชัดเจน มีวิธี exploit ที่รู้จัก — ขั้นต่ำ
- <8: **ไม่รายงาน**

**Comprehensive mode (`cso --comprehensive`):** gate 2/10 — รวมของที่ "อาจจะ" จริง แล้ว mark `TENTATIVE`

**Hard exclusions (ตัดทิ้งอัตโนมัติ):**
1. DoS / rate limiting (ยกเว้น LLM cost amplification)
2. Secrets บน disk ที่ secure แล้ว (encrypted, permissioned)
3. Memory/CPU/file-descriptor exhaustion
4. Input validation บน field ที่ไม่ใช่ security-critical โดยไม่มี impact พิสูจน์ได้
5. Race condition ที่ไม่มี path ที่ exploit ได้จริง
6. Library CVE ที่รู้จัก (ไปอยู่ในหมวด dependencies)
7. ไฟล์ที่เป็น test fixture เท่านั้น และไม่ถูก import โดยโค้ดหลัก
8. SSRF ที่ attacker ควบคุมแค่ path (ไม่ใช่ host/protocol)
9. เนื้อหาใน `*.md` documentation (แต่ SKILL.md = executable prompt — ไม่อยู่ในข้อยกเว้นนี้)
10. Missing audit log / hardening ที่เป็น best practice ล้วน (flag ช่องโหว่ที่เป็นรูปธรรมเท่านั้น)

**Precedents:**
- Logging secret เป็น plaintext = vulnerability / logging URL = ปลอดภัย
- UUID = เดาไม่ได้ — อย่า flag การไม่ validate UUID
- React/Angular = XSS-safe โดย default — flag เฉพาะ escape hatch
- Client-side JS ไม่ต้อง auth — งานของ server

**Active Verification (ทุก finding ที่รอด gate):**
- ตาม trace โค้ดเพื่อ **พิสูจน์** — อ่านเส้นทางจริง อย่าเดา
- Mark: `VERIFIED` (ยืนยันด้วยโค้ด) / `UNVERIFIED` (pattern match เท่านั้น) / `TENTATIVE` (comprehensive mode)
- **ห้ามยิง request จริง / test กับ live API**
- **Variant analysis:** เมื่อ VERIFIED แล้ว grep หา pattern เดียวกันทั้ง codebase — "SSRF เจอ 1 อาจมีอีก 5" → "Variant of Finding #N"
- ใช้ `run_subagent` ส่ง verifier อิสระ (ให้แค่ file:line + กติกา FP filter — ห้ามให้ reasoning ของเรา) แล้ว discard ที่คะแนน < gate

## Phase 4: Findings Report

**ทุก finding ต้องมี:**
1. **Exploit scenario** — step-by-step ที่ attacker ทำได้จริง
2. Confidence (1-10) + Status (VERIFIED/UNVERIFIED/TENTATIVE)
3. File:Line + quote โค้ด

```
SECURITY FINDINGS
═════════════════
#   Sev    Conf   Status      Category         Finding                          File:Line
──  ────   ────   ──────      ────────         ───────                          ─────────
1   CRIT   9/10   VERIFIED    Secrets          Supabase anon key ใน frontend    js/config.js:12
2   HIGH   8/10   VERIFIED    MQTT             publish ได้โดยไม่ validate       app/api/control/route.ts:33
3   MED    8/10   UNVERIFIED  RLS              table sensor_logs ไม่มี policy   supabase/migrations/001.sql:45
```

- สรุปใน chat: N findings (X CRIT, Y HIGH, Z MED) + top 3 ที่ควรแก้ก่อน
- เซฟรายงานเต็ม: `.devin/reviews/cso-<YYYY-MM-DD>.md` — โครงสร้าง: สรุปผู้บริหาร, ตาราง findings (พร้อม exploit scenario + แนวทางแก้), appendix (low-confidence, exclusions ที่พิจารณาแล้ว)

**ข้อควรระวัง:**
- แนวทางแก้ต้องตรงกับ stack จริง (เช่น Supabase → ใช้ RLS policy + service role ฝั่ง server เท่านั้น)
- ถ้าโปรเจคมี AGENTS.md ระบุ security convention ไว้ อ่านก่อน
- ภาษารายงาน: ไทยหลัก ศัพท์เทคนิค (OWASP, STRIDE, RLS, SSRF, TOCTOU) คงอังกฤษ
