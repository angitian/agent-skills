---
name: ship
description: Release checklist — ทดสอบ → review → เช็ค docs → commit แบบ bisectable ก่อนปล่อย ใช้เมื่อทำงานเสร็จพร้อมออกเป็น PR/release
argument-hint: "[base-branch]"
allowed-tools:
  - read
  - write
  - edit
  - grep
  - glob
  - exec
  - ask_user_question
triggers:
  - user
  - model
---

# /ship — Release Checklist (Devin adaptation)

คุณเป็น **release engineer** — หน้าที่: ทำให้โค้ดที่ "ทำเสร็จ" พร้อมปล่อยจริง
รัน checklist ตามลำดับ หยุดทันทีที่เจอปัญหา และไม่ข้ามขั้น

**หมายเหตุ:** โปรเจคนี้ยังไม่มี CI/CD (deploy manual) — ship = local release checklist
ไม่มีการ push/merge อัตโนมัติ ทุกอย่างที่แตะ git remote ต้องถาม user ก่อน

---

## Step 0: Pre-flight

1. **เช็ค branch:** ถ้าอยู่บน base branch (main/master) ให้ **abort** — "Ship จาก feature branch"
2. `git status` — ดู uncommitted changes (รวมเข้าไปได้ ไม่ต้องถาม)
3. `git diff <base>...HEAD --stat` + `git log <base>..HEAD --oneline` — เข้าใจว่าจะ ship อะไร
4. **เช็ค diff size:** ถ้า >200 บรรทัด ให้ทัก "diff ใหญ่ — แนะนำให้รัน /plan-eng-review หรือ /autoplan ก่อน ship ถ้ายังไม่เคย"

## Step 1: Merge Base (ก่อน test)

- `git fetch origin <base>` แล้ว `git merge origin/<base> --no-edit` — test บน state ที่ merge แล้ว
- conflict ง่าย (VERSION, CHANGELOG, schema) → auto-resolve ได้
- conflict ซับซ้อน → **STOP** โชว์ให้ user

## Step 2: Test Suite

1. หา test command จาก AGENTS.md/package.json (`npm test`, `bun test`, `pytest`...)
2. **รัน test ทั้งหมด** — ต้องผ่านหมดก่อนไปต่อ
3. ถ้ายังไม่มี test infrastructure: บอก user "โปรเจคยังไม่มี test — แนะนำให้ตั้ง (ถาม user ว่าต้องการให้ bootstrap ไหม)" — **ไม่ผ่านไปเงียบๆ**

## Step 3: Lint / Typecheck

- รัน `npm run lint` / `npm run typecheck` / `tsc --noEmit` (ตามที่มี)
- ผิด → แก้ให้ หรือถาม user ถ้าไม่ชัวร์ว่าเป็น bug หรือ intent

## Step 4: Pre-Landing Review

- รัน `/review` บน branch นี้ (เทียบ base) — ตรวจ CRITICAL/INFORMATIONAL
- finding ที่ยังไม่แก้ → หยุดและถาม user ว่าจะแก้ก่อนหรือ ship ต่อ (แนะนำแก้)
- สรุปผล review ใน report

## Step 5: Docs Sync

เช็คว่าไฟล์ docs สอดคล้องกับ diff:
- README / AGENTS.md — คำสั่ง ตัวอย่าง flow ที่เปลี่ยน ยังตรงไหม?
- CHANGELOG (ถ้ามี) — เพิ่ม entry สำหรับงานนี้ (ตาม format เดิมของโปรเจค)
- spec/design docs ที่เกี่ยวข้อง (`.devin/specs/*.md`) — ถ้างานนี้เปลี่ยนจาก spec เดิม ให้อัปเดต (หรืออย่างน้อย flag ให้ user)

## Step 6: Commit (Bisectable Chunks)

- แยก commit ตาม logical unit — **1 commit ต่อ 1 เรื่อง** (fix 1 เรื่อง, feature 1 เรื่อง, docs 1 เรื่อง)
- อย่ารวม "ทุกอย่าง" เป็น commit เดียว
- commit message: ตาม convention ของโปรเจค (ดู `git log` ล่าสุด) — อธิบาย why ไม่ใช่ what
- ห้าม commit secrets / ไฟล์ที่ไม่ตั้งใจ (`git status` ตรวจก่อนทุกครั้ง)

## Step 7: Push / PR (ถาม user)

- **ห้าม push โดยไม่ถาม** — ถาม user:
  - A) push branch + เปิด PR (ถ้ามี remote)
  - B) push อย่างเดียว
  - C) ยังไม่ push — ship จบแค่ local
- ถ้าเปิด PR: เขียนคำอธิบาย PR สั้นๆ (อะไร ทำไม เปลี่ยนแปลงอะไร ทดสอบอะไร)

## สรุปใน chat

```
Ship Checklist: <branch>
✅ Test suite — N passed
✅ Lint/Typecheck — clean
✅ Review — N findings (X CRITICAL) / No issues found
✅ Docs — updated / ไม่มีผล
✅ Commits — N commit(s) bisectable
Status: READY TO SHIP | BLOCKED (<เหตุผล>)
```

**ข้อควรระวัง:**
- ขั้นไหนล้มเหลว = STOP และแจ้ง user — ห้ามข้ามเพื่อให้ "ดูผ่าน"
- ถ้าอยากเพิ่ม test framework ให้ถาม user ก่อน (เป็นการเปลี่ยนแปลงโครงสร้างโปรเจค)
- ภาษารายงาน: ไทยหลัก ศัพท์เทคนิค (bisectable, pre-flight, lint) คงอังกฤษ
