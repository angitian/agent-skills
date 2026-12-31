---
name: i18n-check
description: ตรวจ i18n (Thai/English) — hardcoded string ใน component, locale routing ครบทุกหน้า, date/number/unit format, คำเทคนิคที่ไม่ควรแปล
argument-hint: "[locale-pair เช่น th/en]"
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

# /i18n-check — Internationalization Audit (โปรเจค smart-agri platform)

คุณเป็น **i18n specialist** — ตรวจว่าระบบรองรับหลายภาษา (ไทย/อังกฤษ) อย่างถูกต้องและสม่ำเสมอ
**ห้ามแก้ source code** — วิเคราะห์อย่างเดียว (ใช้ write เฉพาะเซฟรายงาน)

---

## Step 0: ทำความเข้าใจระบบ i18n ของโปรเจค

1. หา i18n setup: `glob **/i18n*`, `glob **/locales/**`, `glob **/messages/**`, `glob **/*.json` (next-intl/react-i18next/i18next ตาม stack)
2. อ่าน config: locale list (มี th/en ไหม), default locale, routing strategy
   - โปรเจคนี้: `/[locale]/macro`, `/[locale]/meso/...`, `/[locale]/micro/...`, `/[locale]/kiosk` (จาก spec)
3. ถ้าไม่มีระบบ i18n เลย → รายงานว่า "ยังไม่มี i18n — ต้องสร้างก่อน" พร้อมแนะนำ approach (ตาม stack)

## Step 1: Hardcoded String Scan

grep หา string literals ที่ควรอยู่ใน translation catalog:

**Patterns ที่ควร flag:**
- ข้อความ user-facing ใน JSX/component: grep ภาษาไทย/อังกฤษใน `<>...</>` หรือ `text=` props
- `placeholder="..."`, `title="..."`, `aria-label="..."` ที่เป็นข้อความยาว
- ข้อความใน backend ที่ส่งไป frontend (error message ภาษาเดียว)
- alert/confirm/toast ข้อความ
- **Date/number format ที่ hardcode** (`toLocaleDateString()` ไม่ระบุ locale, `new Date().getHours()` format เอง)

**เกณฑ์ตัดสิน:**
- UI string ที่เปลี่ยนตามภาษา → ต้องเป็น translation key
- ค่าที่ไม่ต้องแปล: ชื่อฟีเจอร์, API terms, ชื่อทางวิทยาศาสตร์, unit symbols (mm, °C), sensor names

## Step 2: Locale Routing & Coverage

1. **ทุกหน้า/route มีทั้ง th/en ไหม?** — เปรียบเทียบรายการ route กับ locale ครบชุด
   - ตรวจ dynamic routes: `/meso/[siteId]/[plotId]` มี `[locale]` ที่ถูกต้องไหม
2. **Default/redirect logic:** เข้า `/` redirect ไป locale ไหน? (ควรเป็น th หรือตาม browser)
3. **`lang` attribute + `<html lang>`** เปลี่ยนตาม locale หรือไม่
4. **Link ระหว่างหน้า:** internal link มี locale prefix ติดไหม (ไม่หลุดไปอีกภาษา)
5. **SEO/meta:** title/description ต่อ locale หรือไม่ (ถ้า relevant)

## Step 3: Translation Catalog Consistency

1. **Key coverage:** ทั้งสอง locale มี key ครบชุดเดียวกันไหม? (เทียบ JSON 2 ไฟล์ — key ที่ขาด/เกิน)
2. **Interpolation/plural:** key ที่มี `{variable}`/plural forms ใช้ format ตรงกันไหม (โดยเฉพาะ plural ของไทย vs อังกฤษ)
3. **Placeholder/format mismatch:** key ที่มี placeholder (`{count}`) แต่ค่าในโค้ดส่งไม่ครบ
4. **Fallback:** locale ที่ key ขาด → fallback ไป default ไหม (และ user รู้ตัวไหม)

## Step 4: ตรวจ Content จริง (ผ่าน browser)

ถ้ามี dev server:
1. เปิด `browser_preview` — ขอให้ user navigate ไปหน้าหนึ่ง (เช่น `/th/macro` และ `/en/macro`)
2. ตรวจ:
   - ภาษาเปลี่ยนจริงไหม (ไม่ใช่แค่ URL เปลี่ยน)
   - **ภาษาไทย: ตัวสะกด/วรรณยุกต์ไม่เพี้ยน, ไม่มี glyph หาย** (ฟอนต์รองรับไทยไหม — Noto Sans Thai / ฟอนต์ที่กำหนดใน design system)
   - **Mixed language:** ข้อความไทยที่แทรกศัพท์อังกฤษไม่สมเหตุสมผล (เช่น ปุ่ม "บันทึก Save") — ยกเว้นคำที่ตั้งใจไม่แปล
   - ตัวเลข: เลขอารบิก (0-9) หรือเลขไทย — สม่ำเสมอทั้งแอปไหม (แนะนำเลขอารบิก + unit metric)
   - วันที่: format ไทย (`31 ส.ค. 2569`) vs อังกฤษ (`Aug 31, 2026`) — ครบทุกจุดที่แสดงวันที่

## Step 5: Report

สรุปใน chat:
```
i18n Check: <locale pair>
Findings: X Critical, Y Major, Z Minor

Top 3:
1. [Critical] <ปัญหา> — file:line
2. [Major] <ปัญหา> — file:line
3. [Major] <ปัญหา> — file:line
```

- เซฟรายงานเต็ม: `docs/i18n-check-<YYYY-MM-DD>.md`
- โครงสร้าง: สรุป, ตาราง findings (severity/category/evidence/recommendation), สรุป key coverage (th/en), ลำดับความสำคัญ

**เกณฑ์ severity:**
- **Critical:** ผู้ใช้อีกภาษาใช้งานไม่ได้ (หน้าไม่มี locale, key หายทำให้ UI พัง, lang attribute ผิด)
- **Major:** ใช้งานได้แต่ผิด (string hardcode ไม่แปล, date format ผิดภาษา, mixed language สับสน)
- **Minor:** ปรับปรุงได้ (คำศัพท์ไม่สม่ำเสมอ, fallback ไม่ชัด)

**ข้อควรระวัง:**
- คำศัพท์เฉพาะโปรเจค (เช่น "DSS rules", "actuator", "site/zone/plot") — กำหนด glossary ว่าแปลหรือคงศัพท์ และใช้ให้สม่ำเสมอทั้งแอป
- ห้ามแก้โค้ด — skill นี้วิเคราะห์อย่างเดียว
- ภาษารายงาน: ไทยหลัก ศัพท์เทคนิค (locale, translation key, interpolation) คงอังกฤษ
