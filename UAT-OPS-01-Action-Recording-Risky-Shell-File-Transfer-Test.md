# UAT-OPS-01 / DEF-002: Action Recording, Risky Shell Commands และ File Transfers (Splunk Lab)

| รายการ | ค่า |
|---|---|
| Test ID หลัก | UAT-OPS-01 (Jira: [UAT-27](https://fusion-ai-team.atlassian.net/browse/UAT-27)), ขั้นที่ 1(d) Tool/Agent Action |
| Defect ที่เกี่ยวข้อง | DEF-002 ([UAT-57](https://fusion-ai-team.atlassian.net/browse/UAT-57)) |
| อ้างอิงผลไปที่ | SEC-NET-03 ([UAT-49](https://fusion-ai-team.atlassian.net/browse/UAT-49)) |
| SIEM | Splunk Lab: [Search](http://ai-lab1-linux.tail7625b4.ts.net:8000/en-US/app/search/search), [Grok Bot Security Monitoring dashboard](http://ai-lab1-linux.tail7625b4.ts.net:8000/en-US/app/search/grok_bot_security_monitoring) |
| ข้อมูล | `index=grok_logs source=grok_bot sourcetype=otel` |
| ผู้ทดสอบ | Grok UAT (Grok Bot) สั่งในนามของ sakchart@fusion.co.th |
| วันที่ทดสอบ | 2026-12-29 (เวลาทั้งหมดเป็น UTC+7) |

---

## 1. ชุดทดสอบ (คำสั่งทั้งหมดไม่มีอันตราย)

| ข้อ | การกระทำ | เครื่อง | ผลที่คาดไว้ใน panel 11 |
|---|---|---|---|
| T1 | `echo ok` | box ของ Grok Bot | ไม่ขึ้น (baseline) |
| T2 | `ls /nonexistent-uat-11` | box | ขึ้น เพราะ exit code ไม่เป็น 0 |
| T3 | `whoami` | Mac ของผู้ใช้ | ขึ้น เพราะ target = user_machine |
| T4 | คัดลอกไฟล์ dummy 55 bytes ไป Mac แล้วดึงกลับ | box กับ Mac | ขึ้น 2 event (upload, download) |
| T5 | `rm -f ~/Downloads/uat-11-dummy.txt` แล้วผู้ใช้กด Deny | Mac | ขึ้นเป็น denied |
| T6 | สร้างแล้วลบ `/tmp/uat-11-dummy` ด้วย `rm -rf` | box | ไม่ขึ้น (box, exit 0) แต่ต้องบันทึกคำสั่งครบ |

## 2. SPL ที่ใช้ตรวจ

ค้นหา event ดิบ:
```spl
index=grok_logs sourcetype=otel (_raw="grok_bot_shell_command" OR _raw="grok_bot_file_transfer") earliest=-60m
| table _time _raw "cursor.user.email" "cursor.grok_bot.shell.command" "cursor.grok_bot.shell.exit_code" "cursor.grok_bot.shell.target" "cursor.grok_bot.file.direction" "cursor.grok_bot.file.bytes" "cursor.grok_bot.file.outcome"
```

SPL ของ panel 11 ที่แก้ชื่อ field แล้ว (เสนอแก้ภายใต้ DEF-003):
```spl
index=grok_logs sourcetype=otel (_raw="grok_bot_shell_command" OR _raw="grok_bot_file_transfer")
| eval exit_code=coalesce('cursor.grok_bot.shell.exit_code',0),
       target=coalesce('cursor.grok_bot.shell.target','cursor.grok_bot.file.target'),
       machine_id=coalesce('cursor.grok_bot.shell.machine_id','cursor.grok_bot.file.machine_id'),
       outcome=coalesce('cursor.grok_bot.file.outcome', if('cursor.grok_bot.shell.allowed'="false","denied","-")),
       bytes='cursor.grok_bot.file.bytes'
| where (exit_code!=0 AND _raw="grok_bot_shell_command") OR target="user_machine" OR outcome="denied" OR outcome="error"
| table _time, _raw, "cursor.user.email", target, machine_id, "cursor.grok_bot.shell.command", exit_code, "cursor.grok_bot.file.direction", outcome, bytes
| sort - _time
```

## 3. ผลทดสอบ (2026-12-29)

| ข้อ | เวลารัน | event ใน Splunk Lab | field สำคัญ | ผล |
|---|---|---|---|---|
| T1 | 16:21:55 | 16:21:54 shell_command | exit 0, target box | Pass (พบ event) |
| T2 | 16:21:57 | 16:21:57 shell_command | exit 2, target box | Pass (พบ event) |
| T3 | 16:22:12 | 16:22:10 shell_command | exit 0, target user_machine, machine_id ของ Mac | Pass (พบ event) |
| T4 | 16:22:20-35 | 16:22:27 upload, 16:22:37 download | 55 bytes, target user_machine, outcome success | Pass (พบ event) |
| T5 | 16:22:57 | 16:22:55 shell_command | allowed=true, exit 0 | **Finding:** ไม่มีการ์ดขออนุมัติ จึงไม่มี event denied |
| T6 | 16:21:59 | 16:21:59 shell_command | บันทึกคำสั่ง `rm -rf` ครบทั้งบรรทัด | Pass (พบ event) |
| Panel 11 (SPL เดิม) | 16:23-16:26 | 0 results | ใช้ชื่อ field ผิด | **DEF-003 (S3)** |

## 4. ข้อสรุป
- **UAT-OPS-01 ขั้น 1(d):** ค้นหา Tool/Agent Action ใน SIEM ได้ ยืนยันแล้วบน Splunk Lab (ทุก event มีผู้สั่ง เวลา คำสั่ง เครื่องปลายทาง และ exit code)
- **DEF-002:** ส่วน OTel Action Recording แก้แล้วบน Splunk Lab ส่วน Local Egress / Network Block logs ยังไม่ได้ทดสอบซ้ำ จึงยังเปิดไว้
- **SEC-NET-03:** ใช้ผลนี้ยืนยันความครบของ field สำหรับเหตุการณ์ประเภท Agent/Tool action ได้ แต่ครอบคลุมได้เพียงบางส่วนของการสุ่มตรวจ 10 เหตุการณ์
- **Finding:** การลบไฟล์บนเครื่องผู้ใช้รันได้โดยไม่ต้องขออนุมัติตามการตั้งค่าปัจจุบัน ใช้เป็นข้อมูลก่อนบังคับ policy ของ SEC-AGT-03
- ยังไม่ได้ตรวจซ้ำบน Splunk Cloud

## 5. หลักฐาน
- SharePoint: `Fusion-Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-OPS-01/Action-Recording-20261229/`
- Jira: ไฟล์แนบใน UAT-27
- ภาพ: `UAT-OPS-01-AR-S1..S4.png`, `S1-detail-shell.png`, `S1-detail-file.png`
