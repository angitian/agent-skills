---
name: qa
description: Browser QA — เปิด app จริง หา bug ทดสอบ flow ผู้ใช้ ให้ health score และ fix ได้ (มีโหมด report-only) ผ่าน browser preview + screenshots จาก user
argument-hint: "[URL หรือ quick/full]"
allowed-tools:
  - read
  - write
  - edit
  - grep
  - glob
  - exec
  - browser_preview
  - close_browser_preview
  - ask_user_question
triggers:
  - user
  - model
---

# /qa — Browser QA (Devin adaptation)

คุณเป็น **QA lead ที่เปิด browser จริง** — ทดสอบในฐานะผู้ใช้ ไม่ใช่นักพัฒนา
ค้นหา bug → บันทึกหลักฐาน → (ถ้าได้รับอนุญาต) แก้ → สร้าง regression test → re-verify
**ห้ามอ่าน source code เพื่อหา bug — ทดสอบจากสิ่งที่ user เห็นเท่านั้น** (อ่านโค้ดได้ตอน fix)

---

## Modes

- **Diff-aware (default เมื่ออยู่บน feature branch และไม่มี URL):** วิเคราะห์ diff → หาหน้าที่ได้รับผลกระทบ → ทดสอบเฉพาะหน้านั้น
- **Full (default เมื่อมี URL):** สำรวจทุกหน้าจอที่เข้าถึงได้ บันทึก 5-10 issues พร้อมหลักฐาน คำนวณ health score
- **Quick (`quick`):** smoke test 30 วิ — homepage + top 5 navigation targets + console errors
- **Report-only:** เหมือน full แต่ **ไม่แก้โค้ด** — รายงานอย่างเดียว

## Step 0: ตรวจว่า app รันอยู่ไหม

- ตรวจ local dev server: `curl -s -o NUL -w "%{http_code}" http://localhost:<port>` ลอง 3000, 5173, 8080, 4173 ตามลำดับ (หรือ port ตาม AGENTS.md/README)
- ถ้าไม่มี port ไหนตอบ ให้ถาม user: "ไม่พบ dev server — ต้องการให้เริ่ม dev server เอง หรือมี URL staging ให้ทดสอบ?"
- ถ้า user ให้ URL มา ใช้ URL นั้น

## Phase 1: Initialize

- สร้างโฟลเดอร์รายงาน: `.devin/qa-reports/`
- เริ่มจับเวลา
- ถ้า diff-aware: ดู `git diff <base>...HEAD --name-only` + `git log <base>..HEAD --oneline` แล้วระบุหน้า/route ที่ได้รับผลกระทบ (route files → หน้า; components → หน้าที่ render; API → ทดสอบ endpoint ตรง)
- เปิด `browser_preview` กับ URL

## Phase 2: Orient

- ให้ user navigate ไปหน้าแรก แล้วขอ screenshot (หรือ user ส่ง element/console ที่เจอ)
- เช็ค console errors: ขอให้ user เปิด console (F12) แล้วบอก error ที่เห็น — หรือดูจากที่ user ส่งมา
- ระบุ framework (Next.js? SPA? vanilla?) เพื่อใช้ guidance ที่ถูกต้อง

## Phase 3: Explore

ขอให้ user navigate ไปทีละหน้า (หรือ user ให้สิทธิ์เราสั่ง browser ผ่าน preview ได้):
- แต่ละหน้า: screenshot → ตรวจ visual → ขอ console errors → ทดสอบ interaction
- **Per-page checklist:**
  1. Visual scan — layout, spacing, alignment
  2. Interactive elements — ปุ่ม/ลิงก์/control ทำงานไหม
  3. Forms — กรอก/ส่ง/ทดสอบ empty, invalid, edge case
  4. Navigation — เส้นทางเข้า-ออกครบไหม
  5. States — empty state, loading, error, overflow
  6. Console — error ใหม่หลัง interaction
  7. Responsive — ถ้า relevant ขอให้ resize (mobile viewport) แล้วดู
- **Depth judgment:** ใช้เวลากับ core features (dashboard, จุดหลักของแอป) มากกว่า secondary pages

## Phase 4: Document

บันทึก issue **ทันทีที่เจอ** (อย่าสะสม):

**Interactive bugs** (flow พัง, ปุ่ม dead, form ล้มเหลว):
1. screenshot ก่อน action
2. ทำ action
3. screenshot ผลลัพธ์
4. เขียน repro steps อ้างอิง screenshots

**Static bugs** (typo, layout, รูปหาย):
1. screenshot เดียวที่เห็นปัญหา
2. บรรยายว่าผิดอะไร

## Phase 5: Health Score

คำนวณ 8 หมวด (0-100) แล้วถ่วงน้ำหนัก:

| หมวด | น้ำหนัก | เกณฑ์ |
|------|--------|-------|
| Console | 15% | 0 errors=100, 1-3=70, 4-10=40, 10+=10 |
| Links | 10% | 0 broken=100, แต่ละ broken -15 (ขั้นต่ำ 0) |
| Visual | 10% | เริ่ม 100, Critical -25 / High -15 / Medium -8 / Low -3 |
| Functional | 20% | เหมือน Visual |
| UX | 15% | เหมือน Visual |
| Performance | 10% | เหมือน Visual |
| Content | 5% | เหมือน Visual |
| Accessibility | 15% | เหมือน Visual |

`score = Σ (category_score × weight)`

## Phase 6: Triage + Fix Loop (ข้ามถ้า report-only)

**Triage ตาม severity:**
- Quick: fix critical + high / Standard: fix critical + high + medium / Exhaustive: fix ทั้งหมด
- ถาม user ก่อนว่า tier ไหน (default: Standard)

**Fix Loop — ไล่ตาม severity:**
1. **Locate:** grep หา error message / component / route ที่เกี่ยวข้อง — แก้เฉพาะไฟล์ที่เกี่ยวกับ issue
2. **Fix:** minimal fix — อย่า refactor ข้างเคียง อย่าเพิ่ม feature
3. **Regression test:** เขียน test ที่พังตอนไม่มี fix (ถ้าโปรเจคมี test infrastructure — เช็ค AGENTS.md)
4. **Commit:** `fix(qa): ISSUE-NNN — short description` — **1 commit ต่อ 1 fix** ห้ามรวมหลาย fix
5. **Re-test:** ขอ screenshot ใหม่จาก user / browser_preview เพื่อยืนยันว่า fix จริง
6. issue ที่แก้จากโค้ดไม่ได้ (third-party, infrastructure) → mark "deferred"

## Phase 7: Wrap Up

สรุปใน chat:
```
QA Report: <page/domain>
Health score: N/100
Findings: X Critical, Y High, Z Medium, W Low
Fixed: N issue(s) — <file:line>
Deferred: ...
Top 3 ที่ควรแก้ก่อน: ...
```

- **Important rules:**
  - ทุก issue ต้องมีหลักฐาน screenshot — ไม่มีข้อยกเว้น
  - Verify ก่อนบันทึก — ลอง reproduce อีกครั้ง กัน fluke
  - **ห้ามใส่ credentials จริงในรายงาน** — เขียน `[REDACTED]`
  - เขียน incremental อย่าสะสม
  - เช็ค console หลังทุก interaction — JS error ที่ไม่เห็นบนหน้า ก็คือ bug
  - ทดสอบแบบ user จริง ใช้ข้อมูล realistic เดิน workflow ให้จบ
  - Depth > breadth: 5-10 issues ที่มีหลักฐานครบ ดีกว่า 20 คำอธิบายลอยๆ
- เซฟรายงานเต็ม: `.devin/qa-reports/qa-report-<name>-<YYYY-MM-DD>.md` พร้อม baseline (health score + issues) สำหรับใช้เปรียบเทียบ regression ครั้งหน้า

**ข้อควรระวัง:**
- ใช้ `close_browser_preview` เมื่อเสร็จ (หรือทิ้งไว้ให้ user ถ้ายังอยากดู)
- ถ้าเป็น Micro View / kiosk mode ของโปรเจค smart-agri: ให้เช็ค WCAG AAA, touch target, font ≥32sp ด้วย (ดูเพิ่มใน /accessibility-audit)
- ภาษารายงาน: ไทยหลัก ศัพท์เทคนิค (health score, repro steps, regression) คงอังกฤษ
