# How the agent works in this project

This is the single source of rules for every coding agent in this repo
(Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, Claude Code, and any
other tool that reads `AGENTS.md`). Agent-specific files (`CLAUDE.md`,
`.gemini/settings.json`, ...) only point here, so edit the rules in this file.

Skills in use: superpowers (workflow), ui-ux-pro-max (UI rules),
Playwright MCP (browser checks), context-mode (saves context, optional).
One tool per layer. Do not install another skill that does the same job.
If a skill is not installed in your agent, follow the same steps by hand:
the rules below still apply.

## Work order (required, for every feature or fix)

1. **Plan.** Use the superpowers flow: brainstorming, then writing-plans
   (without superpowers: write a short plan and wait for the owner's OK).
   For small changes (typo, text change, one color) a 2-3 line plan is enough.
2. **Design.** Before writing UI, read `DESIGN.md`. It is the only source of
   colors, fonts, spacing, and components. Use ui-ux-pro-max for UX rules
   (accessibility, forms, empty states, errors), but when ui-ux-pro-max
   conflicts with `DESIGN.md`, `DESIGN.md` wins.
   If it still says `status: starter`, fill it in with the owner first.
   After that, do not invent a new palette or style unless asked.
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

## Project rules

**Fill in the TODO lines before the first feature.** Agent: if one still says
TODO, ask the owner. Do not guess, and do not take over values from an example.

- What the app does, and for whom: TODO
- UI language and tone: TODO
- Date, time, number, and currency format: TODO
- Used mostly on: TODO (phone, laptop, or both)
- Data that must never leave the app or show up in logs: TODO

These hold for every project:

- Never show raw codes (IDs, enums, status_code) to users; use human labels.
- Never write secrets (passwords, tokens, API keys, connection strings) in
  code, tests, examples, or commits. Use environment variables and a `.env`
  that is not committed. Example values in `.env.example` must be fake and
  obviously fake (`replace-with-real-token`).
- Sample and seed data must be synthetic. Never use real customer or
  production data.
- Never change the security part of `.gitlab-ci.yml` (gitleaks, semgrep,
  trivy) to make the pipeline green. If there is a finding, fix the code or
  ask before adding an exception.
- Do not add a new library without stating why in the plan.

## Saving context

If context-mode is installed in your agent, use its tools for long output (build logs,
test results, large files) so the context does not fill up. If it is not
installed, limit output yourself (`| tail -50`, filter errors only).
