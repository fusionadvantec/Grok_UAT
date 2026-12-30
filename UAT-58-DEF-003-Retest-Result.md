# UAT-58 / DEF-003 – ผลการทดสอบซ้ำ Panel 11 (2026-12-29)

- **Jira:** [UAT-58](https://fusion-ai-team.atlassian.net/browse/UAT-58) (DEF-003, S3 Medium)
- **Test ที่เกี่ยวข้อง:** UAT-OPS-01 – [UAT-27](https://fusion-ai-team.atlassian.net/browse/UAT-27)
- **วันที่ทดสอบซ้ำ:** 2026-12-29 (เวลาทั้งหมดเป็น Asia/Bangkok, UTC+7)
- **ผล:** **Pass (Splunk Lab)** | **Splunk Cloud: Not Run**

## สรุป

ก่อนแก้ไข panel 11 "Risky Shell Commands & File Transfers" บน dashboard ของ Splunk Lab แสดง "No results found." แม้ว่ามี log ของ Action Recording ครบ หลังแก้ไขทั้งการค้นหาด้วย SPL ใหม่และ panel 11 บน dashboard แสดงครบ 5 แถวตรงตามที่คาดไว้ และไม่พบ error แนะนำให้ปิด UAT-58 หลังจากนำการแก้ไขไปใช้และตรวจสอบบน Splunk Cloud แล้ว

## ขั้นตอนการจำลองปัญหา (ก่อนแก้ไข)

1. ใช้ log เดิมจากการทดสอบ Action Recording T1–T6 ของ UAT-OPS-01 เมื่อวันที่ 2026-12-29 เวลา 16:21–16:23 โดยไม่สร้าง log ใหม่
2. เปิด [Splunk Lab dashboard](http://ai-lab1-linux.tail7625b4.ts.net:8000/en-US/app/fusion_grok_bot_security/grok_bot_security_team_monitoring)
3. ตั้งช่วงเวลาเป็น 2026-12-29 16:20–16:24
4. ดู panel 11: แสดง "No results found." (ดู `S3-lab-panel11-before.png`)

สาเหตุ: SPL เดิมใช้ field `exit_code`, `target`, `outcome`, `machine_id` และ `bytes` ซึ่งไม่มีโดยตรงใน event ส่วนข้อมูลจริงอยู่ใน field `cursor.grok_bot.shell.*` และ `cursor.grok_bot.file.*`

## การแก้ไข

- ไฟล์: [`splunk-app/fusion_grok_bot_security/default/data/ui/views/grok_bot_security_team_monitoring.xml`](https://github.com/fusionadvantec/Fusion-XSI-Log-kit/blob/7a3f13b8702cbe16f413b5b8c58be51a1cd7ee49/splunk-app/fusion_grok_bot_security/default/data/ui/views/grok_bot_security_team_monitoring.xml)
- เพิ่ม `eval` ที่ใช้ `coalesce(...)` ก่อน `fillnull` เพื่อสร้าง field จาก `cursor.grok_bot.shell.*` และ `cursor.grok_bot.file.*` โดยยังใช้ macro `grok_otel_index` เดิม
- commit แก้ไข: [7a3f13b](https://github.com/fusionadvantec/Fusion-XSI-Log-kit/commit/7a3f13b8702cbe16f413b5b8c58be51a1cd7ee49) เปลี่ยนเฉพาะ panel 11 (พร้อม package ที่ build ใหม่)
- branch `fix/uat-58-def-003-panel11` มี commit [4a3f64c](https://github.com/fusionadvantec/Fusion-XSI-Log-kit/commit/4a3f64cfdf6534369794697b2933d0023f7e4a76) ซึ่งอัปเดตไอคอนและโลโก้ของแอปด้วย
- อัปเดต panel 11 บน dashboard ของ Splunk Lab แล้ว

### SPL ก่อนแก้ไข

```spl
`grok_otel_index` (_raw="grok_bot_shell_command" OR _raw="grok_bot_file_transfer") | fillnull value="-" target machine_id outcome "cursor.grok_bot.shell.command" "cursor.grok_bot.file.direction" bytes | fillnull value=0 exit_code | where (exit_code!=0 AND _raw="grok_bot_shell_command") OR target="user_machine" OR outcome="denied" OR outcome="error" | table _time, sourcetype, _raw, "cursor.user.email", target, machine_id, "cursor.grok_bot.shell.command", exit_code, "cursor.grok_bot.file.direction", outcome, bytes | sort - _time
```

### SPL หลังแก้ไข

```spl
`grok_otel_index` (_raw="grok_bot_shell_command" OR _raw="grok_bot_file_transfer") | eval exit_code=coalesce('cursor.grok_bot.shell.exit_code',0), target=coalesce('cursor.grok_bot.shell.target','cursor.grok_bot.file.target'), machine_id=coalesce('cursor.grok_bot.shell.machine_id','cursor.grok_bot.file.machine_id'), outcome=coalesce('cursor.grok_bot.file.outcome',if('cursor.grok_bot.shell.allowed'="false","denied","-")), bytes='cursor.grok_bot.file.bytes' | fillnull value="-" target machine_id outcome "cursor.grok_bot.shell.command" "cursor.grok_bot.file.direction" bytes | where (exit_code!=0 AND _raw="grok_bot_shell_command") OR target="user_machine" OR outcome="denied" OR outcome="error" | table _time, sourcetype, _raw, "cursor.user.email", target, machine_id, "cursor.grok_bot.shell.command", exit_code, "cursor.grok_bot.file.direction", outcome, bytes | sort - _time
```

การค้นหาเพื่อทดสอบในภาพ `S1-panel11-fixed-spl.png` ใช้ `index=otel` แทน macro `grok_otel_index` ส่วน panel 11 ของ Private App ยังใช้ macro เดิม

## ผลการทดสอบซ้ำ

ช่วงเวลาค้นหา: 2026-12-29 16:20–16:24 (UTC+7) ด้วย log ชุดเดิม ได้ **5 แถว**

| # | ทดสอบ | เวลา (UTC+7) | ประเภท | target | รายละเอียด | exit_code / direction | outcome | bytes |
|---|---|---|---|---|---|---|---|---|
| 1 | T5 | 16:22:55.473 | grok_bot_shell_command | user_machine | `rm -f /Users/oppo/Downloads/uat-11-dummy.txt` | exit_code 0 | - | - |
| 2 | T4 | 16:22:37.799 | grok_bot_file_transfer | user_machine | ดาวน์โหลด Mac → bot box | download | success | 55 |
| 3 | T4 | 16:22:27.451 | grok_bot_file_transfer | user_machine | อัปโหลด bot box → Mac | upload | success | 55 |
| 4 | T3 | 16:22:10.633 | grok_bot_shell_command | user_machine | `whoami` | exit_code 0 | - | - |
| 5 | T2 | 16:21:57.010 | grok_bot_shell_command | box | `ls /nonexistent-uat-11` | exit_code 2 | - | - |

ทุกแถวมี sourcetype เป็น `otel` และผู้ใช้ `sakchart@fusion.co.th` ตัวกรอง `_raw` ใช้งานได้ เนื่องจากค่า `_raw` ของ event ตรงกับ `grok_bot_shell_command` และ `grok_bot_file_transfer` ทั้งค่า

| รายการตรวจสอบ | ผล |
|---|---|
| Splunk Lab: panel 11 ก่อนแก้ไข | Fail – "No results found." |
| Splunk Lab: ค้นหาด้วย SPL หลังแก้ไข | Pass – 5 แถว |
| Splunk Lab: dashboard panel 11 หลังแก้ไข | Pass – 5 แถว ไม่พบ error |
| Splunk Cloud | **Not Run** – ยังไม่ได้นำการแก้ไขไปใช้และยังไม่ได้ทดสอบ |

## หลักฐาน

โฟลเดอร์: [SharePoint: DEF-003-Retest-20261229](https://fusionprd.sharepoint.com/sites/Fusion-Documents/Shared%20Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-OPS-01/DEF-003-Retest-20261229)

- [S1-panel11-fixed-spl.png](https://fusionprd.sharepoint.com/sites/Fusion-Documents/Shared%20Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-OPS-01/DEF-003-Retest-20261229/S1-panel11-fixed-spl.png) – ผลการค้นหาด้วย SPL ที่แก้ไขแล้ว 5 แถว
- [S3-lab-panel11-before.png](https://fusionprd.sharepoint.com/sites/Fusion-Documents/Shared%20Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-OPS-01/DEF-003-Retest-20261229/S3-lab-panel11-before.png) – panel 11 ก่อนแก้ไข
- [S4-lab-panel11-after.png](https://fusionprd.sharepoint.com/sites/Fusion-Documents/Shared%20Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-OPS-01/DEF-003-Retest-20261229/S4-lab-panel11-after.png) – panel 11 หลังแก้ไข 5 แถว

## ลิงก์ที่เกี่ยวข้อง

- [Splunk Lab Search](http://ai-lab1-linux.tail7625b4.ts.net:8000/en-US/app/search/search)
- [Splunk Lab dashboard](http://ai-lab1-linux.tail7625b4.ts.net:8000/en-US/app/fusion_grok_bot_security/grok_bot_security_team_monitoring)
- [Pull Request #1](https://github.com/fusionadvantec/Fusion-XSI-Log-kit/pull/1) (ยังไม่ได้ merge)
- [Branch fix/uat-58-def-003-panel11](https://github.com/fusionadvantec/Fusion-XSI-Log-kit/tree/fix/uat-58-def-003-panel11)
- [หลักฐานการทดสอบครั้งแรก](https://fusionprd.sharepoint.com/sites/Fusion-Documents/Shared%20Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-OPS-01/Action-Recording-20261229)
- [Markdown working tracker](https://fusionprd.sharepoint.com/sites/Fusion-Documents/Shared%20Documents/10_Public/12_Solutions-Datasheets/Fusion-Banking-UAT-Security-Test-Tracker-Grok-Enterprise-TH-v1.1-working.md)
