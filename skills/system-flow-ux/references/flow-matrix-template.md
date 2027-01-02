# Flow Matrix Template — Role & Entry

ใช้ใน **Step 2** ของ `/system-flow-ux` หลังอ่าน ground truth แล้ว — output ของขั้นนี้คือตารางนี้ + mermaid
ห้าม invent route/role — ทุก gap เขียน `[TBD]` / `[ASSUMPTION: ...]`

## 0. เลือกระดับ matrix

- routes ≤ 25 → matrix ราย route ตรง ๆ
- **routes > 25 → จัดกลุ่ม route ก่อน** แล้ว matrix ระดับกลุ่ม (Step 2 ของ SKILL.md):

| Group | Routes ที่รวม | เหตุผลที่รวมกัน |
|---|---|---|
| (เช่น `PUBLIC`, `ONBOARDING`, `HOME`, `CORE`, `OPERATIONS`, `EXECUTIVE/ADMIN`, `LEGACY`) | (route list จริง) | (เข้าถึงกลุ่ม role ใกล้กัน / สิทธิ์เดียวกัน / lifecycle เดียวกัน) |

- กลุ่มที่ตั้งต้องสะท้อนบริบทจริงของโปรเจค ไม่ใช่ยึดตัวอย่าง — ห้าม hard-code ชื่อโปรเจคอื่น
- ต่อจากนี้ matrix ระดับกลุ่ม; รายละเอียด per-route อยู่ที่ per-screen spec (Step 3)

## 1. Role & Entry Matrix

| Role | Allowed routes | Landing & restore target | Denied fallback | Session/timeout |
|---|---|---|---|---|
| (role จาก ground truth) | (route ที่เข้าถึงได้) | (หน้าแรกหลัง login + หน้าที่คืนให้เมื่อกลับเข้า ถ้ามี deep-link) | (redirect เมื่อไม่มีสิทธิ์ เช่น 403 หน้าหรือย้อน landing) | (หมดอายุเท่าไหร่, หลัง timeout ไปไหน, state/draft คืนไหม) |

- **Landing & restore target:** หน้าแรกหลัง login + หน้าที่คืนให้เมื่อกลับเข้า (deep-link) ถ้ามี
- **Denied fallback:** redirect เมื่อ role ไม่มีสิทธิ์ — ระบุ path จริง ไม่ใช่ "error page" ลอย ๆ
- **Session/timeout:** หมดอายุเท่าไหร่, หลัง timeout ไปไหน, มี draft/state คืนไหม

## 2. Mermaid skeleton (Role → Route graph)

```mermaid
flowchart TD
    A["เข้าสู่ระบบ"] -->|"admin"| B["Dashboard admin"]
    A -->|"viewer"| C["Dashboard viewer"]
    B -->|"หมดเวลา"| D["หน้าเข้าสู่ระบบ"]
    C -->|"หมดเวลา"| D
    C -->|"ไม่มีสิทธิ์"| E["แจ้งไม่มีสิทธิ์"]
```

### กติกา mermaid (quoting ไทย — สำคัญ)

- **node id เป็น ASCII เสมอ** (`A`, `B`, `Home`) — label ไทยใส่ใน `["..."]`: `A["label ไทย"]`
- **edge label ครอบ `"..."` เสมอ**: `A -->|"บันทึกแล้ว"| B`
- label ที่มีช่องว่างหรืออักขระพิเศษ ต้องครอบ `["..."]` ไม่งั้น parser บางตัว render ผิด
- ทุก arrow ต้องมี label — arrow เปล่า = อ่าน flow ไม่รู้เรื่อง