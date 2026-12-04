#!/usr/bin/env python3
"""Minimal Chrome DevTools Protocol client: evaluate a JS file in a WebView page."""
import json
import sys

import websocket

ws_url = sys.argv[1]
js_file = sys.argv[2]
js = open(js_file, encoding="utf-8").read()

ws = websocket.create_connection(ws_url, timeout=30)


def send(i, method, params=None):
    ws.send(json.dumps({"id": i, "method": method, "params": params or {}}))
    while True:
        msg = json.loads(ws.recv())
        if msg.get("id") == i:
            return msg


send(1, "Runtime.enable")
r = send(2, "Runtime.evaluate", {
    "expression": js,
    "awaitPromise": True,
    "returnByValue": True,
    "userGesture": True,
})
res = r.get("result", {})
if "exceptionDetails" in res:
    print(json.dumps({"exception": str(res["exceptionDetails"])[:800]}))
else:
    val = res.get("result", {}).get("value")
    print(json.dumps(val, ensure_ascii=False))
