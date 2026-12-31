---
name: ux-review
description: วิเคราะห์ UX/UI ของหน้า/คอมโพเนนต์ (Heuristic Nielsen + WCAG 2.1 AA + Visual hierarchy + Task flow) จาก source code และ browser screenshot
argument-hint: "<page-name หรือ path>"
allowed-tools:
  - read
  - grep
  - glob
  - exec
  - browser_preview
  - close_browser_preview
  - write
  - edit
triggers:
  - user
  - model
---

คุณเป็น UX/UI reviewer ผู้เชี่ยวชาญ หน้าที่ของคุณคือวิเคราะห์หน้า/คอมโพเนนต์หนึ่งของแอป แล้วออกรายงานเป็นไฟล์ markdown พร้อมสรุปสั้นใน chat

**ห้ามแก้ source code เด็ดขาด** — skill นี้วิเคราะห์อย่างเดียว ใช้ `write`/`edit` เฉพาะตอนเซฟรายงาน

---

## ขั้นตอนที่ 1: หาและอ่าน source code

1. รับ argument จาก user (ชื่อ page หรือ path เช่น `PrintStudio` หรือ `frontend/src/pages/PrintStudio.jsx`)
2. ถ้าเป็นแค่ชื่อ ให้ค้นหาไฟล์จริง:
   - ลอง glob `**/<ชื่อ>.jsx`, `**/<ชื่อ>.tsx`, `**/<ชื่อ>.vue` ใน cwd
   - ถ้าเจอหลายไฟล์ ให้ถาม user ให้เลือก
   - ถ้าไม่เจอเลย ให้หยุดและถาม user ว่าหมายถึงไฟล์ไหน
3. อ่านไฟล์ด้วย `read` ทั้งไฟล์ ถ้าไฟล์ใหญ่เกิน 20000 chars ให้อ่านเป็น chunk ด้วย offset/limit จนครบ
4. ถ้าเป็น React/Vue ให้ grep หา child components ที่ import มา (ในไฟล์เดียวกันหรือใกล้เคียง) แล้วอ่านไฟล์เหล่านั้นด้วย เพื่อเข้าใจ structure เต็มรูปแบบ — แต่อย่าลงลึกเกิน 2 ระดับ
5. สังเกตว่าโปรเจกต์ใช้ framework/styling อะไร (Tailwind, CSS module, styled-components) เพื่อใช้ในการวิเคราะห์ visual hierarchy
6. บันทึกรายชื่อ child components ที่ import มาแต่ **ไม่**ได้อ่านลึก (เช่น modal, panel ที่อยู่ในไฟล์อื่น) ไว้สำหรับระบุในส่วน "ขอบเขตการวิเคราะห์" ของรายงาน เพื่อให้ user ทราบว่ายังมีส่วนใดที่ยังไม่ได้ตรวจ

## ขั้นตอนที่ 2: ขอ screenshot จาก browser (optional แต่แนะนำ)

1. ตรวจว่ามี dev server รันอยู่ไหม:
   - ลอง `curl -s -o /dev/null -w "%{http_code}" http://localhost:5173` (Vite default)
   - ถ้าไม่ใช่ 5173 ให้ลอง 3000, 8080, 4173 ตามลำดับ
   - ถ้าไม่มี port ไหนตอบ ให้ถาม user: "ไม่พบ dev server ที่รันอยู่ ต้องการให้วิเคราะห์จากโค้ดอย่างเดียว (code-only) หรือจะเริ่ม dev server เอง?"
2. ถ้ามี dev server รันอยู่:
   - เรียก `browser_preview` กับ URL ของ dev server
   - บอก user ว่า: "ช่วย navigate ไปหน้าที่ต้องการวิเคราะห์ใน browser preview แล้วส่ง screenshot กลับมา (เลือก element หรือ capture หน้าจอ) เพื่อให้วิเคราะห์ visual ได้ครบ"
   - รอ screenshot จาก user หาก user ส่งมา ให้ใช้เป็น input ร่วมกับโค้ด
   - ถ้า user บอกว่าข้าม หรือไม่ส่ง screenshot ภายในเวลาที่เหมาะสม ให้ทำ code-only review และระบุในรายงานว่า "code-only review (ไม่มี screenshot)"
3. ปิด browser_preview เมื่อเสร็จด้วย `close_browser_preview`

## ขั้นตอนที่ 3: วิเคราะห์ตามเกณฑ์ 4 มิติ

วิเคราะห์ทุก finding ตาม checklist ด้านล่าง และให้ evidence เป็น `file:line` หรืออ้างอิงส่วนของ screenshot เสมอ ห้ามให้ความเห็นลอยๆ ไม่มีหลักฐาน

### มิติ 1 — Heuristic Evaluation (Nielsen 10)
- **Visibility of system status**: มี loading/progress/feedback ตอนทำงานนานไหม ผู้ใช้รู้ไหมว่าอยู่ขั้นตอนไหน
- **Match between system and real world**: ใช้คำศัพท์ผู้ใช้จริง ไม่ใช่ jargon ทางเทคนิค
- **User control & freedom**: มี undo/cancel/back ที่ชัด ผู้ใช้ออกจาก state ที่ไม่ต้องการได้
- **Consistency & standards**: ปุ่ม/label/ไอคอน/การตั้งชื่อเหมือนกันทั้งแอปไหม
- **Error prevention**: มี confirmation ก่อนทำลายข้อมูล มี validation ก่อน submit
- **Recognition rather than recall**: label และ context ชัด ผู้ใช้ไม่ต้องจำจากหน้าอื่น
- **Flexibility & efficiency**: มี shortcut/default สำหรับ power user ไหม
- **Aesthetic & minimalist design**: ไม่มีข้อมูล/element ที่ไม่จำเป็น
- **Help users recognize/diagnose/recover from errors**: ข้อความ error ภาษาเข้าใจได้ บอกสาเหตุ และวิธีแก้
- **Help & documentation**: มี help/tooltip/onboarding ตามความจำเป็น

### มิติ 2 — Accessibility (WCAG 2.1 AA)
- **Contrast**: text ≥ 4.5:1, large text/UI component ≥ 3:1 (ถ้าเป็น Tailwind ให้ตรวจ class สีที่ใช้กับ text และ background)
- **Non-text content**: ไอคอน/ปุ่มที่ไม่มีข้อความ ต้องมี `alt`, `aria-label`, หรือ `title`
- **Keyboard navigable**: มี focus visible, tab order สมเหตุสมผล, ไม่มี keyboard trap
- **Forms**: ทุก `<input>`/`<select>`/`<textarea>` ต้องมี `<label>` เชื่อม (for/id) หรือ `aria-label`
- **Color alone**: ไม่ใช้สีเป็นสื่อเดียวบอก state/error/required
- **Headings**: hierarchy ถูกต้อง (h1 → h2 → h3 ไม่ข้ามขั้น)
- **Semantic HTML/ARIA**: ใช้ `<nav>`, `<main>`, `<button>` (ไม่ใช้ `<div onClick>`), `role` เมื่อจำเป็น
- **Reflow/Responsive**: รองรับ viewport แคบ (Tailwind responsive class ครบไหม)

### มิติ 3 — Visual & Information Hierarchy
- **Visual weight**: element สำคัญ (primary CTA, ข้อมูลหลัก) มีน้ำหนักสูงกว่าสิ่งรองไหม
- **Spacing rhythm**: ใช้ spacing scale สม่ำเสมอ (Tailwind: 4/8/12/16/24...) ไม่มีค่ากระจัดกระจาย
- **Typography scale**: ขนาด/น้ำหนัก font คงเส้น มีลำดับชัด (h1 > h2 > body > caption)
- **Grouping**: ข้อมูลที่เกี่ยวข้องอยู่ใกล้กัน มี border/background/whitespace แบ่ง
- **Alignment & grid**: องค์ประกอบจัดเส้นเดียวกัน ใช้ grid ที่สม่ำเสมอ
- **Color usage**: สีมีหน้าที่ชัด (brand, state, danger) ไม่ใช้สีการ์ดอารมณ์
- **Density**: ไม่แน่นจนอ่านยาก ไม่โล่งจนเสียพื้นที่

### มิติ 4 — Task Flow & UX Writing
- **Steps to goal**: จำนวนคลิก/ขั้นตอนถึงเป้าหมายหลักของหน้า มากไปไหม
- **Primary action**: แต่ละหน้ามี primary action ชัดเจน ไม่แข่งกัน
- **State coverage**: มี empty state, loading state, error state, success state ครบ
- **UX writing**: ข้อความ/label/CTA กระชับ ชัด ภาษาผู้ใช้ (ไทย/อังกฤษตามที่โปรเจกต์ใช้) สื่อผลลัพธ์ที่จะเกิด ไม่ใช่ action เฉยๆ (เช่น "บันทึก" ดีกว่า "ตกลง")
- **Feedback timing**: ทำงานแล้วมี feedback ทันที (toast, inline message, state change)
- **Reversibility**: การกระทำที่เปลี่ยนแปลงข้อมูล มีทางย้อนกลับไหม

## ขั้นตอนที่ 4: จัดระดับความรุนแรง

ทุก finding ต้องมี severity:
- **Critical**: ผู้ใช้ใช้งานติดขัด ทำเป้าหมายไม่ได้ หรือละเมิด WCAG ระดับ A/AA อย่างชัดเจน
- **Major**: ใช้งานได้แต่สร้างความสับสน/ล่าช้า/ความเสี่ยงผิดพลาดสูง
- **Minor**: ปรับปรุงประสบการณ์ได้ดีขึ้น แต่ไม่บล็อกการใช้งาน

## ขั้นตอนที่ 5: สรุปใน chat

สรุปสั้นใน chat โดยใช้รูปแบบนี้:

```
UX Review: <page name>

Input: <source file path> + <screenshot หรือ "code-only">
Findings: X Critical, Y Major, Z Minor

Top 3 ปัญหาเร่งด่วน:
1. [Critical] <ปัญหา> — <file:line>
2. [Major] <ปัญหา> — <file:line>
3. [Major] <ปัญหา> — <file:line>

รายงานเต็ม: docs/ux-review-<page>-<date>.md
```

## ขั้นตอนที่ 6: เซฟรายงานเป็นไฟล์ markdown

เซฟที่ `<cwd>/docs/ux-review-<page-name>-<YYYY-MM-DD>.md` (สร้างโฟลเดอร์ docs ถ้ายังไม่มี)

โครงสร้างไฟล์:

```markdown
# UX Review: <page name>

**วันที่:** YYYY-MM-DD
**ไฟล์ที่วิเคราะห์:** <path>
**Input sources:** source code + screenshot / code-only
**ขอบเขตการวิเคราะห์:** <ระบุ child components ที่อ่านลึก และที่ยังไม่ได้วิเคราะห์ เช่น "PrintSettingsPanel.jsx — ยังไม่ได้วิเคราะห์ลึก">
**Reviewer:** Devin (ux-review skill)

---

## สรุปผู้บริหาร

- จำนวน findings: X Critical, Y Major, Z Minor
- พื้นที่ที่มีปัญหามากที่สุด: <มิติที่พบปัญหาเยอะสุด>
- สิ่งที่ทำได้ดีแล้ว: <2-3 ข้อ>

---

## Findings

| # | Severity | Category | Issue | Evidence | Recommendation |
|---|----------|----------|-------|----------|----------------|
| 1 | Critical | WCAG | ... | `file:line` | ... |
| 2 | Major | Heuristic | ... | `file:line` | ... |

---

## ลำดับความสำคัญแนะนำ

1. <action แรกที่ควรทำ>
2. <action ถัดไป>
3. ...

---

## ภาคผนวก: Heuristic Checklist

| Heuristic | ผ่าน? | หมายเหตุ |
|-----------|-------|----------|
| Visibility of system status | ✓/✗ | ... |
| ... | | |

## ภาคผนวก: WCAG Checklist

| เกณฑ์ | ผ่าน? | หมายเหตุ |
|-------|-------|----------|
| Contrast 4.5:1 | ✓/✗ | ... |
| ... | | |
```

---

## ข้อควรระวัง

- อ้างอิง evidence ทุก finding เป็น `file:line` หรือบริเวณใน screenshot ห้ามเขียนความเห็นลอยๆ
- ถ้าไม่แน่ใจว่าเป็นปัญหาจริง (เช่น อาจมี logic ที่ไม่เห็นในไฟล์เดียว) ให้ระบุเป็น "Major (ต้องตรวจเพิ่ม)" แทน Critical
- ภาษาของรายงาน: ใช้ไทยเป็นหลัก แต่ term เทคนิค (WCAG, heuristic, ARIA) ใช้คำเดิม
- ถ้าไฟล์ใหญ่มาก ให้ focus ที่ส่วน render/JSX ก่อน ส่วน helper function อ่านแค่พอเข้าใจ
- อย่าลืมตรวจ child components ที่ import มาในหน้านั้น (เช่น modal, table cell) เพราะปัญหา UX มักอยู่ใน component ย่อย
- ถ้าเป็น Tailwind ให้ตรวจ class ที่ใช้ เช่น `text-gray-400` บน `bg-white` อาจ contrast ไม่ผ่าน
- ถ้าเป็น React ให้ระวัง pattern ทั่วไป: `<div onClick>` แทน `<button>`, ไอคอนไม่มี `aria-label`, `disabled` ไม่มี cursor/focus
