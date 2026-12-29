# Third-party notices

This repo is MIT licensed (see `LICENSE`). Two parts are taken or adapted
from other projects, and their original licenses still apply to those parts.

## 1. Format DESIGN.md: VoltAgent/awesome-design-md

Used in `*/template/DESIGN.md` and `examples/DESIGN-public-service.md`. Its structure follows the DESIGN.md format from
https://github.com/VoltAgent/awesome-design-md. The colors, sizes, and rules
were replaced. Neither file is the official style of any brand.

```
MIT License

Copyright (c) 2026 VoltAgent

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 2. docker-compose.yml Langfuse

`v3-full/server/langfuse/docker-compose.yml` is an as-is copy from
https://github.com/langfuse/langfuse (main branch, fetched 28 Dec 2026), with
only its 3-line header comment translated. The file is outside the `ee/`
folders, so the MIT part below applies.

```
Copyright (c) 2023-2026 ClickHouse, Inc.

Portions of this software are licensed as follows:

- All content that resides under the "ee/", "web/src/ee/", "worker/src/ee/", and/or "packages/shared/src/server/ee/" directories of this repository, if these directories exist, is licensed under the license defined in "ee/LICENSE".
- All third party components incorporated into the Langfuse Software are licensed under the original license provided by the owner of the applicable component.
- Content outside of the above mentioned directories or restrictions above is available under the "MIT Expat" license as defined below.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Tools that are only called, not copied

None of these tools' code is in this repo. The repo only holds install
commands, versions, and config for calling them. Their licenses apply when
you install the tools:

| Tool | License | Notes |
|---|---|---|
| obra/superpowers | MIT | |
| nextlevelbuilder/ui-ux-pro-max-skill | MIT | |
| GoogleChrome/modern-web-guidance | Apache-2.0 | |
| DeadInternetStudios/100x-engineer-skill | MIT | v2 |
| microsoft/playwright-mcp | Apache-2.0 | |
| upstash/context7 (MCP server) | MIT | the service behind it is not open source |
| mksglu/context-mode | Elastic License 2.0 | not pure open source, optional |
| gitleaks | MIT | |
| semgrep (engine) | LGPL-2.1 | semgrep.dev rulesets have their own license |
| trivy | Apache-2.0 | |
| promptfoo | MIT | |
| zizmor | MIT | |
| knip | ISC | |
| Lighthouse | Apache-2.0 | |
| Renovate | AGPL-3.0 | used as a tool, not copied |
| ZAP | Apache-2.0 | |
| nuclei | MIT | |
| NVIDIA/garak | Apache-2.0 | |
| CrowdSec | MIT | |
| Uptime Kuma | MIT | |
| Langfuse | MIT (except the `ee/` folders) | |
