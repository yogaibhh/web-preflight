# Mock Coolify/Dokploy API for testing deploy.sh locally (port 18099).
import json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
LOG = open('request-log.jsonl', 'a')
class H(BaseHTTPRequestHandler):
    def _h(self):
        n = int(self.headers.get('Content-Length') or 0)
        body = self.rfile.read(n).decode() if n else ''
        auth = self.headers.get('Authorization') or self.headers.get('x-api-key') or ''
        LOG.write(json.dumps({'method': self.command, 'path': self.path, 'auth_ok': auth in ('Bearer fake-coolify-token', 'fake-dokploy-key'), 'body': body}) + '\n'); LOG.flush()
        if not auth: self.send_response(401); self.end_headers(); self.wfile.write(b'{"message":"Unauthenticated"}'); return
        self.send_response(200); self.send_header('Content-Type', 'application/json'); self.end_headers(); self.wfile.write(b'{"ok":true}')
    do_GET = do_POST = do_PATCH = _h
    def log_message(self, *a): pass
HTTPServer(('127.0.0.1', 18099), H).serve_forever()
