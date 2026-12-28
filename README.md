# vibecode-ready2prod

A copy-ready pack that keeps web apps built with an AI agent (Claude Code)
tidy, secure, and able to reach production. It contains agent working rules,
design rules, a GitLab CI pipeline with security checks, and examples for
deployment and server monitoring.

Made for React/PWA web projects on GitLab, with a Windows laptop. Every
example uses synthetic data.

![Flow from laptop to production](v3-full/diagram/flow.png)

## Pick a version

| Folder | Contents | Good for |
|---|---|---|
| [`v3-full/`](v3-full/) | Six layers, from laptop to production, plus a step-by-step `GUIDE.md` | **Start here** |
| [`v1-basic/`](v1-basic/) | Layers 1 and 2 only, superpowers workflow | Repos that only need the agent + security CI |
| [`v2-100x/`](v2-100x/) | Layers 1 and 2 with the 100x workflow | Personal projects or POCs, if you want to try 100x |

v3 uses superpowers. If you want 100x, take the `CLAUDE.md` from v2. Never
use both together.

## Six layers (v3)

| # | Layer | Tools |
|---|---|---|
| 1 | Agent writes code | superpowers, ui-ux-pro-max + DESIGN.md, Modern Web Guidance, Playwright MCP, context-mode (optional) |
| 2 | Guard on every push | gitleaks (blocks), semgrep, trivy, promptfoo, legacy-scan |
| 3 | Maintenance | Renovate |
| 4 | Attack tests on staging | ZAP, nuclei, garak (manual, only against your own staging) |
| 5 | Deploy | image built once, released by tag, Coolify or Dokploy |
| 6 | Production | CrowdSec, Uptime Kuma, Langfuse |

## Quick start

1. Read `v3-full/GUIDE.md`.
2. Install the agent skills in Claude Code as described in `v3-full/INSTALL.md`.
3. Copy the template into your project without overwriting existing files:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\v3-full\install-pack.ps1 -Project "C:\work\project-name"
   ```

4. Push to GitLab and watch your first pipeline.

The example project rules in `CLAUDE.md` and `DESIGN.md` come from an
Indonesian public service app (Indonesian UI text, "27 Des 2026" dates,
"Rp 1.250.000" currency, a green theme). Change them to fit your project.

## For company repos

Layers 1 and 2 are safe to use anywhere. Layers 3 to 6 touch servers,
registries, and staging, so in company repos run them **only after your
DevOps team agrees**. Without the `DEPLOY_TARGET` variable, the v3 pipeline
only runs build, tests, and security checks.

Only point attack tests (ZAP, nuclei, garak) at apps you own or have
written permission to test.

## Tested and not tested

Tested in a Linux sandbox with gitlab-ci-local, sample projects with fake
secrets and vulnerable libraries planted on purpose, local containers, and
mock deploy APIs. Details are in `*/tests/TEST-RESULTS*.md`.

Not tested yet: a real GitLab Runner, real Coolify and Dokploy, Claude Code
on Windows, full CrowdSec, running Langfuse, and Telegram alerts. Treat this
pack as a starting point to try in your own environment.

## License

MIT, see [`LICENSE`](LICENSE). Parts taken from other projects and the
licenses of the tools it calls are listed in
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
