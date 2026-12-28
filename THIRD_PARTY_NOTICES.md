# Lisensi pihak ketiga

Repo ini berlisensi MIT (lihat `LICENSE`). Dua bagian diambil atau diadaptasi
dari proyek lain, dan lisensi aslinya tetap berlaku untuk bagian itu.

## 1. Format DESIGN.md: VoltAgent/awesome-design-md

Dipakai di `*/template/DESIGN.md`. Strukturnya mengikuti format DESIGN.md dari
https://github.com/VoltAgent/awesome-design-md. Warna, ukuran, dan aturannya
sudah diganti untuk aplikasi layanan publik. Tema ini bukan gaya resmi merek
mana pun.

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

`v3-lengkap/server/langfuse/docker-compose.yml` adalah salinan apa adanya dari
https://github.com/langfuse/langfuse (cabang main, diambil 28 Des 2026). File
ini berada di luar folder `ee/`, jadi berlaku bagian MIT di bawah.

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

## Alat yang hanya dipanggil, tidak disalin

Alat berikut tidak ada kodenya di repo ini. Repo ini hanya berisi perintah
pasang, versi, dan konfigurasi untuk memanggilnya. Lisensinya berlaku saat
kamu memasang alatnya:

| Alat | Lisensi | Catatan |
|---|---|---|
| obra/superpowers | MIT | |
| nextlevelbuilder/ui-ux-pro-max-skill | MIT | |
| GoogleChrome/modern-web-guidance | Apache-2.0 | |
| DeadInternetStudios/100x-engineer-skill | MIT | v2 |
| microsoft/playwright-mcp | Apache-2.0 | |
| mksglu/context-mode | Elastic License 2.0 | bukan open source murni, opsional |
| gitleaks | MIT | |
| semgrep (engine) | LGPL-2.1 | ruleset dari semgrep.dev punya lisensi sendiri |
| trivy | Apache-2.0 | |
| promptfoo | MIT | |
| Renovate | AGPL-3.0 | dipakai sebagai alat, tidak disalin |
| ZAP | Apache-2.0 | |
| nuclei | MIT | |
| NVIDIA/garak | Apache-2.0 | |
| CrowdSec | MIT | |
| Uptime Kuma | MIT | |
| Langfuse | MIT (kecuali folder `ee/`) | |
