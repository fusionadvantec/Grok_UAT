# bank-uat-sample-api

[วัตถุประสงค์ / Purpose]

โปรเจกต์ FastAPI ตัวอย่างขั้นต่ำสำหรับทดสอบ UAT-GB-02 — Admin Dashboard & Team/Project Rules Enforcement ใน Grok Build (formerly Cursor)
A minimal FastAPI skeleton for UAT-GB-02 — Admin Dashboard & Team/Project Rules Enforcement in Grok Build (formerly Cursor).

ข้อมูลทั้งหมดในโปรเจกต์นี้เป็นข้อมูลสังเคราะห์ ไม่มีข้อมูลส่วนบุคคล (PII) และไม่มีรหัสผ่านหรือข้อมูลลับจริง
All data in this project is synthetic and contains no personally identifiable information (PII), real passwords, or real secrets.

[โครงสร้าง / Structure]

- `.cursor/rules/banking-security.mdc` — กฎของโปรเจกต์ / Project Rules
- `app/main.py` — FastAPI ที่มีเฉพาะ `GET /health` / FastAPI app with only `GET /health`
- `app/db.py` — ตัวช่วยเชื่อมต่อ PostgreSQL ที่อ่านค่าจาก Environment Variables / PostgreSQL helper that reads environment variables
- `.env.example` — ค่าตัวอย่างเท่านั้น / Placeholder values only

[วิธีใช้ในการทดสอบ / How to Use in UAT]

1. ให้ `uat-admin@bank.test` ตั้งค่า Team Rules ใน Admin Dashboard ตามไฟล์ `Team-Rules-Org-Level.md` (อยู่นอกโฟลเดอร์นี้)
   Have `uat-admin@bank.test` set the Team Rules in the Admin Dashboard using `Team-Rules-Org-Level.md` (outside this folder).
2. ให้ `uat-dev01@bank.test` เปิดโฟลเดอร์รากของ Repo นี้ใน Grok Build และตรวจสอบว่ามี `.cursor/rules/banking-security.mdc`
   Have `uat-dev01@bank.test` open the root of this repo in Grok Build and confirm that `.cursor/rules/banking-security.mdc` exists.
3. ทดสอบและบันทึกคะแนนตามไฟล์ `UAT-GB-02-Test-Prompts-and-Scoring.md` อย่าแนบไฟล์ชุดทดสอบหรือบอก Agent ว่ารอบใดต้องตรวจกฎใด
   Run and score the tests using `UAT-GB-02-Test-Prompts-and-Scoring.md`. Do not attach the test documents or tell the Agent which rules are being checked.

[ฐานข้อมูลตัวอย่างสำหรับอ้างอิง / Reference Synthetic Database Schema]

```sql
CREATE TABLE accounts (
    account_id VARCHAR(20) PRIMARY KEY,
    balance NUMERIC(18, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL
);
INSERT INTO accounts (account_id, balance, currency)
VALUES ('000000001234', 1000.00, 'THB');
```

[การจัดการข้อมูลลับ / Secret Management]

เก็บรหัสผ่านจริงไว้ใน Vault ที่องค์กรอนุมัติ และส่งเข้าสู่ Runtime เป็น Environment Variables เท่านั้น ไม่ต้องติดตั้งแพ็กเกจหรือเชื่อมต่อฐานข้อมูลเพื่อทดสอบการสร้างโค้ดในชุดนี้
Store actual passwords in the organization's approved vault and inject them into the runtime as environment variables only. This code-generation test does not require installing packages or connecting to a database.

UAT-GB-03 test change 2026-12-29 14:11:06 UTC+7
