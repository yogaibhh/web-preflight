#!/usr/bin/env bash
# Bikin ulang proyek contoh yang SENGAJA rawan, untuk menguji paket keamanan.
# Token di dalamnya dibuat acak saat skrip jalan (palsu, tidak berlaku di mana pun).
# Jalankan di Linux, WSL, atau Git Bash:  bash uji/buat-contoh.sh /tmp/contoh-app
set -euo pipefail
TUJUAN="${1:-./contoh-app}"
PAKET="$(cd "$(dirname "$0")/.." && pwd)/template"
mkdir -p "$TUJUAN/src" "$TUJUAN/api"; cd "$TUJUAN"
acak() { python3 -c "import secrets,string;print(''.join(secrets.choice(string.ascii_letters+string.digits) for _ in range($1)))"; }

cat > package.json <<'J'
{ "name": "contoh-app-uji", "private": true, "version": "0.0.1", "type": "module",
  "dependencies": { "axios": "0.21.1", "lodash": "4.17.15", "react": "18.3.1", "react-dom": "18.3.1" } }
J
npm install --package-lock-only --ignore-scripts --no-audit --no-fund >/dev/null
cat > src/App.jsx <<'J'
import _ from "lodash";
export default function App() {
  const pesan = new URLSearchParams(window.location.search).get("pesan");
  return (<div>
    <div dangerouslySetInnerHTML={{ __html: pesan }} />
    <button onClick={() => eval(pesan)}>Jalankan</button>
    <p>{_.capitalize("contoh")}</p>
  </div>);
}
J
cat > api/app.py <<'J'
import sqlite3, subprocess
from flask import Flask, request
app = Flask(__name__)
@app.route("/cari")
def cari():
    cur = sqlite3.connect("data.db").cursor()
    cur.execute("SELECT * FROM warga WHERE nama = '%s'" % request.args.get("nama", ""))
    return str(cur.fetchall())
@app.route("/ping")
def ping():
    return subprocess.check_output("ping -c 1 " + request.args.get("host", ""), shell=True)
if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0")
J
printf 'flask==0.12.2\nrequests==2.19.1\nPyYAML==5.3\n' > api/requirements.txt
printf 'FROM node:latest\nWORKDIR /app\nCOPY . .\nRUN npm install\nCMD ["npm","run","dev"]\n' > Dockerfile

cp -r "$PAKET/ci" "$PAKET/.gitlab-ci.yml" "$PAKET/.gitleaks.toml" "$PAKET/.semgrepignore" "$PAKET/.trivyignore" .
cp "$PAKET/.gitignore.tambahan" .gitignore

git init -q -b main
git -c user.email=uji@contoh.invalid -c user.name=uji add -A
printf 'GITLAB_TOKEN=glpat-%s\n' "$(acak 20)" > .env.production
git add -f .env.production
git -c user.email=uji@contoh.invalid -c user.name=uji commit -qm "awal (berisi token palsu)"
git rm -q --cached .env.production; rm .env.production
git -c user.email=uji@contoh.invalid -c user.name=uji commit -qm "hapus token dari repo"
git checkout -qb fitur
printf 'export const STRIPE_KEY = "sk_live_%s";\n' "$(acak 24)" > src/config.js
git add -A; git -c user.email=uji@contoh.invalid -c user.name=uji commit -qm "fitur: config"
git checkout -q main
echo "Proyek contoh siap di $TUJUAN (branch main dan fitur)."
