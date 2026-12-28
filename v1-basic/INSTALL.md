# Installing on Windows (PowerShell)

Every command below was checked against each repo's official README on
27 Dec 2026. Commands starting with `/` are typed inside Claude Code, the
rest in PowerShell.

> [!NOTE]
> These steps use Claude Code. The pack works with any coding agent that reads
> `AGENTS.md` (Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, ...). For
> their install commands, see [`AGENT-SUPPORT.md`](../AGENT-SUPPORT.md).

## 0. Prerequisites (once per laptop)

```powershell
node -v      # at least v20 for Playwright MCP; v24.15+ if you want context-mode
python --version   # used by the ui-ux-pro-max search script
git --version      # Git for Windows, required for context-mode
claude --version
```

If Node is below 24.15 and you want context-mode, upgrade first
(e.g. `winget install OpenJS.NodeJS`). Without context-mode, Node 20/22 is enough.

## 1. Copy the `template/` folder into the project root

Use the script that comes with the pack. It **never overwrites** existing
files, and only adds `.gitignore` lines that are not there yet.

```powershell
cd C:\Users\you\Downloads\vibecode-ready2prod\v1-basic
powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name" -Agent claude
```

`-Agent` picks which agents get their config files (`claude`, `codex`,
`cursor`, `copilot`, `gemini`, `opencode`, or `all`). On macOS/Linux use
`bash install-pack.sh <project-folder> claude`.

The script lists the files it skipped because they already exist. Merge them
by hand:

- **`.gitlab-ci.yml` already exists** (the most common case): do not
  overwrite it, add this to the existing file:

  ```yaml
  include:
    - local: ci/security.gitlab-ci.yml
  ```

  If that file has its own `stages:` list, make sure `test` is in it.
- **`AGENTS.md` or `CLAUDE.md` already exists**: paste the "Work order" and
  "Project rules" sections into `AGENTS.md`, and make sure `CLAUDE.md` has the
  `@AGENTS.md` import line.
- **`.claude\settings.json` already exists**: add the `extraKnownMarketplaces`,
  `enabledPlugins`, and `enabledMcpjsonServers` entries from the pack.

## 2. Workflow skill: superpowers

Inside Claude Code (opened in the project folder):

```
/plugin install superpowers@claude-plugins-official
```

## 3. Design skill: ui-ux-pro-max

```
/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
/plugin install ui-ux-pro-max@ui-ux-pro-max-skill
```

If it fails with a "symbolic link" message, use the CLI route from PowerShell:

```powershell
npx ui-ux-pro-max-cli init --ai claude
```

Note: the pack's `.claude\settings.json` already registers these two plugins
for the project. Teammates who open the project are offered the install
after they accept the "trust this folder" dialog.

## 4. Browser checks: Playwright MCP

No command needed. The `.mcp.json` in the project root already defines the
`playwright` server. The first time you open `claude` in the project folder:

1. Accept the trust folder dialog.
2. Approve the `playwright` server if asked.
3. Check: `claude mcp get playwright` should show connected.

Playwright MCP uses the Google Chrome installed on the laptop. Without
Chrome, add `"--browser=msedge"` to `args` in `.mcp.json` (Edge is always
on Windows).

If it fails to start with an error like `spawn npx ENOENT`, change the
server block in `.mcp.json` to:

```json
"playwright": {
  "command": "cmd",
  "args": ["/c", "npx", "-y", "@playwright/mcp@0.0.88", "--isolated", "--viewport-size=1366x768", "--output-dir=.playwright-mcp"]
}
```

## 5. Saving context: context-mode (optional, per laptop)

Install it for your user, not the project, because this plugin installs a
hook that intercepts tool output and needs Node 24.15+.

```powershell
claude plugin marketplace add mksglu/context-mode
claude plugin install context-mode@context-mode
```

Restart Claude Code, then type `/ctx-doctor`. Every check should PASS.

Its license is the Elastic License 2.0: free to use, including for work,
but it may not be resold as a hosted service.

## 6. Animation: transitions.dev (optional, per project)

Install it only if the project really needs UI animation:

```powershell
npx skills add Jakubantalik/transitions.dev -s transitions-dev
```

License: the transitions and skill may be used in personal and commercial
projects. The only restriction is redistributing the library as a competing
transition kit. The CLI is MIT. The 15 Pro transitions need a paid account
and are not used here.

## 7. Check everything

In Claude Code:

```
/plugin
/mcp
```

`superpowers`, `ui-ux-pro-max` (and `context-mode` if installed) should show
in the plugin list, and `playwright` should be connected in `/mcp`.

Quick test: ask for "add a simple profile page". If everything is installed,
the agent starts with planning questions (brainstorming), reads `DESIGN.md`,
and at the end opens the browser to check at 1366 and 390 wide.

## 8. GitLab CI

Push to GitLab. The first pipeline on the default branch will run:

- **security:secrets** (gitleaks): scans the entire git history. If it is
  red, a secret was committed at some point. Revoke or rotate the secret
  first, then decide whether to clean the history or just record it in
  `.gitleaks.toml`.
- **security:code** (semgrep) and **security:dependencies** (trivy): orange
  when there are findings. They do not block.

The runner needs internet access to `semgrep.dev` (rulesets) and
`mirror.gcr.io` or `ghcr.io` (the trivy vulnerability database). If company
runners are blocked from those, ask DevOps first.
