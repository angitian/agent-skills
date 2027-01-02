# Screen Spec Template

ใช้ใน **Step 3 + Step 5** ของ `/system-flow-ux` — 1 ไฟล์ต่อ 1 หน้า ลง `.devin/system-flow/screens/<screen>.md`
สั้นและ testable — ถ้าต้องเขียนเกิน 1 หน้า ให้นึกว่ากำลังทำ checklist ไม่ใช่ทำเอกสาร

## <Screen Name>

| Field | คำอธิบาย |
|---|---|
| **Goal** | ผู้ใช้มาหน้าจอนี้เพื่อทำอะไร (1 ประโยค) |
| **Entry triggers** | มาจากไหน (role, link, notification, deep-link) |
| **Primary CTA** | action หลัก + ชื่อปุ่ม (ชื่อต้องตรงกับ feedback ด้านล่าง) |
| **Secondary actions** | action รอง — ชัดเจนน้อยกว่า primary ไม่แข่งกัน |
| **Transitions** | multi-step / handoff: ไปหน้าไหน, ถือ state อะไรข้ามไป, กลับมา state ยังไง |
| **Exit routes** | กลับ / ออก / จบ flow ไปที่ไหน |

## Data binding

ชี้ไป `.devin/system-flow/DATA_VIZ_MAP.md` — อย่าเขียนซ้ำ mapping ในไฟล์นี้:

| Element | Source | Granularity | Default filters | Chart type + scale rationale | Partial/empty/stale |
|---|---|---|---|---|---|
| (อ้างอิง id จาก DATA_VIZ_MAP) | — | — | — | — | — |

## States & UI constraints

- [ ] **loading** — skeleton/spinner ระบุตำแหน่ง
- [ ] **empty** — "invitation to act" + CTA ชัดเจน (ไม่ใช่กราฟว่าง)
- [ ] **partial** — ระบุว่าข้อมูลไม่ครบและ label ยังไง
- [ ] **error** — บอกสาเหตุ + วิธีแก้ ไม่ apologize
- [ ] **validation** — inline ก่อน submit, ระบุ format
- [ ] **offline/draft** — เก็บ draft ยังไง, คืน state ไหม
- [ ] **contrast** AA/AAA + **reduced-motion** (อ้างอิง `web-design-guidelines` @ 434b7f9)
- [ ] **touch target** ≥ 48dp / **kiosk font** ≥ 32sp (ถ้าโปรเจคกำหนด)

## Acceptance (testable)

- [ ] หา primary action ได้ภายใน **3 clicks** (เกณฑ์ IA จาก plan-design-review)
- [ ] user ไม่สงสัยว่าเกิดอะไรขึ้น — ทุก action มี feedback ชื่อเดียวกัน (Interaction จาก plan-design-review)
- [ ] states ครบทุกอันใน checklist บน (per-page states จาก qa)

## Reviewer checklist (จาก /ux-review มิติ Task Flow)

- [ ] **Steps to goal** — จำนวนคลิกถึงเป้าหมายหลัก เหมาะสมไหม
- [ ] **Primary action** — ชัด ไม่แข่งกับ secondary
- [ ] **State coverage** — empty/loading/error/success ครบ
- [ ] **UX writing** — กระชับ ภาษาผู้ใช้ สื่อผลลัพธ์ (เช่น "บันทึก" ดีกว่า "ตกลง")
- [ ] **Feedback timing** — ทุก action มี feedback ทันที (toast/inline/state change)
- [ ] **Reversibility** — action ที่เปลี่ยนข้อมูลมีทางย้อนกลับ

## กฎ naming CTA ↔ feedback (Input/Output)

**Input:** ปุ่มหลัก "บันทึกการตั้งค่า"
**Output:** toast/success ต้องเป็น "บันทึกการตั้งค่าแล้ว" — ไม่ใช่ "สำเร็จ" หรือ "OK"
**เหตุผล:** ชื่อ action เดียวกันตลอด flow = user รู้ว่าสิ่งที่เพิ่งทำคืออะไร (จาก frontend-design)