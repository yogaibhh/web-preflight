# Changelog

Newest first. To bring these changes into a project that already has the pack, see [Stay up to date](README.md#stay-up-to-date).

## 29 December 2026

- **New: `update.mjs` brings an installed project up to date.** It replaces files you never changed, merges the ones you did, and leaves your design and project rules alone. It also works for projects installed before today.
- **New: deploy from GitHub Actions** to Coolify or Dokploy. A push to `main` goes to staging, and production is a button you press on a version tag. [How to set it up](v3-full/INSTALL.md#deploy-from-github)
- **New: four more tools in the full pack.** [Context7](https://github.com/upstash/context7) gives the agent current docs of the libraries you use. [zizmor](https://github.com/zizmorcore/zizmor) checks your GitHub workflows, [knip](https://github.com/webpro-nl/knip) lists files and packages nothing uses, and [Lighthouse](https://github.com/GoogleChrome/lighthouse) checks the running page. All three only warn.
- **Fixed: a deploy that Coolify skipped or refused** now fails at once with the reason, or waits its turn. It used to fail after 5 minutes without one. This also applies to GitLab.

## 28 December 2026

- **First release**: agent rules, security checks, updates, staging attack tests, deploys, and server setups for GitLab.
- **New: a GitHub Actions pipeline**, picked when the project's `origin` is on GitHub.
- **Smaller installs.** API and AI files are only copied with `--api` and `--ai`. `DESIGN.md` is a neutral starter.
- **Fixed: `.env` was not ignored** when the project's `.gitignore` did not end with a new line. If you installed the pack on this day, run `git check-ignore -v .env`. No output means it is still not ignored.
- **Fixed: staging and production shared one API address.** Each environment now has its own `API_URL`.
- **Fixed: a leaked secret did not stop the staging deploy** on GitLab.
- **Fixed: the nginx image had moved** to another name on Docker Hub and got no more patches under the old one.
