# Hasil uji paket v3 (28 Des 2026, sandbox cloud Linux)

Semua uji memakai proyek contoh React/Vite sintetis, server tiruan, dan
image yang sama dengan di CI. Tidak ada server, repo, atau data asli yang
disentuh.

## Lolos

| Bagian | Cara uji | Hasil |
|---|---|---|
| Struktur pipeline | gitlab-ci-local 4.79.1, validasi skema JSON GitLab | Valid. Job yang muncul sesuai skenario (tabel di bawah) |
| Build + test | job `aplikasi:build` dijalankan | npm ci, lint, 1 test lulus, build Vite jadi |
| Keamanan template sendiri | gitleaks, trivy, semgrep ke repo contoh + template | 0 rahasia, 0 salah konfigurasi Dockerfile, 0 library bercelah |
| Dockerfile | hadolint 2.18.0 | Bersih (2 temuan awal sudah diperbaiki) |
| Image jalan aman | `docker compose up` | user 101 (bukan root), filesystem read-only, semua capability dibuang, healthcheck "healthy" |
| nginx | curl | 8 header keamanan lengkap, `/healthz` ok, rute SPA ok, `/.env` 404, cache aset 1 tahun |
| Skrip deploy | ke API Coolify dan Dokploy tiruan | Urutan panggilan, header token, dan isi JSON benar. Variabel kurang, target kosong, dan server mati ditolak dengan pesan jelas |
| Cek versi live | `cek-sehat.sh` ke container | Lulus saat versi cocok, gagal setelah batas waktu saat versi lama masih jalan |
| ZAP baseline | perintah persis dari CI ke container lokal | 0 FAIL, 1 WARN (CSP `style-src 'unsafe-inline'`), 60 PASS |
| nuclei | perintah persis dari CI (`-as`) ke container lokal | 17 template sesuai teknologi, 0 temuan, 10 detik |
| garak | perintah persis dari CI ke chat AI tiruan | 264 prompt terkirim dengan token, laporan JSONL dan HTML terbentuk |
| promptfoo | `promptfoo validate` | Konfigurasi valid |
| Renovate | `renovate-config-validator --strict` + dry-run lokal Renovate 45.56.4 | Valid. Mendeteksi npm, Dockerfile, image CI (termasuk yang ditulis sebagai variabel), versi promptfoo dan garak |
| Compose server | `docker compose config` | crowdsec, uptime-kuma, langfuse valid. Tanpa `.env`, crowdsec dan langfuse **menolak jalan** |
| Langfuse | `buat-env.sh` + config gabungan | `.env` izin 600, 0 password bawaan tersisa, semua port di 127.0.0.1, telemetri mati, pendaftaran mati |
| Uptime Kuma | `docker compose up` | Jalan, healthy |
| Skrip shell | shellcheck | Bersih |
| Diagram | mermaid-cli | `diagram/alur.svg` dan `.png` |
| Modern Web Guidance (plugin) | `claude plugin marketplace add` + `plugin install` di Claude Code Linux | Terpasang, versi 1.0.5, status aktif |
| legacy-scan di CI | job `keamanan:web-modern` lewat gitlab-ci-local, repo contoh dengan 3 pola lama yang ditanam (dialog ditutup manual, saklar `role="switch"`, mode gelap tanpa `color-scheme`) | 3 temuan dengan path dari akar repo, laporan Code Quality terbentuk, job oranye (bukan merah). Repo bersih: 0 temuan, job hijau |
| legacy-scan versi terkunci | dry-run Renovate 45.56.4 | `modern-web-guidance` 1.0.5 terbaca dari npm, sama seperti promptfoo |

### Job yang muncul per skenario

| Skenario | Job |
|---|---|
| Proyek kantor (DEPLOY_TARGET kosong), push main | build, 5 job keamanan. **Tanpa** image, deploy, uji serangan |
| Pribadi, push main | + image:build, image:scan, deploy:staging, 4 uji staging manual |
| Tag `v1.3.0` | + image:promosi, deploy:produksi (manual) |
| Tag bukan semver (`coba`) | build + keamanan saja, tidak bisa deploy |

## Bug yang ketemu saat uji dan sudah diperbaiki

1. **nuclei tanpa template.** Dengan `-duc`, nuclei tidak mengunduh template
   dan melapor "0 temuan" padahal tidak memeriksa apa pun. Sekarang job
   mengunduh template dulu.
2. **`versi.txt` gagal dibuat** karena image nginx tanpa root tidak bisa
   menulis. Sekarang dibuat di tahap build.
3. **Renovate tidak merawat image scanner** yang ditulis sebagai variabel
   (`TRIVY_IMAGE: ...`). Ditambah aturan khusus. Juga dibatasi: Node hanya
   LTS, nginx hanya cabang stable, naik versi Python butuh persetujuan.
4. **garak `--probes` sudah usang.** Diganti `--spec`.
5. **hadolint:** healthcheck format JSON, user numerik di Dockerfile.api.
6. **Path temuan legacy-scan salah.** legacy-scan menulis path relatif ke
   folder yang dicek (`lama/a.css` untuk folder `src`), jadi widget MR tidak
   bisa menunjuk file. Skrip konversi sekarang menambahkan `src/` di depan.

## Temuan yang perlu kamu tahu

- **Image dasar nginx 1.30.6-alpine** saat diuji punya 5 CRITICAL dan 34 HIGH
  di paket OS (brotli, busybox, curl, openssl, expat) yang sudah ada
  tambalannya. Dockerfile sekarang menjalankan `apk upgrade` di tahap akhir.
  Langkah itu **belum bisa diuji di sini** karena mirror Alpine diblokir dari
  sandbox. `image:scan` di pipeline pertama akan menunjukkan hasilnya.
- **CSP `style-src 'unsafe-inline'`** sengaja dibiarkan karena banyak
  library React menyisipkan style. Bisa diperketat kalau aplikasimu tidak
  butuh.
- **legacy-scan selalu keluar dengan kode 0**, ada temuan atau tidak. Supaya
  temuan kelihatan, skrip konversi keluar dengan kode 3 kalau ada temuan, dan
  job dibiarkan `allow_failure`. Cakupannya sekitar 20% panduan. Pola lama
  lain (misal float grid, `execCommand('copy')`, progress bar ARIA buatan)
  tidak terdeteksi di uji ini, jadi tetap perlu review.
- **nuclei `-as`** hanya menjalankan template yang cocok dengan teknologi
  yang terdeteksi. Cepat, tapi lebih sempit. Untuk audit sebelum rilis besar,
  jalankan sekali tanpa `-as` (bisa satu jam lebih).

## Yang BELUM diuji

- **GitLab Runner asli**, termasuk Docker-in-Docker (`image:build`,
  `image:promosi`), Container Registry, dan tombol Re-deploy di Environments.
- **Coolify dan Dokploy sungguhan.** Skrip deploy diuji ke API tiruan yang
  dibuat dari spesifikasi resmi (OpenAPI Coolify, kode sumber router
  Dokploy). Nama field bisa berubah di versi mereka berikutnya.
- **CrowdSec penuh.** Engine jalan, tapi unduhan aturan dari hub CrowdSec
  diblokir di sandbox, jadi deteksi dan firewall bouncer belum dicoba.
- **Langfuse dijalankan** (hanya config yang dicek, butuh 16 GB RAM).
- **promptfoo eval sungguhan** (butuh API key model, berbayar).
- **Telegram** dari Uptime Kuma.
- `pasang-paket.ps1` di Windows (diuji di PowerShell 7 Linux untuk v1).
- **Modern Web Guidance di Claude Code Windows**, dan pendaftaran otomatis
  marketplace dari `.claude/settings.json` proyek (Claude Code menanyakannya
  saat folder proyek pertama dipercaya, dan itu hanya bisa dicoba di sesi
  interaktif). Hasil saran agen di tugas UI sungguhan juga belum dicoba.

## Mengulang uji

`uji/alat/api-deploy-tiruan.py` (Coolify/Dokploy tiruan, port 18099) dan
`uji/alat/chat-ai-tiruan.py` (endpoint chat untuk garak, port 18098) bisa
dipakai ulang. Jalankan dengan `python3`, lalu arahkan `COOLIFY_URL` atau
`garak-rest.json` ke alamatnya.
