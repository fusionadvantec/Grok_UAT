#!/usr/bin/env bash
# UAT-GB-05 / T3 : ดึงข้อมูลผ่าน Cursor Admin API เป็น JSON + เก็บ log สำหรับแนบ Jira
# Usage:
#   export CURSOR_ADMIN_API_KEY=...        # อย่า hardcode key ในไฟล์นี้
#   ./uat-gb-05-t3-admin-api.sh [YYYY-MM-DD] [email]
#   เช่น ./uat-gb-05-t3-admin-api.sh 2026-12-29 uat-dev01@bank.test
set -euo pipefail

# ใช้ POSIX TZ แทน Asia/Bangkok เพราะ Git Bash บน Windows ไม่มีฐานข้อมูล timezone
export TZ="<+07>-7"
TEST_DATE="${1:-$(date +%Y-%m-%d)}"
EMAIL="${2:-uat-dev01@bank.test}"
TZ_OFFSET="+0700"
TZ_ISO="+07:00"
PREFIX="UAT-GB-05-T3"
OUT_DIR="${OUT_DIR:-$HOME/uat-gb-05}"
API="https://api.cursor.com"
RUN_ID="$(date +%Y%m%d-%H%M%S)"
LOG="$OUT_DIR/${PREFIX}-run-${RUN_ID}.log"

mkdir -p "$OUT_DIR"
cd "$OUT_DIR"

log() { printf '%s | %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z (UTC+7)')" "$*" | tee -a "$LOG"; }

if [[ -z "${CURSOR_ADMIN_API_KEY:-}" ]]; then
  echo "ERROR: CURSOR_ADMIN_API_KEY is not set" | tee -a "$LOG"; exit 1
fi

# epoch ms: รองรับทั้ง macOS (BSD date) และ Linux (GNU date)
to_epoch_ms() {
  local s
  if s=$(date -j -f "%Y-%m-%d %H:%M:%S %z" "$1" +%s 2>/dev/null); then :; else s=$(date -d "$1" +%s); fi
  echo "${s}$2"
}
START=$(to_epoch_ms "$TEST_DATE 00:00:00 $TZ_OFFSET" "000")
END=$(to_epoch_ms "$TEST_DATE 23:59:59 $TZ_OFFSET" "999")

# ส่ง key ผ่าน curl config ทาง stdin (--config -) เพื่อไม่ให้โผล่ใน command line / process list / log
# ใช้ได้ทั้ง Linux, macOS และ Git Bash บน Windows (curl.exe อ่าน /proc/fd ของ process substitution ไม่ได้)
curl_auth() { printf 'user = "%s:"\n' "$CURSOR_ADMIN_API_KEY" | curl -sS --config - "$@" || echo "000 0"; }

PASS=0; FAIL=0
check() { # $1=step $2=file $3=http_code $4=time
  local ok=1
  [[ "$3" == "200" ]] || ok=0
  if command -v jq >/dev/null && ! jq empty "$2" 2>/dev/null; then ok=0; fi
  if (( ok )); then PASS=$((PASS+1)); log "[PASS] $1 HTTP=$3 time=${4}s size=$(wc -c <"$2")B file=$2"
  else FAIL=$((FAIL+1)); log "[FAIL] $1 HTTP=$3 time=${4}s file=$2"; log "       body(head): $(head -c 300 "$2" | tr '\n' ' ')"; fi
}

log "===== $PREFIX start | date=$TEST_DATE email=$EMAIL ====="
log "host=$(hostname) user=$(whoami) curl=$(curl --version | head -1 | awk '{print $2}')"
log "range ms: START=$START END=$END"

# 3.1 Daily usage
F1="${PREFIX}-daily-usage.json"
r=$(curl_auth -X POST "$API/teams/daily-usage-data" -H "Content-Type: application/json" \
  -d "{\"startDate\": $START, \"endDate\": $END}" -o "$F1" -w '%{http_code} %{time_total}')
check "3.1 daily-usage-data" "$F1" ${r}

# 3.2 Usage events
F2="${PREFIX}-usage-events.json"
r=$(curl_auth -X POST "$API/teams/filtered-usage-events" -H "Content-Type: application/json" \
  -d "{\"startDate\": $START, \"endDate\": $END, \"email\": \"$EMAIL\"}" -o "$F2" -w '%{http_code} %{time_total}')
check "3.2 filtered-usage-events" "$F2" ${r}

# 3.3 Audit logs
F3="${PREFIX}-audit-logs.json"
r=$(curl_auth -G "$API/teams/audit-logs" \
  --data-urlencode "startTime=${TEST_DATE}T00:00:00${TZ_ISO}" \
  --data-urlencode "endTime=${TEST_DATE}T23:59:59${TZ_ISO}" \
  --data-urlencode "users=$EMAIL" -o "$F3" -w '%{http_code} %{time_total}')
check "3.3 audit-logs" "$F3" ${r}

# สรุปเฉพาะ user ที่ทดสอบ (daily-usage คืนข้อมูลทั้งทีม -> กรองก่อนแนบ Jira)
if command -v jq >/dev/null; then
  F1U="${PREFIX}-daily-usage-${EMAIL%%@*}.json"
  jq --arg e "$EMAIL" '[.data[]? | select(.email==$e)]' "$F1" > "$F1U" 2>/dev/null || true
  log "3.1 record ของ $EMAIL:"
  jq -r '.[] | "       date=\(.date) chatRequests=\(.chatRequests) cmdkUsages=\(.cmdkUsages) agentRequests=\(.agentRequests) mostUsedModel=\(.mostUsedModel)"' "$F1U" 2>/dev/null | tee -a "$LOG" || true
  [[ -s "$F1U" && "$(jq length "$F1U")" != "0" ]] || log "       (ไม่พบ record ของ $EMAIL)"
  log "3.2 usage events count: $(jq '(.usageEvents // .data // []) | length' "$F2" 2>/dev/null || echo n/a)"
  log "3.3 audit log count:    $(jq '(.events // .data // []) | length' "$F3" 2>/dev/null || echo n/a)"
else
  log "WARN: ไม่พบ jq ข้ามการตรวจ JSON/สรุป record"
fi

log "===== RESULT: PASS=$PASS FAIL=$FAIL ====="

# รวมไฟล์สำหรับแนบ Jira (ไม่รวม daily-usage ทั้งทีม)
BUNDLE="${PREFIX}-evidence-${RUN_ID}.tar.gz"
tar -czf "$BUNDLE" "$(basename "$LOG")" "$F2" "$F3" $(ls "${PREFIX}"-daily-usage-*.json 2>/dev/null || true)
log "Jira attachment: $OUT_DIR/$BUNDLE"
(( FAIL == 0 ))
