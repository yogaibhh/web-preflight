# How the agent works in this project

Claude Code reads this file every session. It holds the work order and the
project rules.
Skills in use: superpowers (workflow), ui-ux-pro-max (UI rules),
Playwright MCP (browser checks), context-mode (saves context, optional).
One tool per layer. Do not install another skill that does the same job.

## Work order (required, for every feature or fix)

1. **Plan.** Use the superpowers flow: brainstorming, then writing-plans.
   For small changes (typo, text change, one color) a 2-3 line plan is enough.
2. **Design.** Before writing UI, read `DESIGN.md`. It is the only source of
   colors, fonts, spacing, and components. Use ui-ux-pro-max for UX rules
   (accessibility, forms, empty states, errors), but when ui-ux-pro-max
   conflicts with `DESIGN.md`, `DESIGN.md` wins.
   Do not invent a new palette or style unless asked.
3. **Code.** Tests first (test-driven-development from superpowers), then code.
   Small commits with clear messages.
4. **Check it yourself in the browser.** Run the app (`npm run dev`), then use
   Playwright MCP:
   - Desktop width: `browser_resize` to 1366x768.
   - Phone width: `browser_resize` to 390x844.
   - At both widths, click through the feature's main flow from start to end,
     take a snapshot, and check for cut-off text, overlapping elements, or
     buttons smaller than 44px on phones.
   - Read console errors (`browser_console_messages`). A red error = not done.
   - Save screenshots only when they need to be shown, in `.playwright-mcp/`.
5. **Review.** Run requesting-code-review from superpowers on the whole
   branch and fix the critical findings.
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
- Never change the security part of `.gitlab-ci.yml` (gitleaks, semgrep,
  trivy) to make the pipeline green. If there is a finding, fix the code or
  ask before adding an exception.
- Do not add a new library without stating why in the plan.

## Saving context

If context-mode is installed, use its tools for long output (build logs,
test results, large files) so the context does not fill up. If it is not
installed, limit output yourself (`| tail -50`, filter errors only).
