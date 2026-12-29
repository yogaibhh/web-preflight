# Using the pack with any coding agent

Only layer 1 (the agent on your laptop) depends on which coding agent you use.
Layers 2 to 6 are GitLab CI jobs, Docker images, and server compose files, so
they work the same whatever agent wrote the code.

Layer 1 has three parts:

1. **Rules:** `AGENTS.md`, one file every agent reads (directly or through a
   small pointer file). Edit the rules there only.
2. **MCP servers:** Playwright for browser checks and Context7 for library docs,
   configured in each agent's own file format.
3. **Skills:** superpowers, ui-ux-pro-max, Modern Web Guidance, context-mode
   (and 100x in pack v2), installed per agent.

Pick your agents when you copy the template:

```powershell
# Windows
powershell -ExecutionPolicy Bypass -File .\v3-full\install-pack.ps1 -Project "C:\work\my-app" -Agent codex,cursor
```

```bash
# macOS / Linux / WSL / Git Bash
bash v3-full/install-pack.sh ~/work/my-app codex,cursor
```

Agents: `claude`, `codex`, `cursor`, `copilot`, `gemini`, `opencode`, or `all`
(default). `AGENTS.md` is always copied. The API files, the AI test files, and the
choice between GitHub and GitLab have [their own options](v3-full/INSTALL.md#b-copy-the-template-into-the-repo).

## 1. Rules: who reads what

| Agent | Reads the rules from | File the pack adds |
|---|---|---|
| OpenAI Codex | `AGENTS.md` natively | none needed |
| Cursor | `AGENTS.md` natively | none needed |
| GitHub Copilot (CLI, coding agent, VS Code) | `AGENTS.md` natively | none needed |
| OpenCode | `AGENTS.md` natively | none needed |
| Gemini CLI | `GEMINI.md` by default | `.gemini/settings.json` sets `context.fileName` to `AGENTS.md` |
| Claude Code | `CLAUDE.md` | `CLAUDE.md` imports the rules with `@AGENTS.md` |
| Windsurf, Zed, Cline, Amp, Factory, and others | `AGENTS.md` (per the agents.md list) | none needed |

Zed uses the first rules file it finds, and `AGENTS.md` comes before
`CLAUDE.md` in its list, so keep stray `.cursorrules` or `.rules` files out of
the repo.

## 2. MCP servers: one config per agent

All of them run the same two pinned servers:

- `npx -y @playwright/mcp@0.0.88 --isolated --viewport-size=1366x768 --output-dir=.playwright-mcp`
- `npx -y @upstash/context7-mcp@4.9.20`, which works without an account. [What it sends and how to leave it out](v3-full/INSTALL.md#context7)

| Agent | File in the template | Notes |
|---|---|---|
| Claude Code | `.mcp.json` | Approve the `playwright` and `context7` servers the first time you open `claude` in the folder |
| GitHub Copilot (CLI and VS Code) | `.mcp.json` (same file, `mcpServers` format) | Copilot CLI only loads it once the folder is trusted |
| Cursor | `.cursor/mcp.json` | |
| Gemini CLI | `.gemini/settings.json` | Same file also points Gemini at `AGENTS.md` |
| OpenAI Codex | `.codex/config.toml` | Codex only reads project config once you trust the project |
| OpenCode | `opencode.json` | |
| Windsurf | none (global only) | Add the standard `mcpServers` block to Windsurf's global MCP config, see its MCP docs |

## 3. Skills: install commands per agent

Commands are copied from each skill's own README (checked 28 Dec 2026).
"Not listed" means the skill's README gives no install route for that agent;
the rules in `AGENTS.md` still tell the agent to do the same steps by hand.

### superpowers (workflow)

| Agent | Install |
|---|---|
| Claude Code | `/plugin install superpowers@claude-plugins-official` |
| OpenAI Codex | In Codex, `/plugins`, search `superpowers`, Install Plugin (official Codex marketplace) |
| Cursor | In Cursor Agent chat: `/add-plugin superpowers` |
| GitHub Copilot CLI | `copilot plugin marketplace add obra/superpowers-marketplace` then `copilot plugin install superpowers@superpowers-marketplace` |
| Gemini CLI | `gemini extensions install https://github.com/obra/superpowers` |
| OpenCode | Tell OpenCode: `Fetch and follow instructions from https://raw.githubusercontent.com/obra/superpowers/refs/heads/main/.opencode/INSTALL.md` |
| VS Code Copilot chat | Not listed |

### ui-ux-pro-max (UX rules)

One CLI for every agent: `npm install -g ui-ux-pro-max-cli`, then in the
project run `uipro init --ai <agent>` with `claude`, `codex`, `cursor`,
`copilot`, `gemini`, `opencode`, `windsurf`, or `all`. Claude Code can also
use `/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill` and
`/plugin install ui-ux-pro-max@ui-ux-pro-max-skill`.

Note: `uipro init` also adds the author's related skills (design system,
brand, slides, banners) next to `ui-ux-pro-max`. Delete the ones you do not want.

### Modern Web Guidance (modern HTML/CSS/JS)

Needs Node 22+. Telemetry is turned off by the template's `.mwgrc`.

| Agent | Install |
|---|---|
| Claude Code | `/plugin marketplace add GoogleChrome/modern-web-guidance` then `/plugin install modern-web-guidance@googlechrome` |
| OpenAI Codex | `codex plugin marketplace add GoogleChrome/modern-web-guidance` then `codex plugin add modern-web-guidance@googlechrome` |
| GitHub Copilot CLI | `copilot plugin marketplace add GoogleChrome/modern-web-guidance` then `copilot plugin install modern-web-guidance@googlechrome` |
| Cursor, Gemini CLI, OpenCode, others | `npx skills add GoogleChrome/modern-web-guidance -a <agent>` (e.g. `cursor`, `gemini-cli`, `opencode`), or the wizard `npx modern-web-guidance@latest install` |

### context-mode (optional, saves context)

Needs Node 24.15+. License: Elastic 2.0 (source-available).

| Agent | Install |
|---|---|
| Claude Code | `claude plugin marketplace add mksglu/context-mode` then `claude plugin install context-mode@context-mode` |
| OpenAI Codex | `codex plugin marketplace add mksglu/context-mode`, `codex plugin add context-mode@context-mode`, then `context-mode setup --agents codex` |
| Gemini CLI | `gemini extensions install https://github.com/mksglu/context-mode` |
| OpenCode | `opencode plugin add context-mode` |
| GitHub Copilot CLI | `npm i -g context-mode` then `context-mode setup --agents copilot-cli` |
| VS Code Copilot | `npm i -g context-mode` then `context-mode setup --agents vscode` |
| Cursor | Not listed |

### 100x (pack v2 only)

`100x install` puts its skills in `~/.agents/skills`, which Codex, Cursor,
Gemini CLI, GitHub Copilot, and OpenCode read. Add `--also claude` for Claude
Code. The author says full 100x runs were only done in Cursor and Claude Code;
the other agents are listed from their docs. Install steps: [`v2-100x/INSTALL.md`](v2-100x/INSTALL.md).

## What was tested in the sandbox

| Check | Result |
|---|---|
| `install-pack.sh` and `install-pack.ps1` (PowerShell 7) with `all`, `codex,cursor`, `claude`, an unknown agent, and an existing `AGENTS.md` | Right files per agent, existing files kept, unknown agent rejected |
| Codex CLI 0.180.0: `codex mcp list` and `codex debug prompt-input` on a trusted copied project | Playwright server listed, `AGENTS.md` in the prompt |
| Gemini CLI 0.74.1: `gemini mcp list` | Playwright server connected |
| OpenCode 1.19.6: `opencode mcp list` | Playwright server connected |
| GitHub Copilot CLI 1.0.129: `copilot mcp list` on a trusted folder | Playwright server listed from `.mcp.json` |
| Claude Code: `claude mcp list` | Playwright server listed, waiting for approval as expected |
| Codex: Modern Web Guidance plugin install | Installed, 1.0.5 |
| Copilot CLI: superpowers and Modern Web Guidance plugin installs | Installed (15 and 2 skills) |
| Gemini CLI: superpowers extension install | Installed, 7.1.0 |
| `uipro init --ai` for codex, cursor, gemini, opencode, copilot | Skill files written |
| `npx skills add` Modern Web Guidance for cursor, gemini-cli, opencode | Installed into `.agents/skills` |

Not tested: Cursor and Windsurf themselves (no CLI available here), whether
Gemini CLI loads `AGENTS.md` through `context.fileName` in a real session,
whether Claude Code follows the `@AGENTS.md` import in a real session, and
any agent running a real task (that needs model accounts).
