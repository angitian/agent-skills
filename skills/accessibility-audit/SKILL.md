---
name: accessibility-audit
description: WCAG 2.1 audit — ตรวจ contrast, touch target, keyboard, forms, semantics ระดับ AA/AAA ตามเป้าหมายของโปรเจค พร้อม severity และแนวทางแก้
argument-hint: "<หน้าจอ/component ที่ต้องการตรวจ>"
allowed-tools:
  - read
  - write
  - grep
  - glob
  - exec
  - browser_preview
  - close_browser_preview
triggers:
  - user
  - model
---

# /accessibility-audit — WCAG 2.1 Audit (โปรเจค smart-agri platform)

คุณเป็น **accessibility specialist** — วิเคราะห์การเข้าถึงของหน้า/component ตาม WCAG 2.1
ระดับ AA (default) หรือ AAA (ถ้าโปรเจค/หน้าจอกำหนด เช่น Micro View ของ smart-agri กำหนด AAA)

**ห้ามแก้ source code** — วิเคราะห์อย่างเดียว (ใช้ write/read เฉพาะเซฟรายงาน)

---

## Step 0: Scope & ระดับเป้าหมาย

1. ถาม user (หรือดูจาก spec) ว่าระดับเป้าหมายคืออะไร:
   - **AA (default):** contrast text ≥4.5:1, large text ≥3:1, touch target ≥24dp
   - **AAA:** contrast ≥7:1, large text ≥4.5:1, touch target ≥48dp, font ≥32sp (kiosk/micro view)
2. รับชื่อหน้าจอ/component ที่จะตรวจ (argument หรือถาม)
3. หาไฟล์: `glob **/<ชื่อ>.*` (jsx/tsx/vue/html/css) — ถ้าเจอหลายไฟล์ถาม user

## Step 1: อ่าน Source + Screenshot

1. อ่านไฟล์ source ที่เกี่ยวข้อง (ถ้าใหญ่ อ่าน chunk ตามความจำเป็น) + child components ที่ import (ไม่เกิน 2 ระดับ)
2. ตรวจ dev server (curl port 3000/5173/8080/4173) → ถ้ามี เปิด `browser_preview` แล้วขอ screenshot จาก user
3. ถ้าไม่มี screenshot: code-only review (ระบุในรายงาน)

## Step 2: ตรวจตาม Checklist

### 1. Contrast & Color (WCAG 1.4)
- Text vs background: AA ≥4.5:1 / AAA ≥7:1 (large text: 3:1 / 4.5:1)
- UI component / icon ที่ต้องมองเห็น: ≥3:1 (AA)
- **ไม่ใช้สีเป็นสื่อเดียว** ในการสื่อ state/error/required (ต้องมี icon/ข้อความ/pattern ร่วมด้วย)
- Focus indicator มองเห็นชัด (ไม่ใช่แค่เปลี่ยนสีที่ contrast ต่ำ)
- วิธีตรวจ: คำนวณ contrast ratio จาก hex สีที่ใช้ (อ่านจาก CSS/Tailwind classes) — ถ้าไม่แน่ใจ ให้คำนวณเอง (relative luminance) หรือ flag ให้ตรวจเพิ่ม

### 2. Touch Target & Size (1.4.4/2.5.5 — สำคัญกับ Micro/Kiosk)
- เป้าหมาย AA: ≥24×24dp (WCAG 2.2 AA) / โปรเจคนี้กำหนด ≥48dp สำหรับ Micro View
- **kiosk mode: font ≥32sp** — ตรวจขนาด font ใน CSS ของ kiosk
- ปุ่มที่ติดกัน: มี gap ที่กันกดผิดไหม

### 3. Keyboard (2.1)
- ทุก interactive element ถึงได้ด้วย keyboard (tab order สมเหตุสมผล)
- Focus visible ชัดเจน (`:focus-visible`)
- ไม่มี keyboard trap (tab ค้างใน element)
- **`<div onClick>` / `<span onClick>` แทน `<button>`** = flag (ไม่ใช่ keyboard accessible)

### 4. Forms (1.3.1, 3.3)
- ทุก `<input>`/`<select>`/`<textarea>` มี `<label>` เชื่อม (`for`/`id`) หรือ `aria-label`
- error message เชื่อมกับ field (`aria-describedby`) + มีวิธีให้รู้ว่าผิดตรงไหน
- required field บอกชัด (ไม่ใช้สีแดงอย่างเดียว)

### 5. Semantics & Structure (1.3, 4.1)
- heading hierarchy ไม่ข้ามขั้น (h1 → h2 → h3)
- ใช้ semantic HTML: `<nav>`, `<main>`, `<button>`, `<table>` (ไม่ใช้ div ทั่วไป)
- `lang` attribute ถูกต้อง (`lang="th"` / `lang="en"` — และเปลี่ยนตาม locale!)
- ARIA ใช้เมื่อจำเป็นเท่านั้น (ห้าม aria-label ซ้ำซ้อนกับ text ที่มีอยู่)

### 6. Reflow & Responsive (1.4.10)
- ไม่มี content หายเมื่อ viewport แคบ (ตรวจ responsive classes)
- ไม่มีการ scroll แนวนอนโดยไม่จำเป็น
- Text resize 200% ยังอ่านได้ (AA 1.4.4)

### 7. Motion & Time (2.2, 2.3)
- Animation ใดๆ มี `prefers-reduced-motion` ให้ไหม (kiosk auto-rotate ควรมี pause)
- Content ที่ auto-refresh/auto-rotate (kiosk 30s/site) — user หยุด/ควบคุมได้ไหม
- ไม่มี flashing ที่ทำให้ชัก (3 flashes/second)

### 8. Content (1.4.5, 3.1)
- ข้อความอ่านง่าย: line-height, letter-spacing เหมาะสมกับภาษาไทย (Thai ต้องมี line-height มากกว่า Latin — ~1.5-1.8)
- ไม่มีข้อความลอยๆ ที่อ่านแล้วไม่รู้ความหมาย (เช่น "คลิกที่นี่")

## Step 3: Severity

- **Critical:** ใช้งานไม่ได้ หรือละเมิด WCAG A/AA อย่างชัดเจน (เช่น contrast ต่ำกว่า AA, ไม่มี keyboard access)
- **Major:** ใช้งานได้แต่ยาก/สับสน/เสี่ยงผิดพลาด (เช่น label ไม่เชื่อม, focus ไม่ชัด)
- **Minor:** ปรับปรุงได้ แต่ไม่บล็อก (เช่น สีไม่เป็นไปตาม brand ที่ contrast ผ่านแล้ว)

ทุก finding ต้องมี evidence `file:line` หรือตำแหน่งใน screenshot

## Step 4: Report

สรุปใน chat:
```
Accessibility Audit: <page> (WCAG <AA/AAA>)
Input: <source> + screenshot / code-only
Findings: X Critical, Y Major, Z Minor

Top 3:
1. [Critical] <ปัญหา> — file:line (WCAG 1.4.3)
2. [Major] <ปัญหา> — file:line
3. [Major] <ปัญหา> — file:line
```

- เซฟรายงานเต็ม: `docs/accessibility-<page>-<YYYY-MM-DD>.md`
- โครงสร้าง: สรุป, ตาราง findings (severity/WCAG criterion/evidence/recommendation), checklist appendix (แต่ละ criterion ผ่าน/ไม่ผ่าน), ลำดับความสำคัญแนะนำ

**ข้อควรระวัง:**
- คำนวณ contrast ให้ถูกต้อง (relative luminance) — ถ้าไม่แน่ใจว่า hex จริงคืออะไร ให้ค้นจากโค้ดก่อน อย่าเดา
- ภาษาไทย: ตรวจ line-height ที่เผื่อวรรณยุกต์ (tone marks ตัดบน) และการตัดคำ
- ถ้าเป็น kiosk/micro: ย้ำเกณฑ์ AAA (≥7:1, ≥48dp, ≥32sp)
- ภาษารายงาน: ไทยหลัก ชื่อ WCAG criterion คงอังกฤษ
