# Roadmap

What comes next, roughly in this order. Something lands once it has a test. What already landed is in the [changelog](CHANGELOG.md).

1. **A daily check of the pack itself.** Run the tests every day, and report when a pinned tool is behind or an image has moved to another name.
2. **Attack tests on GitHub.** ZAP and nuclei against staging, started by hand, as on GitLab.
3. **Choose what stops a merge.** One variable that turns semgrep and trivy from a warning into a stop.
4. **Backend checks.** Lint, test, and build the FastAPI image from `Dockerfile.api`.
5. **Backend deploy**, next to the web app and with the same rollback.
6. **Next.js with server rendering.**
7. **Install without cloning**, with one `npx` command.

Waiting for a server or an account:

- A deploy to a real Coolify server
- The GitLab pipeline on a real Runner

Missing something? [Open an issue](https://github.com/yogaibhh/web-preflight/issues).
