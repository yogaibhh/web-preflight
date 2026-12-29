# A stand-in for Coolify and Dokploy that really runs the image it is told to deploy.
#   python3 tests/fake-deploy-server.py <port>
#
# The answers follow Coolify's source (v4.7.13): a wrong token is a 401, an unknown app
# a 404, and two problems still answer 200:
#   - without force=true the request is skipped while an older deployment is running.
#     Here one is always running, so a pipeline that forgets force never gets through.
#   - an app the token may not deploy gets a message without a deployment_uuid.
import json, shutil, subprocess, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

APPS = {"app-staging": 18081, "app-production": 18082, "app-locked": None}  # app id: port it is served on
IMAGES = {}
DOCKER = shutil.which("docker")


def deploy(app):
    subprocess.run([DOCKER, "rm", "-f", app], capture_output=True)
    run = subprocess.run([DOCKER, "run", "-d", "--pull", "always", "--name", app,
                          "-p", f"127.0.0.1:{APPS[app]}:8080", IMAGES[app]], capture_output=True, text=True)
    print("deploy", app, IMAGES[app], "ok" if run.returncode == 0 else run.stderr, flush=True)


class Handler(BaseHTTPRequestHandler):
    def answer(self, code, data):
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps(data).encode())

    def handle_call(self):
        url = urlparse(self.path)
        query = {k: v[0] for k, v in parse_qs(url.query).items()}
        length = int(self.headers.get("Content-Length") or 0)
        body = json.loads(self.rfile.read(length) or "{}") if length else {}
        call = (self.command, url.path)

        if url.path.startswith("/api/v1/"):
            if self.headers.get("Authorization") != "Bearer 1|coolify-test-token":
                return self.answer(401, {"message": "Unauthenticated."})
            app = query.get("uuid") or url.path.rsplit("/", 1)[-1]
            if app not in APPS:
                return self.answer(404, {"message": "Application not found"})
            if call == ("PATCH", f"/api/v1/applications/{app}"):
                IMAGES[app] = f'{body["docker_registry_image_name"]}:{body["docker_registry_image_tag"]}'
                return self.answer(200, {"uuid": app})
            if call == ("POST", "/api/v1/deploy"):
                if APPS[app] is None:
                    return self.answer(200, {"deployments": [{"message": "Unauthorized to deploy this application.", "resource_uuid": app}]})
                message = "Deployment already queued for this commit."
                if query.get("force") == "true":
                    message = "Application deployment queued."
                    deploy(app)
                return self.answer(200, {"deployments": [{"message": message, "resource_uuid": app, "deployment_uuid": "d1"}]})
        elif url.path.startswith("/api/application."):
            if self.headers.get("x-api-key") != "dokploy-test-key":
                return self.answer(401, {"message": "Unauthorized"})
            app = body.get("applicationId")
            if app not in APPS:
                return self.answer(404, {"message": "Application not found"})
            if call == ("POST", "/api/application.update"):
                IMAGES[app] = body["dockerImage"]
                return self.answer(200, True)
            if call == ("POST", "/api/application.deploy"):
                deploy(app)
                return self.answer(200, True)
        self.answer(404, {"message": "Not found."})

    do_GET = do_POST = do_PATCH = handle_call

    def log_message(self, *args):
        pass


HTTPServer(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
