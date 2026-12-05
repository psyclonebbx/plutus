#!/usr/bin/env python3
"""CDP eval with Network + console capture (diagnose fetch failures)."""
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
send(4, "Log.enable")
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

ws.settimeout(2)
end = time.time() + dur
while time.time() < end:
    try:
        msg = json.loads(ws.recv())
    except Exception:
        continue
    m = msg.get("method")
    p = msg.get("params", {}) or {}
    if m == "Log.entryAdded":
        e = p.get("entry", {}) or {}
        print(json.dumps({"log": (e.get("text") or "")[:300], "level": e.get("level")}))
        continue
    if m == "Runtime.consoleAPICalled":
        try:
            txt = " ".join(str(a.get("value", a.get("description", ""))) for a in p.get("args", []))
        except Exception:
            txt = str(p)[:200]
        print(json.dumps({"console": txt[:300], "type": p.get("type")}))
    elif m == "Network.requestWillBeSent":
        req = p.get("request", {}) or {}
        url = req.get("url", "")
        if "relay" in url:
            print(json.dumps({"req": req.get("method"), "url": url[:100]}))
    elif m == "Network.responseReceived":
        resp = p.get("response", {}) or {}
        url = resp.get("url", "")
        if "relay" in url:
            print(json.dumps({"resp": resp.get("status"), "url": url[:100], "acao": (resp.get("headers", {}) or {}).get("access-control-allow-origin")}))
    elif m == "Network.loadingFailed":
        url = p.get("url", "")
        if "relay" in url or p.get("errorText"):
            print(json.dumps({"fail": p.get("errorText"), "url": url[:100], "blocked": p.get("blockedReason")}))
