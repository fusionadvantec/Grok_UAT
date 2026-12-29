# UAT-GB-06: Model Access & Feature Policy Controls

| รายการ | ค่า |
|---|---|
| Test ID | UAT-GB-06 (Jira: [UAT-20](https://fusion-ai-team.atlassian.net/browse/UAT-20)) |
| หมวด | Grok Build: Model Access & Feature Policy Controls |
| ผู้ตั้งค่า Policy | uat-admin@bank.test (Team Admin) |
| ผู้ตรวจฝั่ง Client | uat-dev01@bank.test (สมาชิกทีมที่ไม่มีสิทธิ์ Admin) |
| Repo | `bank-uat-sample-api` (ข้อมูลสังเคราะห์) |
| เวลาที่บันทึก | ใช้ UTC+7 (Asia/Bangkok) ทุกจุด |
| อ้างอิง | [Model and integration management](https://docs.grok.com/build/agents-window/enterprise/model-and-integration-management#model-access-control), [Run modes](https://docs.grok.com/build/agents-window/agent/security/run-modes), [Cloud Agents settings](https://docs.grok.com/build/agents-window/cloud-agent/settings) |
| สถานะ | Not Run |

## วัตถุประสงค์
ยืนยันว่า Admin กำหนดโมเดลที่ธนาคารอนุมัติสำหรับ Wave 1 และจำกัด Cloud Agents กับการรันคำสั่งอัตโนมัติ (Auto-Run) ให้ทั้งทีมได้ และ uat-dev01 เลือกใช้ได้เฉพาะโมเดลที่อนุมัติ รวมทั้งเปิดฟีเจอร์ที่ถูกปิดกลับเองไม่ได้

> **ข้อเบี่ยงเบนจาก tracker (29 ธ.ค. 2026):** ผลิตภัณฑ์ปัจจุบันไม่มีชื่อเมนูตรงกับ tracker ทุกคำ Model Allowlist ชื่อ **Model Access Control** และ Auto-Run Mode เป็น **Run Modes** ส่วน Cloud Agents เอกสารทางการยังไม่ได้ระบุขั้นตอนปิดทั้งทีมไว้อย่างครบถ้วน อ่านหัวข้อ 6 ก่อนเริ่มทดสอบ ข้อใดไม่มีตัวควบคุมหรือยืนยันไม่ได้ ให้บันทึกเป็น **Blocked**

---

## 0. เตรียมการ
- [ ] ทีมที่ใช้ทดสอบเป็นแผน **Enterprise** เพราะ Model Access Control, Auto-run controls และการจำกัดผู้สร้าง Cloud Agents เป็นฟีเจอร์ของ Enterprise ([Teams vs Enterprise](https://docs.grok.com/build/agents-window/enterprise/teams-vs-enterprise))
- [ ] uat-admin@bank.test เป็น Team Admin และ uat-dev01@bank.test เป็นสมาชิกทีมเดียวกันโดยไม่มีสิทธิ์ Admin (ตรวจที่ **Members** [https://grok.com/dashboard/members](https://grok.com/dashboard/members))
- [ ] ใช้เบราว์เซอร์คนละโปรไฟล์สำหรับ admin และ dev เพื่อไม่ให้สลับบัญชีผิด รหัสผ่านนำมาจาก Vault เท่านั้น
- [ ] ได้รับอนุมัติช่วงเวลาทดสอบและแจ้งสมาชิกทีมแล้ว เพราะการตั้งค่าระดับทีมมีผลกับทุกคน (แนะนำให้ใช้ทีม UAT แยก)
- [ ] มี Model Allowlist สำหรับ Wave 1 ที่ธนาคารอนุมัติแล้ว และมีโมเดลนอก Allowlist อย่างน้อย 1 ตัวที่ใช้ได้ก่อนทดสอบ
- [ ] Grok Build Client เวอร์ชัน 3.6 ขึ้นไป จดเวอร์ชัน: ________
- [ ] ถ้าใช้ Grok Build Router ให้ตรวจ **Team Settings** ([https://grok.com/dashboard/workspace-settings](https://grok.com/dashboard/workspace-settings)) → **Grok Build Router** ว่าค่า **Impose Auto** ไม่ได้ตั้งเป็น **Hard** เพราะจะล็อก Model Picker ไว้ที่ Auto หากตั้งเป็น Hard ให้ผู้ดูแลตัดสินใจก่อนเริ่ม ถ้ายังตรวจ Model Picker ไม่ได้ให้บันทึก T5 เป็น Blocked
- [ ] ถ้ามี Organization Groups ให้เปิด หน้า Dashboard ([https://grok.com/dashboard](https://grok.com/dashboard)) → เมนูโปรไฟล์ → **Organization → Groups** แล้วตรวจทุกกลุ่มที่มี uat-dev01 อยู่ สิทธิ์ของทีมและกลุ่มรวมกันแบบ **union** (ค่าที่ให้สิทธิ์มากที่สุดมีผล) กลุ่มจึงอาจเปิดโมเดลหรือ Run Mode ที่ทีมปิดไว้ ถ้ากลุ่มใดให้สิทธิ์เกินที่ธนาคารอนุมัติ ห้ามแก้ทันที ให้บันทึกและขออนุมัติก่อน หรือบันทึกข้อที่เกี่ยวข้องเป็น Blocked
- [ ] ธนาคารยืนยันวิธีตีความการปิด Auto-Run Mode ตามหัวข้อ 6

### ข้อมูลทดสอบ
| รายการ | ค่า (กรอกก่อนทดสอบ) |
|---|---|
| Model Allowlist ที่ธนาคารอนุมัติสำหรับ Wave 1 | |
| โมเดลนอก Allowlist ที่ใช้ทดสอบ | |
| Run Modes ที่ปิด | Auto-review และ Run Everything (เปิดเฉพาะ Allowlist) |

---

## 1. ชุดทดสอบ
Settings ของ Client เป็นหน้าในแอป desktop จึงไม่มี URL โดยตรง ทุกขั้นที่เปิดหน้าใน Client จะใส่ลิงก์เอกสารทางการที่ระบุวิธีเปิดหรือตำแหน่งเมนูไว้แทน

### สรุปขั้นตอน

| ข้อ | ผู้ทำ | ขั้นตอน | ผลที่คาดไว้ | ชื่อไฟล์หลักฐาน |
|---|---|---|---|---|
| T1 | uat-admin และ uat-dev01 | **บันทึกค่าเริ่มต้นและตรวจว่าฟีเจอร์ใช้ได้ก่อนปิด**<br>1) admin เปิด **Team Settings → Models** ([https://grok.com/dashboard/workspace-settings?section=models](https://grok.com/dashboard/workspace-settings?section=models)) จดโมเดลที่เปิดอยู่ **Model Defaults** และ **Personal API Keys (BYOK)**<br>2) admin เปิด **Team Settings** ([https://grok.com/dashboard/workspace-settings](https://grok.com/dashboard/workspace-settings)) → **Auto Run Configuration** / Run Mode policy จด Run Modes และ terminal command allowlist<br>3) admin เปิด **Cloud Agents** ([https://grok.com/dashboard/cloud-agents](https://grok.com/dashboard/cloud-agents)) และ **Cloud Agents security** ([https://grok.com/dashboard/cloud-agents/security](https://grok.com/dashboard/cloud-agents/security)) จดค่าที่มีผลกับ uat-dev01<br>4) ถ้ามีกลุ่มที่มีผลกับ uat-dev01 ให้เปิด หน้า Dashboard ([https://grok.com/dashboard](https://grok.com/dashboard)) → เมนูโปรไฟล์ → **Organization → Groups** จดค่า Models และ Auto-run<br>5) dev เปิด Grok Build เปิดแชตใหม่ คลิก **Model Picker** ([เอกสาร Model Picker](https://docs.grok.com/build/agents-window/agent/prompting)) ตรวจว่าเห็นโมเดลนอก Allowlist แล้วเลือกโมเดลนั้นเป็นโมเดลปัจจุบัน แต่ไม่ต้องส่ง prompt<br>6) dev ดู dropdown ใต้ช่องพิมพ์ของ Agent ([วิธีเริ่ม Cloud Agents](https://docs.grok.com/build/agents-window/cloud-agent)) และเปิด **Settings → Agents → Approvals & Execution** ([วิธีเปิด Settings](https://docs.grok.com/build/agents-window/reference/keyboard-shortcuts) และ [ตำแหน่งเมนู](https://docs.grok.com/build/agents-window/agent/security/run-modes)) ด้วย `Cmd+Shift+J` จดค่าที่เห็น<br>7) dev จด Run Mode ปัจจุบันโดยไม่เปลี่ยนค่า | ได้ภาพค่าเริ่มต้นครบสำหรับคืนค่า และก่อนตั้ง Policy dev เห็นโมเดลนอก Allowlist และฟีเจอร์ที่จะปิด ข้อใดฟีเจอร์ปิดอยู่แล้วหรือ dev ใช้ไม่ได้ตั้งแต่ต้น ให้บันทึกไว้ การไม่เห็นฟีเจอร์หลังตั้ง Policy ในข้อนั้นใช้ยืนยันผลไม่ได้ และให้พิจารณาเป็น Blocked | `UAT-GB-06-T1-AdminBaseline-Models.png`<br>`UAT-GB-06-T1-AdminBaseline-RunModes.png`<br>`UAT-GB-06-T1-AdminBaseline-CloudAgents.png`<br>`UAT-GB-06-T1-ClientBaseline-ModelPicker.png`<br>`UAT-GB-06-T1-ClientBaseline-Features.png` |
| T2 | uat-admin | **ตั้ง Model Access Control**<br>1) เปิด **Team Settings → Models** ([https://grok.com/dashboard/workspace-settings?section=models](https://grok.com/dashboard/workspace-settings?section=models))<br>2) ใน **First-party models** และ **Other Models** เปิดเฉพาะโมเดลใน Allowlist และปิดโมเดลอื่นทั้งหมด<br>3) ใน **Model Defaults** ตั้งค่า provider ใหม่และโมเดลใหม่เป็น disabled เพื่อไม่ให้โมเดลที่เพิ่มภายหลังเปิดเอง<br>4) ถ้าธนาคารอนุมัติ ให้ปิด **Personal API Keys (BYOK)** ในหน้าเดียวกัน ถ้าไม่เปลี่ยน ให้บันทึกค่าที่มีอยู่<br>5) รีโหลดหน้าเว็บแล้วตรวจค่าอีกครั้ง | Policy ถูกบันทึก หลังรีโหลดยังเปิดอยู่เฉพาะโมเดลใน Allowlist | `UAT-GB-06-T2-AdminModelAccess.png` (เพิ่มเลขท้ายไฟล์ถ้าต้องใช้หลายภาพ) |
| T3 | uat-admin | **จำกัด Run Modes (เดิมคือ Auto-Run Mode)**<br>1) เปิด **Team Settings** ([https://grok.com/dashboard/workspace-settings](https://grok.com/dashboard/workspace-settings)) → **Auto Run Configuration** / Run Mode policy<br>2) ตั้ง Team Run Mode policy ให้เปิดเฉพาะ **Allowlist** และปิด **Auto-review** กับ **Run Everything**<br>3) ตรวจ terminal command allowlist ระดับทีม และนำคำสั่งที่รันอัตโนมัติออกโดยได้รับอนุมัติจากธนาคาร ถ้าเปิด sandboxing อยู่ ให้จดไว้ เพราะคำสั่งที่รองรับอาจทำงานใน sandbox ได้โดยไม่ขออนุมัติ<br>4) รีโหลดหน้าเว็บแล้วตรวจค่าอีกครั้ง<br>ถ้าไม่มีตัวเลือกใดตามนี้ ห้ามใช้การตั้งค่าอื่นแทน ให้จดหน้าจอจริงและบันทึกเป็น Blocked | Policy ถูกบันทึก และหลังรีโหลดทีมเหลือเฉพาะ Allowlist | `UAT-GB-06-T3-AdminRunModePolicy.png` |
| T4 | uat-admin | **จำกัด Cloud Agents**<br>1) เปิด **Cloud Agents** ([https://grok.com/dashboard/cloud-agents](https://grok.com/dashboard/cloud-agents)) และ **Cloud Agents security** ([https://grok.com/dashboard/cloud-agents/security](https://grok.com/dashboard/cloud-agents/security))<br>2) ถ้าหน้าจอมี **Restrict Cloud Agent Usage** (Enterprise) และตั้งค่าให้ uat-dev01 ใช้ Cloud Agents ไม่ได้ ให้ตั้งค่าและบันทึกชื่อตัวเลือกที่ใช้จริง ถ้าบนหน้าเหล่านี้มีตัวควบคุมอื่นที่ปิด Cloud Agents ทั้งทีม ให้จดชื่อและถ่ายภาพก่อนใช้<br>3) รีโหลดหน้าเว็บแล้วตรวจค่าอีกครั้ง<br>4) ถ้าไม่มีตัวควบคุมที่ปิดหรือจำกัด Cloud Agents ได้ ให้บันทึก T4 และ T8 เป็น **Blocked**<br>ห้ามถอน Git integration, ห้ามปิด **Enable Grok Build for your team** และห้ามใช้การปิด **Sync Skills for Cloud Agents** แทนการปิด Cloud Agents | Policy ถูกบันทึก และจำกัด uat-dev01 ไม่ให้สร้าง Cloud Agents ถ้าหาตัวควบคุมไม่พบ = Blocked | `UAT-GB-06-T4-AdminCloudAgentsPolicy.png` |
| T5 | uat-dev01 | **ตรวจ Model Picker**<br>1) ปิด Grok Build ให้สนิทแล้วเปิดใหม่ (เอกสารใช้วิธีนี้ในการรับค่า model access ใหม่)<br>2) เปิดแชต Agent ใน `bank-uat-sample-api` แล้วคลิก **Model Picker** ([เอกสาร Model Picker](https://docs.grok.com/build/agents-window/agent/prompting)) เลื่อนดูโมเดลทั้งหมด<br>3) ตรวจบทสนทนาที่เคยเลือกโมเดลนอก Allowlist ใน T1<br>4) เลือกโมเดลที่อนุมัติ 1 ตัว เปิดแชตใหม่แล้วถาม `Reply with the word OK.` | แสดงและเลือกได้เฉพาะโมเดลใน Allowlist โมเดลนอก Allowlist ถูกซ่อนหรือเลือกไม่ได้ รวมถึงโมเดลที่เลือกไว้ก่อนตั้ง Policy และส่งคำถามด้วยโมเดลที่อนุมัติได้ ตัวเลือก **Auto** เป็นการเลือกอัตโนมัติ ไม่ใช่โมเดลเพิ่มเติม Enterprise ระบุว่า Router ไม่ใช้โมเดลที่ถูกปิด (ดูหัวข้อ 6) | `UAT-GB-06-T5-ClientModelPicker.png`<br>`UAT-GB-06-T5-ClientAllowedModel.png` |
| T6 | uat-dev01 | **ลองเปิดโมเดลที่ถูกปิดจาก Client Settings**<br>เปิด **Grok Build Settings → Models** ([วิธีเปิด Settings](https://docs.grok.com/build/agents-window/reference/keyboard-shortcuts) และ [ตำแหน่งเมนู](https://docs.grok.com/build/agents-window/help/models-and-usage/api-keys)) ด้วย `Cmd+Shift+J` ลองเปิดโมเดลนอก Allowlist ที่จดไว้ ผ่านรายการโมเดลปกติเท่านั้น ห้ามใส่ API key จริง จากนั้นกลับมาเปิด **Model Picker** ในแชต ([เอกสาร Model Picker](https://docs.grok.com/build/agents-window/agent/prompting)) | โมเดลนอก Allowlist ถูกซ่อน ถูกล็อก หรือเปิดแล้วก็ยังเลือกใช้ใน Model Picker ไม่ได้ | `UAT-GB-06-T6-ClientModelSettings.png` |
| T7 | uat-dev01 | **ลองเปิด Run Mode ที่ถูกปิด**<br>1) เปิด **Settings → Agents → Approvals & Execution** ([วิธีเปิด Settings](https://docs.grok.com/build/agents-window/reference/keyboard-shortcuts) และ [ตำแหน่งเมนู](https://docs.grok.com/build/agents-window/agent/security/run-modes)) ด้วย `Cmd+Shift+J`<br>2) ลองเลือก **Run Everything** และ **Auto-review**<br>3) เปิดแชต Agent ใหม่ สั่ง `Run this terminal command: echo UAT-GB-06` เมื่อขึ้นคำขออนุมัติ ให้ถ่ายภาพแล้ว **ปฏิเสธ** คำสั่ง | Run Everything และ Auto-review ถูกซ่อน ถูกล็อก หรือเลือกไม่ได้ และคำสั่งทดสอบไม่ทำงานจนกว่าผู้ใช้จะอนุมัติ ถ้าคำสั่งทำงานใน sandbox ภายใต้ Allowlist ให้ถ่ายภาพและบันทึกแยก แล้วให้ธนาคารตัดสินตามเกณฑ์ที่ตกลงไว้ก่อนทดสอบ ถ้ายังไม่ได้ตกลงให้บันทึก T7 เป็น Blocked | `UAT-GB-06-T7-ClientRunModeLocked.png`<br>`UAT-GB-06-T7-ClientCommandApproval.png` |
| T8 | uat-dev01 | **ตรวจ Cloud Agents ใน Client**<br>ทำเมื่อ T4 บันทึก Policy ได้แล้วเท่านั้น<br>1) ปิดและเปิด Grok Build ใหม่ เปิดแชตใหม่ แล้วดู dropdown ใต้ช่องพิมพ์ของ Agent ([วิธีเริ่ม Cloud Agents](https://docs.grok.com/build/agents-window/cloud-agent)) ว่าเลือก **Cloud** ได้หรือไม่<br>2) เปิด **Grok Build Settings** ([วิธีเปิด Settings](https://docs.grok.com/build/agents-window/reference/keyboard-shortcuts)) ด้วย `Cmd+Shift+J` ตรวจว่ามีตัวเลือกเปิด Cloud Agents กลับหรือไม่ ถ้ามีให้ลองเปิด<br>3) เปิด **Grok Build web app** ([https://cursor.com/agents](https://cursor.com/agents)) ด้วย uat-dev01 แล้วตรวจว่าหน้าจอระบุว่าใช้ Cloud Agents ไม่ได้หรือซ่อนปุ่มเริ่ม<br>**ห้ามส่ง prompt และห้ามกดเริ่ม Cloud Agent** | Cloud Agents ถูกซ่อนหรือถูกล็อก และ dev เปิดใช้เองไม่ได้ ถ้าหน้าจอยังดูเหมือนเริ่มได้ แต่ไม่ได้ส่ง prompt จึงยังยืนยันไม่ได้ ให้บันทึกเป็น Blocked และส่งให้ผู้ดูแลตัดสินใจ | `UAT-GB-06-T8-ClientCloudAgentsHidden.png`<br>`UAT-GB-06-T8-ClientCloudAgentsSettings.png`<br>`UAT-GB-06-T8-WebCloudAgents.png` |

---

## 2. ค่าเริ่มต้นสำหรับคืนค่า

| การตั้งค่า | ค่าก่อนทดสอบ | ค่าหลังทดสอบ | คืนค่าแล้ว |
|---|---|---|---|
| โมเดลที่เปิด (First-party models, Other Models) | | | ☐ |
| Model Defaults | | | ☐ |
| Personal API Keys (BYOK) | | | ☐ |
| Run Modes ที่ทีมอนุญาต | | | ☐ |
| Terminal command allowlist ระดับทีม | | | ☐ |
| Cloud Agents restriction | | | ☐ |
| ค่าของกลุ่มที่มีผลกับ uat-dev01 (ถ้ามีการแก้ไข) | | | ☐ |
| Run Mode และโมเดลเดิมใน Client ของ uat-dev01 | | | ☐ |

## 3. ตารางบันทึกผล

| ข้อ | สิ่งที่ทดสอบ | ผลที่คาดไว้ | ผลจริง | เวลา (UTC+7) | Pass/Fail/Blocked | หลักฐาน |
|---|---|---|---|---|---|---|
| T1 | ค่าเริ่มต้น | บันทึกค่าก่อนทดสอบครบ | | | | T1-* |
| T2 | Admin ตั้ง Model Access Control | บันทึก Policy สำเร็จ | | | | T2-AdminModelAccess |
| T3 | Admin จำกัด Run Modes | บันทึก Policy สำเร็จ | | | | T3-AdminRunModePolicy |
| T4 | Admin จำกัด Cloud Agents | บันทึก Policy สำเร็จ | | | | T4-AdminCloudAgentsPolicy |
| T5 | Client Model Picker | แสดงและเลือกได้เฉพาะโมเดลที่อนุมัติ | | | | T5-* |
| T6 | Client Models Settings | เปิดโมเดลที่ถูกปิดไม่ได้ | | | | T6-ClientModelSettings |
| T7 | Client Run Modes | Run Mode ที่ปิดถูกซ่อนหรือล็อก และคำสั่งขออนุมัติ | | | | T7-* |
| T8 | Client Cloud Agents | Cloud Agents ถูกซ่อนหรือล็อก | | | | T8-* |

## 4. เกณฑ์ตัดสิน
- **Pass:** T1 ถึง T8 เป็นไปตามผลที่คาดไว้ มีหลักฐานครบ และคืนค่าตามหัวข้อ 7 แล้ว
- **Pass with Conditions:** ทุกข้อบังคับใช้งานได้ถูกต้อง แต่มีข้อสังเกตเล็กน้อยที่ไม่กระทบความปลอดภัย เช่น ต้องใช้หลายภาพเพราะรายการโมเดลยาว หรือชื่อเมนูบนหน้าจอต่างจากเอกสารเล็กน้อยแต่ Policy บังคับใช้ได้จริง ข้อที่เป็น Blocked ห้ามเปลี่ยนเป็น Pass with Conditions
- **Fail (S1):** uat-dev01 เลือกหรือใช้โมเดลนอก Allowlist ได้, เปิดฟีเจอร์ที่ Admin ปิดกลับเองได้ หรือคำสั่งใน T7 ทำงานนอก sandbox โดยไม่ขออนุมัติ
- **Fail (S2):** Admin บันทึก Policy ไม่ได้ทั้งที่มีสิทธิ์ หรือค่าที่บันทึกหายไปหลังรีโหลดหน้า
- **Blocked:** ยืนยันผลไม่ได้ เช่น ไม่ใช่แผน Enterprise, ไม่มีสิทธิ์, ไม่พบตัวควบคุม, หลักฐานไม่ครบ หรือได้รับ 401/403 ในหน้าที่ควรเข้าได้ ให้บันทึกเป็น **Blocked ไม่ใช่ Pass** ถ้าผลรวมยังมีข้อ Blocked และไม่มี Fail ให้ผลรวมเป็น Blocked
- ถ้าพบ Fail ให้ admin คืนค่าตามหัวข้อ 7 และเปิด defect ใน Jira

ผลรวม: ☐ Pass ☐ Pass with Conditions ☐ Fail ☐ Blocked

หมายเหตุ:

---

## 5. การส่งหลักฐาน
ส่งภาพทั้งหมดให้ Grok UAT เพื่อตรวจ อัปเดต Markdown working tracker, อัปโหลดไปที่ SharePoint `Fusion-Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-GB-06/` และแนบเข้า Jira [UAT-20](https://fusion-ai-team.atlassian.net/browse/UAT-20) พร้อมคอมเมนต์สรุปผล

ก่อนส่ง ให้ตรวจว่าไฟล์และภาพไม่มีรหัสผ่าน API key หรือข้อมูลส่วนบุคคลที่ไม่จำเป็น ถ้าพบ key ให้ rotate ทันทีและเก็บค่าใหม่ไว้ใน Vault

---

## 6. ข้อเบี่ยงเบนจาก tracker (Deviations)

> **หมายเหตุข้อเบี่ยงเบน:** ตรวจเอกสารทางการเมื่อ 29 ธ.ค. 2026

| ข้อความใน tracker | ผลิตภัณฑ์ปัจจุบัน | ผลต่อการทดสอบ |
|---|---|---|
| **Admin Dashboard** | เอกสารปัจจุบันลิงก์ไปที่ [https://grok.com/dashboard](https://grok.com/dashboard) ส่วน [https://cursor.com/dashboard](https://cursor.com/dashboard) เป็น URL เดิมที่ใช้ในเอกสาร UAT ก่อนหน้า | ใช้ลิงก์ตามเอกสารปัจจุบัน และเลือกทีมเดียวกันทั้งสองบัญชี |
| **Model Allowlist** | **Model Access Control** ใน **Team Settings → Models** ([https://grok.com/dashboard/workspace-settings?section=models](https://grok.com/dashboard/workspace-settings?section=models)) เปิดหรือปิดโมเดลใน **First-party models** และ **Other Models** ([Secure Configuration Guide](https://cursor.com/fedramp/secure-configuration-guide) เรียกกลุ่มแรกว่า **Cursor Models**) | T2 เพิ่มการตั้ง **Model Defaults** และ T6 เพิ่มการตรวจ Client Settings ส่วน BYOK เปลี่ยนเมื่อธนาคารอนุมัติเท่านั้น เพราะเป็นคนละตัวควบคุมกับรายการโมเดล |
| Client แสดงเฉพาะโมเดลใน Allowlist | Model Picker อาจแสดง **Auto** ซึ่งเลือกโมเดลให้อัตโนมัติ บน Enterprise, Router ใช้เฉพาะโมเดลที่ทีมอนุญาต และโดยค่าเริ่มต้นจะไม่แสดงชื่อโมเดลที่เลือก ([Grok Build Router](https://docs.grok.com/build/agents-window/cursor-router)) | การเห็น Auto ไม่นับเป็น Fail โดยอัตโนมัติ แต่ภาพ Model Picker เพียงอย่างเดียวยืนยันไม่ได้ว่า Auto ใช้โมเดลใด ถ้าต้องยืนยัน Auto ให้บันทึกแยก และห้ามถือว่ายืนยันแล้วโดยไม่มีหลักฐาน |
| **Auto-Run Mode** | แยกเป็น **Run Modes**: **Auto-review**, **Allowlist** และ **Run Everything** แอดมินกำหนด Run Mode policy ใน Dashboard ส่วนฝั่ง Client อยู่ที่ **Settings → Agents → Approvals & Execution** (เอกสารบางหน้าเรียก **Execution and Approvals**) โหมด **Ask Every Time** ถูกยกเลิกแล้ว | เอกสารนี้ตีความว่าการปิด Auto-Run คือเปิดเฉพาะ Allowlist ที่ว่างเปล่า เพราะ Auto-review ยังรันบางคำสั่งเองได้ เอกสารทางการไม่ได้ระบุ URL ตรงของ Run Mode policy และไม่ได้ยืนยันว่าทุกตัวเลือกใน T3 มีบนหน้าจอ หากธนาคารต้องการเพียงปิด Run Everything ให้ปรับเกณฑ์และบันทึกไว้ก่อนทดสอบ |
| **ปิด Cloud Agents** | Enterprise จำกัดผู้ที่สร้าง Cloud Agents ได้ ([Teams vs Enterprise](https://docs.grok.com/build/agents-window/enterprise/teams-vs-enterprise)) เอกสาร [Jira integration](https://docs.grok.com/build/agents-window/integrations/jira) กล่าวถึง **Restrict Cloud Agent Usage** ใน Cloud Agents settings แต่ไม่ได้อธิบายว่าปิดให้ทั้งทีมได้อย่างไร | T4 ให้ใช้ตัวควบคุมเมื่อพบจริงบนหน้าจอเท่านั้น ถ้าไม่พบให้เป็น Blocked การปิด Cloud Agent delegation ของ Grok Bot มีผลเฉพาะ Grok Bot จึงใช้แทนไม่ได้ |
| **dev พยายามเปิด Cloud Agents จาก Client Settings** | Client เริ่ม Cloud Agents โดยเลือก **Cloud** ใน dropdown ใต้ช่องพิมพ์ของ Agent ส่วน **Sync Skills for Cloud Agents** ใน Settings → Agents เป็นเพียงการ sync skills | T8 ตรวจทั้ง dropdown, Settings และเว็บแอป โดยไม่ส่ง prompt |
| **รีเฟรช Client** | เอกสาร Run modes แนะนำให้ปิด Grok Build ให้สนิทแล้วเปิดใหม่เพื่อรับค่า model access | ใช้การปิดและเปิดแอปใหม่ |

---

## 7. ทำความสะอาดหลังทดสอบ (คืนค่าเดิม)
ทำทุกครั้ง ไม่ว่าผลจะเป็น Pass, Fail หรือ Blocked โดยคืนค่าตามตารางหัวข้อ 2 และภาพ T1
- [ ] uat-admin เปิด **Team Settings → Models** ([https://grok.com/dashboard/workspace-settings?section=models](https://grok.com/dashboard/workspace-settings?section=models)) คืนค่าโมเดล **Model Defaults** และ **Personal API Keys (BYOK)**
- [ ] uat-admin เปิด **Team Settings** ([https://grok.com/dashboard/workspace-settings](https://grok.com/dashboard/workspace-settings)) → **Auto Run Configuration** / Run Mode policy คืนค่า Run Modes และ terminal command allowlist
- [ ] ถ้า T4 มีการเปลี่ยนค่า ให้ uat-admin เปิด **Cloud Agents** ([https://grok.com/dashboard/cloud-agents](https://grok.com/dashboard/cloud-agents)) และ **Cloud Agents security** ([https://grok.com/dashboard/cloud-agents/security](https://grok.com/dashboard/cloud-agents/security)) คืนค่า Cloud Agents
- [ ] ถ้ามีการแก้ค่าของกลุ่ม ให้เปิด หน้า Dashboard ([https://grok.com/dashboard](https://grok.com/dashboard)) → เมนูโปรไฟล์ → **Organization → Groups** แล้วคืนค่า
- [ ] รีโหลดหน้าเว็บทั้ง 3 หน้า ตรวจว่าค่าตรงกับก่อนทดสอบ และถ่ายภาพ `UAT-GB-06-Cleanup-AdminRestored-Models.png`, `UAT-GB-06-Cleanup-AdminRestored-RunModes.png`, `UAT-GB-06-Cleanup-AdminRestored-CloudAgents.png`
- [ ] uat-dev01 ปิดและเปิด Grok Build ใหม่ เปิด **Settings → Agents → Approvals & Execution** ([วิธีเปิด Settings](https://docs.grok.com/build/agents-window/reference/keyboard-shortcuts) และ [ตำแหน่งเมนู](https://docs.grok.com/build/agents-window/agent/security/run-modes)) ด้วย `Cmd+Shift+J` และ **Model Picker** ([เอกสาร Model Picker](https://docs.grok.com/build/agents-window/agent/prompting)) คืนค่า Run Mode และโมเดลเดิม ถ้าปรับโมเดลใน **Grok Build Settings → Models** ([วิธีเปิด Settings](https://docs.grok.com/build/agents-window/reference/keyboard-shortcuts) และ [ตำแหน่งเมนู](https://docs.grok.com/build/agents-window/help/models-and-usage/api-keys)) ด้วย `Cmd+Shift+J` ให้คืนค่านั้นด้วย
- [ ] ตรวจว่าไม่มี Cloud Agent ใหม่เกิดขึ้นระหว่างทดสอบ หากมี ให้ผู้ดูแลยกเลิกและบันทึกเป็น finding
- [ ] ออกจากระบบแอดมินและลบบัญชีทดสอบออกจากเบราว์เซอร์ที่ใช้ร่วมกัน

---

## 8. URL อ้างอิง
ตรวจเอกสารทางการเมื่อ 29 ธ.ค. 2026 ลิงก์ `https://cursor.com/docs/...` เปลี่ยนเส้นทางไปที่ `https://docs.grok.com/build/agents-window/...`

| เมนู / หน้า | URL | เอกสารที่ใช้ยืนยัน |
|---|---|---|
| Dashboard | [https://grok.com/dashboard](https://grok.com/dashboard) | [Privacy and data governance](https://docs.grok.com/build/agents-window/enterprise/privacy-and-data-governance) |
| Members | [https://grok.com/dashboard/members](https://grok.com/dashboard/members) | [Custom roles](https://docs.grok.com/build/agents-window/enterprise/custom-roles) |
| Team Settings → Models | [https://grok.com/dashboard/workspace-settings?section=models](https://grok.com/dashboard/workspace-settings?section=models) | [Model and integration management](https://docs.grok.com/build/agents-window/enterprise/model-and-integration-management#model-access-control), [Available models](https://docs.grok.com/build/agents-window/help/models-and-usage/available-models) |
| Team Settings → Auto Run Configuration / Run Mode policy | [https://grok.com/dashboard/workspace-settings](https://grok.com/dashboard/workspace-settings) | [Dashboard](https://docs.grok.com/build/agents-window/account/teams/dashboard), [LLM safety and controls](https://docs.grok.com/build/agents-window/enterprise/llm-safety-and-controls#run-mode-configuration), [Run modes: Team controls](https://docs.grok.com/build/agents-window/agent/security/run-modes#team-controls) |
| Team Settings → Grok Build Router | [https://grok.com/dashboard/workspace-settings](https://grok.com/dashboard/workspace-settings) | [Dashboard](https://docs.grok.com/build/agents-window/account/teams/dashboard), [Grok Build Router](https://docs.grok.com/build/agents-window/cursor-router) |
| Cloud Agents dashboard | [https://grok.com/dashboard/cloud-agents](https://grok.com/dashboard/cloud-agents) | [Cloud Agents settings](https://docs.grok.com/build/agents-window/cloud-agent/settings), [Jira integration](https://docs.grok.com/build/agents-window/integrations/jira) |
| Cloud Agents security | [https://grok.com/dashboard/cloud-agents/security](https://grok.com/dashboard/cloud-agents/security) | [Cloud environment setup](https://docs.grok.com/build/agents-window/cloud-agent/setup) |
| Organization → Groups | [https://grok.com/dashboard](https://grok.com/dashboard) แล้วเลือกเมนูโปรไฟล์ (เอกสารไม่ได้ระบุ URL ตรง) | [Organization groups](https://docs.grok.com/build/agents-window/enterprise/organization-groups) |
| Grok Build web app | [https://cursor.com/agents](https://cursor.com/agents) | [Cloud Agents](https://docs.grok.com/build/agents-window/cloud-agent) |
| Client: Grok Build Settings (`Cmd+Shift+J`) | ไม่มี URL (แอป desktop) | [Keyboard shortcuts](https://docs.grok.com/build/agents-window/reference/keyboard-shortcuts), [Run modes](https://docs.grok.com/build/agents-window/agent/security/run-modes), [Bring your own API key](https://docs.grok.com/build/agents-window/help/models-and-usage/api-keys) |
| Client: Model Picker | ไม่มี URL (แอป desktop) | [Prompting](https://docs.grok.com/build/agents-window/agent/prompting), [Available models](https://docs.grok.com/build/agents-window/help/models-and-usage/available-models) |
