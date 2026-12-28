# Cara pasang paket v3 (Windows PowerShell)

Urutan pasang mengikuti lapisan. Lapisan 1 dan 2 bisa langsung dipakai di
proyek mana pun. Lapisan 3 sampai 6 untuk proyek pribadi, atau proyek kantor
**setelah DevOps setuju**.

| Lapisan | Isi | Di mana dipasang | Panduan |
|---|---|---|---|
| 1. Agen | superpowers, ui-ux-pro-max, DESIGN.md, Modern Web Guidance, Playwright MCP, context-mode | laptop + repo | bagian A |
| 2. CI keamanan | gitleaks, semgrep, trivy, promptfoo, legacy-scan | repo (`ci/keamanan.gitlab-ci.yml`) | bagian B |
| 3. Perawatan | Renovate | proyek GitLab terpisah + `renovate.json` di repo | `renovate-runner/README.md` |
| 4. Uji staging | ZAP, nuclei, garak | repo (`ci/uji-staging.gitlab-ci.yml`) | `PANDUAN.md` 5.1 |
| 5. Deploy | Dockerfile, nginx, Coolify/Dokploy | repo + panel Coolify/Dokploy | `PANDUAN.md` 1.4, 5 |
| 6. Produksi | crowdsec, uptime-kuma, langfuse | server | `server/README.md` |

## A. Lapisan 1: agen di laptop

Sama dengan paket v1, ditambah Modern Web Guidance dan tanpa transitions.dev.
Ringkasnya, di Claude Code:

```
/plugin install superpowers@claude-plugins-official
/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
/plugin install ui-ux-pro-max@ui-ux-pro-max-skill
/plugin marketplace add GoogleChrome/modern-web-guidance
/plugin install modern-web-guidance@googlechrome
/reload-plugins
```

Modern Web Guidance butuh **Node 22 atau lebih baru** di laptop, karena skill
ini memanggil `npx modern-web-guidance` saat agen bekerja. Cek dengan
`node -v`. Pakai marketplace `googlechrome` seperti di atas, bukan salinan di
marketplace resmi Claude, karena salinan itu versinya tertinggal. Supaya
selalu versi terbaru, nyalakan AutoUpdate untuk marketplace `googlechrome` di
menu `/plugin`.

Telemetri Modern Web Guidance dimatikan lewat file `.mwgrc` di template
(`"telemetry": false`). Kalau mau mematikannya untuk semua proyek di laptop:

```powershell
'{ "telemetry": false }' | Set-Content "$HOME\.mwgrc"
```

transitions.dev tidak dipakai lagi di v3. Animasi dan transisi ditulis dengan
fitur bawaan browser (CSS transition, `@starting-style`, View Transitions)
yang sudah dicakup Modern Web Guidance. Kalau dulu sudah dipasang dari v1,
copot supaya agen tidak dapat dua saran yang berbeda.

Playwright MCP sudah ada di `.mcp.json` (setujui saat pertama buka `claude`
di folder proyek). context-mode opsional:

```powershell
claude plugin marketplace add mksglu/context-mode
claude plugin install context-mode@context-mode
```

Mau pakai 100x sebagai pengganti superpowers: ikuti `PASANG.md` paket v2,
lalu ganti bagian "Urutan kerja" di `CLAUDE.md` dengan versi v2.

## B. Salin template ke repo

```powershell
powershell -ExecutionPolicy Bypass -File .\pasang-paket.ps1 -Proyek "C:\kerja\nama-proyek"
```

Skrip tidak menimpa file yang sudah ada dan menambah baris `.gitignore`
yang belum ada. File yang dilewati, gabungkan manual:

- **`.gitlab-ci.yml` sudah ada (proyek kantor):** jangan ditimpa. Tambahkan
  hanya bagian yang boleh:

  ```yaml
  include:
    - local: ci/keamanan.gitlab-ci.yml     # lapisan 2, aman dipakai
    # - local: ci/aplikasi.gitlab-ci.yml   # build image: tanya DevOps
    # - local: ci/uji-staging.gitlab-ci.yml # serangan ke staging: izin DevOps
    # - local: ci/deploy.gitlab-ci.yml      # deploy: kantor pakai pipeline DevOps
  ```

  Pastikan `test` ada di `stages:`.
- **`Dockerfile` sudah ada:** bandingkan dengan `Dockerfile` paket (non-root,
  multi-stage, versi terkunci, healthcheck, `versi.txt`). `cek-sehat.sh`
  butuh `/healthz` dan `/versi.txt`.
- **`CLAUDE.md` sudah ada:** tempel bagian "Siapa yang menang kalau sarannya
  bertabrakan", "Urutan kerja", "Aturan proyek", dan "Rilis dan produksi".

File yang mungkin perlu kamu sesuaikan:

| File | Yang disesuaikan |
|---|---|
| `nginx/keamanan-header.conf` | `connect-src` di CSP kalau API di domain lain |
| `Dockerfile` | `npm run build` dan folder `dist` kalau bukan Vite |
| `promptfooconfig.yaml` | hapus kalau tanpa fitur AI, atau isi kasus uji asli |
| `keamanan/garak-rest.json` | alamat dan format endpoint chat AI |
| `renovate.json` | jadwal (default malam hari kerja dan akhir pekan, WIB) |
| `ci/keamanan.gitlab-ci.yml` | `LEGACY_SCAN_PATH` kalau kode web bukan di `src` |

## C. Coba di laptop sebelum push

```powershell
npx modern-web-guidance@1.0.5 legacy-scan src --telemetry=false   # pola web lama, cuma saran
docker build -t aplikasi:coba --build-arg GIT_SHA=coba .
$env:IMAGE="aplikasi:coba"; docker compose up -d
curl.exe -I http://127.0.0.1:8080/            # header keamanan muncul
curl.exe http://127.0.0.1:8080/versi.txt      # "coba"
docker compose down
```

## D. Lanjut

Ikuti `PANDUAN.md` dari bagian 1 (siapkan proyek) sampai 5 (rilis).
