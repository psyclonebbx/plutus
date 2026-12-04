#!/usr/bin/env bash
# Orca Scan mobile deeplink PoC driver — runs inside an Android emulator on a GitHub runner.
# Usage: bash poc/mobile_poc.sh <mode>   mode: connect | debug | screens
set -u
MODE="${1:-connect}"
mkdir -p out
log() { echo "[poc] $*"; }

log "install + launch"
adb install -r apk/app.apk
adb shell am start -W -n com.orcascan.bulkbarcodescanner/com.orcascan.bulkbarcodescanner.MainActivity
sleep 12

log "login"
adb shell input tap 540 1040
sleep 3
adb shell input tap 540 916
sleep 1
adb shell input text "orca.001@psyclone.biz.id"
sleep 1
adb shell input keyevent 61
sleep 1
adb shell input text "Orca785f55a96a51Xy9!"
sleep 1
adb shell input keyevent 66
sleep 12
adb shell screencap -p /sdcard/50.png
adb pull /sdcard/50.png out/50_after_login.png || true

if [ "$MODE" = "screens" ]; then
  adb shell screencap -p /sdcard/51.png
  adb pull /sdcard/51.png out/51_screen.png || true
  exit 0
fi

log "open relay SSE and poll for sid"
nohup curl -sN --max-time 240 https://relay.orcascan.com/connect > out/sse.txt 2>&1 &
SID=""
i=0
while [ "$i" -lt 40 ]; do
  i=$((i+1))
  sleep 1
  SID=$(grep -o '"_sid":"[^"]*"' out/sse.txt 2>/dev/null | head -1 | cut -d'"' -f4 || true)
  if [ -n "$SID" ]; then break; fi
done
log "SID=[$SID]"
echo "$SID" > out/sid.txt
if [ -z "$SID" ]; then log "no sid"; cat out/sse.txt; exit 1; fi

if [ "$MODE" = "connect" ]; then
  log "cold-start deeplink orcascan://connect?sid=$SID"
  adb shell am force-stop com.orcascan.bulkbarcodescanner
  sleep 2
  adb shell am start -W -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "orcascan://connect?sid=$SID"
  for t in 5 10 15; do
    sleep 5
    adb shell screencap -p /sdcard/d$t.png
    adb pull /sdcard/d$t.png out/6${t}_dialog.png || true
  done
  adb shell uiautomator dump /sdcard/uid.xml
  adb pull /sdcard/uid.xml out/uid.xml || true
  adb shell dumpsys window | grep -E 'mCurrentFocus' || true
  sleep 10
  log "SSE content follows"
  cat out/sse.txt || true
  exit 0
fi

if [ "$MODE" = "debug" ]; then
  log "cold-start deeplink orcascan://debug?api=..."
  adb shell am force-stop com.orcascan.bulkbarcodescanner
  sleep 2
  adb shell am start -W -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "orcascan://debug?api=https://example.com/"
  for t in 5 10 15; do
    sleep 5
    adb shell screencap -p /sdcard/e$t.png
    adb pull /sdcard/e$t.png out/7${t}_debug.png || true
  done
  adb shell uiautomator dump /sdcard/uie.xml
  adb pull /sdcard/uie.xml out/uie.xml || true
  adb shell dumpsys window | grep -E 'mCurrentFocus' || true
  exit 0
fi
