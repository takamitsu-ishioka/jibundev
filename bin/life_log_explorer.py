# LifeLogExplorer のサーバー。life_log_explorer.sh から呼ばれる。説明もそちらにある。
import http.server
import json
import os
import subprocess
import sys

LOG, PERSON, PORT = sys.argv[1], sys.argv[2], int(sys.argv[3])
HERE = os.path.dirname(os.path.abspath(__file__))
FILES = {"/": ("life_log_explorer.html", "text/html"), "/life_log_view.js": ("life_log_view.js", "text/javascript")}


def read():
    if not os.path.exists(LOG):
        return []
    with open(LOG, "rb") as f:
        done = subprocess.run([os.path.join(HERE, "life_log_print.sh"), "json"], stdin=f, capture_output=True, timeout=20)
    if done.returncode:
        raise RuntimeError("記録を読めませんでした: " + done.stderr.decode("utf-8", "replace").splitlines()[0])
    return json.loads(done.stdout)


def write(events):
    """画面から来るのは、ヒトの判断と、ヒトが足した候補だけ。判断した人と時刻は、ここで書く"""
    if not isinstance(events, list) or not 1 <= len(events) <= 20 or not all(isinstance(e, dict) and e.get("op") in ("add", "status", "break", "undo") for e in events):
        raise ValueError("書き足せない内容です")
    for e in events:
        for k in ("ts", "by", "entrusted_by"):
            e.pop(k, None)
        if e["op"] != "add":
            e["by"] = PERSON
    lines = "".join(json.dumps(e, ensure_ascii=False) + "\n" for e in events)
    done = subprocess.run([os.path.join(HERE, "life_log_append.sh"), LOG], input=lines.encode(), capture_output=True, timeout=20)
    if done.returncode:
        raise RuntimeError("書き足せませんでした。何も変わっていません: " + done.stderr.decode("utf-8", "replace").splitlines()[1])


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, code, body, kind="application/json"):
        data = body if isinstance(body, bytes) else json.dumps(body, ensure_ascii=False).encode()
        self.send_response(code)
        for k, v in (("Content-Type", kind + "; charset=utf-8"), ("Content-Length", str(len(data))), ("Cache-Control", "no-store"), ("X-Content-Type-Options", "nosniff"),
                     ("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; script-src 'self' 'unsafe-inline'; connect-src 'self'; frame-ancestors 'none'")):
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(data)

    def ours(self):
        """同じブラウザーで開いている、ほかのページからの要求を断る"""
        hosts, origin = (f"127.0.0.1:{PORT}", f"localhost:{PORT}"), self.headers.get("Origin")
        ok = self.headers.get("Host") in hosts and (origin is None or origin in ["http://" + h for h in hosts])
        ok = ok and (self.command != "POST" or self.headers.get("Content-Type") == "application/json")
        if not ok:
            self.reply(403, {"error": "forbidden"})
        return ok

    def do_GET(self):
        if not self.ours():
            return
        try:
            if self.path in FILES:
                with open(os.path.join(HERE, FILES[self.path][0]), "rb") as f:
                    self.reply(200, f.read(), FILES[self.path][1])
            elif self.path == "/api/who":
                self.reply(200, {"log": LOG, "person": PERSON})
            elif self.path == "/api/log":
                self.reply(200, read())
            else:
                self.reply(404, {"error": "not found"})
        except (OSError, RuntimeError, ValueError, subprocess.TimeoutExpired) as e:
            self.reply(500, {"error": str(e)})

    def do_POST(self):
        if not self.ours():
            return
        try:
            size = int(self.headers.get("Content-Length", 0))
            if self.path != "/api/log" or not 0 < size <= 60000:
                self.close_connection = True
                return self.reply(400, {"error": "書き足せない内容です"})
            write(json.loads(self.rfile.read(size))["events"])
            self.reply(200, read())
        except (KeyError, TypeError, ValueError) as e:
            self.reply(400, {"error": str(e)})
        except (OSError, RuntimeError, subprocess.TimeoutExpired) as e:
            self.reply(500, {"error": str(e)})


http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
