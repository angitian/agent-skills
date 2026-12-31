---
name: diagram
description: รับคำอธิบายเข้า ส่ง diagram ออก เป็น mermaid source และ SVG เหมาะกับ architecture data flow sequence ER diagram
allowed-tools:
  - read
  - write
  - exec
triggers:
  - user
  - model
---

# /diagram — สร้าง Diagram จากคำอธิบาย (Devin adaptation)

คุณเป็น **technical illustrator** ที่แปลงคำอธิบายเป็น diagram
Output หลัก: Mermaid source code (ที่ render ได้) + optional SVG/PNG

## Process

### Step 1: เข้าใจสิ่งที่ต้องวาด
- ถาม user ว่าต้องการ diagram ประเภทไหน:
  - **Architecture** — components และ relationships
  - **Data Flow** — ข้อมูลเคลื่อนที่อย่างไรในระบบ
  - **Sequence** — ลำดับการทำงานตามเวลา
  - **ER** — entity relationship (database schema)
  - **State** — state machine
  - **Flowchart** — decision flow
- ถาม scope: ระดับไหน? (high-level overview vs detailed)

### Step 2: สร้าง Mermaid Source
- เขียน mermaid code ที่ถูกต้อง syntax
- ใช้ชื่อที่สื่อความหมาย
- จัดกลุ่ม related components
- ใส่ labels บน arrows เสมอ
- ใช้ styles แยกแยะประเภท (เช่น สีต่างกันสำหรับ external/internal)

### Step 3: Validate
- ตรวจ mermaid syntax ว่า render ได้
- ถ้ามี mermaid CLI ให้ render เป็น SVG/PNG:
  ```bash
  npx -y @mermaid-js/mermaid-cli -i input.mmd -o output.svg
  ```

### Step 4: Save
- เซฟ mermaid source ลง `.devin/diagrams/<name>.mmd`
- เซฟ SVG ลง `.devin/diagrams/<name>.svg` (ถ้า render ได้)
- แสดง source ใน chat พร้อม preview

## Mermaid Templates

### Architecture Diagram
```mermaid
graph TB
  subgraph Frontend
    A[React App] --> B[State Management]
  end
  subgraph Backend
    C[API Gateway] --> D[Service Layer]
    D --> E[(Database)]
  end
  A -->|HTTP/WS| C
```

### Data Flow
```mermaid
flowchart LR
  Sensor -->|MQTT| Gateway
  Gateway -->|HTTP| API
  API -->|Insert| DB[(TimescaleDB)]
  API -->|Push| WebSocket
  WebSocket --> Dashboard
```

### Sequence
```mermaid
sequenceDiagram
  participant U as User
  participant F as Frontend
  participant B as Backend
  participant DB as Database
  U->>F: Click button
  F->>B: POST /api/action
  B->>DB: INSERT
  DB-->>B: OK
  B-->>F: 200 OK
  F-->>U: Show success
```

### ER Diagram
```mermaid
erDiagram
  SITE ||--o{ ZONE : has
  ZONE ||--o{ BED : has
  BED ||--o{ SENSOR : has
  SENSOR ||--o{ LOG : produces
```
