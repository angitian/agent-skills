# Data Viz Rules

ใช้ใน **Step 4** ของ `/system-flow-ux` — เลือก chart + scale + granularity + วิธีจัดการข้อมูลบางส่วน/เก่า
กฎเหล่านี้เป็นหลักการทั่วไป ไม่ผูกกับโปรเจคใดโปรเจคหนึ่ง

## 1. Chart type selection

| เป้าหมายของคำถาม | Chart ที่ควรใช้ |
|---|---|
| เปรียบเทียบระหว่างกลุ่ม (comparison) | bar |
| แนวโน้มตามเวลา (trend) | line |
| สัดส่วนรวมเป็น 100% (composition) | stacked bar — pie เฉพาะ ≤5 ส่วน |
| การกระจายตัว (distribution) | histogram |
| ความสัมพันธ์ระหว่าง 2 ตัวแปร (relationship) | scatter |
| ภูมิศาสตร์ (geo) | map |

- ถ้าเลือกได้หลายแบบ ให้เลือกแบบที่อ่านค่าแม่นสุด ไม่ใช่สวยสุด
- pie/radar ต้องมีเหตุผลเฉพาะ — default ไม่ใช่

## 2. Scale rationale

- **bar ต้องเริ่มแกนที่ 0** — ตัดแกนต้องมีเหตุผล + ระบุเหตุผลใน spec
- **log scale** ต้องระบุเหตุผล (เช่น ข้อมูลกระจายหลาย order of magnitude)
- ทุกแกน: label + หน่วยชัดเจน ตัวเลขใช้ tabular-nums
- การ์ดสรุป (KPI) ต้องระบุช่วงเวลา + เปรียบเทียบกับช่วงก่อน (YoY/MoM) ถ้ามี

## 3. Granularity + default filters

- granularity ผูกกับ role matrix (Step 2) — แต่ละ role เห็นระดับไหน (province/district/village ฯลฯ)
- default filter = มุมมองที่ตอบคำถามหลักของหน้าก่อน ไม่ใช่ "ทุกอย่าง"
- ถ้า default เป็น subset ต้องเห็นตัวเลขของทั้งชุดประกอบ (เช่น total + breakdown)

## 4. Partial / empty / stale

- **ระบุ vintage ของข้อมูลเสมอ** (เช่น "2568-12") — ใกล้ label/หัวกราฟ
- **ข้อมูลบางส่วน (partial):** ป้ายกำกับชัดเจนว่าขาดช่วงไหน/ทำไม (เช่น "บางจังหวัดไม่มีข้อมูล")
- **ข้อมูลเก่า (stale):** ระบุวันที่อัปเดตล่าสุด ไม่ซ่อน ไม่ปนกับของใหม่
- **empty:** แสดง "invitation to act" — คำแนะนำสิ่งที่ทำได้ ไม่ใช่แค่กราฟว่าง
- ห้ามใช้สีเดียวกับข้อมูลปกติเพื่อบอก "ไม่ครบ" — ต้องมีข้อความประกอบ (color alone ใช้ไม่ได้)

## 5. Role × data granularity (บังคับใน Step 4)

ทุก dashboard/table/form ต้องมีตารางนี้กำกับ เพื่อกัน surface ที่ห้ามมีข้อมูลรายบุคคล:

| Role/กลุ่มผู้ใช้ | Row-level (รายบุคคล) | Aggregate | Anonymized | หมายเหตุ/ข้อจำกัด |
|---|---|---|---|---|
| (role จาก ground truth) | ✓/✗ | ✓/✗ | ✓/✗ | (เช่น write role, consent requirement) |

- granularity ต้องสอดคล้องกับ role matrix ใน Step 2 — ถ้าขัดกัน ให้ flag เป็น finding (Critical/Major)
- surface ที่เปิด public / share / executive ต้องระบุชัดเจนว่า **ห้ามมีข้อมูลรายบุคคล**
- ถ้าโปรเจคมีข้อบังคับ PDPA/student data: ให้ระบุเงื่อนไข row-level (เช่น ต้องมี consent + key) ในช่องหมายเหตุ