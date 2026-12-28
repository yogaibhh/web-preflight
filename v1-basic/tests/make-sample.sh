#!/usr/bin/env bash
# Rebuild a DELIBERATELY vulnerable sample project for testing the security pack.
# Tokens inside are generated randomly when the script runs (fake, valid nowhere).
# Run on Linux, WSL, or Git Bash:  bash tests/make-sample.sh /tmp/sample-app
set -euo pipefail
TARGET="${1:-./sample-app}"
PACK="$(cd "$(dirname "$0")/.." && pwd)/template"
mkdir -p "$TARGET/src" "$TARGET/api"; cd "$TARGET"
rnd() { python3 -c "import secrets,string;print(''.join(secrets.choice(string.ascii_letters+string.digits) for _ in range($1)))"; }

cat > package.json <<'J'
{ "name": "sample-app-test", "private": true, "version": "0.0.1", "type": "module",
  "dependencies": { "axios": "0.21.1", "lodash": "4.17.15", "react": "18.3.1", "react-dom": "18.3.1" } }
J
npm install --package-lock-only --ignore-scripts --no-audit --no-fund >/dev/null
cat > src/App.jsx <<'J'
import _ from "lodash";
export default function App() {
  const message = new URLSearchParams(window.location.search).get("message");
  return (<div>
    <div dangerouslySetInnerHTML={{ __html: message }} />
    <button onClick={() => eval(message)}>Run</button>
    <p>{_.capitalize("sample")}</p>
  </div>);
}
J
cat > api/app.py <<'J'
import sqlite3, subprocess
from flask import Flask, request
app = Flask(__name__)
@app.route("/search")
def search():
    cur = sqlite3.connect("data.db").cursor()
    cur.execute("SELECT * FROM residents WHERE name = '%s'" % request.args.get("name", ""))
    return str(cur.fetchall())
@app.route("/ping")
def ping():
    return subprocess.check_output("ping -c 1 " + request.args.get("host", ""), shell=True)
if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0")
J
printf 'flask==0.12.2\nrequests==2.19.1\nPyYAML==5.3\n' > api/requirements.txt
printf 'FROM node:latest\nWORKDIR /app\nCOPY . .\nRUN npm install\nCMD ["npm","run","dev"]\n' > Dockerfile

cp -R "$PACK/ci" "$PACK/.gitlab-ci.yml" "$PACK/.gitleaks.toml" "$PACK/.semgrepignore" "$PACK/.trivyignore" .
cp "$PACK/.gitignore.additions" .gitignore

git init -q -b main
git -c user.email=test@example.invalid -c user.name=test add -A
printf 'GITLAB_TOKEN=glpat-%s\n' "$(rnd 20)" > .env.production
git add -f .env.production
git -c user.email=test@example.invalid -c user.name=test commit -qm "initial (contains a fake token)"
git rm -q --cached .env.production; rm .env.production
git -c user.email=test@example.invalid -c user.name=test commit -qm "remove token from repo"
git checkout -qb feature
printf 'export const STRIPE_KEY = "sk_live_%s";\n' "$(rnd 24)" > src/config.js
git add -A; git -c user.email=test@example.invalid -c user.name=test commit -qm "feature: config"
git checkout -q main
echo "Sample project ready in $TARGET (branches main and feature)."
