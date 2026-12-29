# Pack v3 test results (28 Dec 2026, Linux cloud sandbox)

Every test used a synthetic React/Vite sample project, mock servers, and the
same images as in CI. No real server, repo, or data was touched.

The pack was first written in Indonesian and tested, then translated to
English, with files, folders, and jobs renamed. After the rename, the
pipeline schema check, the `security:modern-web` job, the deploy and health
check scripts, and gitleaks were run again (see the last section).

## Passed

| Part | How it was tested | Result |
|---|---|---|
| Pipeline structure | gitlab-ci-local 4.79.1, GitLab JSON schema validation | Valid. The jobs that appear match each scenario (table below) |
| Build + test | ran the `app:build` job | npm ci, lint, 1 test passed, Vite build done |
| The template's own security | gitleaks, trivy, semgrep on the sample repo + template | 0 secrets, 0 Dockerfile misconfigurations, 0 vulnerable libraries |
| Dockerfile | hadolint 2.18.0 | Clean (2 initial findings fixed) |
| Image runs safely | `docker compose up` | user 101 (not root), read-only filesystem, all capabilities dropped, healthcheck "healthy" |
| nginx | curl | all 8 security headers, `/healthz` ok, SPA routes ok, `/.env` 404, assets cached for 1 year |
| Deploy script | against mock Coolify and Dokploy APIs | Call order, token header, and JSON body correct. Missing variables, empty target, and a dead server are rejected with clear messages |
| Live version check | `health-check.sh` against the container | Passes when the version matches, fails after the timeout while the old version still runs |
| ZAP baseline | exact CI command against a local container | 0 FAIL, 1 WARN (CSP `style-src 'unsafe-inline'`), 60 PASS |
| nuclei | exact CI command (`-as`) against a local container | 17 technology-matched templates, 0 findings, 10 seconds |
| garak | exact CI command against a mock AI chat | 264 prompts sent with the token, JSONL and HTML reports created |
| promptfoo | `promptfoo validate` | Config valid |
| Renovate | `renovate-config-validator --strict` + local Renovate 45.56.4 dry run | Valid. Detects npm, Dockerfile, CI images (including ones written as variables), promptfoo and garak versions |
| Server compose files | `docker compose config` | CrowdSec, Uptime Kuma, Langfuse valid. Without `.env`, CrowdSec and Langfuse **refuse to start** |
| Langfuse | `make-env.sh` + merged config | `.env` mode 600, 0 default passwords left, every port on 127.0.0.1, telemetry off, sign-ups off |
| Uptime Kuma | `docker compose up` | Runs, healthy |
| Shell scripts | shellcheck | Clean |
| Diagram | mermaid-cli | `diagram/flow.svg` and `.png` |
| Modern Web Guidance (plugin) | `claude plugin marketplace add` + `plugin install` in Claude Code on Linux | Installed, version 1.0.5, enabled |
| legacy-scan in CI | `security:modern-web` job through gitlab-ci-local, sample repo with 3 planted legacy patterns (dialog closed by hand, `role="switch"` checkbox, dark mode without `color-scheme`) | 3 findings with repo-root paths, Code Quality report created, job orange (not red). Clean repo: 0 findings, job green |
| Pinned legacy-scan version | Renovate 45.56.4 dry run | `modern-web-guidance` 1.0.5 read from npm, same as promptfoo |

### Jobs that appear per scenario

| Scenario | Jobs |
|---|---|
| Company project (DEPLOY_TARGET empty), push to main | build, 5 security jobs. **No** image, deploy, or attack tests |
| Personal, push to main | + image:build, image:scan, deploy:staging, 4 manual staging tests |
| Tag `v1.3.0` | + image:promote, deploy:production (manual) |
| Non-semver tag (`try`) | build + security only, cannot deploy |

## Bugs found during testing and fixed

1. **nuclei with no templates.** With `-duc`, nuclei did not download
   templates and reported "0 findings" while checking nothing. The job now
   downloads templates first.
2. **`version.txt` could not be created** because the non-root nginx image
   cannot write. It is now created in the build stage.
3. **Renovate did not maintain scanner images** written as variables
   (`TRIVY_IMAGE: ...`). A custom rule was added. Also limited: Node LTS
   only, nginx stable branch only, Python version bumps need approval.
4. **garak `--probes` is deprecated.** Replaced with `--spec`.
5. **hadolint:** JSON-form healthcheck, numeric user in Dockerfile.api.
6. **Wrong legacy-scan finding paths.** legacy-scan writes paths relative to
   the scanned folder (`old/a.css` for the `src` folder), so the MR widget
   could not point at the file. The converter script now prefixes `src/`.

## Findings you should know about

- **The nginx 1.30.6-alpine base image** had 5 CRITICAL and 34 HIGH OS
  package vulnerabilities at test time (brotli, busybox, curl, openssl,
  expat) that already had patches. The Dockerfile now runs `apk upgrade` in
  the final stage. That step **could not be tested here** because the
  Alpine mirror was blocked from the sandbox. Tested later on GitHub Actions,
  see "First app built with the pack" below.
- **CSP `style-src 'unsafe-inline'`** is left on purpose because many React
  libraries inject styles. Tighten it if your app does not need it.
- **legacy-scan always exits with code 0**, findings or not. To make
  findings visible, the converter exits with code 3 when there are findings,
  and the job has `allow_failure`. It covers about 20% of the guides. Other
  legacy patterns (e.g. float grids, `execCommand('copy')`, home-made ARIA
  progress bars) were not detected in this test, so review is still needed.
- **nuclei `-as`** only runs templates that match the detected technology.
  Fast, but narrower. For an audit before a big release, run it once
  without `-as` (can take over an hour).

## NOT tested yet

- **A real GitLab Runner**, including Docker-in-Docker (`image:build`,
  `image:promote`), the Container Registry, and the Re-deploy button in
  Environments.
- **Real Coolify and Dokploy.** The deploy script was tested against mock
  APIs built from the official specs (Coolify OpenAPI, Dokploy router
  source). Field names may change in their next versions.
- **Full CrowdSec.** The engine runs, but downloading rules from the
  CrowdSec hub was blocked in the sandbox, so detection and the firewall
  bouncer were not tried.
- **Running Langfuse** (only the config was checked; it needs 16 GB RAM).
- **A real promptfoo eval** (needs a model API key, costs money).
- **Telegram** alerts from Uptime Kuma.
- `install-pack.ps1` on Windows (tested on PowerShell 7 on Linux for v1).
- **Modern Web Guidance in Claude Code on Windows**, and automatic
  marketplace registration from the project's `.claude/settings.json`
  (Claude Code asks for it when the project folder is first trusted, which
  can only be tried in an interactive session). The agent's advice on a
  real UI task was not tried either.

## Rerunning the tests

`tests/tools/mock-deploy-api.py` (mock Coolify/Dokploy, port 18099) and
`tests/tools/mock-ai-chat.py` (chat endpoint for garak, port 18098) can be
reused. Run them with `python3`, then point `COOLIFY_URL` or
`garak-rest.json` at their address.

## Agent-agnostic layer 1 (28 Dec 2026)

The rules moved to `AGENTS.md`; `CLAUDE.md` now only imports it. Configs for
Playwright MCP were added for Cursor, Gemini CLI, Codex, and OpenCode, and the
install scripts take `-Agent` (PowerShell) or a second argument (bash).

| Check | How | Result |
|---|---|---|
| `install-pack.sh` | `all`, `codex,cursor`, `claude`, unknown agent | Right files per agent; unknown agent exits 2 |
| `install-pack.ps1` | PowerShell 7.5: `all`, `"codex,cursor"`, `claude`, `"copilot, gemini"`, `foo`, existing `AGENTS.md` | Right files; error on `foo`; existing file kept |
| Codex CLI 0.180.0 | `codex mcp list`, `codex debug prompt-input` (project trusted) | Playwright listed; `AGENTS.md` text in the prompt. Untrusted project: config ignored, as documented |
| Gemini CLI 0.74.1 | `gemini mcp list` | Playwright connected |
| OpenCode 1.19.6 | `opencode mcp list` | Playwright connected |
| GitHub Copilot CLI 1.0.129 | `copilot mcp list` (folder trusted) | Playwright listed from `.mcp.json`. Untrusted folder: skipped with a warning |
| Claude Code | `claude mcp list` | Playwright listed, pending approval as expected |
| Skill installs | Codex MWG plugin, Copilot CLI superpowers + MWG plugins, Gemini superpowers extension, `uipro init --ai` for 5 agents, `npx skills add` MWG for cursor/gemini-cli/opencode | All installed |

Not tested: Cursor and Windsurf apps, VS Code Copilot chat, Gemini CLI and
Claude Code actually following `AGENTS.md` in a live session (needs model
accounts), and Windows.

## Fixes after the first release (28 Dec 2026, Windows 11)

Four bugs found by reading and running the pack, plus one found while testing
the first fix. No Docker or GitLab was available on this machine.

| Bug | Fix |
|---|---|
| `install-pack` on a `.gitignore` without a final newline wrote `node_modules.env`, so `.env` was **not** ignored (v1, v2, v3) | The script adds the missing newline first |
| `install-pack.sh` from a Windows checkout (CRLF) added every `.gitignore` line again on each run | It strips the CR |
| `VITE_API_URL` was baked into the one image that staging and production share, so both used the same API | `API_URL` is read when the container starts and served as `/config.js`. The CSP follows it |
| `image:build` had `needs: [app:build]`, so staging deployed even when gitleaks failed | No `needs:`, the image waits for the whole test stage |
| `security:prompt` ran in MRs, where the Protected API key cannot be read, and in projects without AI | It only appears when the pipeline can read a key |

| Check | How | Result |
|---|---|---|
| Installers | All 6 scripts (bash 5 in Git Bash, Windows PowerShell 5.1), 5 kinds of `.gitignore`, run twice each | `.env` ignored, old lines intact, no change on the second run |
| nginx config | nginx 1.30.9 for Windows with only paths and port changed, `runtime.conf` rendered by the image's own envsubst script | `/config.js` and CSP right for a staging URL with a path, a production URL, and an empty one. 8 security headers on every route. nginx refuses to start without `runtime.conf` |
| Vite | Production build of a sample `index.html` with the script tag | Tag kept, before the app bundle |
| Pipeline | A small script that applies `rules`, `needs`, and stage order to the real YAML files, before and after | gitleaks fails on `main`: image and staging skipped (before: deployed). `security:prompt` only with a key |

A company project without an AI key now gets 4 security jobs on `main`, not 5.

Not tested: the new job order on a real GitLab Runner. The built Docker image
with `API_URL` was tested afterwards, see below.

## First app built with the pack (28 Dec 2026)

[Cek Dulu](https://github.com/yogaibhh/cek-dulu-pesan), a small static web app,
was built with the v3 template. Its pipeline runs the same tools and versions as
this pack, ported to GitHub Actions.

| Check | Result |
|---|---|
| Install, lint, tests, build on Node 22.24.0 | Passed |
| gitleaks, semgrep, trivy on the repo | Ran, 0 findings |
| `Dockerfile` | Builds. Starts read-only, without extra rights, as uid 101 |
| nginx in that image | Security headers on every tested route, right cache headers, hidden files blocked, `/config.js` and CSP follow `API_URL` |
| trivy on the image | 4 critical and 2 high in nginx 1.30.6, 0 after the fix below |

**Fixed: the nginx image had moved.** On Docker Hub the unprivileged image went
from `nginxinc/nginx-unprivileged` to `nginx/nginx-unprivileged`. The old name
stopped at 1.30.6, and `apk upgrade` does not update nginx in this image. The
template now uses the new name with 1.30.9, in `Dockerfile` and in the
stable-branch rule in `renovate.json`.

A project that already uses this pack gets both changes from `update.mjs`. Do not
count on Renovate to switch the name for you.

Not tested: the GitLab pipeline on a real Runner, and a deploy to a server.

## GitHub Actions and a smaller copy (28 Dec 2026)

Building Cek Dulu showed what the pack got wrong for an ordinary app:

| Problem | Change |
|---|---|
| Cloned on Windows, `ci/scripts/deploy.sh` could be committed with Windows line endings and stop at its first command | `.gitattributes` in this repo, and the installer adds the lines a project needs |
| Every app got the FastAPI, promptfoo, and garak files | Left out unless asked for with `--api` and `--ai` |
| Every app got the green theme and the rules of a public service app | `DESIGN.md` is a neutral starter, `AGENTS.md` has TODO lines. The theme moved to `examples/` |
| Only GitLab had a pipeline | `.github/workflows/pipeline.yml`, picked by the project's `origin` |

From now on `.github/workflows/test.yml` tests this on every push:

| Check | How | Result |
|---|---|---|
| Installers | 13 sample projects, 78 checks: `install-pack.sh` on Ubuntu, `install-pack.ps1` on Ubuntu (PowerShell 7) and Windows (5.1) | Passed. Three bugs put back on purpose were all caught |
| Line endings | A copy of the pack with Windows line endings, installed and committed with `autocrlf` off | Every script in the commit has Linux line endings |
| GitHub pipeline | Its own steps, run on a new Vite app with all options on | Passed, up to the running Docker image |
| Leaked key | A generated AWS-style key in a commit | `secrets` fails |
| Inline script | Added to `index.html` | `image` fails |
| Starter colors | Contrast of 19 text, status, and border pairs in `DESIGN.md` | At least 4.5:1, borders at least 3:1 |
| `vite-plugin-pwa` 2.0.0 | Built Cek Dulu with `injectRegister` left out, `auto`, and `script-defer` | All use a file. `script-defer` drops the immediate update |

Not tested: `prompt` with a real API key (it only ran without one), the branch
rule on GitHub, Renovate with the new file patterns on a real repo, and still the
GitLab pipeline on a real Runner and a deploy to a server.

## Deploy from GitHub Actions (28 Dec 2026)

GitHub got the two deploys that GitLab already had: staging after every push to
`main`, and production by hand on a `vX.Y.Z` tag (`production.yml`). Both hosts use
the same `deploy.sh` and `health-check.sh`.

Reading Coolify's source (v4.7.13) showed two ways in which the old `deploy.sh`
took an answer of 200 for a deploy that never started. Both are fixed, for GitLab too:

| Coolify answers 200 when | Before | Now |
|---|---|---|
| An older deployment of the same app is still running. Without `force=true` it skips the new one | Red after 5 minutes, without a reason | `force=true`, so it waits its turn. An image app is not rebuilt |
| The token may not deploy this app | The same | Red at once, with Coolify's message |

`tests/test-deploy.sh` runs the real steps of both workflows. The registry is local,
and `tests/fake-deploy-server.py` answers like Coolify and Dokploy and starts the image
it is told to deploy:

| Check | Result |
|---|---|
| Two pushes in a row | Staging serves each new commit |
| Release `v1.0.0`, then `v1.1.0` (a tag with a message), then `v1.0.0` again | Production follows each time, staging does not move |
| Production started on a branch, on a tag like `nightly`, or on a commit that was never on staging | Refused |
| Wrong token, missing token, app the token may not deploy, old version that stays up | Red, with the reason. Production keeps running |
| The same release through Dokploy | Passed |
| Six faults put in on purpose, such as a forgotten variable or no `force=true` | All caught |
| Both workflows against GitHub's published schema | Valid |

The test runs with real Docker on GitHub Actions, on every push to this repo. The six
faults were tried on a laptop without Docker, with a small script in place of the
`docker` command.

Not tested: a real Coolify or Dokploy server, `ghcr.io`, and the environment rules
and the Run workflow button on GitHub.

## Updating a project (29 Dec 2026)

`update.mjs` compares three versions of each file: the one the project started from,
the project's own, and the newest in the pack. It runs git's three-way merge on files
that both sides changed.

`tests/update.test.mjs` runs on every push to this repo:

| Check | Result |
|---|---|
| A project from every earlier commit of the v3 template, updated to the newest | The same files a new install gets, and a second run changes nothing |
| Unchanged, changed, deleted, and own files, a real conflict, Windows line endings | Each handled as the main README says |
| `DESIGN.md`, `prompts/`, and the project rules in `AGENTS.md` | Not touched, also when they still look like the starter |
| Uncommitted changes, a project without git, a ZIP or a shallow clone of the pack | Refused with the reason, nothing written |
| Seven faults put in on purpose, such as skipping the check for uncommitted changes | All caught |

Also tried on a copy of Cek Dulu, which was installed before this command existed and
then edited. Four files were replaced, `AGENTS.md` was merged without a conflict, and its
own rules stayed. It wrote its own GitHub pipeline before the pack had one, so those three
files were left alone and reported.

Not tested: macOS.

## Four more tools (29 Dec 2026)

Tried on Windows 11 with the sample Vite app that has the whole pack installed:

| Tool | Tried | Result |
|---|---|---|
| Context7 MCP 4.9.20 | Started the server without an account, looked up Vite, asked about its proxy option | Both tools answered with the current Vite docs |
| zizmor 1.33.1, offline | The pack's own two workflows, then a workflow that runs an issue title as code | No findings, then `template-injection` |
| knip 6.59.0 | The new app, then the same app with a file that nothing uses | No findings, then `src/old.ts` |
| knip 6.59.0 | A copy of Cek Dulu updated with `update.mjs` | It called a script of the pack unused. Fixed in `knip.json`, now no findings |
| Lighthouse 13.9.1 | Vite's start page, in Edge | Accessibility 91: too little contrast and no main landmark. Performance and best practices 100 |

`tests/test-pipeline.sh` repeats the last three with planted faults on Linux with Docker,
and runs the script of the GitLab Lighthouse job against the built image.

Not tested: the two new GitLab jobs on a real Runner, and Context7 inside each coding agent.
