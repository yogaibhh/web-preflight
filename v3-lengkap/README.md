# Paket web agen v3: enam lapisan, dari laptop sampai produksi

Versi lengkap dari paket v1. Lapisan 1 dan 2 berangkat dari v1 (superpowers,
desain, CI keamanan), ditambah Modern Web Guidance dari tim Chrome, Edge,
Firefox, dan MDN supaya agen menulis HTML/CSS/JS modern, tanpa transitions.dev.
Lapisan 3 sampai 6 baru: Renovate, uji serangan di
staging, deploy dengan tag ke Coolify/Dokploy, dan server produksi.

**Mulai dari `PANDUAN.md`.** Isinya langkah demi langkah dari branch sampai
produksi, termasuk rollback dan cek sebelum rilis.

![Alur dari laptop sampai produksi](diagram/alur.png)

## Isi

```
v3-lengkap/
├─ PANDUAN.md               alur kerja dari branch sampai produksi (baca ini dulu)
├─ PASANG.md                cara pasang per lapisan, Windows PowerShell
├─ pasang-paket.ps1         salin template ke repo tanpa menimpa file lama
├─ diagram/                 alur.mmd, alur.svg, alur.png
├─ template/                disalin ke root repo aplikasi
│  ├─ CLAUDE.md, DESIGN.md, .mcp.json, .claude/, .mwgrc   lapisan 1
│  ├─ .gitlab-ci.yml        pipeline lengkap (6 stage)
│  ├─ ci/keamanan.gitlab-ci.yml      lapisan 2: gitleaks, semgrep, trivy, promptfoo, legacy-scan
│  ├─ ci/aplikasi.gitlab-ci.yml      build, test, image sekali, scan image, promosi tag
│  ├─ ci/uji-staging.gitlab-ci.yml   lapisan 4: ZAP, nuclei, garak (manual, staging saja)
│  ├─ ci/deploy.gitlab-ci.yml        lapisan 5: staging otomatis, produksi manual via tag
│  ├─ ci/scripts/deploy.sh           panggil API Coolify/Dokploy
│  ├─ ci/scripts/cek-sehat.sh        tunggu sampai versi baru benar-benar live
│  ├─ ci/scripts/legacy-scan-ke-codequality.mjs  temuan legacy-scan ke widget MR
│  ├─ Dockerfile, Dockerfile.api     image produksi (SPA nginx tanpa root, FastAPI)
│  ├─ nginx/                         SPA, cache PWA, 8 header keamanan
│  ├─ docker-compose.yml             jalankan image dengan pengaman (read-only, tanpa root)
│  ├─ renovate.json                  lapisan 3, aturan update
│  ├─ promptfooconfig.yaml, prompts/ contoh uji fitur AI
│  ├─ keamanan/                      aturan ZAP, konfigurasi garak
│  ├─ .gitlab/merge_request_templates/  checklist MR
│  └─ .gitleaks.toml, .semgrepignore, .trivyignore, .env.example, .gitignore.tambahan
├─ renovate-runner/         lapisan 3: proyek GitLab terpisah yang menjalankan Renovate
├─ server/                  lapisan 6, compose untuk server
│  ├─ crowdsec/             deteksi + blokir penyerang (+ panduan firewall bouncer)
│  ├─ uptime-kuma/          pantau hidup/mati, notif Telegram
│  └─ langfuse/             lacak kualitas dan biaya AI (compose resmi + pengaman)
└─ uji/HASIL-UJI-v3.md      apa yang sudah dan belum diuji
```

## Enam lapisan

| # | Lapisan | Alat | Otomatis? | Kantor |
|---|---|---|---|---|
| 1 | Agen nulis kode | superpowers, ui-ux-pro-max + DESIGN.md, Modern Web Guidance, Playwright MCP, context-mode | tiap sesi | boleh |
| 2 | Penjaga tiap push | gitleaks (blokir), semgrep, trivy, promptfoo, legacy-scan (saran) | tiap MR dan push | boleh |
| 3 | Perawatan | Renovate | terjadwal | izin DevOps |
| 4 | Uji staging | ZAP baseline/penuh, nuclei, garak | manual | izin DevOps |
| 5 | Deploy | image sekali + promosi tag, Coolify/Dokploy | staging otomatis, produksi manual | pakai pipeline DevOps |
| 6 | Produksi | crowdsec, uptime-kuma, langfuse | jalan terus | izin DevOps |

## Apa yang membuatnya siap produksi

- **Yang dirilis = yang diuji.** Image dibangun sekali dari `main`, lalu tag
  `vX.Y.Z` hanya memberi nama versi pada image yang sama.
- **Deploy dianggap selesai hanya kalau versi baru benar-benar live.**
  Pipeline membaca `/versi.txt` di server sampai cocok dengan commit.
- **Rollback satu tombol** lewat Environments GitLab, tanpa build ulang.
- **Rahasia tidak bisa jalan dengan nilai bawaan.** Compose server menolak
  start kalau `.env` kosong, Langfuse dibuatkan rahasia acak.
- **Semua versi terkunci** dan Renovate yang menaikkannya lewat MR yang
  diuji CI.
- **Serangan hanya ke staging.** Job uji menolak jalan kalau
  `STAGING_URL` sama dengan `PRODUCTION_URL`.
- **Proyek kantor aman secara bawaan.** Tanpa `DEPLOY_TARGET`, pipeline
  hanya build, test, dan scan keamanan.

## Hubungan dengan v1 dan v2

- v1: lapisan 1-2 dengan superpowers. v3 memakai isi v1, ditambah Modern
  Web Guidance dan job legacy-scan, dan transitions.dev dicabut.
- v2: lapisan 1 dengan 100x. Untuk pakai 100x di v3, ganti `CLAUDE.md`
  dengan versi v2 (PASANG.md bagian A).
- v1 dan v2 tidak diubah.

## Belum diuji

Ringkas (detail di `uji/HASIL-UJI-v3.md`): GitLab Runner asli, Coolify dan
Dokploy sungguhan, CrowdSec penuh, Langfuse dijalankan, promptfoo eval
dengan model asli, Telegram, `apk upgrade` di Dockerfile, dan plugin Modern
Web Guidance di Claude Code Windows.
