## What changed

<!-- 1-3 sentences. Why this change is needed. -->

## How to check

<!-- Short steps for the reviewer, or a link to phone and desktop screenshots. -->

## Checklist

- [ ] Pipeline is green (gitleaks must be green; orange semgrep/trivy/legacy-scan results have been read)
- [ ] Logic changes have tests
- [ ] Checked at phone width (390px) and desktop width (1366px)
- [ ] No secrets, personal data, or production data in code/tests/screenshots
- [ ] If there is a database migration: it is safe for the old version (see the rollback section of GUIDE.md)
- [ ] If there are new variables: added to `.env.example` and CI/CD Variables
- [ ] If it is an AI feature: test cases added to `promptfooconfig.yaml`
