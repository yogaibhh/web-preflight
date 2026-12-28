<p>
<picture>
  <source media="(max-width: 600px) and (prefers-color-scheme: dark)" srcset=".github/assets/banner-narrow-dark.svg">
  <source media="(max-width: 600px)" srcset=".github/assets/banner-narrow-light.svg">
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/banner-wide-dark.svg">
  <img src=".github/assets/banner-wide-light.svg" width="100%" alt="vibecode-ready2prod: rules, checks and deploys for the web app your AI agent wrote. A commit travels from the agent through checks, image, staging and tag to production. A commit with a leaked secret is stopped at the checks.">
</picture>
</p>

Your agent built a web app and it runs on localhost. This pack is what you copy into that repo next: rules the agent has to follow, a GitLab pipeline that stops leaked secrets, and a deploy that only turns green once the new version is really live.

It works with Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, and any other agent that reads `AGENTS.md`.

[Quick start](#quick-start) · [What you get](#what-lands-in-your-repo) · [Six layers](#the-six-layers) · [What was tested](#what-was-tested) · [Full guide](v3-full/GUIDE.md)

## Quick start

You need Git, Node 22 or newer, a GitLab project, and a coding agent.

**1. Copy the pack into your project.** Files you already have are never overwritten, only `.gitignore` gets a few extra lines.

```powershell
# Windows
git clone https://github.com/yogaibhh/vibecode-ready2prod.git
cd vibecode-ready2prod\v3-full
powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\my-app" -Agent claude
```

```bash
# macOS, Linux
git clone https://github.com/yogaibhh/vibecode-ready2prod.git
cd vibecode-ready2prod/v3-full
bash install-pack.sh ~/work/my-app claude
```

Swap `claude` for `codex`, `cursor`, `copilot`, `gemini`, `opencode`, a list like `codex,cursor`, or `all`.

**2. Install the agent skills.** For Claude Code (other agents: [AGENT-SUPPORT.md](AGENT-SUPPORT.md)):

```bash
claude plugin install superpowers@claude-plugins-official
claude plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill
claude plugin marketplace add GoogleChrome/modern-web-guidance
claude plugin install modern-web-guidance@googlechrome
```

**3. Make it yours.** `DESIGN.md` ships with an example green theme and `AGENTS.md` with example project rules. Your agent will follow them as written, so change them first. If the app calls an API, [set its address per environment](v3-full/INSTALL.md#api-address-per-environment).

**4. Push to GitLab** and watch the first pipeline.

> [!TIP]
> Until you set the `DEPLOY_TARGET` variable, the pipeline only builds, tests, and scans. You can try it in a company repo without deploying anything.

From here, [GUIDE.md](v3-full/GUIDE.md) walks you from the first branch to production and back again if a release goes wrong.

## What lands in your repo

```
my-app/
├─ AGENTS.md              how the agent works: plan, design, test, code, look, review
├─ DESIGN.md              the only source of colors, type, and spacing
├─ .gitlab-ci.yml         the pipeline
├─ ci/                    its parts: security, image, deploy, staging tests
├─ Dockerfile             non-root nginx, pinned versions
├─ nginx/                 security headers, API address per environment
├─ renovate.json          update rules
└─ .mcp.json, .cursor/    browser checks, only for the agents you picked
```

What happens when a check finds something:

| Check | Result |
|---|---|
| Leaked secret (gitleaks) | **Stops** the merge and the staging deploy |
| Lint, tests, or build fail | **Stops** the merge and the staging deploy |
| Risky code (semgrep), vulnerable libraries (trivy) | Warns, until you switch it to block |
| Weak AI prompts (promptfoo), old web patterns (legacy-scan) | Warns |

To stop a merge, GitLab needs the setting "Pipelines must succeed". It is in the [one-time setup](v3-full/GUIDE.md#12-protect-branches-and-tags-in-gitlab).

## The six layers

Take only the layers you need. The attack tests need a staging app, which layer 5 can give you.

| | Layer | Built with | Set up |
|:-:|---|---|---|
| 1 | **Agent rules** and browser checks | [superpowers](https://github.com/obra/superpowers), [ui-ux-pro-max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill), [Modern Web Guidance](https://github.com/GoogleChrome/modern-web-guidance), [Playwright MCP](https://github.com/microsoft/playwright-mcp) | [Install](v3-full/INSTALL.md#a-layer-1-the-agent-on-your-laptop) |
| 2 | **Checks** on every push | [gitleaks](https://github.com/gitleaks/gitleaks), [semgrep](https://github.com/semgrep/semgrep), [trivy](https://github.com/aquasecurity/trivy), [promptfoo](https://github.com/promptfoo/promptfoo) | [Install](v3-full/INSTALL.md#b-copy-the-template-into-the-repo) |
| 3 | **Updates** as merge requests | [Renovate](https://github.com/renovatebot/renovate) | [Runner](v3-full/renovate-runner/README.md) |
| 4 | **Attack tests** on staging | [ZAP](https://github.com/zaproxy/zaproxy), [nuclei](https://github.com/projectdiscovery/nuclei), [garak](https://github.com/NVIDIA/garak) | [Guide](v3-full/GUIDE.md#51-pre-release-checks) |
| 5 | **Deploy** and rollback | Docker, [Coolify](https://github.com/coollabsio/coolify) or [Dokploy](https://github.com/Dokploy/dokploy) | [Guide](v3-full/GUIDE.md#14-coolify-or-dokploy-personal-projects) |
| 6 | **Production** watch | [CrowdSec](https://github.com/crowdsecurity/crowdsec), [Uptime Kuma](https://github.com/louislam/uptime-kuma), [Langfuse](https://github.com/langfuse/langfuse) | [Servers](v3-full/server/README.md) |

Layers 1 and 2 are fine in any repo. Layers 3 to 6 touch servers, registries, and staging, so in a company repo ask your DevOps team first.

> [!WARNING]
> Point the attack tests only at apps you own or have written permission to test.

## Does it fit your app?

**Yes** if it is a React or Vite app that builds to static files, has a `package-lock.json`, and lives on GitLab.

**Partly** if there is a backend. `Dockerfile.api` for FastAPI is included, but the pipeline does not build, test, or deploy it yet.

**Not yet** for Next.js with server rendering, or for GitHub Actions. Layer 1 still works there, the CI jobs would need porting.

## What was tested

The pack was tested in a Linux sandbox and on Windows 11, with planted secrets, mock servers, and local containers. It has not shipped a real app yet.

| Tested | Not tested yet |
|---|---|
| Planted secrets, risky code, and vulnerable libraries are caught | A real GitLab Runner and its merge request widgets |
| Install scripts on Linux and Windows | Coolify and Dokploy servers, only mock APIs so far |
| Agent configs load in Claude Code, Codex, Copilot, Gemini CLI, OpenCode | Cursor, and agents doing a full task by these rules |
| ZAP, nuclei, and garak against local containers | CrowdSec blocking, Langfuse running, Telegram alerts |

Every check and its result: [v3](v3-full/tests/TEST-RESULTS-v3.md), [v2](v2-100x/tests/TEST-RESULTS-v2.md), [v1](v1-basic/tests/TEST-RESULTS.md).

## Questions

<details>
<summary><b>What are v1-basic and v2-100x?</b></summary>

<br>

Smaller versions with layers 1 and 2 only. [`v1-basic`](v1-basic/) uses the superpowers workflow. [`v2-100x`](v2-100x/) uses 100x, which adds automatic screen checks in 6 sizes and a second model as judge, but it is in beta and uses more of your quota. Start with [`v3-full`](v3-full/) unless you only want rules and checks.

</details>

<details>
<summary><b>Does it cost anything to run?</b></summary>

<br>

The tools are free. Two jobs call a paid LLM API on each run: `security:prompt` and `staging-test:garak`. Neither runs until you give it a key or turn it on. All tools are open source except the optional context-mode (source-available, Elastic License 2.0).

</details>

<details>
<summary><b>Why is some text in Indonesian?</b></summary>

<br>

The example rules come from an Indonesian public service app: UI text, dates like "27 Des 2026", and "Rp 1.250.000". They are marked as examples in `AGENTS.md` and `DESIGN.md`. Change them to your language and formats.

</details>

## License

[MIT](LICENSE). Adapted parts and the licenses of the tools are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
