# Installing pack v3 (Windows PowerShell)

Install in layer order. Layers 1 and 2 can be used in any project right away.
Layers 3 to 6 are for personal projects, or for company projects **once
DevOps agrees**.

| Layer | Contents | Where it goes | Guide |
|---|---|---|---|
| 1. Agent | superpowers, ui-ux-pro-max, DESIGN.md, Modern Web Guidance, Playwright MCP, context-mode | laptop + repo | section A |
| 2. Security CI | gitleaks, semgrep, trivy, promptfoo, legacy-scan | repo (`ci/security.gitlab-ci.yml`) | section B |
| 3. Maintenance | Renovate | separate GitLab project + `renovate.json` in the repo | `renovate-runner/README.md` |
| 4. Staging tests | ZAP, nuclei, garak | repo (`ci/staging-tests.gitlab-ci.yml`) | `GUIDE.md` 5.1 |
| 5. Deploy | Dockerfile, nginx, Coolify/Dokploy | repo + Coolify/Dokploy panel | `GUIDE.md` 1.4, 5 |
| 6. Production | CrowdSec, Uptime Kuma, Langfuse | server | `server/README.md` |

## A. Layer 1: the agent on your laptop

Same as pack v1, plus Modern Web Guidance and without transitions.dev.
The rules live in `AGENTS.md`, which every agent reads. The commands below
are for Claude Code; for Codex, Cursor, GitHub Copilot, Gemini CLI, and
OpenCode, use the tables in [`AGENT-SUPPORT.md`](../AGENT-SUPPORT.md).

In Claude Code:

```
/plugin install superpowers@claude-plugins-official
/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
/plugin install ui-ux-pro-max@ui-ux-pro-max-skill
/plugin marketplace add GoogleChrome/modern-web-guidance
/plugin install modern-web-guidance@googlechrome
/reload-plugins
```

Modern Web Guidance needs **Node 22 or newer** on the laptop, because the
skill calls `npx modern-web-guidance` while the agent works. Check with
`node -v`. Use the `googlechrome` marketplace as above, not the copy in the
official Claude marketplace, because that copy lags behind. To always get
the latest version, turn on AutoUpdate for the `googlechrome` marketplace in
the `/plugin` menu.

Modern Web Guidance telemetry is turned off by the `.mwgrc` file in the
template (`"telemetry": false`). To turn it off for every project on the laptop:

```powershell
'{ "telemetry": false }' | Set-Content "$HOME\.mwgrc"
```

transitions.dev is no longer used in v3. Animations and transitions are
written with built-in browser features (CSS transitions, `@starting-style`,
View Transitions), which Modern Web Guidance already covers. If you
installed it from v1, remove it so the agent does not get two different
sets of advice.

Playwright MCP is configured for every agent (`.mcp.json` for Claude Code and
Copilot, `.cursor/mcp.json`, `.gemini/settings.json`, `.codex/config.toml`,
`opencode.json`). Approve or trust it the first time your agent opens the
folder. context-mode is optional (Claude Code commands shown):

```powershell
claude plugin marketplace add mksglu/context-mode
claude plugin install context-mode@context-mode
```

To use 100x instead of superpowers: follow pack v2's `INSTALL.md`,
then replace the "Work order" section of `AGENTS.md` with the v2 version.

## B. Copy the template into the repo

```powershell
powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name" -Agent codex,cursor
```

`-Agent` picks which agents get their config files: `claude`, `codex`,
`cursor`, `copilot`, `gemini`, `opencode`, or `all` (default). On macOS/Linux:
`bash install-pack.sh <project-folder> codex,cursor`.

The script never overwrites existing files and only adds `.gitignore` lines
that are missing. Merge skipped files by hand:

- **`.gitlab-ci.yml` already exists (company project):** do not overwrite
  it. Add only the parts that are allowed:

  ```yaml
  include:
    - local: ci/security.gitlab-ci.yml          # layer 2, safe to use
    # - local: ci/app.gitlab-ci.yml             # image build: ask DevOps
    # - local: ci/staging-tests.gitlab-ci.yml   # attacks on staging: DevOps approval
    # - local: ci/deploy.gitlab-ci.yml          # deploy: company repos use the DevOps pipeline
  ```

  Make sure `test` is in `stages:`.
- **`Dockerfile` already exists:** compare it with the pack's `Dockerfile`
  (non-root, multi-stage, pinned versions, healthcheck, `version.txt`).
  `health-check.sh` needs `/healthz` and `/version.txt`.
- **`AGENTS.md` or `CLAUDE.md` already exists:** paste the "Which advice
  wins when they conflict", "Work order", "Project rules", and "Release and
  production" sections into `AGENTS.md`, and keep the `@AGENTS.md` import line
  in `CLAUDE.md`.

Files you may need to adjust:

| File | What to adjust |
|---|---|
| `nginx/security-headers.conf` | `connect-src` in the CSP if the app calls more domains than `API_URL` |
| `Dockerfile` | `npm run build` and the `dist` folder if it is not Vite |
| `promptfooconfig.yaml` | fill in real test cases if there is an AI feature. Without an LLM API key in CI/CD Variables the job does not run |
| `security/garak-rest.json` | address and format of the AI chat endpoint |
| `renovate.json` | schedule and `timezone` (defaults: weekday nights and weekends, Asia/Jakarta) |
| `ci/security.gitlab-ci.yml` | `LEGACY_SCAN_PATH` if the web code is not in `src` |
| `AGENTS.md`, `DESIGN.md` | the example project rules (UI language, date and currency format, colors) |

### API address per environment

Staging and production run the same image, so the API address cannot be baked
in with `VITE_API_URL`: staging would then use the production API. Instead,
nginx serves `/config.js` with the `API_URL` of that environment. Your app
needs two changes:

1. In `index.html`, before the app's own script:

   ```html
   <script src="/config.js"></script>
   ```

2. Where the code reads the API address:

   ```js
   const API_URL = window.__APP_CONFIG__?.apiUrl || import.meta.env.VITE_API_URL || "";
   ```

   `VITE_API_URL` is only for local development (`.env`). In TypeScript, declare
   the type once: `declare global { interface Window { __APP_CONFIG__?: { apiUrl?: string } } }`.

If you use `vite-plugin-pwa`, keep the service worker from storing an old
address: add `globIgnores: ["**/config.js"]` and a `NetworkFirst` runtime cache
for `/config.js` to its `workbox` options.

## C. Try it on your laptop before pushing

```powershell
npx modern-web-guidance@1.0.5 legacy-scan src --telemetry=false   # legacy web patterns, advice only
docker build -t app:try --build-arg GIT_SHA=try .
$env:IMAGE="app:try"; $env:API_URL="https://api-staging.example.com"; docker compose up -d
curl.exe -I http://127.0.0.1:8080/              # security headers present
curl.exe http://127.0.0.1:8080/version.txt      # "try"
curl.exe http://127.0.0.1:8080/config.js        # the API_URL from above
docker compose down
```

## D. Next

Follow `GUIDE.md` from section 1 (set up the project) to 5 (release).
