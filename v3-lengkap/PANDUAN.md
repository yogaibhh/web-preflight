# Panduan: dari branch sampai produksi

Panduan ini untuk diikuti langkah demi langkah. Urutannya sama dengan
urutan kerja sungguhan: siapkan proyek sekali, lalu ulangi siklus harian
(branch, MR, merge, staging), dan rilis ke produksi lewat tag.

> **Proyek kantor:** lapisan 1 (agen) dan 2 (CI keamanan) boleh langsung
> dipakai. Lapisan 3 sampai 6 (Renovate, uji serangan di staging, deploy,
> server produksi) **wajib seizin DevOps**, walau kamu punya akses. Deploy
> kantor tetap lewat pipeline DevOps. Di paket ini, cukup biarkan
> `DEPLOY_TARGET` kosong: job deploy dan uji staging otomatis tidak muncul.

## Daftar isi

0. [Gambaran besar](#0-gambaran-besar)
1. [Siapkan proyek (sekali)](#1-siapkan-proyek-sekali)
2. [Siklus harian: branch sampai merge](#2-siklus-harian-branch-sampai-merge)
3. [Lingkungan: lokal, staging, produksi](#3-lingkungan-lokal-staging-produksi)
4. [Rahasia dan variabel](#4-rahasia-dan-variabel)
5. [Rilis ke produksi](#5-rilis-ke-produksi)
6. [Rollback](#6-rollback)
7. [Setelah rilis: pantau](#7-setelah-rilis-pantau)
8. [Perawatan rutin](#8-perawatan-rutin)
9. [Kalau produksi bermasalah](#9-kalau-produksi-bermasalah)

---

## 0. Gambaran besar

```mermaid
flowchart TB
  subgraph L1["1 · Laptop, agen"]
    A["Branch feat/..."] --> B["Claude Code: rencana, desain,<br/>Modern Web Guidance,<br/>test, kode, cek HP + desktop"]
  end
  subgraph L2["2 · Penjaga tiap push, CI"]
    C["build + test"] --> D["gitleaks blokir<br/>semgrep, trivy, promptfoo,<br/>legacy-scan (saran)"]
  end
  subgraph L3["3 · Perawatan"]
    R["Renovate: MR update library"]
  end
  subgraph L5["5 · Image dan deploy"]
    E["build image sekali :sha<br/>+ scan image"] --> G["deploy staging otomatis<br/>tunggu versi live"]
    I["promosi :sha jadi :vX.Y.Z"] --> J["deploy produksi, tombol manual<br/>tunggu versi live"]
  end
  subgraph L4["4 · Uji staging, manual"]
    H["ZAP, nuclei, garak"]
  end
  subgraph L6["6 · Produksi"]
    K["uptime-kuma ke Telegram<br/>crowdsec, langfuse"]
  end
  B -->|push + MR| C
  R -.->|MR| C
  D -->|review + merge ke main| E
  G --> H
  H -->|buat tag vX.Y.Z| I
  J --> K
  K -.->|masalah: Re-deploy versi lama| J
```

Gambar yang sama ada di `diagram/alur.svg` dan `diagram/alur.png`.

Tiga prinsip yang dipegang seluruh paket:

1. **Build sekali, promosikan.** Image dibangun satu kali dari `main`, diuji
   di staging, lalu image yang sama persis diberi tag versi untuk produksi.
   Yang jalan di produksi selalu yang sudah diuji.
2. **Produksi selalu manual dan lewat tag.** Tidak ada yang sampai ke
   produksi tanpa kamu membuat tag dan menekan tombol.
3. **Rahasia tidak pernah di repo.** Semua lewat variabel CI/CD atau panel
   Coolify/Dokploy, dan gitleaks memblokir kalau ada yang lolos.

---

## 1. Siapkan proyek (sekali)

### 1.1 Salin paket

```powershell
powershell -ExecutionPolicy Bypass -File .\pasang-paket.ps1 -Proyek "C:\kerja\nama-proyek"
```

Lalu pasang skill agen (lapisan 1) sesuai `PASANG.md`.

### 1.2 Lindungi branch dan tag di GitLab

Settings > Repository:

| Pengaturan | Isi |
|---|---|
| Protected branches: `main` | Allowed to merge: Maintainers. Allowed to push: **No one**. |
| Protected tags: `v*` | Allowed to create: Maintainers |

Settings > Merge requests:

| Pengaturan | Isi |
|---|---|
| Merge method | Fast-forward merge atau Merge commit with semi-linear history |
| Squash commits | Encourage |
| Merge checks | **Pipelines must succeed**, All threads must be resolved |
| Delete source branch | Aktif secara default |

### 1.3 Container Registry

Settings > General > Visibility: pastikan **Container registry** aktif.
Pipeline mendorong image ke `registry.gitlab.com/<grup>/<proyek>`.

### 1.4 Coolify atau Dokploy (proyek pribadi)

Buat dua aplikasi bertipe **Docker Image**: satu staging, satu produksi.

- Image: `registry.gitlab.com/<grup>/<proyek>`, tag sementara `latest`
  (pipeline yang akan menggantinya).
- Registry: isi kredensial **Deploy Token** GitLab (Settings > Repository >
  Deploy tokens, scope `read_registry`). Jangan pakai token pribadimu.
- Port container: `8080`. Health check path: `/healthz`.
- Domain: `staging.domainmu.id` dan `app.domainmu.id`, HTTPS otomatis.
- Variabel rahasia server (kalau ada backend) diisi di panel aplikasi,
  bukan di repo.

Catat UUID (Coolify) atau Application ID (Dokploy) masing-masing, dan buat
API token. Untuk Coolify: Keys & Tokens > API tokens. Untuk Dokploy: buat
API key di pengaturan profil (bagian API). Beri token hak seminimal mungkin.

### 1.5 Variabel CI/CD

Settings > CI/CD > Variables. **Masked** = disensor di log.
**Protected** = hanya tersedia di branch/tag yang dilindungi (`main`, `v*`).

| Variabel | Contoh | Masked | Protected |
|---|---|---|---|
| `DEPLOY_TARGET` | `coolify` atau `dokploy` | | |
| `STAGING_URL` | `https://staging.domainmu.id` | | |
| `PRODUCTION_URL` | `https://app.domainmu.id` | | |
| `COOLIFY_URL` | `https://coolify.domainmu.id` | | ya |
| `COOLIFY_TOKEN` | token API | **ya** | **ya** |
| `COOLIFY_APP_UUID_STAGING` | UUID aplikasi staging | | ya |
| `COOLIFY_APP_UUID_PRODUKSI` | UUID aplikasi produksi | | ya |
| `DOKPLOY_URL`, `DOKPLOY_API_KEY`, `DOKPLOY_APP_ID_STAGING`, `DOKPLOY_APP_ID_PRODUKSI` | (kalau pakai Dokploy) | key: **ya** | **ya** |
| `VITE_API_URL` | `https://api.domainmu.id` | | |
| `GARAK_ENABLED` | `true` kalau ada fitur chat AI | | |
| `GARAK_API_KEY` | token endpoint AI staging | **ya** | **ya** |
| `ANTHROPIC_API_KEY` / `OPENAI_API_KEY` | untuk promptfoo | **ya** | **ya** |

Variabel yang Protected tidak tersedia di pipeline MR dari branch biasa.
Itu disengaja: kode yang belum di-review tidak bisa membaca token deploy.

### 1.6 Renovate

Ikuti `renovate-runner/README.md`. Sekali pasang, satu runner merawat semua
repo pribadimu.

### 1.7 Server produksi (opsional)

Ikuti `server/README.md`: crowdsec di server aplikasi, uptime-kuma di
server lain, langfuse kalau ada fitur AI.

---

## 2. Siklus harian: branch sampai merge

### 2.1 Buat branch dari `main` terbaru

```bash
git switch main
git pull
git switch -c feat/filter-aduan-per-opd
```

Nama branch: `feat/` fitur baru, `fix/` perbaikan, `chore/` perawatan,
`docs/` dokumentasi. Satu branch untuk satu hal.

### 2.2 Kerjakan bersama agen

Buka Claude Code di folder proyek. `CLAUDE.md` membuat agen bekerja dengan
urutan: rencana, desain (`DESIGN.md`), test, kode, cek di browser lebar HP
dan desktop, review. Kamu yang memutuskan rencana dan menerima hasil.

Untuk UI, agen mencari dulu cara modern di Modern Web Guidance sebelum
menulis kode, misalnya `<dialog>` untuk modal, popover untuk tooltip, dan
View Transitions untuk animasi pindah halaman. Tampilannya tetap dari
`DESIGN.md`, aturan UX-nya dari ui-ux-pro-max.

### 2.3 Commit kecil dengan pesan jelas

Pakai format Conventional Commits, supaya riwayat mudah dibaca dan catatan
rilis mudah dibuat:

```
feat: filter aduan per OPD di dasbor
fix: tanggal aduan salah zona waktu
chore(deps): update vite ke 7.3.8
```

### 2.4 Push dan buka MR

```bash
git push -u origin feat/filter-aduan-per-opd
```

GitLab menampilkan tautan untuk membuat MR. Template MR (checklist) terisi
otomatis. Pipeline MR menjalankan:

| Job | Kalau gagal |
|---|---|
| `aplikasi:build` (lint, test, build) | Merah, MR tidak bisa di-merge |
| `keamanan:rahasia` (gitleaks) | Merah, MR tidak bisa di-merge |
| `keamanan:kode` (semgrep, hanya temuan baru) | Oranye, baca dulu |
| `keamanan:dependensi` (trivy) | Oranye, baca dulu |
| `keamanan:prompt` (promptfoo, kalau ada fitur AI) | Oranye, baca dulu |
| `keamanan:web-modern` (legacy-scan, pola HTML/CSS/JS lama) | Oranye, saran saja. Temuan tampil di widget Code Quality MR |

### 2.5 Review dan merge

- Baca diff sendiri dulu. Cek screenshot HP dan desktop.
- Selesaikan semua komentar.
- Merge (squash). Branch terhapus otomatis.

### 2.6 Setelah merge: staging otomatis

Pipeline `main` membangun image `:sha`, scan image, lalu deploy ke staging
dan **menunggu sampai `STAGING_URL/versi.txt` menunjukkan commit ini**.
Kalau dalam 5 menit versinya belum berganti, job merah. Jadi hijau artinya
versi baru benar-benar live, bukan sekadar "perintah deploy terkirim".

---

## 3. Lingkungan: lokal, staging, produksi

| | Lokal | Staging | Produksi |
|---|---|---|---|
| Dari mana | `npm run dev` | setiap merge ke `main` | tag `vX.Y.Z` + tombol |
| Data | palsu | **palsu** (sintetis) | asli |
| Rahasia | `.env` (tidak di-commit) | panel Coolify/Dokploy | panel Coolify/Dokploy |
| Boleh diserang (ZAP, nuclei, garak) | ya | **ya** | **tidak** |
| Siapa yang deploy | kamu | pipeline | pipeline, setelah kamu tekan |

Staging harus semirip mungkin dengan produksi (image sama, konfigurasi
sama), kecuali datanya. Jangan menyalin database produksi ke staging.

---

## 4. Rahasia dan variabel

### 4.1 Di mana menaruh apa

| Jenis | Tempat | Contoh |
|---|---|---|
| Publik, dibutuhkan browser | `VITE_*` di CI/CD Variables | alamat API |
| Rahasia backend | panel Coolify/Dokploy (env aplikasi) | password database, API key LLM |
| Rahasia pipeline | CI/CD Variables, Masked + Protected | token deploy, API key promptfoo |
| Development lokal | `.env` (sudah di `.gitignore`) | apa pun, nilai milikmu sendiri |
| Contoh untuk tim | `.env.example` | nilai yang jelas palsu |

**Semua yang diawali `VITE_` terbaca siapa pun** yang membuka aplikasi di
browser. Jangan pernah menaruh rahasia di sana.

### 4.2 Kalau rahasia bocor ke git

1. **Cabut dulu** rahasianya di sumbernya (buat token baru, ganti password).
   Ini yang paling penting. Menghapus dari git tidak cukup, karena salinan
   repo dan log CI bisa sudah menyimpannya.
2. Pasang nilai baru di tempat yang benar (tabel di atas).
3. Hapus dari kode, commit.
4. Kalau commit lama masih memicu gitleaks, tambahkan commit itu ke
   `.gitleaks.toml` bagian `commits` dengan catatan "sudah dicabut tanggal
   ...". Menulis ulang riwayat git hanya kalau benar perlu, dan koordinasikan
   dengan semua yang punya salinan repo.

### 4.3 Rotasi

Setiap 3 bulan: ganti token deploy, Deploy Token registry, dan token
Renovate. Catat tanggalnya.

---

## 5. Rilis ke produksi

### 5.1 Cek sebelum rilis

| Cek | Di mana |
|---|---|
| Pipeline `main` terakhir hijau | CI/CD > Pipelines |
| Staging menjalankan commit yang mau dirilis | buka `STAGING_URL/versi.txt` |
| Alur utama dicoba manual di staging, di HP dan desktop | browser |
| `uji:zap-baseline` dijalankan, tidak ada FAIL | job manual di pipeline `main` |
| `uji:nuclei` dijalankan, tidak ada temuan high/critical | job manual |
| Kalau ada fitur AI: `uji:garak` dan `keamanan:prompt` dibaca | job manual / MR |
| `image:scan` tidak ada CRITICAL baru | job di pipeline `main` |
| Migrasi database aman untuk versi lama (lihat 6.2) | review MR |
| Catatan rilis ditulis | Deploy > Releases |

### 5.2 Buat tag versi

Versi mengikuti Semantic Versioning `vMAJOR.MINOR.PATCH`:
`PATCH` untuk perbaikan, `MINOR` untuk fitur baru yang tidak merusak,
`MAJOR` untuk perubahan yang merusak cara pakai lama.

```bash
git switch main
git pull
git tag -a v1.3.0 -m "Rilis 1.3.0: filter aduan per OPD"
git push origin v1.3.0
```

Atau lewat GitLab: Code > Tags > New tag, dari `main`, lalu tulis catatan
rilis di Deploy > Releases.

Tag harus dibuat dari commit yang pipeline `main`-nya sudah hijau. Kalau
belum, `image:promosi` gagal dengan pesan "Image ... belum ada".

### 5.3 Deploy

1. Buka pipeline tag `v1.3.0`.
2. Tunggu `image:promosi` hijau (image `:sha` diberi tag `:v1.3.0`).
3. Tekan tombol play di `deploy:produksi`.
4. Job menunggu sampai `PRODUCTION_URL/versi.txt` menunjukkan commit ini.
   Hijau = versi baru live.

### 5.4 Setelah deploy

- Buka aplikasi produksi, coba alur utama sekali.
- Lihat uptime-kuma 15 menit pertama.
- Kalau ada fitur AI, lihat langfuse: error rate dan biaya per jam.

---

## 6. Rollback

### 6.1 Kembali ke versi sebelumnya (1 menit)

Operate > Environments > **production**. Di daftar deployment, cari versi
sebelumnya yang sehat, tekan **Re-deploy**. Job lama itu memasang image
versi lamanya lagi dan menunggu versinya live. Tidak ada build ulang.

Kalau GitLab tidak bisa diakses: di panel Coolify/Dokploy, ganti tag image
aplikasi produksi ke versi lama dan tekan Deploy.

### 6.2 Database: syarat supaya rollback aman

Rollback aplikasi tidak mengembalikan database. Supaya versi lama tetap
jalan di atas database versi baru, pakai pola **expand lalu contract**:

1. Rilis A: **tambah** kolom/tabel baru, kode menulis ke lama dan baru.
2. Rilis B: kode membaca dari yang baru.
3. Rilis C (setelah yakin): **hapus** kolom lama.

Jangan menghapus atau mengganti nama kolom di rilis yang sama dengan kode
yang membutuhkannya. Backup database sebelum rilis yang ada migrasinya.

---

## 7. Setelah rilis: pantau

| Alat | Yang dilihat | Kapan |
|---|---|---|
| Uptime Kuma | `/healthz` hidup, SSL belum habis | notif Telegram otomatis |
| CrowdSec | `cscli alerts list`, `cscli decisions list` | seminggu sekali |
| Langfuse | error LLM, waktu jawab, biaya per hari | setelah rilis fitur AI, lalu mingguan |
| GitLab | Renovate MR, job oranye | seminggu sekali |

---

## 8. Perawatan rutin

**Mingguan (30 menit):**
- Review dan merge MR Renovate (CI-nya sudah menguji). Update major ada di
  Dependency Dashboard (issue di repo), setujui satu per satu.
- Baca job oranye semgrep/trivy di pipeline `main`.

**Bulanan:**
- Jalankan `uji:zap-baseline` dan `uji:nuclei` walau tidak ada rilis.
- Coba restore backup database ke server uji. Backup yang belum pernah
  dicoba restore belum terbukti.

**Setelah temuan lama bersih:**
- Ubah `allow_failure: true` jadi `false` di `keamanan:kode` dan
  `keamanan:dependensi` supaya ikut memblokir.
- Tambah `MEDIUM` ke `TRIVY_SEVERITY`.

**Tiap 3 bulan:** rotasi token (bagian 4.3).

---

## 9. Kalau produksi bermasalah

1. **Pulihkan dulu, cari sebab kemudian.** Kalau masalah muncul setelah
   rilis, rollback (bagian 6.1) sebelum menganalisis.
2. Kalau diserang (lonjakan request, login aneh): cek
   `cscli decisions list`, blokir IP manual kalau perlu
   (`cscli decisions add --ip <IP> --duration 24h`).
3. Kalau rahasia diduga bocor: bagian 4.2, langkah 1 dulu.
4. Tulis catatan singkat setelahnya: apa yang terjadi, jam berapa, apa yang
   dilakukan, apa yang diubah supaya tidak terulang. Tanpa menyalahkan orang.

---

## Lampiran: yang sengaja tidak ada di paket ini

- **Kubernetes.** Untuk satu sampai belasan aplikasi, Coolify/Dokploy di
  satu atau dua VPS jauh lebih sederhana. Kantor yang sudah pakai K8s:
  ikuti DevOps.
- **Approval deploy di GitLab** (Protected Environments dengan approver) ada
  di GitLab Premium. Di Free, pengamannya: tag `v*` yang dilindungi +
  job produksi manual + variabel Protected.
- **Scan aktif otomatis tiap push.** ZAP penuh, nuclei, dan garak sengaja
  manual: lambat, membebani server, dan hanya untuk staging.
