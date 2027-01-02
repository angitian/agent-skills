# Audit Report Template — synthesis (optional artifact)

ใช้ใน **Step 6** ของ `/system-flow-ux` เมื่อขอบเขตใหญ่/หลาย domain → แยกเป็น `.devin/system-flow/AUDIT_REPORT.md`
(ขอบเขตเล็กให้ใส่ใน `SYSTEM_FLOW.md` หัวข้อ synthesis ด้วยโครงสร้างเดียวกัน)

## โครงสร้างบังคับ

```markdown
# Synthesis / Audit Report — <scope>

## Verdict
<อนุมัติส่งต่อ / ต้องแก้ — 1 บรรทัด + เหตุผลหลัก>

## Findings (final severity เท่านั้น)
| ID | Severity | Finding | Evidence (file:line) | ผลกระทบ |
|---|---|---|---|---|
| C1 | Critical | ... | ... | ... |

> ห้ามคง strikethrough / เวอร์ชันข้ามขั้นค้าง — แสดงเฉพาะ final severity

## Gap counts
- TBD: <n>
- ASSUMPTION: <n>

## Inherited TBDs (จาก artifact เดิม)
| ที่มา (file) | TBD เดิม | สถานะ (carried/resolved/still-blocking) | หมายเหตุ |
|---|---|---|---|

## Decisions (ที่ user ล็อกผ่าน ask_user_question)
| คำถาม | คำตอบที่ล็อก |
|---|---|

## Exceptions / Waivers
| ข้อยกเว้น | เงื่อนไข | ขอบเขต |
|---|---|---|
| (เช่น touch target 40px) | (เช่น kiosk เท่านั้น) | (หน้า/ส่วนที่ใช้ได้) |
```

## Report hygiene (บังคับ)

- [ ] severity แสดงเฉพาะ final — ไม่มี strikethrough/version เก่าค้าง
- [ ] นับ `[TBD]` และ `[ASSUMPTION]` แยกคนละบรรทัด
- [ ] exception/waiver ทุกตัวมีเงื่อนไขและขอบเขตชัดเจน (ไม่ใช่ blanket waiver)
- [ ] TBD ที่สืบทอดจาก `.devin/system-flow/<domain>/` หรือ `.devin/specs/*.md` ถูก carry พร้อมสถานะ
- [ ] findings P0/P1 เป็นตัวตั้ง verdict — P2 แค่ note