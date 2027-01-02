# Devin Skills — ชุด skill ส่วนตัว

Global skills สำหรับ Devin Desktop บนทุกเครื่อง (solo, 2+ เครื่อง) — sync ผ่าน git นี้

## โครงสร้าง

```
devin-skills/
├── README.md            ← ไฟล์นี้ (provenance + วิธีใช้)
├── sync.ps1             ← Windows: copy ไป %APPDATA%\devin\{skills,rules}
├── sync.sh              ← macOS/Linux: copy ไป ~/.config/devin/{skills,rules}
├── skills/<name>/       ← แต่ละสกิล = โฟลเดอร์ (SKILL.md + references/scripts)
└── rules/<name>.md      ← global rules ไฟล์ละ 1 กติกา (frontmatter trigger)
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
| accessibility-audit · autoplan · cso · design-consultation · design-html · diagram · i18n-check · investigate · plan-design-review · plan-eng-review · qa · retro · review · ship · spec · system-flow-ux · ux-review | local (เขียนเอง, ไม่มี upstream) | — | SKILL.md เดี่ยว ๆ (system-flow-ux มี references/ + evals/) ปรับแต่งเพื่อ workflow ส่วนตัว |
| web-design-guidelines | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) → `skills/web-design-guidelines` | repo ต้นทางไม่มี LICENSE | rules pinned ถึง `vercel-labs/web-interface-guidelines` @ 434b7f9 (ดู SHA-256 ใน SKILL.md) · **เก็บ repo นี้เป็น private** |
| unslop | [heydamir/unslop](https://github.com/heydamir/unslop) → `skills/unslop` | **CC BY 4.0** | ต้องให้ credit Damir Sokolovsky ([@heydamir](https://x.com/heydamir)) + ลิงก์ repo — เครดิตอยู่ใน SKILL.md ของสกิลแล้ว |

ซิงก์ล่าสุด: 2026-12-31 (shallow clone @ main)

## Rules (global rules — เข้า context ทุก session)

`rules/` = global rules ไฟล์ละ 1 กติกา sync ไป `%APPDATA%\devin\rules` (Windows) / `~/.config/devin/rules` (macOS/Linux) — รองรับ frontmatter `trigger: always_on | model_decision | glob | manual`

| กลุ่ม | ไฟล์ | trigger |
|---|---|---|
| contract/proxy | `api-contract.md` · `proxy-testing.md` | always_on |
| data/privacy | `data-privacy.md` (PII/secrets) | always_on |
| code hygiene | `why-docstrings.md` · `token-lean.md` · `verification-lanes.md` | always_on |
| เฉพาะบริบท | `adr-decisions.md` · `stale-dev-server.md` · `giant-file-navigation.md` | model_decision |

> ตัดออก: `db-safety.md` (ซ้ำกับกฎ AGENTS.md ของโปรเจค data-pipeline — ไม่มี migration workflow) · `file-size.md` (ขัดกับไฟล์จริงของ SRO — 41 ไฟล์เกิน 600 บรรทัดอยู่แล้ว; อ่านไฟล์ใหญ่ใช้ `giant-file-navigation` แทน)

**กติกาการเขียน rules:** สั้น 3-8 บรรทัด/ตัว · ทั่วไป ไม่ผูกกับโปรเจค (กติกาเฉพาะโปรเจคให้อยู่ใน `AGENTS.md`/`skills` ของโปรเจคนั้น) · always_on คุมให้ ≤8-10 ตัว — rules ทุกตัวเข้า context ทุก session ไม่งั้นกิน context ทุกโปรเจค

## กติกาการเรียกใช้ (UI review gates)

- **ทุกครั้ง (routine):** ใช้ gate ของโปรเจคเอง (`npm run verify` ฯลฯ) — ไม่ต้องเรียกสกิล heavy
- **`system-flow-ux`:** ใช้ก่อน `design-consultation`/`design-html` สำหรับงานหลายหน้า/หลาย role หรือต้อง map data → หน้าจอ — ไม่จำเป็นสำหรับ micro flow (แก้ 1 หน้า/1 แท็บ)
- **`web-design-guidelines`:** เฉพาะรอบใหญ่ — หน้าใหม่หลัง build แรก / แก้ theme-token / ก่อน merge UI PR ใหญ่
- **`unslop`:** เฉพาะ redesign รอบใหญ่ หรือหน้าที่ยังไม่ผ่านรอบ design (เช่น embed/widget สร้างไว) — ขอแบบ audit+direction ก่อนเสมอ ห้ามให้ auto-edit ทันที (description ของสกิลแก้ให้แคบแล้ว)

## อัปเดตสกิลจาก upstream

```bash
git clone --depth 1 https://github.com/vercel-labs/agent-skills _vendor/agent-skills
git clone --depth 1 https://github.com/heydamir/unslop          _vendor/unslop
# copy โฟลเดอร์สกิลใหม่ทับ skills/ แล้ว commit
```

`_vendor/` อยู่ใน .gitignore — ไม่ commit ตัว clone