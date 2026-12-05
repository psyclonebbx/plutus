#!/usr/bin/env python3
"""CDP eval with Network event capture (for diagnosing fetch failures)."""
import json
import sys
import time

import websocket

ws_url = sys.argv[1]
js_file = sys.argv[2]
dur = int(sys.argv[3]) if len(sys.argv) > 3 else 12
js = open(js_file, encoding="utf-8").read()

ws = websocket.create_connection(ws_url, timeout=30)


def send(i, method, params=None):
    ws.send(json.dumps({"id": i, "method": method, "params": params or {}}))
    while True:
        msg = json.loads(ws.recv())
        if msg.get("id") == i:
            return msg


send(1, "Runtime.enable")
send(2, "Network.enable")
r = send(3, "Runtime.evaluate", {
    "expression": js,
    "awaitPromise": True,
    "returnByValue": True,
    "userGesture": True,
})
res = r.get("result", {})
if "exceptionDetails" in res:
    print(json.dumps({"exception": str(res["exceptionDetails"])[:500]}))
else:
    print(json.dumps(res.get("result", {}).get("value"), ensure_ascii=False))

ws.settimeout(3)
end = time.time() + dur
while time.time() < end:
    try:
        msg = json.loads(ws.recv())
    except Exception:
        continue
    m = msg.get("method")
    if m not in ("Network.requestWillBeSent", "Network.responseReceived", "Network.loadingFailed"):
        continue
    p = msg.get("params", {})
    url = (p.get("request", {}) or {}).get("url") or (p.get("response", {}) or {}).get("url") or ""
    if "relay.orcascan.com" in url or p.get("errorText"):
        print(json.dumps({
            "event": m,
            "url": url[:120],
            "error": p.get("errorText"),
            "blocked": p.get("blockedReason"),
            "status": (p.get("response", {}) or {}).get("status"),
        }))
