#!/usr/bin/env bash
# UI-login (real key events) + CDP confirm click + relay SSE capture.
set -u
mkdir -p out
echo "=== register fresh account (idempotent)"
curl -s -o out/register.json -w 'REGISTER_HTTP=%{http_code}\n' -X POST https://api.orcascan.com/users/ -H 'Content-Type: application/json' -d '{"email":"orca.004@psyclone.biz.id","password":"Orca9a7b3c1d2e4Xy!"}' || true
head -c 200 out/register.json 2>/dev/null; echo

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

echo "=== login via form.submit + api fallback"
python3 poc/cdp.py "$WS" poc/js/login6.js | tee out/login5.json
sleep 2
python3 poc/cdp.py "$WS" poc/js/init_state.js | tee out/state_after_login.json

echo "=== handle device-conflict dialog (Reconnect if present)"
python3 poc/cdp.py "$WS" poc/js/conflict5.js | tee out/conflict.json
XY=$(python3 -c "import json;d=json.loads(open('out/conflict.json').read().strip().splitlines()[-1]);print(d['x'],d['y']) if d.get('x') else None" 2>/dev/null)
echo "conflict_tap_xy=[$XY]"
[ -n "$XY" ] && adb shell input tap $XY
sleep 5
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

echo "=== click Confirm (real tap on coords)"
python3 poc/cdp.py "$WS" poc/js/confirm5.js | tee out/confirm.json
XY=$(python3 -c "import json;d=json.loads(open('out/confirm.json').read().strip().splitlines()[-1]);print(d['x'],d['y']) if d.get('x') else None" 2>/dev/null)
echo "confirm_tap_xy=[$XY]"
[ -n "$XY" ] && adb shell input tap $XY
sleep 10
python3 poc/cdp.py "$WS" poc/js/state.js | tee out/state_after_confirm.json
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
