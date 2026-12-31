# Devin Skills — ชุด skill ส่วนตัว

Global skills สำหรับ Devin Desktop บนทุกเครื่อง (solo, 2+ เครื่อง) — sync ผ่าน git นี้

## โครงสร้าง

```
devin-skills/
├── README.md            ← ไฟล์นี้ (provenance + วิธีใช้)
├── sync.ps1             ← Windows: copy ไป %APPDATA%\devin\skills
├── sync.sh              ← macOS/Linux: copy ไป ~/.config/devin/skills
└── skills/<name>/       ← แต่ละสกิล = โฟลเดอร์ (SKILL.md + references/scripts)
```

## ติดตั้ง / อัปเดต (ต่อเครื่อง ครั้งเดียวตอนตั้ง แล้ว git pull + sync)

```bash
# เครื่องใหม่ (ครั้งเดียว)
git clone https://github.com/<you>/devin-skills
./devin-skills/sync.ps1        # Windows  (PowerShell)
./devin-skills/sync.sh         # macOS/Linux

# อัปเดตทุกครั้ง (เมื่อแก้สกิล หรือ upstream ออกเวอร์ชันใหม่)
cd devin-skills && git pull && ./sync.ps1
```

> ลงสกิลใหม่แล้วต้องเปิด session ใหม่ของ Devin ถึงจะเห็น (สแกน skills ตอน session start)

## Provenance

| สกิล | แหล่ง | license | หมายเหตุ |
|---|---|---|---|
| accessibility-audit · autoplan · cso · design-consultation · design-html · diagram · i18n-check · investigate · plan-design-review · plan-eng-review · qa · retro · review · ship · spec · ux-review | local (เขียนเอง, ไม่มี upstream) | — | SKILL.md เดี่ยว ๆ ปรับแต่งเพื่อ workflow ส่วนตัว |
| web-design-guidelines | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) → `skills/web-design-guidelines` | repo ต้นทางไม่มี LICENSE | rules pinned ถึง `vercel-labs/web-interface-guidelines` @ 434b7f9 (ดู SHA-256 ใน SKILL.md) · **เก็บ repo นี้เป็น private** |
| unslop | [heydamir/unslop](https://github.com/heydamir/unslop) → `skills/unslop` | **CC BY 4.0** | ต้องให้ credit Damir Sokolovsky ([@heydamir](https://x.com/heydamir)) + ลิงก์ repo — เครดิตอยู่ใน SKILL.md ของสกิลแล้ว |

ซิงก์ล่าสุด: 2026-12-31 (shallow clone @ main)

## กติกาการเรียกใช้ (UI review gates)

- **ทุกครั้ง (routine):** ใช้ gate ของโปรเจคเอง (`npm run verify` ฯลฯ) — ไม่ต้องเรียกสกิล heavy
- **`web-design-guidelines`:** เฉพาะรอบใหญ่ — หน้าใหม่หลัง build แรก / แก้ theme-token / ก่อน merge UI PR ใหญ่
- **`unslop`:** เฉพาะ redesign รอบใหญ่ หรือหน้าที่ยังไม่ผ่านรอบ design (เช่น embed/widget สร้างไว) — ขอแบบ audit+direction ก่อนเสมอ ห้ามให้ auto-edit ทันที (description ของสกิลแก้ให้แคบแล้ว)

## อัปเดตสกิลจาก upstream

```bash
git clone --depth 1 https://github.com/vercel-labs/agent-skills _vendor/agent-skills
git clone --depth 1 https://github.com/heydamir/unslop          _vendor/unslop
# copy โฟลเดอร์สกิลใหม่ทับ skills/ แล้ว commit
```

`_vendor/` อยู่ใน .gitignore — ไม่ commit ตัว clone