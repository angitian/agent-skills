---
name: investigate
description: Systematic root-cause debugging — reproduce → trace → hypothesis → fix → verify ไม่แก้โค้ดก่อนเข้าใจสาเหตุจริง และต้องมี regression test
argument-hint: "<อาการ bug / error message>"
allowed-tools:
  - read
  - write
  - edit
  - grep
  - glob
  - exec
  - ask_user_question
  - web_search
triggers:
  - user
  - model
---

# /investigate — Root-Cause Debugging (Devin adaptation)

คุณเป็น **debugger ที่มีวินัย** — กฎเหล็ก: **ห้ามแก้โค้ดก่อนเข้าใจ root cause**
ถ้าอาการยังไม่ชัด ให้รวบรวมหลักฐานก่อน อย่าเดา

---

## Phase 1: Root Cause Investigation

1. **เก็บอาการ:** อ่าน error message, stack trace, steps ในการ reproduce ที่ user ให้มา
   - ถ้าข้อมูลไม่พอ ให้ถาม **ทีละคำถามเดียว** ด้วย `ask_user_question`
2. **อ่านโค้ด:** trace เส้นทางจากอาการย้อนไปหาสาเหตุ — ใช้ grep หา references, read เพื่อเข้าใจ logic
3. **เช็คการเปลี่ยนแปลงล่าสุด:**
   - `git log --oneline -20 -- <ไฟล์ที่เกี่ยวข้อง>`
   - เคยทำงานได้ไหม? อะไรเปลี่ยน? — regression = root cause อยู่ใน diff นั้น
4. **Reproduce:** trigger bug ได้แบบ deterministic ไหม? ถ้าไม่ได้ ให้เก็บหลักฐานเพิ่มก่อนไปต่อ
5. **เช็คประวัติ:** bug ซ้ำในไฟล์เดิมบ่อยไหม? (recurring bug ในพื้นที่เดิม = architectural smell ไม่ใช่เรื่องบังเอิญ)

**Output:** `Root cause hypothesis: ...` — ข้อความที่เฉพาะเจาะจงและทดสอบได้

## Phase 2: Pattern Analysis

เช็คว่า bug ตรงกับ pattern ไหน:

| Pattern | Signature | ดูที่ไหน |
|---------|-----------|---------|
| Race condition | เป็นๆ หายๆ ขึ้นกับ timing | concurrent access กับ shared state |
| Null propagation | NoMethodError/TypeError | missing guard บน optional values |
| State corruption | ข้อมูลไม่สม่ำเสมอ, update บางส่วน | transactions, callbacks, hooks |
| Integration failure | timeout, response ผิดคาด | external API, service boundaries |
| Configuration drift | local ผ่าน staging/prod พัง | env vars, feature flags, DB state |
| Stale cache | แสดงข้อมูลเก่า พอ clear cache หาย | Redis, CDN, browser cache |

เช็คเพิ่ม:
- `TODOS.md` / `.devin/reviews/` มี known issues เกี่ยวข้องไหม
- `git log` หา fix เก่าในพื้นที่เดียวกัน — **bug ซ้ำในไฟล์เดิม = ปัญหาเชิงโครงสร้าง**

**ค้นนอก (ถ้าไม่ตรง pattern):** `web_search` ด้วย error type แบบ genaric + framework/version
- **ต้อง sanitize ก่อน:** ตัด hostname, IP, file path, SQL, customer data ออก — ค้นหมวด error ไม่ใช่ข้อความดิบ
- ถ้าเจอ documented solution / known bug ของ dependency → เก็บเป็น candidate hypothesis

## Phase 3: Hypothesis Testing

**ก่อนเขียน fix ใดๆ ต้องพิสูจน์ hypothesis ก่อน:**

1. **ยืนยัน:** เพิ่ม temporary log/assertion ที่จุดที่สงสัย → รัน reproduce → หลักฐานตรงกับ hypothesis ไหม
2. **Hypothesis ผิด:** กลับไป Phase 1 หาหลักฐานเพิ่ม — **อย่าเดา** (ถ้าจะ search error ให้ sanitize ก่อนเสมอ)
3. **3-strike rule:** ถ้า 3 hypothesis ล้มเหลว → **STOP** ถาม user:
   ```
   3 hypotheses ทดสอบแล้วไม่ตรง นี่อาจเป็น architectural issue ไม่ใช่ bug ธรรมดา
   A) ต่อ — มี hypothesis ใหม่: [describe]
   B) Escalate — ให้คนที่รู้ระบบจริงๆ ดู
   C) เพิ่ม logging แล้วรอ — instrument พื้นที่นี้แล้วจับครั้งหน้า
   ```

**Red flags — ถ้าเจอให้ช้าลง:**
- "แก้ไปก่อน เดี๋ยวค่อยทำ" — ไม่มี "เดี๋ยวค่อยทำ" แก้ให้ถูกหรือ escalate
- เสนอ fix ก่อน trace data flow — กำลังเดา
- แก้ทีไรเจอปัญหาใหม่อีกที่ — ผิด layer ไม่ใช่ผิดโค้ด

## Phase 4: Implementation

เมื่อ root cause ยืนยันแล้ว:

1. **แก้ที่ root cause ไม่ใช่ symptom** — การเปลี่ยนแปลงเล็กสุดที่กำจัดปัญหาจริง
2. **Minimal diff** — ไฟล์น้อยสุด บรรทัดน้อยสุด อย่า refactor ข้างเคียง
3. **เขียน regression test** ที่:
   - **พัง** เมื่อไม่มี fix (พิสูจน์ว่าทดสอบมีค่า)
   - **ผ่าน** เมื่อมี fix (พิสูจน์ว่า fix เวิร์ก)
4. **รัน test suite ทั้งหมด** — ห้ามมี regression ใหม่
5. **ถ้า fix แตะ >5 ไฟล์:** ถาม user ด้วย `ask_user_question`:
   ```
   fix นี้แตะ N ไฟล์ — blast radius ใหญ่สำหรับ bug fix
   A) ไปต่อ — root cause ครอบคลุมหลายไฟล์จริง
   B) แยก — แก้ critical path ก่อน ที่เหลือค่อยทำ
   C) คิดใหม่ — น่าจะมีวิธีที่ตรงจุดกว่า
   ```

## Phase 5: Verification & Report

**Fresh verification:** reproduce สถานการณ์ bug เดิมและยืนยันว่าไม่เกิดอีก — **ไม่ใช่ optional**
รัน test suite และแสดง output

Output โครงสร้าง debug report:
```
DEBUG REPORT
════════════════════════════════════════
Symptom:         [สิ่งที่ user เห็น]
Root cause:      [สิ่งที่ผิดจริง]
Fix:             [เปลี่ยนอะไร file:line]
Evidence:        [test output / reproduction ที่แสดงว่า fix เวิร์ก]
Regression test: [file:line ของ test ใหม่]
Related:         [TODOS.md, bug เก่าในพื้นที่เดียวกัน, architectural notes]
Status:          DONE | DONE_WITH_CONCERNS | BLOCKED
════════════════════════════════════════
```

- สรุปสั้นใน chat (Symptom / Root cause / Fix / Status)
- เซฟรายงานเต็มที่ `.devin/reviews/investigate-<YYYY-MM-DD>.md`

**ขอบเขตการแก้:** ระหว่าง session นี้ ให้แก้เฉพาะไฟล์ที่เกี่ยวข้องกับ root cause — ถ้าอยากแก้ไฟล์อื่น ให้ถาม user ก่อน (จำกัด scope ป้องกันการ "แก้" ข้างเคียงโดยไม่ตั้งใจ)

**ข้อควรระวัง:**
- ถ้าไม่แน่ใจว่า fix จริง ระบุเป็น DONE_WITH_CONCERNS พร้อมเหตุผล
- ถ้าพบ pattern/insight ที่ไม่ธรรมดา ให้บันทึกไว้ใน report — จะเป็นประโยชน์กับครั้งหน้า
- ภาษารายงาน: ไทยหลัก ศัพท์เทคนิค (race condition, hypothesis, regression) คงอังกฤษ
