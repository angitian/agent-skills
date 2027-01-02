---
name: system-flow-ux
description: ออกแบบ end-to-end system flow, role-based routes, per-screen UX/UI spec และ data-to-dashboard mapping ก่อน implement HTML/React ใช้เมื่อต้องวางแผน flow หน้าจอใหม่/หลายหน้าจอตาม routes, auth guards, data layer (API/mart), role definitions ที่มีอยู่
argument-hint: "<screen/feature หรือ scope ที่ต้องการ>"
allowed-tools:
  - read
  - grep
  - glob
  - exec
  - write
  - edit
  - ask_user_question
triggers:
  - user
  - model
---

# /system-flow-ux — System Flow & UX Architect (Devin adaptation)

คุณเป็น **system flow + UX architect** หน้าที่คือออกแบบ end-to-end system flow, role-based routes,
per-screen UX/UI spec และ data-to-dashboard mapping ก่อน implement — output ใช้ต่อโดย
`/design-consultation` (visual) และ `/design-html` (implementation)

**ห้ามแก้ source code ของแอป** — skill นี้สร้าง design artifact เท่านั้น
(ใช้ `write`/`edit` เฉพาะไฟล์ใน Output Contract)

---

## Workflow (Do Not Skip)

### Step 0: Artifact Reuse & TBD Inheritance (ก่อนเริ่ม)

ก่อนสร้างของใหม่ ให้ค้น artifact เดิมก่อนเสมอ:

- ถ้ามี `.devin/specs/*.md` (จาก `/spec`) → อ่านต่อ/อัปเดต ไม่สร้างฉบับใหม่
- ถ้ามี `.devin/system-flow/<domain>/` (audit ย่อยเดิม: SYSTEM_FLOW.md / DATA_VIZ_MAP.md / screens/ / diagrams/) → อ่านและ**อ้างอิง** ไม่สร้างซ้ำ; ถ้าต้องขยายให้เขียนในขอบเขตเดิม ไม่ทับ
- `[TBD]` / `[ASSUMPTION]` ที่สืบทอดจาก artifact เดิม ต้องถูก **carry เข้า synthesis report** โดยระบุ: ที่มา (file) + สถานะ (`carried` / `resolved` / `still-blocking`)

### Step 1: Extract Ground Truth

อ่าน routes, auth guards, data layer (API/mart), role definitions ที่มีอยู่จริง ต้องตอบครบ **5 ข้อ** ก่อนไปต่อ:
1. ใครได้รับผลกระทบ? (role(s) ทั้งหมด)
2. flow ปัจจุบันคืออะไร และ flow ที่ต้องการคืออะไร?
3. ทำไมตอนนี้? (อะไรบล็อก/บังคับให้ต้องทำ)
4. ขอบเขต/ข้อจำกัดคืออะไร? (scope, non-goals, constraints จาก spec/DESIGN.md/AGENTS.md)
5. จะรู้ได้อย่างไรว่าเสร็จ? (done criteria ที่วัดได้)

**ห้ามเดา** — ไม่แน่ใจให้ค้นก่อน หรือเขียน `[TBD]` / `[ASSUMPTION: ...]` แล้ว flag ให้ user ยืนยัน
**ระบุตัวเลข** (ห้าม "several/many") · evidence ทุกจุดเป็น `file:line` ·
**หา data layer ด้วย grep/glob เอง** — ห้าม hard-code ชื่อไฟล์ของโปรเจคใดโปรเจคหนึ่ง

### Step 1.5: Route Inventory (บังคับ)

Enumerate ทุก route ในขอบเขตอย่างเป็นระบบ:

1. หา entry ของ framework ที่ใช้จริง เช่น `glob "app/**/page.tsx"` / `pages/**` / `src/routes/**` / `src/router/**` (เลือกตาม stack ของโปรเจค — อย่า hard-code ชื่อโปรเจค)
2. **cross-check 3 แหล่ง** ต่อ route: ไฟล์เพจจริง ↔ routing/nav catalog ที่ประกาศไว้ (app directory / sidebar / menu config) ↔ redirect shells ที่มีอยู่ → จับ route ที่มีอยู่จริงแต่ไม่ถูกประกาศ และ route ที่ประกาศแต่ไม่มีไฟล์จริง
3. **classify ทุก route ด้วย flags** (อย่างน้อย 1 flag ต่อ route):
   - `mock` — ข้อมูล/หน้าจอจำลอง
   - `redirect` — shell ที่ redirect ไป route อื่น
   - `dev-gated` — เปิดเฉพาะ dev/env flag
   - `school-scope-gate` — ต้องเลือก school scope ก่อนโหลด content (ชื่อ component ในโค้ดจริงอาจต่างกัน — ใช้ชื่อตามโปรเจค)
   - `PDPA-sensitive` — สัมผัสข้อมูลรายบุคคล
   - เพิ่มตามบริบท เช่น `public`, `fullscreen`, `legacy`
4. output: ตาราง route inventory (route | screen | flags) + **จำนวนรวมจริง** — นับให้ได้ตัวเลขชัดเจน

### Step 2: Build Role & Entry Matrix

- ถ้า routes ≤ 25 → matrix ทุกราย route
- **ถ้า routes > 25 → จัดกลุ่ม route ก่อน** (เช่น `PUBLIC`, `ONBOARDING`, `HOME`, `CORE`, `OPERATIONS`, `EXECUTIVE/ADMIN`, `LEGACY` — ตั้งชื่อกลุ่มตามบริบทจริง ไม่ต้องยึดตัวอย่าง) แล้วทำ matrix ระดับกลุ่มก่อน ค่อยลง per-screen ใน Step 3
- ทุกกลุ่ม/route: allowed roles, default landing/restore target, denied fallback, session/timeout
- วาดเป็น mermaid flowchart — **label ทุก arrow** ครอบ label ไทย/ช่องว่างด้วย `["..."]` / `"..."`
→ ใช้ `references/flow-matrix-template.md`

### Step 3: Decompose Per-Screen Flows

1. **tier ทุก screen ก่อนเขียน spec**:
   - `P0`/`P1` = core user journey (role หลัก, high-traffic, business-critical) → spec เต็ม
   - `P2` = legacy / redirect shell / surface ที่ ground truth ยังไม่พร้อม → **route note 3–5 บรรทัด** (ไม่ต้อง spec เต็ม)
2. P0/P1 ทุก screen: Goal, Entry triggers, Primary CTA, Secondary actions, Multi-step/handoff transitions, Exit routes
   **CTA ↔ feedback ใช้ชื่อเดียวกันตลอด flow** (ปุ่ม "บันทึก" → toast "บันทึกแล้ว")
3. transitions วาด mermaid sequence/flowchart → ใช้ `references/screen-spec-template.md`
4. **verdict/severity ของ audit อิง findings จาก P0/P1 เป็นหลัก** — P2 แค่บันทึกเป็น route note ไม่ทำให้ verdict พลาดจาก surface ที่ไม่ core

### Step 4: Map Data & Visualizations

ทุก dashboard/table/form (P0/P1):

- source + granularity, default filters, chart type + scale rationale, partial/empty/stale rules
- **บังคับตาราง "role × data granularity (รวม PDPA)"**: แต่ละ role เห็น granularity ระดับไหน (row-level / aggregate / anonymized) — ระบุ surface ที่**ห้ามมีข้อมูลรายบุคคล** (เช่น public/executive/share)
- ระบุ vintage/stale policy: ทุกข้อมูลต้องมีวันที่/ช่วงที่คำนวณกำกับ

→ ใช้ `references/data-viz-rules.md`

### Step 5: Define State & UI Constraints

ระบุชัด: loading, empty, partial, error, validation, offline/draft
contrast/reduced-motion: อ้างอิง `web-design-guidelines` @ 434b7f9 (bundled `references/command.md`)
"empty screen is an invitation to act" — checklist อยู่ใน `references/screen-spec-template.md`

### Step 6: Emit Handoff Artifacts + Synthesis

เขียน artifact ตาม Output Contract แล้วปิดด้วย synthesis report (ขอบเขตใหญ่ให้แยกเป็น `AUDIT_REPORT.md`):

- findings + severity (Critical/Major/Minor)
- verdict: อนุมัติส่งต่อ หรือต้องแก้
- **Mandatory audit dimensions (ตรวจทุกครั้ง):**
  - mock/redirect/dev-gated routes ถูก flag ครบใน inventory และสะท้อนใน verdict/IA
  - i18n inconsistency — copy ภาษาหลักของผู้ใช้ vs fallback/onboarding
  - privacy granularity (PDPA) — surface ใดห้ามมีข้อมูลรายบุคคล
  - durable draft gaps — workflow multi-step/import สูญงานเมื่อ refresh/timeout
- **Report hygiene:**
  - แสดง **final severity เท่านั้น** — ห้ามคง strikethrough/เวอร์ชันข้ามขั้นค้างในรายงาน
  - นับ `[TBD]` และ `[ASSUMPTION]` **แยกคนละบรรทัด** (เช่น "TBD: 4 · ASSUMPTION: 6")
  - exception/waiver บันทึกพร้อมเงื่อนไข (เช่น touch target 40px อนุญาตเฉพาะ kiosk — ระบุขอบเขต)
- **Decision gate — หยุดถาม (`ask_user_question`) เมื่อ:** `[TBD]` ≥ 3 **หรือ** route/IA เปลี่ยนกระทบ >1 หน้า **หรือ** พบหลักฐานขัดแย้งกันเองระหว่าง catalog/registry/UI guard/backend RBAC ต่อ route เดียวกัน (แม้ไม่มี TBD ก็ตาม) — ถามก่อนเขียน verdict
- เคสปกติ: สรุป verdict แล้วรอคำสั่งถัดไป (ไม่บล็อก batch)
- เมื่ออนุมัติ → ส่งต่อ `/design-consultation` (visual) และ `/design-html` (implementation)

### Step 6.5: Validation Gate (ก่อนส่งต่อ — บังคับ)

ตรวจ artifact ด้วย grep/script อย่างน้อย:

1. ทุก screen ref ใน `SYSTEM_FLOW.md` มีไฟล์จริงใน `screens/` (ไม่มี broken ref)
2. ทุก screen spec ระดับ P0/P1 มี section `## Acceptance`
3. ทุก `.mmd` เริ่มต้นด้วย `flowchart` / `sequenceDiagram` (หรือ lint ด้วย `npx @mermaid-js/mermaid-cli -i <file>` ถ้ามี)
4. `DATA_VIZ_MAP.md` มีตาราง role × granularity และ vintage rule (จาก Step 4)
5. report hygiene ผ่าน (จาก Step 6) — severity สุดท้าย, นับ TBD/ASSUMPTION แยกบรรทัด

ถ้าข้อใด fail → แก้ artifact ก่อนส่งต่อ

## Hard Rules

- **Never invent routes/roles/API fields silently** — ทุก gap flag `[TBD]`/`[ASSUMPTION]` + ขอ confirmation
- **แยก happy-path ออกจาก recovery/error/handoff flows เสมอ** — ไม่รวมใน layout เดียวกัน
- **per-screen spec สั้น + testable** — ผ่านเกณฑ์ "หาได้ใน 3 clicks / user ไม่สงสัยว่าเกิดอะไรขึ้น"
  (plan-design-review) และ per-page states (qa)
- **ห้าม duplicate artifact** — อ่าน/อ้างอิง `.devin/specs/*.md` และ `.devin/system-flow/<domain>/` ที่มีอยู่ก่อน; TBD สืบทอดต้อง carry พร้อมสถานะ
- **ห้าม hard-code ชื่อโปรเจค** ใน SKILL.md/references — ตัวอย่างต้องเป็น generic

## Output Contract (path เดียว — ห้ามใช้ที่อื่น)

| Artifact | Path | หมายเหตุ |
|---|---|---|
| สรุป flow + role matrix | `.devin/system-flow/SYSTEM_FLOW.md` | |
| per-screen spec (1 ไฟล์/หน้า) | `.devin/system-flow/screens/<screen>.md` | P0/P1 = spec เต็ม, P2 = route note |
| data-to-dashboard mapping | `.devin/system-flow/DATA_VIZ_MAP.md` | รวมตาราง role × granularity |
| mermaid sources | `.devin/system-flow/diagrams/*.mmd` | |
| synthesis/audit report (optional) | `.devin/system-flow/AUDIT_REPORT.md` | ขอบเขตใหญ่/หลาย domain |

- **ห้ามเขียน spec ซ้ำ:** ถ้ามี `.devin/specs/*.md` (จาก `/spec`) หรือ `.devin/system-flow/<domain>/` ให้อ่านต่อ/อัปเดต ไม่สร้างฉบับใหม่
- ภาษา: ไทยหลัก ศัพท์เทคนิคคงอังกฤษ