# v2 test results (27 Dec 2026, Linux cloud sandbox)

## Tested

- **Download and verify the release:** the file `100x-engineer-skill-0.2.0.tgz`
  from the GitHub release page; its SHA-256 matches the official install docs.
- **Install:** `npm install -g` then `100x install --also claude` creates 14
  skill links in `~/.claude/skills` (13 100x modes + unslop-text).
  `100x doctor`: 25 of 27 checks ok. The other two are waiting on later
  steps: no judge picked yet (`/100x-setup`) and no Chromium yet.
- **Presets:** `100x config preset lite --global` and
  `100x config set deploy.preview off --global` run and are saved in config.
- **Screen checks (`100x shots`):** a test page with a 900px table and a 28px
  button with 11px text. Result: 4 broken (layout overflows on phone 360, 390,
  landscape, tablet) and 8 weak (buttons under 44px, text under 12px) across
  6 screen sizes, in 5.6 seconds. This was Playwright MCP's job in v1, which
  is why MCP is optional in v2.
  Note: the Chromium for this test came from the official Playwright 1.65.1
  image, because browser downloads were blocked in the sandbox. On a laptop,
  `100x browsers` downloads it.
- **Skill name clashes:** none of the 14 100x skills share a name with
  ui-ux-pro-max, Playwright MCP, or context-mode. The only real clash is
  with superpowers (both control the workflow), so superpowers is turned off
  in `.claude/settings.json`.
- **CLAUDE.md:** 100x reads the project `CLAUDE.md` and puts it ahead of its
  own default rules (stated in its SKILL.md). The v2 CLAUDE.md does not
  forbid subagents or a second model, so it does not block the judge.
- **`install-pack.ps1`:** runs on PowerShell 7 and does not overwrite an
  existing `.gitlab-ci.yml`.

## NOT tested yet

- **A real 100x run in Claude Code** (`/100x`, judge, `100x finish`,
  REPORT.html). That uses your account's quota, so it was not run.
- **Windows:** install, skill junctions, Git for Windows `sh.exe`, and
  `100x browsers`. The author notes that some Windows install paths are not
  measured yet.
- A cross-vendor judge (Claude + Codex) has never succeeded according to its
  own docs. This pack uses Claude model judges only.
