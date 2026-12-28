# How the agent works in this project

This is the single source of rules for every coding agent in this repo
(Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, Claude Code, and any
other tool that reads `AGENTS.md`). Agent-specific files (`CLAUDE.md`,
`.gemini/settings.json`, ...) only point here, so edit the rules in this file.

Skills in use: superpowers (workflow), ui-ux-pro-max (UX rules),
Modern Web Guidance (how to write modern HTML/CSS/JS), Playwright MCP (browser
checks), context-mode (saves context, optional).
One tool per layer. Do not install another skill that does the same job.
If a skill is not installed in your agent, follow the same steps by hand:
the rules below still apply.

## Which advice wins when they conflict

| Topic | Winner |
|---|---|
| Look: colors, fonts, spacing, radius, component shapes, animation durations | `DESIGN.md` |
| Experience: accessibility, forms, empty states, errors, flows | ui-ux-pro-max |
| How to write it: built-in browser elements and APIs (dialog, popover, View Transitions, container queries, native form validation, INP performance) | Modern Web Guidance |

Example: a modal is written with `<dialog>` as Modern Web Guidance says, its
content follows ui-ux-pro-max UX rules, and its colors come from `DESIGN.md`.
If Modern Web Guidance suggests a feature not yet supported in every browser,
follow the fallback in its guide. The app must keep working on the older
Android Chrome versions your users commonly have.

## Work order (required, for every feature or fix)

1. **Plan.** Use the superpowers flow: brainstorming, then writing-plans
   (without superpowers: write a short plan and wait for the owner's OK).
   For small changes (typo, text change, one color) a 2-3 line plan is enough.
2. **Design.** Before writing UI, read `DESIGN.md`. It is the only source of
   colors, fonts, spacing, and components. Use ui-ux-pro-max for UX rules
   (accessibility, forms, empty states, errors), but when ui-ux-pro-max
   conflicts with `DESIGN.md`, `DESIGN.md` wins.
   Do not invent a new palette or style unless asked.
   For each component or UI pattern (modal, tooltip, table, form, dark mode,
   transition animation), look it up in Modern Web Guidance first (`search`,
   then `retrieve`) before writing code or adding a library. Animations and
   transitions use built-in CSS and View Transitions, no animation library,
   and respect `prefers-reduced-motion`.
3. **Code.** Tests first (test-driven-development from superpowers, or by hand), then code.
   Small commits with clear messages.
4. **Check it yourself in the browser.** Run the app (`npm run dev`), then use
   the Playwright MCP server (configured for each agent in this repo):
   - Desktop width: `browser_resize` to 1366x768.
   - Phone width: `browser_resize` to 390x844.
   - At both widths, click through the feature's main flow from start to end,
     take a snapshot, and check for cut-off text, overlapping elements, or
     buttons smaller than 44px on phones.
   - Read console errors (`browser_console_messages`). A red error = not done.
   - Save screenshots only when they need to be shown, in `.playwright-mcp/`.
5. **Review.** Run requesting-code-review from superpowers (or review the
   whole branch diff yourself) and fix the critical findings.
6. Only then say it is done. Final report: what changed, test results, desktop
   and phone browser check results, and anything not yet checked.

Never say "done" or "it works" if step 4 was skipped.

## Project rules (example, adapt to your project)

These rules come from an Indonesian public service app. Change the language,
formats, and data rules to fit your project.

- UI language: Indonesian, short and plain (change for your project).
- Date format: "27 Des 2026". Currency format: "Rp 1.250.000" (change for
  your project).
- Never show raw codes (IDs, enums, status_code) to users; use human labels.
- Mobile-first. The app is a PWA and is mostly opened on phones.
- Never write secrets (passwords, tokens, API keys, connection strings) in
  code, tests, examples, or commits. Use environment variables and a `.env`
  that is not committed. Example values in `.env.example` must be fake and
  obviously fake (`replace-with-real-token`).
- Sample and seed data must be synthetic. Never use real citizen, customer,
  or production data.
- Never change the security part of the CI config (gitleaks, semgrep, trivy,
  legacy-scan) to make the pipeline green. If there is a finding, fix the
  code or ask before adding an exception.
- Do not add a new library without stating why in the plan. First check in
  Modern Web Guidance whether the browser already has the feature built in.
- Run `legacy-scan` only when the owner asks for a general code
  modernization. Findings from the `security:modern-web` job in an MR are
  advice: check each finding's Keep/Drop criteria first, do not change them
  all automatically.
- Do not delete `.mwgrc`. It turns off Modern Web Guidance telemetry.

## Saving context

If context-mode is installed in your agent, use its tools for long output (build logs,
test results, large files) so the context does not fill up. If it is not
installed, limit output yourself (`| tail -50`, filter errors only).

## Release and production (pack v3)

- The release flow is in `GUIDE.md`. The agent does not create release tags,
  does not deploy, and does not press manual jobs in the pipeline. That is
  the owner's job.
- Do not change `ci/`, `Dockerfile`, `nginx/`, or `renovate.json` unless
  asked. If they need changes, explain why in the plan.
- `VITE_*` variables end up in browser JavaScript and are publicly readable.
  Never put secrets there, and nothing that differs between staging and
  production: both run the same image.
- The API address comes from `/config.js`, which each environment fills in with
  its own `API_URL`. `index.html` loads `<script src="/config.js"></script>`
  before the app bundle, and code reads
  `window.__APP_CONFIG__?.apiUrl || import.meta.env.VITE_API_URL || ""`
  (`VITE_API_URL` is for local development only). Never hardcode an API address.
- New features must still pass `/healthz` and must not break the CSP in
  `nginx/security-headers.conf`. The `API_URL` domain is allowed automatically.
  If you need another domain, add it to `connect-src` and mention it in the report.
- For AI features: add test cases to `promptfooconfig.yaml` (including one
  prompt injection attempt) before saying it is done.

## Alternative workflow

This pack uses superpowers. If the owner picks 100x (see pack v2), replace
the "Work order" section with the work order from v2's `AGENTS.md` and turn
superpowers off. Never use both at the same time.
