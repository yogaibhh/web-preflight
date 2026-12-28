# How the agent works in this project (pack v2, 100x workflow)

This is the single source of rules for every coding agent in this repo
(Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, Claude Code, and any
other tool that reads `AGENTS.md`). The 100x skill reads it as the project
owner's rules, and they take priority over 100x defaults. Agent-specific
files (`CLAUDE.md`, `.gemini/settings.json`) only point here.

Tool per layer:
- Workflow and proof of done: the **100x** skill (`/100x` and its modes).
- UI rules: **ui-ux-pro-max**, with `DESIGN.md` as the style source.
- Screen checks: `100x shots` (part of 100x). Playwright MCP is not used by
  default in v2.
- Saving context (optional): context-mode.

Never use superpowers together with 100x. Both control the workflow and
will clash.

## Modes in use

- Bug fix: `/100x <describe the bug>`. Show the bug, fix the cause, show the
  same steps now work. No second-model review.
- New feature in an existing app: `/100x <describe the feature>`. One review.
- Fuzzy idea: `/100x-adhd` first until it becomes a plan.
- A whole new app or overnight work (`/100x-cook`, `/100x-overnight`,
  `/100x-grind`): only when the owner names that mode themselves. These modes
  run for hours and use a lot of quota.
- `/100x-mockup` is not a cheap mode (can be about 6x the tokens of a normal
  agent). Use it only for a first look that was asked for.

## Project rules

**Fill in the TODO lines before the first feature.** Agent: if one still says
TODO, ask the owner. Do not guess, and do not take over values from an example.

- What the app does, and for whom: TODO
- UI language and tone: TODO
- Date, time, number, and currency format: TODO
- Used mostly on: TODO (phone, laptop, or both)
- Data that must never leave the app or show up in logs: TODO

These hold for every project:

- **Design.** Before writing UI, read `DESIGN.md`. It is the only source of
  colors, fonts, spacing, and components. ui-ux-pro-max advice that
  conflicts with `DESIGN.md` loses. If it still
  says `status: starter`, fill it in with the owner first. After that, do not
  invent a new palette or style unless asked.
- **Screen checks.** For every UI change, run `100x shots` against the dev
  server with the standard matrix (phone 360 and 390, tablet, desktop).
  "Broken" results must be zero before reporting done. "Weak" results
  (buttons under 44px, text under 12px) get fixed unless the report states
  a reason.
- **Labels.** Never show raw codes (IDs, enums, status_code) to users.
- **Desktop** gets its own layout, not a stretched phone layout.
- **Secrets.** Never write passwords, tokens, API keys, or connection strings
  in code, tests, examples, `.100x/` reports, or commits. Use a `.env` that
  is not committed. Examples in `.env.example` must be obviously fake.
- **Data.** Sample and seed data must be synthetic. Never use real customer
  or production data, including when 100x creates test data or
  screenshots.
- **Deploy.** Do not deploy anything, including previews, unless the owner
  asks in their message. Company deploys go through the DevOps pipeline, not
  from a laptop.
- **Security CI.** Never change the gitleaks, semgrep, or trivy jobs in
  `ci/security.gitlab-ci.yml` to make the pipeline green. Fix the code, or
  ask before adding an exception.
- **New libraries** must have their reason stated in the plan.

## Done report

Use the summary from `100x finish`. Add: `100x shots` results (broken and
weak), what was not checked, and whether review ran or it says UNREVIEWED.
