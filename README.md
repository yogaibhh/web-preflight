# vibecode-ready2prod

Paket siap salin supaya aplikasi web yang dibuat bareng agen AI (Claude Code)
tetap rapi, aman, dan bisa sampai produksi. Isinya aturan kerja agen, aturan
desain, pipeline GitLab CI dengan pemeriksaan keamanan, sampai contoh deploy
dan pemantauan server.

Dibuat untuk proyek web React/PWA di GitLab, dengan laptop Windows. Semua
contoh memakai data sintetis.

![Alur dari laptop sampai produksi](v3-lengkap/diagram/alur.png)

## Pilih versi

| Folder | Isi | Cocok untuk |
|---|---|---|
| [`v3-lengkap/`](v3-lengkap/) | Enam lapisan, dari laptop sampai produksi, plus `PANDUAN.md` langkah demi langkah | **Mulai dari sini** |
| [`v1-dasar/`](v1-dasar/) | Lapisan 1 dan 2 saja, alur kerja superpowers | Repo yang cuma butuh agen + CI keamanan |
| [`v2-100x/`](v2-100x/) | Lapisan 1 dan 2 dengan alur kerja 100x | Proyek pribadi atau POC, kalau mau mencoba 100x |

v3 memakai superpowers. Kalau mau 100x, ambil `CLAUDE.md` dari v2. Jangan
pakai keduanya bersamaan.

## Enam lapisan (v3)

| # | Lapisan | Alat |
|---|---|---|
| 1 | Agen nulis kode | superpowers, ui-ux-pro-max + DESIGN.md, Modern Web Guidance, Playwright MCP, context-mode (opsional) |
| 2 | Penjaga tiap push | gitleaks (memblokir), semgrep, trivy, promptfoo, legacy-scan |
| 3 | Perawatan | Renovate |
| 4 | Uji serangan di staging | ZAP, nuclei, garak (manual, hanya ke staging milikmu) |
| 5 | Deploy | image dibangun sekali, rilis lewat tag, Coolify atau Dokploy |
| 6 | Produksi | CrowdSec, Uptime Kuma, Langfuse |

## Cara pakai singkat

1. Baca `v3-lengkap/PANDUAN.md`.
2. Pasang skill agen di Claude Code sesuai `v3-lengkap/PASANG.md`.
3. Salin template ke proyekmu tanpa menimpa file lama:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\v3-lengkap\pasang-paket.ps1 -Proyek "C:\kerja\nama-proyek"
   ```

4. Push ke GitLab dan lihat pipeline pertamamu.

## Untuk repo kantor

Lapisan 1 dan 2 aman dipakai di mana saja. Lapisan 3 sampai 6 menyentuh
server, registry, dan staging, jadi untuk repo kantor jalankan **setelah
tim DevOps setuju**. Tanpa variabel `DEPLOY_TARGET`, pipeline v3 hanya
menjalankan build, test, dan pemeriksaan keamanan.

Uji serangan (ZAP, nuclei, garak) hanya boleh diarahkan ke aplikasi milikmu
sendiri atau yang kamu punya izin tertulis untuk diuji.

## Sudah dan belum diuji

Sudah diuji di sandbox Linux dengan
gitlab-ci-local, proyek contoh
dengan rahasia palsu dan library bercelah yang sengaja ditanam, container
lokal, dan API deploy tiruan. Detailnya ada di `*/uji/HASIL-UJI*.md`.

Belum diuji: GitLab Runner asli, Coolify dan Dokploy sungguhan, Claude Code
di Windows, CrowdSec penuh, Langfuse yang dijalankan, dan notifikasi
Telegram. Anggap paket ini titik awal yang perlu dicoba di lingkunganmu.

## Lisensi

MIT, lihat [`LICENSE`](LICENSE). Bagian yang diambil dari proyek lain dan
lisensi alat yang dipanggil ada di
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
