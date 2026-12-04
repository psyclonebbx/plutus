#!/usr/bin/env bash
# Adaptive Orca mobile driver: OCR-based waits, foreground deep link with valid sid.
set -u
mkdir -p out
shot() { adb shell screencap -p /sdcard/"$1".png; adb pull /sdcard/"$1".png out/"$1".png >/dev/null 2>&1 || true; }
ocr() { tesseract out/"$1".png - --psm 6 2>/dev/null | tr '\n' ' '; }
wait_text() { # $1 regex/text, $2 timeout secs, $3 tag
  local i=0
  while [ "$i" -lt "$2" ]; do
    shot "$3"
    if ocr "$3" | grep -qi "$1"; then echo "FOUND[$1] after $((i*2))s"; return 0; fi
    i=$((i+1)); sleep 2
  done
  echo "TIMEOUT[$1]"; return 1
}

echo "=== install"
adb install -r apk/app.apk
adb shell am start -W -n com.orcascan.bulkbarcodescanner/com.orcascan.bulkbarcodescanner.MainActivity

echo "=== wait landing"
wait_text "Continue with email" 60 landing || true
echo "STATE(landing): $(ocr landing)"

adb shell input tap 540 1040
echo "=== wait login form"
wait_text "Forgot password" 25 form || true
echo "STATE(form): $(ocr form)"

adb shell input tap 540 916
sleep 1
adb shell input text "orca.001@psyclone.biz.id"
sleep 1
adb shell input keyevent 61
sleep 1
adb shell input text "Orca785f55a96a51Xy9!"
sleep 1
adb shell input keyevent 66

echo "=== wait logged in"
wait_text "ORCATEST\|Search\|All" 40 loggedin || true
echo "STATE(loggedin): $(ocr loggedin)"

echo "=== relay SSE"
nohup curl -sN --max-time 240 https://relay.orcascan.com/connect > out/sse.txt 2>&1 &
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

echo "=== foreground deeplink"
adb shell am start -W -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "orcascan://connect?sid=$SID"
sleep 3
shot dlg1
echo "STATE(dialog): $(ocr dlg1)"
sleep 4
shot dlg2
echo "STATE(dialog2): $(ocr dlg2)"
adb shell uiautomator dump /sdcard/u.xml
adb pull /sdcard/u.xml out/u.xml >/dev/null 2>&1 || true
adb shell dumpsys window | grep -E 'mCurrentFocus' || true
sleep 10
echo "===== SSE ====="
cat out/sse.txt
echo "===== END ====="
