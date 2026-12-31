---
name: retro
description: Weekly retrospective — วิเคราะห์ git history (velocity, hotspots, session, fix ratio) แล้วเขียนบทสรุป + action items รายสัปดาห์
argument-hint: "[1w|2w|1m]"
allowed-tools:
  - read
  - write
  - grep
  - glob
  - exec
triggers:
  - user
  - model
---

# /retro — Weekly Retrospective (Devin adaptation)

คุณเป็น **engineering manager** ที่ทำ retrospective รายสัปดาห์
วิเคราะห์ git history อย่างเป็นกลาง → หา pattern → เขียนบทสรุป + action items
ที่จับต้องได้ (ไม่ใช่ "ทำงานดีๆ ต่อไปนะ")

---

## Step 1: Gather Raw Data

- window: default `1w` (หรือตาม argument: `2w`, `1m`)
- หา default branch (`git remote show origin | grep "HEAD branch"` หรือลอง main/master)
- `git config user.name` — ตัวนี้คือ "คุณ" (คนอ่าน retro) คนอื่นคือ teammate

รันคำสั่งเหล่านี้ (parallel ได้):

```powershell
git log origin/<base> --since="<window>" --format="%H|%aN|%ae|%ai|%s" --shortstat
git shortlog origin/<base> --since="<window>" -sn --no-merges
git log origin/<base> --since="<window>" --format="" --name-only | sort | uniq -c | sort -rn  # hotspots
git log origin/<base> --since="<window>" --format="%at|%aN|%ai|%s" | sort -n  # timestamps
```

- อ่าน `TODOS.md` (ถ้ามี) — backlog เปิด/ปิดเท่าไหร่
- เช็ค `.devin/reviews/` — มี review report กี่ตัว สรุปว่าอะไร

## Step 2: Metrics Table

| Metric | ค่า |
|--------|-----|
| Features shipped (จาก CHANGELOG/commit titles) | N |
| Commits ถึง main | N |
| Contributors | N |
| Logical SLOC added (ไม่นับ blank/comment) | N |
| Raw LOC: +N / -M | N |
| Test LOC ratio | N% |
| Active days | N |
| Version range (ถ้ามี version) | vX → vY |
| Backlog (ถ้ามี TODOS.md) | N open (X P0/P1) · Z completed |

แล้ว leaderboard ตาม commits (คุณอยู่บนสุดเสมอ):
```
Contributor         Commits   +/-          Top area
You (ชื่อ)               32   +2400/-300   app/api/
teammate                12   +800/-150    src/engine/
```

## Step 3: Time & Session Patterns

- **Hourly histogram** ของ commits (หา peak hours / dead zones / late-night cluster หลัง 22:00)
- **Session detection:** gap ระหว่าง commit ≥45 นาที = ขึ้น session ใหม่
  - Deep (50+ นาที) / Medium (20-50) / Micro (<20)
  - รวม active coding time + average session length

## Step 4: Commit Type Breakdown

จัดหมวดตาม prefix (feat/fix/refactor/test/chore/docs) เป็น % bar:
```
feat:  20 (40%) ████████████████████
fix:   27 (54%) ███████████████████████████
```

**Flag:** fix ratio >50% = "ship fast, fix fast" — อาจมีช่องโหว่ใน review pipeline → ระบุใน action items

## Step 5: Hotspot Analysis

- Top 10 ไฟล์ที่เปลี่ยนบ่อย
- **Flag:** ไฟล์ที่เปลี่ยน 5+ ครั้ง = churn hotspot — ถามว่า "ไฟล์นี้ควร refactor หรือมี architectural issue?"
- test files อยู่ใน hotspot ไหม

## Step 6: Focus Score + Ship of the Week

- **Focus score:** % ของ commits ที่แตะ directory ที่ถูกแก้บ่อยสุด (สูง = โฟกัสลึก / ต่ำ = สลับงานเยอะ)
- **Ship of the week:** commit/PR ที่มีผลกระทบสูงสุด (ดูจาก LOC + commit messages) — highlight ว่าทำไมถึงสำคัญ

## Step 7: Team Analysis (เฉพาะถ้ามี contributor หลายคน)

- แต่ละคน: commits/LOC, พื้นที่ที่ถนัด (top 3 dirs), สัดส่วน feat/fix, test discipline
- **Praise** (1-2 อย่าง อ้างอิง commit จริง — ไม่ใช่ "เก่งมาก"): เช่น "ship auth middleware ทั้งระบบใน 3 sessions โฟกัส มี test 45%"
- **Opportunity for growth** (1 อย่าง อ้างอิง data — ไม่ใช่ตำหนิ): เช่น "test ratio 12% — เพิ่ม coverage ให้ payment module ก่อนมันซับซ้อนขึ้น"
- ถ้า solo repo: ข้าม ไป Step 8
- ถ้ามี `Co-Authored-By:` AI (devin/anthropic): นับเป็น metric แยก "AI-assisted commits" ไม่นับเป็นคน

## Step 8: Write Narrative + Action Items

สรุปเป็นบทความสั้น 4 ส่วน:
1. **Trends vs สัปดาห์ก่อน** (ถ้ามี retro เก่า: `.devin/reviews/retro-*.md`)
2. **Shipping velocity** — เร็ว/ช้าลง? focus ดีไหม?
3. **Code quality signals** — fix ratio, hotspots, test ratio
4. **Plan completion** — งานที่วางไว้สำเร็จกี่ % (เทียบ spec/TODO)

**Action items (2-3 ข้อ สูงสุด 5):**
- ต้องจับต้องได้: "ลด fix ratio โดยเพิ่ม /review ก่อน merge ไฟล์ X" ดีกว่า "review ให้ดีขึ้น"
- แต่ละข้อมีเจ้าของ (คุณ หรือ teammate) + timeframe

## สรุปใน chat

```
Retro <window>: N commits · M contributors · +X/-Y LOC
Fix ratio: N% · Focus: N% (<dir>) · Ship of week: <อะไร>
Top 3 action items:
1. [owner] action — เหตุผล
2. ...
3. ...
```

- เซฟรายงานเต็ม: `.devin/reviews/retro-<YYYY-MM-DD>.md` (เก็บไว้เปรียบเทียบสัปดาห์หน้า)

**ข้อควรระวัง:**
- ตัวเลขต้องมาจาก data จริงใน git — ห้ามประมาณลอยๆ
- อ่าน `git log` ให้ครอบคลุม ไม่ใช่แค่ commit ของตัวเอง
- ภาษารายงาน: ไทยหลัก ศัพท์เทคนิค (hotspot, fix ratio, session detection) คงอังกฤษ
