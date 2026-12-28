# Renovate runner (layer 3)

Renovate opens merge requests on its own whenever a library or Docker image
has a new version, with the changelog attached. CI in that MR (tests +
gitleaks + semgrep + trivy) makes sure the update breaks nothing. You only
review and merge.

This runner is for GitLab. On GitHub, install the
[Renovate app](https://github.com/apps/renovate) instead, it reads the same
`renovate.json`.

## Set up (once)

1. Create a new private GitLab project, e.g. `group/renovate-runner`.
2. Copy the `.gitlab-ci.yml` from this folder into that project.
3. Create a **Group Access Token** (or a Project Access Token in each app
   repo) with the Developer role and scopes `api`, `read_user`,
   `write_repository`. Save it as the `RENOVATE_TOKEN` variable
   (Masked + Protected) in the runner project.
4. Create a GitHub token with no scopes and save it as
   `RENOVATE_GITHUB_COM_TOKEN`. It is only used to read changelogs.
5. Set `RENOVATE_EXTRA_FLAGS` to the list of repos to maintain, space separated.
6. Build > Pipeline schedules > New schedule: `0 * * * *`, in your time zone.
7. Make sure every app repo has a `renovate.json` (already in the template).

This path follows the official README at gitlab.com/renovate-bot/renovate-runner.

## License

Renovate is licensed AGPL-3.0. Using it as a tool, as here, is fine. You only
need to be careful if you copy Renovate's code into your own product.

## For a company (self-hosted) GitLab

`include: remote` needs a runner that can reach gitlab.com and ghcr.io. If
it cannot, ask DevOps to mirror the Renovate image into the internal
registry and copy the template contents into a local file. A bot token for
company repos needs DevOps approval.
