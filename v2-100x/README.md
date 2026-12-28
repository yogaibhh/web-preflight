# Web agent pack v2: the 100x workflow

The second version of the layer 1-2 pack. The only difference is the
workflow layer: **superpowers is replaced by [DeadInternetStudios/100x-engineer-skill](https://github.com/DeadInternetStudios/100x-engineer-skill)**
(MIT, release 0.2.0, still beta). Design and security CI are identical to v1.

## v1 or v2?

| | v1 (superpowers) | v2 (100x) |
|---|---|---|
| Workflow | brainstorming, plan, TDD, review | size the task, build, prove it, second-model judge |
| Proof of done | the agent checks itself with Playwright MCP (rule in AGENTS.md) | `100x shots` checks 6 screen sizes automatically + proof receipts + a separate judge |
| Review | review by the same agent | judge from a different model (e.g. Sonnet builds, Opus judges) |
| Report | summary in chat | `.100x/REPORT.html` with screenshots and judge findings |
| Install | 1 plugin command | CLI tool (npm, SHA-256 check) + skill links + its own Playwright |
| Needs | any agent that reads AGENTS.md | Node 22+, Git for Windows, and an agent 100x supports (full runs proven in Claude Code and Cursor) |
| Quota cost | medium | light for bug fixes; features get 1 review; `/100x-cook` and overnight are heavy (hours) |
| If quota runs out midway | start over | `/100x-continue` resumes from `.100x/STATE.md` |
| Maturity | stable, widely used | beta, one author |
| Risks | its TDD can delete code written before the tests | auto preview deploy by default (this pack turns it off), scheduled watchdog in overnight mode |

Suggestion: **v2 for personal projects and POCs** you want to show off
(report + screenshots + judge suit a demo). **v1 for company repos** for now,
since it is lighter and more mature. Never install both in one project.

## Quota-friendly 100x modes

| Task | Type | Load |
|---|---|---|
| Fix a bug | `/100x <bug>` | Light, no second-model review |
| Small feature | `/100x <feature>` | One review |
| Fuzzy idea | `/100x-adhd` | Q&A, no building yet |
| No second model | `/100x-solo` | One chat, judges itself, report marked UNREVIEWED |
| Whole app | `/100x-cook` | Heavy, can take hours. Avoid on the Pro plan |
| Quick first look | `/100x-mockup` | Fast but **not** cheap (about 6x a normal agent's tokens per its author's tests) |

Plus `100x config preset lite --global` so long runs stay light.

## Contents

```
v2-100x/
├─ README.md            this file
├─ INSTALL.md           install steps for Windows PowerShell
├─ install-pack.ps1/.sh  copies the template into a project without overwriting files (pick agents with -Agent)
├─ template/            copied into the project root
│  ├─ AGENTS.md          project rules for the 100x flow (modes, design, shots, secrets, deploy)
│  ├─ CLAUDE.md          imports AGENTS.md for Claude Code
│  ├─ .gemini/settings.json  points Gemini CLI at AGENTS.md
│  ├─ DESIGN.md          same as v1
│  ├─ .claude/settings.json  ui-ux-pro-max on, superpowers off for this project
│  ├─ .gitlab-ci.yml, ci/security.gitlab-ci.yml  same as v1
│  ├─ .gitleaks.toml, .semgrepignore, .trivyignore  same as v1
│  └─ .gitignore.additions  v1 + .100x/ and 100x-shots/
├─ optional/            Playwright MCP per agent, if you still want manual exploring
└─ tests/TEST-RESULTS-v2.md  what was and was not tested
```

CI test results (gitleaks, semgrep, trivy) are in pack v1, file
`v1-basic/tests/TEST-RESULTS.md`, because the CI files are identical.
