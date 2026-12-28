<div align="center">

# vibecode-ready2prod

**Take a web app your AI agent built, and get it to production without the scary parts.**

A copy-ready pack of agent rules, design rules, security CI, deploy and monitoring setups
for React/PWA projects on GitLab. Works with any coding agent that reads `AGENTS.md`:
Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, and more.

[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Pack](https://img.shields.io/badge/pack-v3-1B5E37.svg)](v3-full/)
[![Agents](https://img.shields.io/badge/agents-any%20AGENTS.md%20agent-6E56CF.svg)](AGENT-SUPPORT.md)
[![GitLab CI](https://img.shields.io/badge/CI-GitLab-FC6D26.svg?logo=gitlab&logoColor=white)](v3-full/template/.gitlab-ci.yml)
[![Docker](https://img.shields.io/badge/deploy-Docker-2496ED.svg?logo=docker&logoColor=white)](v3-full/template/Dockerfile)
[![Status](https://img.shields.io/badge/status-sandbox%20tested-yellow.svg)](#-tested-and-not-tested)

[Quick start](#-quick-start) ·
[Pick a version](#-which-version-should-i-use) ·
[The six layers](#-the-six-layers) ·
[Your agent](#-pick-your-agent) ·
[Install per layer](#-install-per-layer) ·
[FAQ](#-faq) ·
[Full guide](v3-full/GUIDE.md)

</div>

---

## ✨ What you get

- 🤖 **An agent that works in order:** plan, design, test, code, check the app in a real browser at phone and desktop width, review. No more "done" without looking.
- 🛡️ **A pipeline that blocks leaked secrets** and warns on risky code, vulnerable libraries, and legacy web patterns, on every push.
- 🚀 **Build once, promote by tag:** what runs in production is exactly the image you tested on staging, with one-click rollback.
- 📈 **Production basics:** attacker blocking, uptime alerts to Telegram, and AI cost/quality tracking, as hardened compose files.

## 🗺️ The flow

```mermaid
flowchart LR
  subgraph dev["1 · Agent on your laptop"]
    A["Plan → design → test → code<br/>browser check 390px + 1366px"]
  end
  subgraph ci["2 · CI on every push"]
    B["gitleaks blocks<br/>semgrep · trivy · promptfoo · legacy-scan warn"]
  end
  subgraph ship["5 · Build and deploy"]
    C["Image built once<br/>auto deploy to staging"]
    E["Tag vX.Y.Z<br/>manual deploy to production"]
  end
  subgraph test["4 · Staging tests"]
    D["ZAP · nuclei · garak"]
  end
  subgraph prod["6 · Production"]
    F["CrowdSec · Uptime Kuma · Langfuse"]
  end
  R["3 · Renovate update MRs"]
  A -->|push + MR| B
  R -.-> B
  B -->|merge to main| C
  C --> D
  D -->|release| E
  E --> F
  F -.->|problem: re-deploy old version| E
```

<sub>A static version is in [`v3-full/diagram/flow.png`](v3-full/diagram/flow.png).</sub>

## ⚡ Quick start

You need Git, Node 22+, Docker, and a coding agent. Commands are for Windows PowerShell; macOS and Linux use `install-pack.sh`.

```powershell
# 1. Get the pack
git clone https://github.com/yogaibhh/vibecode-ready2prod.git
cd vibecode-ready2prod\v3-full

# 2. Copy the template into your project (never overwrites existing files)
#    -Agent: claude, codex, cursor, copilot, gemini, opencode, or all
powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\my-app" -Agent claude

# 3. Install the agent skills (Claude Code shown; other agents: AGENT-SUPPORT.md)
claude plugin install superpowers@claude-plugins-official
claude plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill
claude plugin marketplace add GoogleChrome/modern-web-guidance
claude plugin install modern-web-guidance@googlechrome

# 4. Push your project to GitLab and watch the first pipeline
```

On macOS or Linux, step 2 is `bash install-pack.sh ~/work/my-app codex,cursor`.

Then follow [`v3-full/GUIDE.md`](v3-full/GUIDE.md) from branch to production.

> [!TIP]
> Without the `DEPLOY_TARGET` CI variable, the pipeline only builds, tests, and runs security checks. That makes it safe to drop into a company repo while you try it.

## 🧭 Which version should I use?

| | [`v1-basic`](v1-basic/) | [`v2-100x`](v2-100x/) | [`v3-full`](v3-full/) |
|---|---|---|---|
| Layers | 1-2 | 1-2 | **1-6** |
| Agent workflow | superpowers | 100x (beta) | superpowers (100x optional) |
| Modern Web Guidance | – | – | ✅ |
| Security CI | ✅ | ✅ | ✅ + legacy-scan |
| Deploy, staging tests, monitoring | – | – | ✅ |
| Step-by-step guide | – | – | ✅ [`GUIDE.md`](v3-full/GUIDE.md) |
| Best for | Repos that only need agent rules + CI | Personal projects and demos | **Start here** |

## 🤝 Pick your agent

The rules live in one file, [`AGENTS.md`](v3-full/template/AGENTS.md). Each agent gets a small config next to it for the Playwright browser checks. Layers 2 to 6 are CI jobs and servers, so they don't care which agent wrote the code.

| Agent | Rules | Playwright MCP config | superpowers | ui-ux-pro-max | Modern Web Guidance | context-mode |
|---|---|---|---|---|---|---|
| Claude Code | `CLAUDE.md` → `@AGENTS.md` | `.mcp.json` | ✅ | ✅ | ✅ | ✅ |
| OpenAI Codex | native | `.codex/config.toml` | ✅ | ✅ | ✅ | ✅ |
| Cursor | native | `.cursor/mcp.json` | ✅ | ✅ | ✅ via skills CLI | – not listed |
| GitHub Copilot | native | `.mcp.json` | ✅ CLI | ✅ | ✅ CLI | ✅ |
| Gemini CLI | via `.gemini/settings.json` | `.gemini/settings.json` | ✅ | ✅ | ✅ via skills CLI | ✅ |
| OpenCode | native | `opencode.json` | ✅ | ✅ | ✅ via skills CLI | ✅ |

✅ means the skill's own README gives an install route for that agent. Exact commands and what was tested: [`AGENT-SUPPORT.md`](AGENT-SUPPORT.md). Windsurf, Zed, Cline, Amp, and others read `AGENTS.md` too; add the Playwright server to their own MCP settings.

## 🧱 The six layers

| # | Layer | Tools | Runs | Company repos |
|---|---|---|---|---|
| 1 | Agent writes code (any agent) | [superpowers](https://github.com/obra/superpowers), [ui-ux-pro-max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) + [DESIGN.md](v3-full/template/DESIGN.md), [Modern Web Guidance](https://github.com/GoogleChrome/modern-web-guidance), [Playwright MCP](https://github.com/microsoft/playwright-mcp), [context-mode](https://github.com/mksglu/context-mode) (optional) | every session | ✅ fine |
| 2 | Guard on every push | [gitleaks](https://github.com/gitleaks/gitleaks) (blocks), [semgrep](https://github.com/semgrep/semgrep), [trivy](https://github.com/aquasecurity/trivy), [promptfoo](https://github.com/promptfoo/promptfoo), legacy-scan | every MR and push | ✅ fine |
| 3 | Maintenance | [Renovate](https://github.com/renovatebot/renovate) | scheduled | ⚠️ ask DevOps |
| 4 | Attack tests on staging | [ZAP](https://github.com/zaproxy/zaproxy), [nuclei](https://github.com/projectdiscovery/nuclei), [garak](https://github.com/NVIDIA/garak) | manual | ⚠️ ask DevOps |
| 5 | Deploy | Docker, [Coolify](https://github.com/coollabsio/coolify) or [Dokploy](https://github.com/Dokploy/dokploy) | staging auto, production manual | ⚠️ use your DevOps pipeline |
| 6 | Production | [CrowdSec](https://github.com/crowdsecurity/crowdsec), [Uptime Kuma](https://github.com/louislam/uptime-kuma), [Langfuse](https://github.com/langfuse/langfuse) | always on | ⚠️ ask DevOps |

## 🔧 Install per layer

<details>
<summary><b>Layer 1 · Agent rules and skills</b></summary>

<br>

Copy the template, then install the skills for your agent ([Quick start](#-quick-start) for Claude Code, [`AGENT-SUPPORT.md`](AGENT-SUPPORT.md) for the rest). What you get in your repo:

- [`AGENTS.md`](v3-full/template/AGENTS.md): the work order, which advice wins when skills disagree, and example project rules to adapt. Read by every agent.
- [`CLAUDE.md`](v3-full/template/CLAUDE.md): one line that imports `AGENTS.md` for Claude Code.
- [`DESIGN.md`](v3-full/template/DESIGN.md): an example green theme with AA contrast. Change the colors for your brand.
- Playwright MCP pinned to a version, for browser checks, in each agent's format: [`.mcp.json`](v3-full/template/.mcp.json) (Claude Code, Copilot), [`.cursor/mcp.json`](v3-full/template/.cursor/mcp.json), [`.gemini/settings.json`](v3-full/template/.gemini/settings.json), [`.codex/config.toml`](v3-full/template/.codex/config.toml), [`opencode.json`](v3-full/template/opencode.json).
- [`.mwgrc`](v3-full/template/.mwgrc): turns Modern Web Guidance telemetry off.

Details: [`v3-full/INSTALL.md`](v3-full/INSTALL.md#a-layer-1-the-agent-on-your-laptop).

</details>

<details>
<summary><b>Layer 2 · Security CI</b></summary>

<br>

Add one line to your existing `.gitlab-ci.yml`:

```yaml
include:
  - local: ci/security.gitlab-ci.yml
```

| Job | Tool | On a finding |
|---|---|---|
| `security:secrets` | gitleaks | ❌ fails, blocks the merge |
| `security:code` | semgrep (new findings only in MRs) | 🟠 warns |
| `security:dependencies` | trivy | 🟠 warns |
| `security:prompt` | promptfoo (only with `promptfooconfig.yaml` and an LLM API key; on `main`, see [`GUIDE.md` 1.5](v3-full/GUIDE.md#15-cicd-variables)) | 🟠 warns |
| `security:modern-web` | Modern Web Guidance legacy-scan | 🟠 advice in the Code Quality widget |

Once old findings are fixed, flip `allow_failure` to `false` so semgrep and trivy block too.

</details>

<details>
<summary><b>Layer 3 · Renovate</b></summary>

<br>

A separate GitLab project runs Renovate on a schedule and opens update MRs in your app repos. Your CI tests each one before you merge.
Setup: [`v3-full/renovate-runner/README.md`](v3-full/renovate-runner/README.md). Rules: [`renovate.json`](v3-full/template/renovate.json).

</details>

<details>
<summary><b>Layer 4 · Attack tests on staging</b></summary>

<br>

Manual jobs in [`ci/staging-tests.gitlab-ci.yml`](v3-full/template/ci/staging-tests.gitlab-ci.yml): ZAP baseline and full scan, nuclei, and garak for AI chat features. They refuse to run when `STAGING_URL` equals `PRODUCTION_URL`.

> [!WARNING]
> Only point these at apps you own or have written permission to test.

</details>

<details>
<summary><b>Layer 5 · Build and deploy</b></summary>

<br>

- [`Dockerfile`](v3-full/template/Dockerfile): multi-stage, non-root nginx, pinned versions, healthcheck, `version.txt`.
- [`ci/app.gitlab-ci.yml`](v3-full/template/ci/app.gitlab-ci.yml): builds the image once on `main`, scans it, promotes it on a `vX.Y.Z` tag.
- [`ci/deploy.gitlab-ci.yml`](v3-full/template/ci/deploy.gitlab-ci.yml): auto deploy to staging, manual to production, and the job waits until `/version.txt` shows the new commit.
- Rollback: Operate > Environments > production > **Re-deploy** on the previous version.

Setup: [`GUIDE.md` sections 1.4 and 5](v3-full/GUIDE.md#14-coolify-or-dokploy-personal-projects).

</details>

<details>
<summary><b>Layer 6 · Production servers</b></summary>

<br>

Hardened compose files in [`v3-full/server/`](v3-full/server/): every port on `127.0.0.1`, pinned versions, and services refuse to start without real secrets in `.env`.

| Folder | What it does |
|---|---|
| [`crowdsec/`](v3-full/server/crowdsec/) | Detects attacks, blocks IPs at the firewall |
| [`uptime-kuma/`](v3-full/server/uptime-kuma/) | Up/down and SSL monitoring with Telegram alerts |
| [`langfuse/`](v3-full/server/langfuse/) | Tracks LLM calls, quality, and cost |

</details>

## 🧪 Tested and not tested

| ✅ Tested in a Linux sandbox | ⏳ Not tested yet |
|---|---|
| GitLab CI schema and job lists with gitlab-ci-local | A real GitLab Runner and its MR widgets |
| Planted fake secrets, risky code, and vulnerable libraries caught | Agent plugins on Windows |
| Agent configs read by Codex, Gemini CLI, OpenCode, Copilot CLI, Claude Code CLIs | Cursor and Windsurf, real agent sessions |
| Hardened image runs non-root and read-only, 8 security headers | Real Coolify and Dokploy servers |
| Deploy script against mock Coolify/Dokploy APIs | Full CrowdSec with the firewall bouncer |
| ZAP, nuclei, garak against local containers | Running Langfuse, Telegram alerts |
| Renovate config, compose configs, shellcheck, gitleaks | promptfoo eval against a real model |

Full results: [v1](v1-basic/tests/TEST-RESULTS.md) · [v2](v2-100x/tests/TEST-RESULTS-v2.md) · [v3](v3-full/tests/TEST-RESULTS-v3.md).
Treat this pack as a starting point to try in your own environment.

## ❓ FAQ

<details>
<summary><b>Which coding agents work?</b></summary>

<br>

Any agent that reads `AGENTS.md`. The pack ships ready configs for Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, and OpenCode, and `install-pack` copies only the ones you pick with `-Agent`. If a skill has no install route for your agent, `AGENTS.md` tells the agent to follow the same steps by hand. Layers 2 to 6 run in CI and on servers, so they work the same with every agent.

</details>

<details>
<summary><b>Can I use this in a company repo?</b></summary>

<br>

Layers 1 and 2 are safe to add anywhere. Layers 3 to 6 touch servers, registries, and staging, so get your DevOps team's approval first. Leave `DEPLOY_TARGET` empty and the deploy and attack test jobs never appear.

</details>

<details>
<summary><b>Do I need GitLab, or does it work on GitHub?</b></summary>

<br>

The CI files are written for GitLab CI. The agent layer (`AGENTS.md`, `DESIGN.md`, skills) works with any host. The same tools run on GitHub Actions, but you would need to port the jobs yourself.

</details>

<details>
<summary><b>Why is some text in Indonesian?</b></summary>

<br>

The example project rules come from an Indonesian public service app: UI text, "27 Des 2026" dates, and "Rp 1.250.000" currency. They are marked as examples in `AGENTS.md` and `DESIGN.md`. Change them to your language and formats.

</details>

<details>
<summary><b>superpowers or 100x?</b></summary>

<br>

superpowers is stable and lighter on quota. 100x adds automatic screen checks across 6 sizes and a second-model judge, but it is beta and heavier. Use one, never both. See the [v2 README](v2-100x/README.md) for a side-by-side.

</details>

<details>
<summary><b>Does the pack cost anything to run?</b></summary>

<br>

The tools the pack installs are free to use, and all are open source except context-mode (source-available, Elastic License 2.0). Two jobs can cost money: `security:prompt` and `staging-test:garak` call an LLM API on each run. The agent itself runs on whatever plan your coding agent uses.

</details>

## 📁 Repository layout

```
vibecode-ready2prod/
├─ v1-basic/   layers 1-2, superpowers
├─ v2-100x/    layers 1-2, 100x workflow
├─ v3-full/    six layers + GUIDE.md   ← start here
│  ├─ template/          copied into your project
│  ├─ server/            production compose files
│  ├─ renovate-runner/   Renovate as a separate GitLab project
│  └─ tests/             what was tested
├─ LICENSE
└─ THIRD_PARTY_NOTICES.md
```

## 📜 License

[MIT](LICENSE). Parts adapted from other projects and the licenses of the tools this pack calls are listed in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
