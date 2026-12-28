# Web agent pack: layer 1 (agent) + layer 2 (security CI)

One folder you can copy into any web project (React/PWA, GitLab). It makes
your coding agent (Claude Code, Codex, Cursor, Copilot, Gemini CLI, OpenCode, ...)
work in the same order in every project, and GitLab
automatically checks for secrets, risky code, and vulnerable libraries on
every push.

## Contents

```
v1-basic/
├─ README.md               this file
├─ INSTALL.md              install steps for Windows PowerShell
├─ install-pack.ps1/.sh   copies the template into a project without overwriting files (pick agents with -Agent)
├─ template/               copied into the project root
│  ├─ AGENTS.md            agent work order for every agent: plan, design, code, browser check, review
│  ├─ CLAUDE.md            imports AGENTS.md for Claude Code
│  ├─ .cursor/ .gemini/ .codex/ opencode.json   Playwright MCP for other agents
│  ├─ DESIGN.md            example green visual style (#1B5E37), contrast checked to AA
│  ├─ .mcp.json            Playwright MCP (version pinned to 0.0.88)
│  ├─ .claude/settings.json  project plugin list: superpowers + ui-ux-pro-max
│  ├─ .gitlab-ci.yml       minimal example (only if the project has none)
│  ├─ ci/security.gitlab-ci.yml   gitleaks, semgrep, trivy jobs (+ image scan and promptfoo examples, commented out)
│  ├─ .gitleaks.toml       gitleaks config + place for exceptions
│  ├─ .semgrepignore       folders semgrep skips
│  ├─ .trivyignore         place for deliberately ignored CVEs
│  └─ .gitignore.additions  lines for .gitignore
└─ tests/
   ├─ make-sample.sh       builds a deliberately vulnerable sample project for testing
   └─ TEST-RESULTS.md      what was and was not tested
```

## Layer 1: agent (any coding agent)

The table shows the Claude Code route. For other agents, see
[`AGENT-SUPPORT.md`](../AGENT-SUPPORT.md).

| Role | Tool | Installed in | License |
|---|---|---|---|
| Workflow | [obra/superpowers](https://github.com/obra/superpowers) | plugin, per project | MIT |
| UI rules | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | plugin, per project | MIT |
| Visual style | `DESIGN.md` (format from [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md)) | file in the repo | MIT (format source) |
| Browser checks | [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp) | `.mcp.json` in the repo | Apache-2.0 |
| Saving context (optional) | [mksglu/context-mode](https://github.com/mksglu/context-mode) | plugin, per laptop | Elastic 2.0 |
| Animation (optional) | [Jakubantalik/transitions.dev](https://github.com/Jakubantalik/transitions.dev) | skill, per project | mixed, see INSTALL.md |

`AGENTS.md` ties everything into one order. The most important part: the
agent may not say it is done before opening the app in Playwright at 1366px
and 390px wide, clicking through the main flow, and checking console errors.

## Layer 2: GitLab CI

| Job | Tool | When it finds a problem |
|---|---|---|
| `security:secrets` | gitleaks v8.30.1 | **Fails**, deploy is held back |
| `security:code` | semgrep 1.190.0, JS/TS/React/Python rulesets | Orange (warning) |
| `security:dependencies` | trivy 0.77.0, libraries + Dockerfile/K8s | Orange (warning) |

- In an **MR**: gitleaks scans only the MR commits, semgrep reports only new
  findings. Old findings do not turn a new MR red.
- On the **default branch**: gitleaks scans the entire git history.
- Results show in the pipeline **Tests** tab (gitleaks, semgrep) and the MR
  **Code Quality** widget (trivy). Both are on GitLab Free. The SAST widget
  is Ultimate only, but the report file is still saved.
- Once old findings are fixed, change `allow_failure: true` to `false` on
  the semgrep and trivy jobs so they block too.

## Quick start

1. Read `INSTALL.md` and run `install-pack.ps1` against your project folder.
2. Install the skills in your agent (see INSTALL.md or [`AGENT-SUPPORT.md`](../AGENT-SUPPORT.md)).
3. Add `include: - local: ci/security.gitlab-ci.yml` to the project's `.gitlab-ci.yml`.
4. Push. If `security:secrets` is red on the first pipeline, there is an old
   secret in the git history: revoke or rotate it first.

## Things for you to decide

- **Company repos.** The pack is safe to copy, but adding new CI and
  plugins to a company boilerplate should happen with your DevOps team and
  manager in the loop, especially if company runners cannot reach the
  internet (semgrep.dev, mirror.gcr.io).
- **context-mode** installs a hook that intercepts tool output on your
  laptop. Its license is not pure open source (Elastic 2.0). Optional.
- **superpowers** is strict: its test-driven-development skill can delete
  code written before the tests. Great for new features, can get in the way
  of small fixes. AGENTS.md already allows a short plan for small changes.
