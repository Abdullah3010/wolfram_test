#!/usr/bin/env python3
"""
Tiny local proxy + static server for wolfram_render.html.

Why this exists: the Wolfram Full Results API does NOT send CORS headers, so a
browser page can't call it directly. This server (a) serves the folder so you can
open wolfram_render.html, and (b) forwards /wa?... requests to the API, injecting
the AppID server-side (so the key never lives in the HTML).

Run:
    WOLFRAM_APP_ID=YOUR_APPID python3 wolfram_proxy.py
    # then open http://localhost:8770/wolfram_render.html

If WOLFRAM_APP_ID isn't set, the committed test key is used (test only).
"""

import http.server
import json
import os
import socketserver
import urllib.parse
import urllib.request

APPID = os.environ.get("WOLFRAM_APP_ID", "W6RK46AX2H")  # test key fallback
PORT = int(os.environ.get("PORT", "8770"))
API = "https://api.wolframalpha.com/v2/query"


class Handler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):  # noqa: N802
        if self.path.startswith("/wa?"):
            return self._proxy()
        return super().do_GET()

    def _proxy(self):
        qs = urllib.parse.urlparse(self.path).query
        # Forward every param except appid; force JSON; inject our AppID.
        pairs = [(k, v) for (k, v) in urllib.parse.parse_qsl(qs, keep_blank_values=True)
                 if k.lower() != "appid"]
        pairs.append(("output", "json"))
        pairs.append(("appid", APPID))
        url = f"{API}?{urllib.parse.urlencode(pairs)}"
        try:
            with urllib.request.urlopen(url, timeout=40) as resp:
                body = resp.read()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(body)
        except Exception as exc:  # noqa: BLE001
            self.send_response(502)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(json.dumps({"error": str(exc)}).encode())

    def log_message(self, *_):  # quieter console
        pass


if __name__ == "__main__":
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer(("", PORT), Handler) as httpd:
        print(f"Wolfram proxy → http://localhost:{PORT}/wolfram_render.html")
        print(f"(AppID: {'set via env' if 'WOLFRAM_APP_ID' in os.environ else 'test fallback'})")
        httpd.serve_forever()
