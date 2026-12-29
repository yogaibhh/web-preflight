# Installing pack v3 (Windows PowerShell)

Install in layer order. Layers 1 and 2 can be used in any project right away.
Layers 3 to 6 are for personal projects, or for company projects **once
DevOps agrees**.

| Layer | Contents | Where it goes | Guide |
|---|---|---|---|
| 1. Agent | superpowers, ui-ux-pro-max, DESIGN.md, Modern Web Guidance, Context7, Playwright MCP, context-mode | laptop + repo | section A |
| 2. Security CI | gitleaks, semgrep, trivy, zizmor (GitHub only), knip, Lighthouse, promptfoo, legacy-scan | repo (`.github/workflows/pipeline.yml` or `ci/security.gitlab-ci.yml`) | section B |
| 3. Maintenance | Renovate | `renovate.json` in the repo + a separate GitLab project, or the Renovate app on GitHub | `renovate-runner/README.md` |
| 4. Staging tests (GitLab only) | ZAP, nuclei, garak | repo (`ci/staging-tests.gitlab-ci.yml`) | `GUIDE.md` 5.1 |
| 5. Deploy | Dockerfile, nginx, Coolify/Dokploy | repo + Coolify/Dokploy panel | GitLab: `GUIDE.md` 1.4, 5. GitHub: [Deploy from GitHub](#deploy-from-github) |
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
`opencode.json`), and so is Context7. Approve or trust them the first time your
agent opens the folder.

<a id="context7"></a>**Context7** answers questions about libraries with their current docs.
The agent's question goes to context7.com, and `AGENTS.md` tells it to keep code, data,
and secrets out of the question. If your company does not allow that, delete the
`context7` entry from your agent's config file. It works without an account, and a free
key from context7.com raises the limit.

context-mode is optional (Claude Code commands shown):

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

The script only copies what the project needs. The rest is asked for:

| Windows | macOS/Linux | Adds |
|---|---|---|
| `-Api` | `--api` | `public/config.js`, `.env.example`, `Dockerfile.api` |
| `-Ai` | `--ai` | `promptfooconfig.yaml`, `prompts/`, and on GitLab `security/garak-rest.json` |
| `-Ci github` | `--ci github` | `.github/`: the pipeline, the Production button, and the pull request checklist |
| `-Ci gitlab` | `--ci gitlab` | `.gitlab-ci.yml`, `ci/`, `.gitlab/`, `security/zap-rules.tsv` |

Without `-Ci`, the script looks at the project's `origin`: GitHub Actions for a
repo on github.com, GitLab for everything else. You can run it again later to
add a part, for example with `-Api` once the app gets a backend.

The script never overwrites existing files. It only adds missing lines to
`.gitignore` and `.gitattributes` (Linux line endings for the scripts, also when
you work on Windows). Merge skipped files by hand:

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
| `knip.json` | add a file to `ignore` if knip calls it unused and it is not |
| `LIGHTHOUSE_MIN` in the pipeline | the lowest Lighthouse scores without a warning |
| `promptfooconfig.yaml` | fill in real test cases if there is an AI feature. Without an LLM API key in CI/CD Variables the job does not run |
| `security/garak-rest.json` | address and format of the AI chat endpoint |
| `renovate.json` | schedule and `timezone` (defaults: weekday nights and weekends, Asia/Jakarta) |
| `ci/security.gitlab-ci.yml` or `.github/workflows/pipeline.yml` | `LEGACY_SCAN_PATH` if the web code is not in `src` |
| `AGENTS.md` | the TODO lines under "Project rules" |
| `DESIGN.md` | everything above "Rules that stay". It is a starter without a style. [A filled-in example](../examples/DESIGN-public-service.md) |

### GitHub Actions

`.github/workflows/pipeline.yml` runs on every pull request and on every push to
`main` or `master`. It uses the same tools and versions as the GitLab jobs, then
builds the Docker image, starts it the way production does, and checks what it
serves. Until you follow [Deploy from GitHub](#deploy-from-github), it does not
deploy and does not publish the image.

Findings from semgrep, trivy, zizmor, knip, Lighthouse, legacy-scan, and promptfoo
show up as warnings on the run. Lighthouse opens the home page of the built image, so
pages behind a login are not checked. To stop a merge on the rest, add a rule once: Settings > Rules >
Rulesets > New branch ruleset, target the default branch, turn on "Require a pull
request before merging" and "Require status checks to pass", and add `app`,
`secrets`, and `image`. The names appear in the list after the first run.

For the prompt tests, add `ANTHROPIC_API_KEY` or `OPENAI_API_KEY` under
Settings > Secrets and variables > Actions. Each run then costs money.

For layer 3, install the [Renovate app](https://github.com/apps/renovate) on the
repo. It reads the same `renovate.json`.

### Deploy from GitHub

After this, every push to `main` that passes the checks goes to staging. Production
is a button you press on a version tag. Both run the image that the checks ran on,
from the GitHub Container Registry (`ghcr.io`).

**1. In Coolify**

- Create two apps of type **Docker Image**, one for staging and one for production.
  Image: `ghcr.io/<owner>/<repo>` in lower case, tag `latest`. Port: `8080`. Health
  check path: `/healthz`. Give each its domain and, if the app calls an API, its own
  `API_URL`. Do not press Deploy, there is no image yet.
- The first image on `ghcr.io` is private. Let the server read it: Servers > your
  server > Registries > Log in > GHCR, with your GitHub name and a classic token that
  only has `read:packages`.
- Settings > Advanced: turn on **API access**. Leave **Allowed IPs** empty, because
  GitHub's runners have no fixed address.
- Keys & Tokens > API tokens: create a token with `write` and `deploy`, limited to
  the project that holds these two apps.

**2. On GitHub, Settings > Environments**

| Environment | Deployment branches and tags | Environment secret |
|---|---|---|
| `staging` | branch `main` | `COOLIFY_TOKEN` |
| `production` | tag `v*` | `COOLIFY_TOKEN` |

The token goes here and not under the repository secrets, because a workflow on any
branch can read those. For a second pair of eyes, add **Required reviewers** to
`production`. In a private repo, environment secrets need GitHub Pro or Team, and
required reviewers need Enterprise. Without them, use a repository secret and only
give write access to people who may deploy.

**3. On GitHub, Settings > Secrets and variables > Actions > Variables**

| Variable | Example |
|---|---|
| `STAGING_URL` | `https://staging.yourdomain.com` |
| `PRODUCTION_URL` | `https://app.yourdomain.com` |
| `COOLIFY_URL` | `https://coolify.yourdomain.com` |
| `COOLIFY_APP_UUID_STAGING` | the last part of the staging app's address in Coolify |
| `COOLIFY_APP_UUID_PRODUCTION` | the same for the production app |
| `DEPLOY_TARGET` | `coolify`. Add this one last, it turns the deploy on |

For Dokploy, set `DEPLOY_TARGET` to `dokploy` and use `DOKPLOY_URL`,
`DOKPLOY_APP_ID_STAGING`, `DOKPLOY_APP_ID_PRODUCTION`, and the secret
`DOKPLOY_API_KEY`.

**4. Try it**

Push to `main`. The `staging` job is green once `STAGING_URL/version.txt` shows this
commit, and red if that takes longer than 5 minutes. Then release it:

```powershell
git tag -a v0.1.0 -m "First release"
git push origin v0.1.0
```

Open Actions > **Production** > Run workflow, choose the tag under "Use workflow
from", and run it. To roll back, do the same with an older tag. The button is there
once `production.yml` is on `main`, and it works for tags made after that.

### API address per environment

This part is for apps installed with `-Api`. Staging and production run the same image, so the API address cannot be baked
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

### PWA with `vite-plugin-pwa`

The CSP only allows scripts from files. The plugin already registers the service
worker from a file, so leave `injectRegister` out (checked with version 2.0.0):

- `"inline"` puts the script in the page. The CSP blocks it, and the app does not
  work offline.
- `"script"` and `"script-defer"` pass the CSP, but with
  `registerType: "autoUpdate"` a new release then waits until every open tab of
  the app is closed.

If the app uses `/config.js`, keep the service worker from storing an old API
address:

```js
VitePWA({
  registerType: "autoUpdate",
  workbox: {
    globIgnores: ["**/config.js"],
    runtimeCaching: [{ urlPattern: /\/config\.js$/, handler: "NetworkFirst" }],
  },
})
```

Check it on the production build, not in `npm run dev`: open the app once, stop
the server, and reload. The GitHub pipeline fails when it finds an inline script
in the built page.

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

## D. Update later

From the root of the pack, with your project's work committed:

```powershell
git pull
node update.mjs "C:\work\project-name" --dry-run   # only shows what would change
node update.mjs "C:\work\project-name"
```

This also brings in new files for the parts you use: a project with the GitHub
pipeline gets new files under `.github/`, not the GitLab ones. For a part you left
out at first, run `install-pack` again with `-Api`, `-Ai`, or `-Ci`.

If a file ends up with `<<<<<<< yours` in it, you and the pack changed the same
lines. Keep the lines you want and remove the markers. Until then the update does not
run again, and a workflow file with markers in it does not run either.

The table in the [main README](../README.md#stay-up-to-date) shows which files are
replaced, merged, or left alone.

## E. Next

Follow `GUIDE.md` from section 1 (set up the project) to 5 (release).
