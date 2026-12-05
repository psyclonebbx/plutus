#!/usr/bin/env bash
# UI-login (real key events) + CDP confirm click + relay SSE capture.
set -u
mkdir -p out
echo "=== register fresh account (idempotent)"
curl -s -o out/register.json -w 'REGISTER_HTTP=%{http_code}\n' -X POST https://api.orcascan.com/users/ -H 'Content-Type: application/json' -d '{"email":"orca.005@psyclone.biz.id","password":"Orca5f8e2d9c1b3Xy!"}' || true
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

if echo "$S" | grep -q 'Unable To Connect'; then
  echo "offline flake - restarting app"
  adb shell am force-stop com.orcascan.bulkbarcodescanner
  sleep 3
  adb shell am start -W -n com.orcascan.bulkbarcodescanner/com.orcascan.bulkbarcodescanner.MainActivity
  sleep 15
  PID=$(adb shell pidof com.orcascan.bulkbarcodescanner | tr -d '\r')
  adb forward tcp:9222 localabstract:webview_devtools_remote_$PID
  for i in $(seq 1 20); do
    S=$(python3 poc/cdp.py "$WS" poc/js/init_state.js 2>/dev/null | tail -1)
    echo "$S" | grep -q '"hasContinue":true' && break
    sleep 3
  done
fi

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

echo "=== dispatch Reconnect (dialog event)"
python3 poc/cdp.py "$WS" poc/js/conflict6.js | tee out/conflict.json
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

echo "=== relay probes"
curl -s -o /dev/null -w 'RELAY_SEND_HTTP=%{http_code}\n' -X POST "https://relay.orcascan.com/send/$SID" -H 'Content-Type: application/json' -H 'Origin: https://localhost' -d '{"eventName":"relay:test","data":{"token":"selftest"}}'
curl -s -o out/preflight.txt -w 'PREFLIGHT_HTTP=%{http_code}\n' -X OPTIONS "https://relay.orcascan.com/send/$SID" -H 'Origin: https://localhost' -H 'Access-Control-Request-Method: POST' -H 'Access-Control-Request-Headers: content-type,authorization'
head -c 400 out/preflight.txt; echo
curl -s -D out/post_headers.txt -o out/post_body.txt -w 'RELAY_SEND2_HTTP=%{http_code}\n' -X POST "https://relay.orcascan.com/send/$SID" -H 'Content-Type: application/json' -H 'Origin: https://localhost' -d '{"eventName":"relay:test2","data":{"token":"selftest2"}}'
grep -i 'access-control' out/post_headers.txt || true
curl -s -D out/preflight2_headers.txt -o /dev/null -w 'PREFLIGHT2_HTTP=%{http_code}\n' -X OPTIONS "https://relay.orcascan.com/send/$SID" -H 'Origin: https://localhost' -H 'Access-Control-Request-Method: POST' -H 'Access-Control-Request-Headers: content-type,authorization,x-requested-with,x-device-id,x-requested-by,x-api-version,x-app-version,x-lang,x-notification'
grep -i 'access-control' out/preflight2_headers.txt || true
sleep 2
echo "sse_selftest=$(grep -c 'selftest' out/sse.txt 2>/dev/null || true)"
[ -z "$SID" ] && { echo NO_SID; cat out/sse.txt; exit 1; }

echo "=== deep link"
adb shell am start -W -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "orcascan://connect?sid=$SID"
sleep 4
curl -s http://127.0.0.1:9222/json > out/ws2.json 2>/dev/null || true
WS2=$(python3 -c "import json;d=json.load(open('out/ws2.json'));u=[p.get('webSocketDebuggerUrl','') for p in d if 'index.html' in p.get('url','')];print(u[0] if u else '')" 2>/dev/null)
[ -n "$WS2" ] && WS="$WS2"
python3 poc/cdp.py "$WS" poc/js/state.js | tee out/state_after_deeplink.json

echo "=== dispatch Confirm (dialog event)"
python3 poc/cdp.py "$WS" poc/js/confirm6.js | tee out/confirm.json
sleep 10
python3 poc/cdp.py "$WS" poc/js/state.js | tee out/state_after_confirm.json

echo "=== direct app.request relay test"
cat > out/diag7_relay.js <<EOF
(async () => {
  const sid = '$SID';
  const h = {
    'x-requested-with': 'XMLHttpRequest',
    'x-device-id': (app.deviceInfo && app.deviceInfo.deviceId) || 'unknown',
    'x-requested-by': 'mobile',
    'x-api-version': '2.0.0',
    'x-app-version': app.fullVersion || app.version || 'x',
    'content-type': 'application/json',
    'accept': 'application/json',
    'Authorization': 'Bearer ' + app.authToken
  };
  try {
    const r = await fetch('https://relay.orcascan.com/send/' + sid, {method: 'POST', mode: 'cors', redirect: 'follow', headers: h, body: JSON.stringify({eventName: 'relay:login', data: {token: app.authToken}})});
    return {ok: true, status: r.status};
  } catch (e) {
    return {ok: false, err: String(e).slice(0, 200)};
  }
})()
EOF
(async () => {
  const sid = '$SID';
  const r = app.apiData['relay-send'] || {};
  const info = {href: r.href || null, sid};
  try {
    const res = await app.request(r.href + '/' + sid, 'POST', {eventName: 'relay:login', data: {token: app.authToken}}, 'json');
    return {info, ok: true, res: JSON.stringify(res).slice(0, 160)};
  } catch (e) {
    return {info, ok: false, err: String(e).slice(0, 200), msg: (e && e.message) || null};
  }
})()
EOF
python3 poc/cdp.py "$WS" out/diag7_relay.js | tee out/diag7.json
sleep 5
echo "sse_has_relay_login=$(grep -c 'relay:login' out/sse.txt 2>/dev/null || true)"

echo "===== SSE ====="
cat out/sse.txt
echo "===== END SSE ====="
TOKEN=$(grep -o '"token":"[^"]*"' out/sse.txt | head -1 | cut -d'"' -f4)
echo "TOKEN_LEN=${#TOKEN}"
if [ -n "$TOKEN" ]; then
  CODE=$(curl -s -o out/api_users.json -w '%{http_code}' -H "Authorization: Bearer $TOKEN" https://api.orcascan.com/sheets/)
  echo "TOKEN_API_CHECK=$CODE"
  head -c 300 out/api_users.json; echo
fi
adb logcat -d -t 400 > out/logcat.txt 2>/dev/null || true
