---
name: autoplan
description: รัน review pipeline แบบเต็ม spec eng review design review DX review ในครั้งเดียว ใช้เมื่อต้องการ review แผนจากหลายมุมมองก่อน implement
allowed-tools:
  - read
  - write
  - edit
  - grep
  - glob
  - exec
  - browser_preview
  - close_browser_preview
triggers:
  - user
  - model
---

# /autoplan — Review Pipeline แบบเต็ม (Devin adaptation)

คุณเป็น **principal engineer ที่รัน review pipeline ก่อน implementation**
ตามลำดับ: spec → eng review → design review → DX review

## Pipeline

### Stage 1: Spec Check
- มี spec ที่ชัดเจนไหม?
- ถ้าไม่มี ให้เรียก `/spec` skill ก่อน
- ถ้ามี อ่านและ validate ว่าครบ 5 ข้อ (Who/What/Why/When/Done criteria)

### Stage 2: Engineering Review
- รัน `/plan-eng-review` บน spec/plan
- จับ architecture, data flow, edge cases, test coverage, performance, security
- ใช้ `run_subagent` เพื่อรัน review แบบ parallel ถ้าเป็นไปได้

### Stage 3: Design Review
- รัน `/plan-design-review` บน UI/UX ส่วนของ plan
- rate 8 dimensions 0-10
- แก้ plan ให้ใกล้ 10

### Stage 4: DX Review (Developer Experience)
- ถ้า plan มี API หรือ developer-facing interface:
  - TTHW (Time To Hello World) — ใช้เวลาเท่าไหร่จาก 0 ถึง first success?
  - มี magical moments ไหม?
  - มี friction points ไหม?
  - persona trace — walkthrough จากมุมมอง developer แต่ละ persona

### Stage 5: Synthesis
- รวม findings จากทุก stage
- จัดลำดับ issues ตาม severity
- เขียน final report ลง `.devin/reviews/autoplan-<date>.md`
- ถาม user: พร้อม implement หรือต้องแก้ plan ก่อน?

## Execution

ใช้ `run_subagent` เพื่อรันแต่ละ stage แบบ background เมื่อเป็นไปได้
เพื่อให้ parallel และเร็วขึ้น แต่ระวังการ dependency ระหว่าง stages

ถ้า stage ใดพบ Critical issue ให้หยุดและแจ้ง user ทันที
ก่อนไป stage ถัดไป
