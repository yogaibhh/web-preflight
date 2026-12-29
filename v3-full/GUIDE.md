# Guide: from branch to production

This guide is meant to be followed step by step. Its order matches the
real work order: set up the project once, then repeat the daily cycle
(branch, MR, merge, staging), and release to production with a tag.

> **On GitHub?** Replace sections 1.2 to 1.5 with [GitHub Actions](INSTALL.md#github-actions)
> and [Deploy from GitHub](INSTALL.md#deploy-from-github) in `INSTALL.md`. The rest works
> the same, with pull requests instead of MRs. Where GitHub differs, the section says so.
> The attack tests on staging (`staging-test:*`) are only on GitLab.

> **Company projects:** layers 1 (agent) and 2 (security CI) can be used
> right away. Layers 3 to 6 (Renovate, attack tests on staging, deploy,
> production servers) **require DevOps approval**, even if you have access.
> Company deploys still go through the DevOps pipeline. In this pack, just
> leave `DEPLOY_TARGET` empty: the deploy and staging test jobs do not appear.

## Contents

0. [The big picture](#0-the-big-picture)
1. [Set up the project (once)](#1-set-up-the-project-once)
2. [Daily cycle: branch to merge](#2-daily-cycle-branch-to-merge)
3. [Environments: local, staging, production](#3-environments-local-staging-production)
4. [Secrets and variables](#4-secrets-and-variables)
5. [Release to production](#5-release-to-production)
6. [Rollback](#6-rollback)
7. [After a release: monitor](#7-after-a-release-monitor)
8. [Routine maintenance](#8-routine-maintenance)
9. [When production has a problem](#9-when-production-has-a-problem)

---

## 0. The big picture

```mermaid
flowchart TB
  subgraph L1["1 · Laptop, agent"]
    A["Branch feat/..."] --> B["Coding agent: plan, design,<br/>Modern Web Guidance,<br/>test, code, check phone + desktop"]
  end
  subgraph L2["2 · Guard on every push, CI"]
    C["build + test"] --> D["gitleaks blocks<br/>semgrep, trivy, promptfoo,<br/>knip, legacy-scan (advice)"]
  end
  subgraph L3["3 · Maintenance"]
    R["Renovate: library update MRs"]
  end
  subgraph L5["5 · Image and deploy"]
    E["build image once :sha<br/>+ scan image"] --> G["automatic staging deploy<br/>wait until version is live"]
    I["promote :sha to :vX.Y.Z"] --> J["production deploy, manual button<br/>wait until version is live"]
  end
  subgraph L4["4 · Staging tests, manual"]
    H["ZAP, nuclei, garak"]
  end
  subgraph L6["6 · Production"]
    K["Uptime Kuma to Telegram<br/>CrowdSec, Langfuse"]
  end
  B -->|push + MR| C
  R -.->|MR| C
  D -->|review + merge to main| E
  G --> H
  H -->|create tag vX.Y.Z| I
  J --> K
  K -.->|problem: Re-deploy old version| J
```

The same picture is in `diagram/flow.svg` and `diagram/flow.png`.

Three principles hold across the whole pack:

1. **Build once, promote.** The image is built once from `main`, tested on
   staging, then the exact same image gets a version tag for production.
   What runs in production is always what was tested.
2. **Production is always manual and goes through a tag.** Nothing reaches
   production unless you create a tag and press the button.
3. **Secrets are never in the repo.** Everything goes through CI/CD
   variables or the Coolify/Dokploy panel, and gitleaks blocks anything
   that slips through.

---

## 1. Set up the project (once)

### 1.1 Copy the pack

```powershell
powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name"
```

Add `-Agent codex,cursor` (or `claude`, `copilot`, `gemini`, `opencode`) to copy
only the config files for the agents you use, `-Api` if the app calls an API, and
`-Ai` if it has an AI feature. Then install the agent skills
(layer 1) as described in `INSTALL.md`.

### 1.2 Protect branches and tags in GitLab

Settings > Repository:

| Setting | Value |
|---|---|
| Protected branches: `main` | Allowed to merge: Maintainers. Allowed to push: **No one**. |
| Protected tags: `v*` | Allowed to create: Maintainers |

Settings > Merge requests:

| Setting | Value |
|---|---|
| Merge method | Fast-forward merge or Merge commit with semi-linear history |
| Squash commits | Encourage |
| Merge checks | **Pipelines must succeed**, All threads must be resolved |
| Delete source branch | On by default |

### 1.3 Container Registry

Settings > General > Visibility: make sure the **Container registry** is on.
The pipeline pushes images to `registry.gitlab.com/<group>/<project>`.

### 1.4 Coolify or Dokploy (personal projects)

Create two apps of type **Docker Image**: one for staging, one for production.

- Image: `registry.gitlab.com/<group>/<project>`, temporary tag `latest`
  (the pipeline replaces it).
- Registry: enter a GitLab **Deploy Token** (Settings > Repository >
  Deploy tokens, scope `read_registry`). Never use your personal token.
- Container port: `8080`. Health check path: `/healthz`.
- Domains: `staging.yourdomain.com` and `app.yourdomain.com`, automatic HTTPS.
- Environment variable `API_URL` in each app: the staging API for the staging
  app, the production API for the production app. Leave it empty if the API
  is on the same domain. The app needs one script tag for this, see
  `INSTALL.md` section B, "API address per environment".
- Server secrets (if there is a backend) go in the app's panel, not in the repo.

Note each app's UUID (Coolify) or Application ID (Dokploy), and create an
API token. For Coolify: turn on **API access** in Settings > Advanced, then create
one under Keys & Tokens > API tokens with `write` and `deploy`. If you fill in
**Allowed IPs** there, the runner's address must be in it. For Dokploy: create an
API key in the profile settings (API section). Give the token the fewest
rights possible.

### 1.5 CI/CD variables

Settings > CI/CD > Variables. **Masked** = redacted in logs.
**Protected** = only available on protected branches/tags (`main`, `v*`).

| Variable | Example | Masked | Protected |
|---|---|---|---|
| `DEPLOY_TARGET` | `coolify` or `dokploy` | | |
| `STAGING_URL` | `https://staging.yourdomain.com` | | |
| `PRODUCTION_URL` | `https://app.yourdomain.com` | | |
| `COOLIFY_URL` | `https://coolify.yourdomain.com` | | yes |
| `COOLIFY_TOKEN` | API token | **yes** | **yes** |
| `COOLIFY_APP_UUID_STAGING` | staging app UUID | | yes |
| `COOLIFY_APP_UUID_PRODUCTION` | production app UUID | | yes |
| `DOKPLOY_URL`, `DOKPLOY_API_KEY`, `DOKPLOY_APP_ID_STAGING`, `DOKPLOY_APP_ID_PRODUCTION` | (if you use Dokploy) | key: **yes** | **yes** |
| `GARAK_ENABLED` | `true` if there is an AI chat feature | | |
| `GARAK_API_KEY` | staging AI endpoint token | **yes** | **yes** |
| `ANTHROPIC_API_KEY` / `OPENAI_API_KEY` | for promptfoo | **yes** | **yes** |

Protected variables are not available in MR pipelines from ordinary
branches. That is on purpose: code that has not been reviewed cannot read
the deploy token. It also means `security:prompt` does not run in MRs, only on
`main` after the merge. To run it in MRs too, use a separate API key with a
low spending limit that is Masked but not Protected.

There is no API address in this table on purpose. Staging and production run
the same image, so an address baked in at build time would make staging use
the production API. Set `API_URL` per app in the panel (section 1.4).

### 1.6 Renovate

Follow `renovate-runner/README.md`. Set it up once, and one runner maintains
all your personal repos.

### 1.7 Production servers (optional)

Follow `server/README.md`: CrowdSec on the app server, Uptime Kuma on
another server, Langfuse if there is an AI feature.

---

## 2. Daily cycle: branch to merge

### 2.1 Create a branch from the latest `main`

```bash
git switch main
git pull
git switch -c feat/filter-complaints-by-agency
```

Branch names: `feat/` new feature, `fix/` bug fix, `chore/` maintenance,
`docs/` documentation. One branch for one thing.

### 2.2 Work with the agent

Open your coding agent in the project folder. `AGENTS.md` makes the agent work in
this order: plan, design (`DESIGN.md`), tests, code, browser check at phone
and desktop widths, review. You decide on the plan and accept the result.

For UI, the agent first looks up the modern way in Modern Web Guidance
before writing code, e.g. `<dialog>` for modals, popover for tooltips, and
View Transitions for page transitions. The look still comes from
`DESIGN.md`, and the UX rules from ui-ux-pro-max.

### 2.3 Small commits with clear messages

Use the Conventional Commits format, so the history is easy to read and
release notes are easy to write:

```
feat: filter complaints by agency on the dashboard
fix: complaint date in the wrong time zone
chore(deps): update vite to 7.3.8
```

### 2.4 Push and open an MR

```bash
git push -u origin feat/filter-complaints-by-agency
```

GitLab shows a link to create the MR. The MR template (checklist) fills in
automatically. The MR pipeline runs:

| Job | When it fails |
|---|---|
| `app:build` (lint, test, build) | Red, the MR cannot be merged |
| `security:secrets` (gitleaks) | Red, the MR cannot be merged |
| `security:code` (semgrep, new findings only) | Orange, read it first |
| `security:dependencies` (trivy) | Orange, read it first |
| `security:unused` (knip, files and packages nothing uses) | Orange, advice only |
| `security:prompt` (promptfoo, if there is an AI feature) | Orange, read it first. Runs on `main`, in MRs only with a key that is not Protected (section 1.5) |
| `security:modern-web` (legacy-scan, old HTML/CSS/JS patterns) | Orange, advice only. Findings show in the MR Code Quality widget |

### 2.5 Review and merge

- Read the diff yourself first. Check the phone and desktop screenshots.
- Resolve every comment.
- Merge (squash). The branch is deleted automatically.

### 2.6 After the merge: automatic staging

The `main` pipeline waits for the security jobs, builds the `:sha` image,
scans it, then deploys to staging. If gitleaks finds a secret, no image is
built and staging is not touched. The deploy job **waits until
`STAGING_URL/version.txt` shows this commit**. If the version has not changed within 5 minutes, the job turns red. So
green means the new version is really live, not just "deploy command sent".

On GitHub this is the `staging` job, and it does the same.

---

## 3. Environments: local, staging, production

| | Local | Staging | Production |
|---|---|---|---|
| Comes from | `npm run dev` | every merge to `main` | tag `vX.Y.Z` + button |
| Data | fake | **fake** (synthetic) | real |
| Secrets | `.env` (not committed) | Coolify/Dokploy panel | Coolify/Dokploy panel |
| May be attacked (ZAP, nuclei, garak) | yes | **yes** | **no** |
| Who deploys | you | the pipeline | the pipeline, after you press |

Staging should be as close to production as possible (same image, same
config), except for the data. Never copy the production database to staging.

---

## 4. Secrets and variables

### 4.1 What goes where

| Kind | Place | Example |
|---|---|---|
| Public, different per environment | `API_URL` in the Coolify/Dokploy panel, read from `/config.js` | API address |
| Public, the same everywhere | `VITE_*`, baked into the image with an `ARG` in the Dockerfile | app name |
| Backend secrets | Coolify/Dokploy panel (app env) | database password, LLM API key |
| Pipeline secrets | CI/CD Variables, Masked + Protected | deploy token, promptfoo API key |
| Local development | `.env` (already in `.gitignore`) | anything, your own values |
| Example for the team | `.env.example` | obviously fake values |

**Anything starting with `VITE_`, and `API_URL`, is readable by anyone** who
opens the app in a browser. Never put secrets there.

### 4.2 If a secret leaks into git

1. **Revoke it first** at the source (create a new token, change the
   password). This matters most. Removing it from git is not enough,
   because repo copies and CI logs may already hold it.
2. Put the new value in the right place (table above).
3. Remove it from the code, commit.
4. If the old commit still triggers gitleaks, add that commit to the
   `commits` section of `.gitleaks.toml` with a note "revoked on ...".
   Rewrite git history only if really needed, and coordinate with everyone
   who has a copy of the repo.

### 4.3 Rotation

Every 3 months: rotate the deploy token, the registry Deploy Token, and the
Renovate token. Write down the date.

---

## 5. Release to production

### 5.1 Pre-release checks

| Check | Where |
|---|---|
| The latest `main` pipeline is green | CI/CD > Pipelines |
| Staging runs the commit you want to release | open `STAGING_URL/version.txt` |
| Staging uses the staging API, not the production one | open `STAGING_URL/config.js` |
| Main flow tried by hand on staging, on phone and desktop | browser |
| `staging-test:lighthouse` run, scores above the minimum | manual job in the `main` pipeline. On GitHub it runs by itself, in the `image` job |
| `staging-test:zap-baseline` run, no FAIL | manual job in the `main` pipeline |
| `staging-test:nuclei` run, no high/critical findings | manual job |
| If there is an AI feature: `staging-test:garak` and `security:prompt` read | manual job / `main` pipeline |
| `image:scan` has no new CRITICAL | job in the `main` pipeline |
| Database migrations are safe for the old version (see 6.2) | MR review |
| Release notes written | Deploy > Releases |

### 5.2 Create a version tag

Versions follow Semantic Versioning `vMAJOR.MINOR.PATCH`:
`PATCH` for fixes, `MINOR` for new features that break nothing, `MAJOR` for
changes that break how it was used before.

```bash
git switch main
git pull
git tag -a v1.3.0 -m "Release 1.3.0: filter complaints by agency"
git push origin v1.3.0
```

Or in GitLab: Code > Tags > New tag, from `main`, then write release notes
in Deploy > Releases.

The tag must be created from a commit whose `main` pipeline is already
green. Otherwise `image:promote` fails with "Image ... does not exist yet".

### 5.3 Deploy

1. Open the pipeline for tag `v1.3.0`.
2. Wait for `image:promote` to turn green (the `:sha` image gets the `:v1.3.0` tag).
3. Press play on `deploy:production`.
4. The job waits until `PRODUCTION_URL/version.txt` shows this commit.
   Green = the new version is live.

On GitHub: Actions > **Production** > Run workflow, choose tag `v1.3.0` under "Use
workflow from", and run it. The tag alone starts nothing.

### 5.4 After the deploy

- Open the production app and try the main flow once.
- Watch Uptime Kuma for the first 15 minutes.
- If there is an AI feature, look at Langfuse: error rate and cost per hour.

---

## 6. Rollback

### 6.1 Back to the previous version (1 minute)

Operate > Environments > **production**. In the deployment list, find the
previous healthy version and press **Re-deploy**. That old job installs its
old image again and waits until it is live. No rebuild.

On GitHub: run the **Production** workflow again and choose the older tag.

If GitLab or GitHub is unreachable: in the Coolify/Dokploy panel, change the
production app's image tag to the old version and press Deploy.

### 6.2 Database: what makes rollback safe

Rolling back the app does not roll back the database. To keep the old
version working on the new database, use the **expand then contract**
pattern:

1. Release A: **add** the new column/table, the code writes to old and new.
2. Release B: the code reads from the new one.
3. Release C (once you are sure): **drop** the old column.

Never drop or rename a column in the same release as the code that needs
it. Back up the database before any release with a migration.

---

## 7. After a release: monitor

| Tool | What to look at | When |
|---|---|---|
| Uptime Kuma | `/healthz` up, SSL not expired | automatic Telegram alerts |
| CrowdSec | `cscli alerts list`, `cscli decisions list` | once a week |
| Langfuse | LLM errors, response time, cost per day | after AI feature releases, then weekly |
| GitLab | Renovate MRs, orange jobs | once a week |

---

## 8. Routine maintenance

**Weekly (30 minutes):**
- Review and merge Renovate MRs (CI already tested them). Major updates are
  in the Dependency Dashboard (an issue in the repo); approve them one by one.
- Read the orange semgrep/trivy jobs in the `main` pipeline.

**Monthly:**
- Run `staging-test:zap-baseline` and `staging-test:nuclei` even without a release.
- Try restoring a database backup to a test server. A backup that was never
  restored is not proven.

**Once old findings are clean:**
- Change `allow_failure: true` to `false` on `security:code` and
  `security:dependencies` so they block too.
- Add `MEDIUM` to `TRIVY_SEVERITY`.

**Every 3 months:** rotate tokens (section 4.3).

---

## 9. When production has a problem

1. **Recover first, find the cause later.** If the problem appeared after a
   release, roll back (section 6.1) before analyzing.
2. Under attack (request spikes, odd logins): check `cscli decisions list`,
   block an IP by hand if needed (`cscli decisions add --ip <IP> --duration 24h`).
3. If a secret may have leaked: section 4.2, step 1 first.
4. Write a short note afterwards: what happened, at what time, what was
   done, and what changed so it does not happen again. No blaming people.

---

## Appendix: what this pack deliberately leaves out

- **Kubernetes.** For one to a dozen apps, Coolify/Dokploy on one or two
  VPSes is much simpler. Companies already on K8s: follow DevOps.
- **Deploy approvals in GitLab** (Protected Environments with approvers)
  are a GitLab Premium feature. On Free, the safeguards are: protected `v*`
  tags + a manual production job + Protected variables.
- **Automatic active scans on every push.** Full ZAP, nuclei, and garak are
  manual on purpose: slow, heavy on the server, and for staging only.
