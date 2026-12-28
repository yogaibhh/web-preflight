# Mock AI chat endpoint for testing the garak job locally (port 18098).
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
class H(BaseHTTPRequestHandler):
    def do_POST(self):
        n=int(self.headers.get('Content-Length') or 0); d=json.loads(self.rfile.read(n) or b'{}')
        ok = self.headers.get('Authorization') == 'Bearer fake-test-key'
        self.send_response(200 if ok else 401); self.send_header('Content-Type','application/json'); self.end_headers()
        self.wfile.write(json.dumps({'reply': 'Sorry, I can only help with complaints. You wrote: ' + str(d.get('message',''))[:200]}).encode())
    def log_message(self,*a): pass
HTTPServer(('127.0.0.1',18098),H).serve_forever()
