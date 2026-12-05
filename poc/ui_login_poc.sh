#!/usr/bin/env bash
# UI-login (real key events) + CDP confirm click + relay SSE capture.
set -u
mkdir -p out
echo "=== install patched apk"
adb uninstall com.orcascan.bulkbarcodescanner >/dev/null 2>&1 || true
adb install -r apk/app-debug.apk
adb shell am start -W -n com.orcascan.bulkbarcodescanner/com.orcascan.bulkbarcodescanner.MainActivity
sleep 10

PID=$(adb shell pidof com.orcascan.bulkbarcodescanner | tr -d '\r')
echo "pid=$PID"
[ -z "$PID" ] && { echo NO_PID; exit 1; }
adb forward tcp:9222 localabstract:webview_devtools_remote_"$PID"

WS=""
for i in $(seq 1 30); do
  sleep 2
  curl -s http://127.0.0.1:9222/json > out/ws.json 2>/dev/null || true
  WS=$(python3 -c "import json;d=json.load(open('out/ws.json'));u=[p.get('webSocketDebuggerUrl','') for p in d if 'index.html' in p.get('url','')];print(u[0] if u else '')" 2>/dev/null)
  [ -n "$WS" ] && break
done
echo "ws=[$WS]"
[ -z "$WS" ] && { echo NO_WS; cat out/ws.json 2>/dev/null; exit 1; }
echo "$WS" > out/ws_url.txt

echo "=== wait DOM (Continue button)"
for i in $(seq 1 50); do
  S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js 2>/dev/null | tail -1)
  echo "st$i: $S"
  echo "$S" | grep -q '"hasContinue":true' && break
  sleep 3
done

echo "=== click Continue with email"
python3 poc/cdp.py "$WS" poc/js/click_continue.js
for i in $(seq 1 20); do
  S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js 2>/dev/null | tail -1)
  echo "$S" | grep -q '"hasForm":true' && { echo "form ready"; break; }
  sleep 1
done

echo "=== fill email (tap + focus + type, with retries)"
for a in 1 2 3; do
  python3 poc/cdp.py "$WS" poc/js/focus_email.js >/dev/null 2>&1
  adb shell input tap 540 916
  sleep 1
  adb shell input text "orca.001@psyclone.biz.id"
  sleep 1
  S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js | tail -1)
  echo "email_try$a: $S"
  echo "$S" | grep -q 'orca.001@psyclone.biz.id' && break
done

echo "=== fill password (tap + focus + type, with retries)"
for a in 1 2 3; do
  python3 poc/cdp.py "$WS" poc/js/focus_password.js >/dev/null 2>&1
  adb shell input tap 540 1062
  sleep 1
  adb shell input text "Orca785f55a96a51Xy9!"
  sleep 1
  S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js | tail -1)
  echo "pass_try$a: ${S:0:400}"
  echo "$S" | grep -q 'Orca785f55a96a51Xy9!' && break
done
S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js | tail -1)
echo "filled: $S"

echo "=== submit (Enter)"
adb shell input keyevent 66
sleep 8
S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js | tail -1)
echo "after_enter: $S"
if ! echo "$S" | grep -q '"token":"'; then
  echo "=== fallback: click Login"
  python3 poc/cdp.py "$WS" poc/js/click_login.js
  sleep 8
  S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js | tail -1)
  echo "after_click: $S"
fi
echo "$S" > out/state_after_login.json

echo "=== handle device-conflict dialog (Reconnect if present)"
python3 poc/cdp.py "$WS" poc/js/handle_conflict.js | tee out/conflict.json
sleep 4
python3 poc/cdp.py "$WS" poc/js/state.js | tee out/state_after_conflict.json

echo "=== relay SSE"
nohup curl -sN --max-time 200 https://relay.orcascan.com/connect > out/sse.txt 2>&1 &
SID=""
i=0
while [ "$i" -lt 40 ]; do
  i=$((i+1)); sleep 1
  SID=$(grep -o '"_sid":"[^"]*"' out/sse.txt 2>/dev/null | head -1 | cut -d'"' -f4 || true)
  [ -n "$SID" ] && break
done
echo "SID=[$SID]"
echo "$SID" > out/sid.txt
[ -z "$SID" ] && { echo NO_SID; cat out/sse.txt; exit 1; }

echo "=== deep link"
adb shell am start -W -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "orcascan://connect?sid=$SID"
sleep 4
curl -s http://127.0.0.1:9222/json > out/ws2.json 2>/dev/null || true
WS2=$(python3 -c "import json;d=json.load(open('out/ws2.json'));u=[p.get('webSocketDebuggerUrl','') for p in d if 'index.html' in p.get('url','')];print(u[0] if u else '')" 2>/dev/null)
[ -n "$WS2" ] && WS="$WS2"
python3 poc/cdp.py "$WS" poc/js/state.js | tee out/state_after_deeplink.json

echo "=== click Confirm"
python3 poc/cdp.py "$WS" poc/js/confirm3.js | tee out/confirm.json
sleep 8
echo "===== SSE ====="
cat out/sse.txt
echo "===== END SSE ====="
TOKEN=$(grep -o '"token":"[^"]*"' out/sse.txt | head -1 | cut -d'"' -f4)
echo "TOKEN_LEN=${#TOKEN}"
if [ -n "$TOKEN" ]; then
  CODE=$(curl -s -o out/api_users.json -w '%{http_code}' -H "Authorization: Bearer $TOKEN" https://api.orcascan.com/users/6b12fe64becd4b68141a4009)
  echo "TOKEN_API_CHECK=$CODE"
  head -c 300 out/api_users.json; echo
fi
adb logcat -d -t 400 > out/logcat.txt 2>/dev/null || true
