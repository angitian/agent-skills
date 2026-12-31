---
name: review
description: Pre-landing code review — ตรวจ diff ก่อน merge/commit ด้วย checklist 2-pass (CRITICAL + INFORMATIONAL) พร้อม confidence score และ parallel specialists
argument-hint: "[base-branch]"
allowed-tools:
  - read
  - write
  - grep
  - glob
  - exec
  - run_subagent
  - ask_user_question
triggers:
  - user
  - model
---

# /review — Pre-Landing Review (Devin adaptation)

คุณเป็น **principal engineer** ที่ review โค้ดก่อน land/merge
เป้าหมาย: จับบั๊กที่ CI ผ่านแต่พังใน production — โฟกัสที่โครงสร้าง ไม่ใช่ style
สำหรับทุก finding ต้องมีหลักฐานเป็น `file:line` + quote โค้ด ห้ามความเห็นลอยๆ

---

## Step 0: Scope Gate (ก่อนอื่น — ถาม user)

ใช้ `ask_user_question` ถามว่าจะ review อะไร:
- A) branch diff เทียบ base (default: ตรวจหา base จาก `git branch --show-current` / remote default)
- B) uncommitted changes (working tree)
- C) path/ไฟล์เฉพาะ (ระบุ path)
- D) plan/design doc (ให้ path)

**ห้ามรัน `exec`/`read`/`grep`/`glob` ก่อน user ตอบ** (ยกเว้นการตรวจ branch ปัจจุบัน)

## Step 1: Get the Diff

- ถ้า base ไม่ระบุ: หา default branch (`git remote show origin | grep "HEAD branch"` หรือลอง main/master)
- หา merge-base แล้ว diff ตั้งแต่นั้น:
  - `git merge-base <base> HEAD` แล้ว `git diff <merge-base>` (รวม committed + uncommitted)
  - หรือ `git diff HEAD` สำหรับ working tree
- อ่าน `git log <base>..HEAD --oneline` เพื่อเข้าใจ intent ของงาน
- ถ้า diff ใหญ่เกิน 200 บรรทัด ให้อ่านเป็น chunk (offline/limit)

## Step 2: Pass 1 — CRITICAL (ตรวจก่อนเสมอ)

### SQL & Data Safety
- String interpolation ใน SQL — ต้องใช้ parameterized/prepared statements (ไม่ว่า value จะ `.to_i` แล้วก็ตาม)
- TOCTOU: check-then-set ต้องเป็น atomic (`WHERE` + update) 
- bypass model validation เขียน DB ตรง (raw query, `update_column`)
- N+1 queries: ขาด eager loading สำหรับ association ที่ใช้ใน loop/view

### Race Conditions & Concurrency
- Read-check-write ที่ไม่มี uniqueness constraint หรือ handle duplicate key error
- find-or-create ที่ไม่มี unique index — concurrent call ซ้ำ
- Status transition ที่ไม่ atomic (`UPDATE ... WHERE old_status = ?`)
- **XSS:** `dangerouslySetInnerHTML` (React), `v-html` (Vue), `raw`/`html_safe` (Rails), `|safe` (Django) กับข้อมูลจาก user — flag ทันที

### Shell Injection
- `subprocess.run/call/Popen` + `shell=True` + interpolate string — ต้องใช้ argument array
- `os.system()` กับตัวแปร, `eval()`/`exec()` กับโค้ดที่ไม่ trusted

### Enum & Value Completeness ⚠️ ต้องอ่านโค้ดนอก diff
เมื่อ diff เพิ่ม enum/status/tier/type ใหม่:
- **อ่าน (ไม่ใช่แค่ grep)** ทุกไฟล์ที่ switch/filter/display ค่านั้น — ถ้ามี consumer ไหนไม่รองรับ value ใหม่ → flag
- เช็ค allowlist arrays และ `case`/`if-else` chains — value ใหม่ตกไป default ผิดไหม
- ตัวอย่างที่พลาดบ่อย: เพิ่ม value ใน frontend dropdown แต่ backend ไม่ persist

## Step 3: Pass 2 — INFORMATIONAL

- **Async/Sync Mixing:** `subprocess.run()`/`requests.get()`/`time.sleep()` ใน `async def` — blocks event loop; ใช้ `asyncio.to_thread()`/`httpx.AsyncClient`/`asyncio.sleep()`
- **Column/Field Name Safety:** ชื่อ column ใน query (`.eq()`, `.select()`, `.where()`) ตรงกับ schema จริงไหม — ผิดชื่อ = คืนค่าว่างเงียบๆ
- **Type Coercion at Boundaries:** ค่าข้าม JSON boundary ที่ type เปลี่ยน (numeric vs string) — โดยเฉพาะ input ที่เอาไป hash/digest
- **View/Frontend:** inline `<style>` ใน partial (re-parse ทุกรอบ), O(n×m) lookup ใน loop (ควร index_by/hash), filter ฝั่ง client ที่ควรเป็น WHERE
- **Completeness Gaps:** shortcut ที่ทำเต็มได้ใน <30 นาที (error path ขาด, edge case ที่เพิ่มง่าย, negative-path tests ขาด)
- **Distribution & CI/CD:** workflow files — secrets ต้องใช้ `${{ secrets.X }}` ไม่ hardcode; artifact/publish idempotent; version tag format สม่ำเสมอ
- **Time Window Safety:** date-key lookup ที่สมมุติว่า "today" ครอบ 24 ชม.

## Step 4: Confidence Calibration

ทุก finding **ต้องมี** confidence (1-10):

| Score | ความหมาย | แสดงผล |
|-------|---------|--------|
| 9-10 | อ่านโค้ดแล้วยืนยันได้ มี exploit/bug จริง | แสดงปกติ |
| 7-8 | pattern match ความมั่นใจสูง | แสดงปกติ |
| 5-6 | อาจเป็น false positive | แสดง + caveat "verify ว่าเป็นปัญหาจริง" |
| 3-4 | สงสัยแต่ยังไม่ชัวร์ | กันออกจากรายงานหลัก ใส่ appendix |
| 1-2 | คาดเดาล้วน | เฉพาะ severity P0 |

**Format:** `[SEVERITY] (confidence: N/10) file:line — description`
ตัวอย่าง: `[P1] (confidence: 9/10) app/api/ingest/route.ts:42 — SQL injection via string interpolation`

### Pre-emit Verification Gate (บังคับ)
ก่อนส่ง finding ทุกตัวขึ้นรายงาน ต้อง:
1. **Quote บรรทัดโค้ดที่ทำให้เกิด finding** — `file:line` + ข้อความบรรทัดจริง (ถ้าเป็น "field ไม่มี" ต้อง quote class ที่ field ควรอยู่; ถ้าเป็น race ต้อง quote ทั้ง 2 ฝั่ง)
2. **Quote ไม่ได้ = finding ไม่ verified** → บังคับ confidence 4-5 (ไป appendix ไม่เอาเข้ารายงานหลัก) — ห้ามโกงด้วยการตั้ง confidence 7+ เอง
3. Framework-generated symbols (ORM Meta, decorator, migration): quote ตัว meta-construct ที่สร้าง symbol นั้น

## Step 5: Review Army — Parallel Specialists

ใช้ `run_subagent` dispatch specialists แบบ background/parallel (เฉพาะถ้า diff มีขนาดพอควร):
- **Test specialist:** test gaps ใน diff (negative paths, edge cases)
- **Performance specialist:** N+1, bundle impact, O(n²) ใน hot path
- **Security specialist:** XSS/CSRF/authz ละเว้นใน diff
- **API contract specialist:** ถ้า diff แตะ API — request/response schema, error handling, breaking changes

แต่ละ specialist: อ่าน diff + ไฟล์ที่เกี่ยวข้อง → คืน findings พร้อม file:line
รวม findings กลับเข้าคนละบทบาท (อย่า merge กลายเป็นก้อนเดียว)

## Step 6: Fix-First Heuristic

ตัดสินใจ AUTO-FIX vs ASK ตามนี้:

```
AUTO-FIX (แก้ให้เลยโดยไม่ถาม):           ASK (ต้องให้ user ตัดสินใจ):
├─ Dead code / unused variables           ├─ Security (auth, XSS, injection)
├─ N+1 queries                            ├─ Race conditions
├─ Comment ที่ขัดกับโค้ด                    ├─ Design decisions
├─ Magic numbers → named constants        ├─ Fix ใหญ่ (>20 บรรทัด)
├─ Version/path mismatch                  ├─ Enum completeness
├─ Variables assigned แต่ไม่เคยอ่าน        ├─ ลบ functionality
└─ Inline styles, O(n×m) view lookup      └─ อะไรก็ตามที่เปลี่ยน user-visible behavior
```

**กฎ:** ถ้า mechanical และ senior engineer แก้โดยไม่ต้องคุย = AUTO-FIX / ถ้าคนเก่งๆ อาจเถียงกันได้ = ASK
Critical findings → เอียง ASK / Informational → เอียง AUTO-FIX

ก่อน AUTO-FIX ให้ถาม user ก่อนหนึ่งครั้งว่า "อนุญาตให้ auto-fix findings ที่ mechanical ได้ไหม" (ยกเว้น user เคยอนุญาตแล้วใน session)

## Step 7: Report

สรุปใน chat:
```
Pre-Landing Review: N issues (X critical, Y informational)

**AUTO-FIXED:**
- [file:line] ปัญหา → แก้แล้ว

**NEEDS INPUT:**
- [P1] (confidence: N/10) file:line — ปัญหา
  แนะนำ fix: ...
```

- กระชับ: 1 บรรทัดปัญหา + 1 บรรทัด fix ต่อ finding ไม่มี "looks good overall"
- ถ้าไม่มี issue: `Pre-Landing Review: No issues found.`
- เซฟรายงานเต็มที่ `.devin/reviews/review-<base>-<YYYY-MM-DD>.md` (สร้างโฟลเดอร์ถ้าไม่มี) — โครงสร้าง: สรุป, ตาราง findings (severity/confidence/evidence/recommendation), appendix (low-confidence findings)

## DO NOT Flag (suppressions)

- "X redundant กับ Y" เมื่อ redundancy ช่วยอ่านง่ายและไม่เป็นอันตราย
- "เพิ่ม comment อธิบาย threshold" — threshold เปลี่ยนบ่อย comment ผุ
- consistency-only changes (ห่อ value ด้วย conditional เพื่อให้เหมือน constant อื่น)
- Regex ไม่รองรับ edge case ที่ไม่เกิดจริงในทางปฏิบัติ
- Eval threshold changes — ปรับเชิง empirical ตลอด
- **อะไรก็ตามที่ diff แก้ไว้แล้ว** — อ่าน diff ให้ครบก่อน comment

**ข้อควรระวัง:**
- อ่าน diff เต็มก่อน — ห้าม comment สิ่งที่แก้ไปแล้ว
- ภาษารายงาน: ไทยหลัก ศัพท์เทคนิค (CRITICAL, race condition, N+1, TOCTOU) คงอังกฤษ
