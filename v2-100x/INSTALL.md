# Installing pack v2 (100x flow) on Windows PowerShell

The 100x commands below are copied from the official install docs for
release **0.2.0** (27 Dec 2026). 100x is still **beta**. Commands starting
with `/` are typed in Claude Code, the rest in PowerShell.

> [!NOTE]
> These steps use Claude Code. 100x itself also installs for Codex, Cursor,
> Gemini CLI, Copilot, and OpenCode through `~/.agents/skills`. The pack works with any coding agent that reads
> `AGENTS.md` (Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, ...). For
> their install commands, see [`AGENT-SUPPORT.md`](../AGENT-SUPPORT.md).

## 0. Prerequisites

```powershell
node -v          # at least v22 for 100x (v24.15+ if you want context-mode)
git --version    # Git for Windows is required: 100x runs judge commands through its sh.exe
python --version # used by the ui-ux-pro-max search script
claude --version
```

## 1. If you installed pack v1: turn superpowers off

100x and superpowers both control the workflow. Use one of them.
In Claude Code:

```
/plugin uninstall
```

then pick `superpowers`. If you want to keep it for other projects, use
`/plugin disable`. The `.claude\settings.json` in pack v2 also turns
superpowers off for this project only.

## 2. Install the 100x tool (once per laptop)

Download the release, check its SHA-256, then install. If the checksum does
not match, nothing is installed.

```powershell
cd $env:TEMP
curl.exe -fsSLO https://github.com/DeadInternetStudios/100x-engineer-skill/releases/download/v0.2.0/100x-engineer-skill-0.2.0.tgz
if ((Get-FileHash .\100x-engineer-skill-0.2.0.tgz -Algorithm SHA256).Hash -eq 'cac676c7317f21c1a6bfa846460b706181edfcc3fbe3ac9e8b719312a50d8ed1') { npm install -g .\100x-engineer-skill-0.2.0.tgz; if ($LASTEXITCODE -eq 0) { 100x install } } else { Write-Error 'The checksum does not match. Nothing was installed.' }
```

Claude Code reads skills from its own folder (`~\.claude\skills`), so link
them there too:

```powershell
100x install --also claude
100x browsers      # Playwright + Chromium for 100x shots, version and hash pinned
100x doctor        # everything should be ok, except "judge" until step 4 is done
```

## 3. Make it cheap and safe (once per laptop)

```powershell
100x config preset lite --global          # 1 polish pass, at most 2 judge rounds
100x config set deploy.preview off --global
```

- `lite`: long runs stay light. Models and proof checks do not change.
- `deploy.preview off`: by default 100x deploys a preview automatically when
  the project has a deploy setup and you are signed in to the platform. Turn
  it off for company repos.

## 4. Pick the builder and judge models

Open Claude Code in the project folder, then:

```
/100x-setup
```

Answer with your subscription plan (Pro, Max, or Ultra). 100x defaults:

| Plan | Builder | Judge | Preset |
|---|---|---|---|
| Pro | Sonnet | Opus | lite |
| Max | Opus | Fable | standard |
| Ultra | Opus (max) | Fable | standard |

Name the plan yourself; 100x does not detect it. On Pro, the lite preset
turns on automatically. The judge must be a different model from the builder.

## 5. Copy the template into the project

```powershell
cd C:\Users\you\Downloads\vibecode-ready2prod\v2-100x
powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name" -Agent claude
```

The script never overwrites existing files. Merge the skipped ones by hand:

- `.gitlab-ci.yml` already exists: add

  ```yaml
  include:
    - local: ci/security.gitlab-ci.yml
  ```

  and make sure `test` is in the `stages:` list.
- `AGENTS.md` or `CLAUDE.md` already exists: paste the "Modes in use" and "Project rules" sections into `AGENTS.md`, and make sure `CLAUDE.md` has the `@AGENTS.md` import line.
- `.claude\settings.json` already exists: add the `extraKnownMarketplaces`
  and `enabledPlugins` entries from the pack.

## 6. Design skill: ui-ux-pro-max

Same as v1:

```
/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
/plugin install ui-ux-pro-max@ui-ux-pro-max-skill
```

## 7. Optional

- **context-mode** (saves context, Node 24.15+, Elastic 2.0 license):

  ```powershell
  claude plugin marketplace add mksglu/context-mode
  claude plugin install context-mode@context-mode
  ```

- **Playwright MCP** for manual exploring in the browser: copy the file for
  your agent from `optional\` (`.mcp.json` for Claude Code and Copilot,
  `.cursor\`, `.codex\`, `.gemini\`, `opencode.json`) to the project root. Not required, since 100x
  already has `100x shots` for screen checks. Every MCP server adds its
  tool list to the context of every session.
- **transitions.dev**: `npx skills add Jakubantalik/transitions.dev -s transitions-dev`

## 8. Check

```
/plugin
```

`ui-ux-pro-max` on, `superpowers` off. Then try one small fix:

```
/100x the Save button on the profile page does not save the phone number
```

If everything is installed, the agent shows the bug first, fixes it, then
runs the same steps again and writes down the proof.

## 9. If it stops at a quota limit

Progress is saved in `.100x\STATE.md`. After the quota resets, in the same
folder:

```
/100x-continue
```

## Notes

- `/100x-overnight` installs a scheduled "watchdog" on the laptop so an
  overnight run does not stop. Turn it off with `100x config set watchdog.mode off`
  if you do not want a scheduled task.
- 100x keeps its work in `.100x\` (excluded from git automatically) and
  `verify\ledger.tsv`.
- GitLab CI (layer 2) is identical to v1. See step 8 of the v1 INSTALL.md.
