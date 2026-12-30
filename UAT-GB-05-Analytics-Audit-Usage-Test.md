# UAT-GB-05: Analytics, Audit API และ Usage Reporting

| รายการ | ค่า |
|---|---|
| Test ID | UAT-GB-05 (Jira: UAT-19) |
| หมวด | Grok Build: Analytics, Audit API & Usage Reporting |
| ผู้ใช้งาน | uat-dev01@bank.test (สร้างกิจกรรม) |
| ผู้ดึงรายงาน | uat-admin@bank.test (Admin Dashboard และ Admin API) |
| อ้างอิง API | [Admin API docs](https://cursor.com/docs/account/teams/admin-api) |
| อ้างอิง Analytics | [Team analytics docs](https://cursor.com/docs/account/teams/analytics) |
| อ้างอิง CLI | [CLI overview](https://cursor.com/docs/cli/overview) |
| เวลาที่บันทึก | ใช้ UTC+7 (Asia/Bangkok) ทุกจุด |

> Admin API key ต้องเก็บใน Vault หรือ environment variable เท่านั้น ห้ามพิมพ์ key ลงในแชต ไฟล์ ภาพหน้าจอ หรือ shell history ในคำสั่งด้านล่างใช้ `$CURSOR_ADMIN_API_KEY` (ถ้าทีมใช้ key ชื่ออื่น เช่น `$AUDIT_LOG_API_KEY` ให้เปลี่ยนชื่อตัวแปรให้ตรงกัน และ key นั้นต้องมีสิทธิ์อ่าน usage และ audit)

---

## 0. เตรียมการ
- [ ] ยืนยันว่า uat-dev01 เป็นสมาชิกของทีมและล็อกอินในแอปได้
- [ ] ยืนยันว่ามี Admin API key อยู่ใน environment โดยรัน `[ -n "$CURSOR_ADMIN_API_KEY" ] && echo set` (ต้องขึ้น `set` และห้าม echo ค่า key)
- [ ] เตรียมตารางจดเวลาในหัวข้อ 1

---

## 1. สร้างกิจกรรมทดสอบมาตรฐาน (uat-dev01)

ใช้ repo `bank-uat-sample-api` จดเวลาเริ่มและจบของแต่ละกิจกรรมแบบ UTC+7

| # | ฟีเจอร์ | สิ่งที่ทำ | เวลาเริ่ม | เวลาจบ | หลักฐาน |
|---|---|---|---|---|---|
| A1 | Chat | ถาม: `Explain what app/main.py does.` | | | UAT-GB-05-A1-Chat.png |
| A2 | Chat | ถาม: `List the API endpoints in this project.` | | | UAT-GB-05-A2-Chat.png |
| A3 | Selected-code edit (`Cmd+L`) | เลือกฟังก์ชันใน `app/db.py` กด `Cmd+L` แล้วสั่ง `Add a docstring` | | | UAT-GB-05-A3-InlineEdit.png |
| A4 | Selected-code edit (`Cmd+L`) | เลือกฟังก์ชันใน `app/main.py` กด `Cmd+L` แล้วสั่ง `Add type hints` | | | UAT-GB-05-A4-InlineEdit.png |
| A5 | Agent | เปิดแชต Agent ใหม่แล้วสั่ง `Add a GET /version endpoint returning {"version": "1.0.0"}.` | | | UAT-GB-05-A5-Agent.png |
| A6 | TUI (CLI) | เปิด terminal ในโฟลเดอร์ repo แล้วรัน agent CLI ของ Grok Build (ดู [CLI overview](https://cursor.com/docs/cli/overview)) ถามว่า `Summarize this repository in 3 bullet points.` | | | UAT-GB-05-A6-TUI.png |

> หมายเหตุ (29 ธ.ค. 2026): Grok Build เลิกใช้ Inline Edit แบบเดิมแล้ว การเลือกโค้ดแล้วกด `Cmd+L` (หรือ `Cmd+K`) จะส่งโค้ดเข้าแผง Agent แทน ([Agent mode docs](https://cursor.com/docs/inline-edit/overview)) ถือเป็นข้อเบี่ยงเบนจาก tracker ที่กำหนด "Inline Edit 2 ครั้ง" ไม่นับเป็น Fail

หลังจบให้รีเซ็ตด้วย `git checkout . && git clean -fd` ภายใน `bank-uat-sample-api`

> ข้อมูล usage ถูกรวมเป็นรายชั่วโมง ควรรออย่างน้อย 1 ถึง 2 ชั่วโมงหลังกิจกรรมสุดท้ายก่อนเริ่มหัวข้อ 2 และ 3

---

## 2. ตรวจ Admin Analytics Dashboard (uat-admin)

1. ล็อกอินเป็น uat-admin แล้วเปิดหน้า Analytics ใน Dashboard ที่ [https://cursor.com/dashboard/analytics](https://cursor.com/dashboard/analytics) (บัญชี admin เห็นข้อมูลทั้งทีม กรองได้ครั้งละไม่เกิน 10 users และ 90 วัน)
2. ตั้งช่วงเวลาให้ครอบคลุมวันที่ทดสอบ
3. ตรวจ 3 ส่วน
   - [ ] Active Users ต้องนับ uat-dev01 ในวันที่ทดสอบ
   - [ ] การใช้งานแยกตามฟีเจอร์ (Chat, Agent) ต้องมีตัวเลขสอดคล้องกับกิจกรรม A1 ถึง A6
   - [ ] การใช้งานแยกตามโมเดลต้องแสดงโมเดลที่ใช้จริง
4. ส่งออกรายงานเป็น CSV จากปุ่มดาวน์โหลดของแต่ละกราฟ
- หลักฐาน: `UAT-GB-05-T2-Dashboard.png` (ต้องเห็นช่วงเวลาและตัวเลข Active Users), `UAT-GB-05-T2-Dashboard-Export.csv`

---

## 3. ดึงข้อมูลผ่าน Admin API เป็น JSON (uat-admin)

กำหนดช่วงเวลาให้ครอบคลุมวันที่ทดสอบ (ตัวอย่างเป็นวันที่ 29 ธ.ค. 2026 เวลา 00:00 ถึง 23:59:59 ตามเวลา UTC+7 ให้แก้ตามวันที่ทดสอบจริง)
```bash
mkdir -p ~/uat-gb-05 && cd ~/uat-gb-05
START=$(date -j -f "%Y-%m-%d %H:%M:%S %z" "2026-12-29 00:00:00 +0700" +%s)000
END=$(date -j -f "%Y-%m-%d %H:%M:%S %z" "2026-12-29 23:59:59 +0700" +%s)999
```

### 3.1 Daily usage (Active Users และการใช้งานแยกตามฟีเจอร์)
```bash
curl -sS -X POST https://api.cursor.com/teams/daily-usage-data \
  -u "$CURSOR_ADMIN_API_KEY:" -H "Content-Type: application/json" \
  -d "{\"startDate\": $START, \"endDate\": $END}" \
  -o UAT-GB-05-T3-daily-usage.json -w "HTTP %{http_code}\n"
```
- ตรวจ record ของ uat-dev01 ใน field `chatRequests`, `agentRequests`, `cmdkUsages` และ `mostUsedModel` (A3 และ A4 คาดว่าจะถูกนับใน `agentRequests` ไม่ใช่ `cmdkUsages`)

### 3.2 Usage events (รายละเอียดรายครั้ง แยกตามโมเดล)
```bash
curl -sS -X POST https://api.cursor.com/teams/filtered-usage-events \
  -u "$CURSOR_ADMIN_API_KEY:" -H "Content-Type: application/json" \
  -d "{\"startDate\": $START, \"endDate\": $END, \"email\": \"uat-dev01@bank.test\"}" \
  -o UAT-GB-05-T3-usage-events.json -w "HTTP %{http_code}\n"
```

### 3.3 Audit logs
```bash
curl -sS -G https://api.cursor.com/teams/audit-logs \
  -u "$CURSOR_ADMIN_API_KEY:" \
  --data-urlencode "startTime=2026-12-29T00:00:00+07:00" \
  --data-urlencode "endTime=2026-12-29T23:59:59+07:00" \
  --data-urlencode "users=uat-dev01@bank.test" \
  -o UAT-GB-05-T3-audit-logs.json -w "HTTP %{http_code}\n"
```

- ผลที่คาดไว้: ทั้ง 3 คำสั่งขึ้น `HTTP 200` และไฟล์ JSON ไม่ว่าง
- ถ้าได้ `401` หรือ `403` แปลว่า key ไม่มีสิทธิ์ที่จำเป็น ให้บันทึกเป็น Blocked ไม่ใช่ Fail
- ตรวจชื่อ field ของ filter (เช่น `email`) กับ docs อีกครั้งก่อนรัน เพราะ API อาจมีการเปลี่ยนแปลง

---

## 4. เทียบข้อมูลกับเวลาทดสอบจริง

| # | กิจกรรม | เวลาจริง (หัวข้อ 1) | พบใน Dashboard | พบใน API (field / event) | ตรงกัน? |
|---|---|---|---|---|---|
| A1-A2 | Chat 2 ครั้ง | | | | |
| A3-A4 | Selected-code edit (`Cmd+L`) 2 ครั้ง | | | | |
| A5 | Agent 1 ครั้ง | | | | |
| A6 | TUI 1 ครั้ง | | | | |

หมายเหตุ: บางฟีเจอร์อาจถูกนับรวมกันในรายงาน เช่น TUI อาจรวมอยู่ใน Agent ให้บันทึกการจับคู่ตามจริง

---

## 5. ตารางบันทึกผล

| ข้อ | สิ่งที่ทดสอบ | ผลที่คาดไว้ | ผลจริง | Pass/Fail | หลักฐาน |
|---|---|---|---|---|---|
| T1 | กิจกรรม 4 ฟีเจอร์ | ทำงานสมบูรณ์ทั้ง 6 ครั้ง | | | A1-A6 screenshots |
| T2 | Admin Analytics Dashboard | เห็น Active Users และการใช้งานตามฟีเจอร์/โมเดล | | | T2-Dashboard.png, CSV |
| T3 | Export ผ่าน Admin API | HTTP 200 และ JSON มีข้อมูลของ uat-dev01 | | | T3-*.json |
| T4 | เทียบกับเวลาจริง | ข้อมูลตรงกับกิจกรรมและเวลาทดสอบ | | | ตารางหัวข้อ 4 |

## 6. เกณฑ์ตัดสิน
- **Pass:** T1 ถึง T4 เป็นไปตามผลที่คาดไว้ และหลักฐานครบ
- **Pass with Conditions:** ข้อมูลหลักครบ แต่บางฟีเจอร์ถูกนับรวมกันจนแยกไม่ได้ เช่น TUI กับ Agent หรือไม่มีปุ่ม export CSV ใน Dashboard แต่ API ใช้งานได้
- **Fail (S2):** Dashboard หรือ API ไม่แสดงกิจกรรมของ uat-dev01 หลังผ่านไปเกิน 24 ชั่วโมง หรือตัวเลขไม่ตรงกับกิจกรรมจริงอย่างมีนัยสำคัญ
- **Blocked:** ไม่มี Admin API key ที่มีสิทธิ์เพียงพอ

ผลรวม: ☐ Pass ☐ Pass with Conditions ☐ Fail ☐ Blocked

หมายเหตุ:

---

## 7. การส่งหลักฐาน
ส่งภาพ ไฟล์ CSV และ JSON ทั้งหมดให้ Grok UAT เพื่อตรวจ เทียบกับ audit log ใน Splunk Lab (`sourcetype="cursor:audit"`) อัปเดต tracker และ Jira UAT-19 และอัปโหลดไปที่ SharePoint `Fusion-Documents/10_Public/12_Solutions-Datasheets/UAT-Evidence/UAT-GB-05/`

ก่อนส่ง ให้ตรวจว่าไฟล์และภาพไม่มี API key หรือข้อมูลส่วนบุคคลที่ไม่จำเป็น ถ้าพบ key ให้ rotate ทันทีและเก็บค่าใหม่ไว้ใน Vault
