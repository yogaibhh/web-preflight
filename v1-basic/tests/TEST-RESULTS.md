# Pack test results (27 Dec 2026, in a cloud sandbox)

The pipeline was run with **gitlab-ci-local 4.79.1** (emulates GitLab Runner
with Docker) using exactly the same images as in CI:
`zricethezav/gitleaks:v8.30.1`, `semgrep/semgrep:1.190.0`, `aquasec/trivy:0.77.0`.
All data is synthetic, and tokens are generated randomly (see `make-sample.sh`).

## Deliberately vulnerable sample project

| Trap | Job | Result |
|---|---|---|
| Fake GitLab token in an old commit, removed in the next commit | secrets, default branch | Found in history, value redacted in the log, job **fails** |
| Fake Stripe key in a new commit in an MR | secrets, MR mode | Only the MR commit is scanned (1 commit), found, job **fails** |
| Push to a branch with no MR | secrets, push mode | Only new commits are scanned, found, job **fails** |
| MR without secrets | secrets, MR mode | **Passes** (no false positives in lockfiles or pack files) |
| String-built SQL, `subprocess(shell=True)`, Flask `debug=True`, `eval()` | code | 13 findings, job **orange** (warning) |
| MR that adds `document.write(location.hash)` | code, MR mode | Only the new finding is reported (1), old ones are not |
| axios 0.21.1, lodash 4.17.15, flask 0.12.2, requests 2.19.1, PyYAML 5.3 | dependencies | 21 HIGH/CRITICAL vulnerabilities, job **orange** |
| Dockerfile without a non-root `USER` | dependencies | DS-0002 (HIGH) found |

The generated reports are valid: gitleaks junit (secret values are not
written), GitLab SAST schema 15.0.4 from semgrep, Code Quality with 22
entries from trivy.

## Clean project (React 19 with no vulnerabilities)

All three jobs are **green** and the pipeline passes. One note: the
`jsx-not-internationalized` rule (React without i18n) showed up; dropping it
through `SEMGREP_EXTRA_ARGS` was tried and works.

## Bug found and fixed

The semgrep image assumes code always sits in `/src`, so the job failed
right away with "without a code volume" on GitLab. Fixed with
`SEMGREP_SRC_DIRECTORY: "$CI_PROJECT_DIR"`.

## NOT tested yet

- **A real GitLab Runner.** An emulator (gitlab-ci-local) was used. The MR
  widgets (Tests, Code Quality) have not been seen directly.
- **Semgrep rulesets from the registry** (`p/javascript p/typescript p/react
  p/python`). semgrep.dev was blocked from the sandbox, so the test used rules
  from the official `semgrep/semgrep-rules` repo (javascript,
  typescript/react, python folders). They are similar but not identical to
  the registry rulesets.
- One trap was **not** caught: `dangerouslySetInnerHTML` filled from a URL
  parameter. Semgrep's React rules only track data from function props. So
  semgrep is no guarantee; review is still needed.
- **Installing the skills in Claude Code on Windows** (plugins,
  context-mode). What was checked: commands from the official READMEs, the
  Playwright `.mcp.json` runs and has the `browser_resize` and
  `browser_console_messages` tools used in CLAUDE.md. Not yet opened in a
  real browser.
- `install-pack.ps1` was tested on PowerShell 7 (Linux), not yet on Windows
  PowerShell 5.1.

## Rerun the tests yourself

```bash
bash tests/make-sample.sh /tmp/sample-app
cd /tmp/sample-app
npx gitlab-ci-local                      # needs Docker; runs as the main branch
```
