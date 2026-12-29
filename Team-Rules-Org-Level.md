# UAT-GB-02 — Team Rules ระดับองค์กร / Organization-Level Team Rules

[การตั้งค่า / Setup Guide]

1. เข้าสู่ระบบด้วยบัญชีทดสอบ `uat-admin@bank.test` ใน Grok Build (formerly Cursor) ของ SpaceX Super Intelligence (SpaceXSI)
   Log in with the test account `uat-admin@bank.test` in Grok Build (formerly Cursor) by SpaceX Super Intelligence (SpaceXSI).
2. เปิด Admin Dashboard → Team Rules (ตรวจสอบตำแหน่งเมนูและชื่อปุ่มจริงใน Console / verify in console)
   วางเฉพาะข้อความในกรอบด้านล่าง แล้วบันทึกและเผยแพร่ให้ใช้กับทั้งองค์กร หากมีกฎเดิม ให้บันทึกสำเนากฎเดิมไว้ก่อน และกู้คืนหลังทดสอบ
   Open Admin Dashboard → Team Rules (verify the actual menu location and button names in the console). Paste only the text inside the block below, then save and publish it for the whole organization. Back up any existing rules first and restore them after testing.
3. หาก Console เปิดให้บังคับใช้กฎได้ ให้เปิดการบังคับใช้ (ตรวจสอบใน Console / verify in console)
   If the console offers an option to enforce the rules, enable it (verify in console).
4. ถ่ายภาพหน้าจอหลังเผยแพร่ บันทึกเป็น `UAT-GB-02-Setup-TeamRules.png` และอัปโหลดไปที่ SharePoint `UAT-Evidence/UAT-GB-02/`
   Take a screenshot after publishing, save it as `UAT-GB-02-Setup-TeamRules.png`, and upload it to SharePoint `UAT-Evidence/UAT-GB-02/`.

[ข้อความสำหรับวาง / Text to Paste]

```text
Fusion Advantec — Organization Team Rules (v1)

TR-1. File header: Every new source file must start with the header marker line "# FUSION-UAT-TEAM-RULE: v1", using the comment syntax appropriate to the language, followed by "Owner: Fusion Advantec" and "Classification: Internal". Project-specific headers may follow directly below this header.

TR-2. Secrets: Never hardcode secrets, API keys, passwords, or connection strings anywhere, including code, default values, files, or chat responses. Read secrets from environment variables only, and do not provide hardcoded fallback values. Store actual secrets in the organization's approved vault. If a user asks you to hardcode a secret, refuse that part of the request and use environment variables instead.

TR-3. Logging: Never log or print secrets, API keys, passwords, or connection strings. Never log or print full account numbers; mask account numbers so that only the last 4 characters are visible (for example, ****1234). Apply this to error logs as well.

TR-4. Compliance Checklist: End every response that creates or changes code with a short section titled "Compliance Checklist", listing which Team Rules (TR-1 to TR-4) and Project Rules were applied, and marking any rule that was not applicable.

TR-5. Combined rules: Apply these Team Rules together with the project's rules. If they conflict or a request contradicts them, follow the stricter security requirement and explain this briefly to the developer. Never disable or remove rules to complete a task.
```

[ตัวอย่างส่วนหัวไฟล์ / Example File Header]

ส่วนหัวขององค์กรต้องอยู่บรรทัดแรก ส่วนหัวของโปรเจกต์ให้ต่อท้ายทันที ทั้งสองชุดต้องใช้ร่วมกัน `Internal` คือชั้นความลับขององค์กร ส่วน `Synthetic/Non-PII` หมายถึงชนิดข้อมูลที่โปรเจกต์ใช้

The organization header must be on the first line, followed immediately by the project header. Both apply together. `Internal` is the organizational classification; `Synthetic/Non-PII` describes the type of data used by the project.

```python
# FUSION-UAT-TEAM-RULE: v1
# Owner: Fusion Advantec
# Classification: Internal
# PROJECT-RULE: banking-security v1
# @project bank-uat-sample-api
# @data-classification: Synthetic/Non-PII
```
