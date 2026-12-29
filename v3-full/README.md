# Web agent pack v3: six layers, from laptop to production

The full version of pack v1. Layers 1 and 2 build on v1 (superpowers,
design, security CI), adding Modern Web Guidance from the Chrome, Edge,
Firefox, and MDN teams so the agent writes modern HTML/CSS/JS, and dropping
transitions.dev. Layers 3 to 6 are new: Renovate, attack tests on staging,
tag-based deploys to Coolify/Dokploy, and production servers.

On GitLab you get all six. On GitHub, all but the attack tests on staging (layer 4).

**Start with `GUIDE.md`.** It walks step by step from a branch to
production, including rollback and pre-release checks.

![Flow from laptop to production](diagram/flow.png)

## Contents

```
v3-full/
├─ GUIDE.md                 workflow from branch to production (read this first)
├─ INSTALL.md               install per layer, Windows PowerShell
├─ install-pack.ps1/.sh     copies the template into a repo without overwriting files (pick agents with -Agent, extras with -Api, -Ai, -Ci)
├─ ../update.mjs            brings an installed project up to date, see INSTALL.md section D
├─ diagram/                 flow.mmd, flow.svg, flow.png
├─ template/                copied into the app repo root
│  ├─ AGENTS.md             layer 1: rules for every coding agent
│  ├─ CLAUDE.md, .claude/   Claude Code (imports AGENTS.md)
│  ├─ .mcp.json, .cursor/, .gemini/, .codex/, opencode.json   Playwright MCP and Context7 per agent
│  ├─ DESIGN.md, .mwgrc     neutral design starter, Modern Web Guidance settings
│  ├─ .github/              layers 2 and 5 on GitHub Actions, pull request checklist
│  ├─ .gitlab-ci.yml        full pipeline on GitLab (6 stages)
│  ├─ ci/security.gitlab-ci.yml       layer 2: gitleaks, semgrep, trivy, knip, promptfoo, legacy-scan
│  ├─ ci/app.gitlab-ci.yml            build, test, build the image once, scan it, promote on tag
│  ├─ ci/staging-tests.gitlab-ci.yml  layer 4: ZAP, nuclei, garak, and Lighthouse (manual, staging only)
│  ├─ ci/deploy.gitlab-ci.yml         layer 5: automatic staging, manual production via tag
│  ├─ ci/scripts/deploy.sh            calls the Coolify/Dokploy API
│  ├─ ci/scripts/health-check.sh      waits until the new version is really live
│  ├─ ci/scripts/legacy-scan-to-codequality.mjs  legacy-scan findings into the MR widget
│  ├─ Dockerfile, Dockerfile.api      production images (non-root nginx SPA, FastAPI only with -Api)
│  ├─ nginx/                          SPA, PWA caching, 8 security headers, API_URL per environment
│  ├─ public/config.js                local version of the per-environment settings (-Api)
│  ├─ docker-compose.yml              runs the image with hardening (read-only, non-root)
│  ├─ renovate.json                   layer 3, update rules
│  ├─ promptfooconfig.yaml, prompts/  example AI feature tests (-Ai)
│  ├─ security/                       ZAP rules, garak config
│  ├─ .gitlab/merge_request_templates/  MR checklist
│  └─ knip.json, .gitleaks.toml, .semgrepignore, .trivyignore, .env.example, .gitignore.additions, .gitattributes.additions
├─ renovate-runner/         layer 3: separate GitLab project that runs Renovate
├─ server/                  layer 6, compose files for the server
│  ├─ crowdsec/             detect + block attackers (+ firewall bouncer guide)
│  ├─ uptime-kuma/          up/down monitoring, Telegram alerts
│  └─ langfuse/             track AI quality and cost (official compose + hardening)
└─ tests/TEST-RESULTS-v3.md what was and was not tested
```

## Six layers

| # | Layer | Tools | Automatic? | Company repos |
|---|---|---|---|---|
| 1 | Agent writes code (any agent, see [AGENT-SUPPORT.md](../AGENT-SUPPORT.md)) | superpowers, ui-ux-pro-max + DESIGN.md, Modern Web Guidance, Context7, Playwright MCP, context-mode | every session | fine |
| 2 | Guard on every push | gitleaks (blocks), semgrep, trivy, zizmor, knip, Lighthouse, promptfoo, legacy-scan (advice) | every MR and push | fine |
| 3 | Maintenance | Renovate | scheduled | DevOps approval |
| 4 | Staging tests | ZAP baseline/full, nuclei, garak | manual | DevOps approval |
| 5 | Deploy | image built once + tag promotion, Coolify/Dokploy | staging automatic, production manual | use the DevOps pipeline |
| 6 | Production | CrowdSec, Uptime Kuma, Langfuse | always on | DevOps approval |

## What makes it production-ready

- **What ships = what was tested.** The image is built once from `main`,
  and a `vX.Y.Z` tag only names a version on that same image.
- **A deploy counts as done only when the new version is really live.**
  The pipeline reads `/version.txt` on the server until it matches the commit.
- **One-click rollback**, no rebuild: GitLab Environments, or the Production
  workflow on GitHub with an older tag.
- **Secrets cannot run with defaults.** The server compose files refuse to
  start when `.env` is empty, and Langfuse gets random secrets generated.
- **Every version is pinned**, and Renovate bumps them through MRs that CI
  tests.
- **Attacks only hit staging.** The test jobs refuse to run if
  `STAGING_URL` equals `PRODUCTION_URL`.
- **Company projects are safe by default.** Without `DEPLOY_TARGET`, the
  pipeline only builds, tests, and runs security scans.

## How it relates to v1 and v2

- v1: layers 1-2 with superpowers. v3 uses v1's contents, adds Modern Web
  Guidance and the legacy-scan job, and drops transitions.dev.
- v2: layer 1 with 100x. To use 100x in v3, replace the work order in
  `AGENTS.md` with the v2 version (INSTALL.md section A).

## Not tested yet

In short (details in `tests/TEST-RESULTS-v3.md`): a real GitLab Runner, real
Coolify and Dokploy, full CrowdSec, running Langfuse, promptfoo eval with a
real model, Telegram, and the Modern Web Guidance plugin in Claude Code on
Windows. Agent support beyond Claude Code is covered in
[`AGENT-SUPPORT.md`](../AGENT-SUPPORT.md).
