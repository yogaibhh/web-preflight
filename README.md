<p>
<picture>
  <source media="(max-width: 600px) and (prefers-color-scheme: dark)" srcset=".github/assets/banner-narrow-dark.svg">
  <source media="(max-width: 600px)" srcset=".github/assets/banner-narrow-light.svg">
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/banner-wide-dark.svg">
  <img src=".github/assets/banner-wide-light.svg" width="100%" alt="web-preflight: rules, checks and deploys for the web app your AI agent wrote. A commit travels from the agent through checks, image, staging and tag to production. A commit with a leaked secret is stopped at the checks.">
</picture>
</p>

Your agent built a web app and it runs on localhost. This pack is what you copy into that repo next: rules the agent has to follow, a pipeline for GitHub or GitLab that stops leaked secrets, and a deploy that only turns green once the new version is really live.

It works with Claude Code, Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, and any other agent that reads `AGENTS.md`.

[Quick start](#quick-start) · [Stay up to date](#stay-up-to-date) · [What you get](#what-lands-in-your-repo) · [Six layers](#the-six-layers) · [What was tested](#what-was-tested) · [Full guide](v3-full/GUIDE.md)

## Quick start

You need Git, Node 22 or newer, a project on GitHub or GitLab, and a coding agent.

**1. Copy the pack into your project.** Files you already have are never overwritten. Only `.gitignore` and `.gitattributes` get a few extra lines.

```powershell
# Windows
git clone https://github.com/yogaibhh/web-preflight.git
cd web-preflight\v3-full
powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\my-app" -Agent claude
```

```bash
# macOS, Linux
git clone https://github.com/yogaibhh/web-preflight.git
cd web-preflight/v3-full
bash install-pack.sh ~/work/my-app claude
```

Swap `claude` for `codex`, `cursor`, `copilot`, `gemini`, `opencode`, a list like `codex,cursor`, or `all`.

The script leaves out what your app may not need. Add these when they fit:

| Windows | macOS, Linux | When |
|---|---|---|
| `-Api` | `--api` | The app calls an API |
| `-Ai` | `--ai` | The app has an AI feature |
| `-Ci github` or `-Ci gitlab` | `--ci github` or `--ci gitlab` | The script picked the wrong pipeline. It looks at where `origin` points |

**2. Install the agent skills.** For Claude Code (other agents: [AGENT-SUPPORT.md](AGENT-SUPPORT.md)):

```bash
claude plugin install superpowers@claude-plugins-official
claude plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill
claude plugin marketplace add GoogleChrome/modern-web-guidance
claude plugin install modern-web-guidance@googlechrome
```

**3. Make it yours.** `DESIGN.md` is a neutral starter with six questions about your app, and the project rules in `AGENTS.md` have TODO lines. Answer them before the first screen, or your agent will ask. If the app calls an API, [set its address per environment](v3-full/INSTALL.md#api-address-per-environment).

**4. Push** and watch the first pipeline.

> [!TIP]
> The pipeline only builds, tests, and scans until you set the `DEPLOY_TARGET` variable, so you can try it in a company repo without deploying anything. To turn the deploy on: [GitHub](v3-full/INSTALL.md#deploy-from-github) or [GitLab](v3-full/GUIDE.md#14-coolify-or-dokploy-personal-projects).

From here, [GUIDE.md](v3-full/GUIDE.md) walks you from the first branch to production and back again if a release goes wrong.

## Stay up to date

The pack keeps changing. What is new is in the [changelog](CHANGELOG.md), what comes next in the [roadmap](ROADMAP.md). To bring the changes into your project, commit your work, then run this in the folder where you cloned the pack:

```bash
git pull
node update.mjs path/to/my-app --dry-run
node update.mjs path/to/my-app
```

The first `update.mjs` only shows what would change. The second one does it:

| Your file | What happens |
|---|---|
| You never changed it | It is replaced with the new version |
| You changed it | The pack's changes are merged into it. If you both changed the same lines, both versions stay in the file until you pick one |
| `DESIGN.md`, `prompts/`, the project rules in `AGENTS.md` | They stay yours. You are told when the pack's version changed |
| You deleted it | It does not come back |

Nothing is committed for you. Read `git diff`, then commit the update together with `.web-preflight.json`, which remembers the version you are on.

## What lands in your repo

```
my-app/
├─ AGENTS.md              how the agent works: plan, design, test, code, look, review
├─ DESIGN.md              the only source of colors, type, and spacing
├─ .github/               the pipeline on GitHub, with staging and a Production button, or
├─ .gitlab-ci.yml, ci/    the pipeline on GitLab, with deploy and staging tests
├─ Dockerfile             non-root nginx, pinned versions
├─ nginx/                 security headers, API address per environment
├─ renovate.json          update rules
└─ .mcp.json, .cursor/    browser checks, only for the agents you picked
```

What happens when a check finds something:

| Check | Result |
|---|---|
| Leaked secret (gitleaks) | **Stops** the merge, the image, and the staging deploy |
| Lint, tests, or build fail | **Stops** the merge, the image, and the staging deploy |
| The image does not start or serves the wrong headers (GitHub only) | **Stops** the merge and the staging deploy |
| Risky code (semgrep), vulnerable libraries (trivy) | Warns, until you switch it to block |
| A GitHub workflow that others can abuse (zizmor) | Warns |
| A page that is slow, hard to read, or hard to use with a screen reader (Lighthouse) | Warns |
| Files and packages that nothing uses (knip), old web patterns (legacy-scan), weak AI prompts (promptfoo) | Warns |

To stop a merge, the repo needs one setting: [a branch rule on GitHub](v3-full/INSTALL.md#github-actions) or ["Pipelines must succeed" on GitLab](v3-full/GUIDE.md#12-protect-branches-and-tags-in-gitlab).

## The six layers

Take only the layers you need. The attack tests need a staging app, which layer 5 can give you.

| | Layer | Built with | Set up |
|:-:|---|---|---|
| 1 | **Agent rules** and browser checks | [superpowers](https://github.com/obra/superpowers), [ui-ux-pro-max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill), [Modern Web Guidance](https://github.com/GoogleChrome/modern-web-guidance), [Context7](https://github.com/upstash/context7), [Playwright MCP](https://github.com/microsoft/playwright-mcp) | [Install](v3-full/INSTALL.md#a-layer-1-the-agent-on-your-laptop) |
| 2 | **Checks** on every push | [gitleaks](https://github.com/gitleaks/gitleaks), [semgrep](https://github.com/semgrep/semgrep), [trivy](https://github.com/aquasecurity/trivy), [zizmor](https://github.com/zizmorcore/zizmor), [Lighthouse](https://github.com/GoogleChrome/lighthouse), [knip](https://github.com/webpro-nl/knip), [promptfoo](https://github.com/promptfoo/promptfoo) | [Install](v3-full/INSTALL.md#b-copy-the-template-into-the-repo) |
| 3 | **Updates** as merge requests | [Renovate](https://github.com/renovatebot/renovate) | [Runner](v3-full/renovate-runner/README.md) |
| 4 | **Attack tests** on staging | [ZAP](https://github.com/zaproxy/zaproxy), [nuclei](https://github.com/projectdiscovery/nuclei), [garak](https://github.com/NVIDIA/garak) | [Guide](v3-full/GUIDE.md#51-pre-release-checks) |
| 5 | **Deploy** and rollback | Docker, [Coolify](https://github.com/coollabsio/coolify) or [Dokploy](https://github.com/Dokploy/dokploy) | [GitHub](v3-full/INSTALL.md#deploy-from-github), [GitLab](v3-full/GUIDE.md#14-coolify-or-dokploy-personal-projects) |
| 6 | **Production** watch | [CrowdSec](https://github.com/crowdsecurity/crowdsec), [Uptime Kuma](https://github.com/louislam/uptime-kuma), [Langfuse](https://github.com/langfuse/langfuse) | [Servers](v3-full/server/README.md) |

Layers 1 and 2 are fine in any repo. Layers 3 to 6 touch servers, registries, and staging, so in a company repo ask your DevOps team first.

> [!WARNING]
> Point the attack tests only at apps you own or have written permission to test.

## Does it fit your app?

**Yes** if it is a React or Vite app that builds to static files and has a `package-lock.json`. On GitLab you get all six layers. On GitHub you get all but the attack tests on staging (layer 4).

**Partly** if there is a backend. `Dockerfile.api` for FastAPI is included, but the pipeline does not build, test, or deploy it yet.

**Not yet** for Next.js with server rendering, or for the attack tests from GitHub Actions.

## What was tested

Every push to this repo tests the installers and the update on Linux and Windows, then runs the GitHub pipeline on a new Vite app and its deploy against a fake Coolify. One real app was built with the pack, [Cek Dulu](https://github.com/yogaibhh/cek-dulu-pesan). It passes the pipeline but has not been deployed.

| Tested | Not tested yet |
|---|---|
| Planted secrets, risky code, vulnerable libraries, unsafe workflows, and unused files are caught | A real GitLab Runner and its merge request widgets |
| GitHub Actions, up to a running Docker image | promptfoo with a real API key |
| Installing on Linux and Windows, and updating from every earlier version | Coolify and Dokploy servers, only fake ones so far |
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
<summary><b>What does a filled-in DESIGN.md look like?</b></summary>

<br>

See [the design of a public service app](examples/DESIGN-public-service.md). Use it for its shape, not its colors. The AI test example (`--ai`) comes from the same kind of app, so replace its Indonesian questions with your own.

</details>

## License

[MIT](LICENSE). Adapted parts and the licenses of the tools are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
