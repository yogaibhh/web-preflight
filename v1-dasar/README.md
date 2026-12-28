# Paket web agen: lapisan 1 (agen) + lapisan 2 (CI keamanan)

Satu folder yang bisa disalin ke proyek web mana pun (React/PWA, GitLab).
Isinya bikin Claude Code kerja dengan urutan yang sama di tiap proyek, dan
GitLab otomatis ngecek rahasia, kode rawan, dan library bercelah tiap push.

## Isi

```
v1-dasar/
├─ README.md               ini
├─ PASANG.md               langkah pasang di Windows PowerShell
├─ pasang-paket.ps1        salin template ke proyek tanpa menimpa file lama
├─ template/               yang disalin ke root proyek
│  ├─ CLAUDE.md            urutan kerja agen: rencana, desain, kode, cek browser, review
│  ├─ DESIGN.md            gaya visual hijau contoh (#1B5E37), kontras sudah dicek AA
│  ├─ .mcp.json            Playwright MCP (versi dikunci 0.0.88)
│  ├─ .claude/settings.json  daftar plugin proyek: superpowers + ui-ux-pro-max
│  ├─ .gitlab-ci.yml       contoh minimal (hanya kalau proyek belum punya)
│  ├─ ci/keamanan.gitlab-ci.yml   job gitleaks, semgrep, trivy (+ contoh image scan dan promptfoo, dimatikan)
│  ├─ .gitleaks.toml       config gitleaks + tempat pengecualian
│  ├─ .semgrepignore       folder yang dilewati semgrep
│  ├─ .trivyignore         tempat CVE yang sengaja diabaikan
│  └─ .gitignore.tambahan  baris untuk .gitignore
└─ uji/
   ├─ buat-contoh.sh       bikin proyek contoh rawan untuk uji
   └─ HASIL-UJI.md         apa yang sudah dan belum diuji
```

## Lapisan 1: agen (Claude Code)

| Peran | Alat | Dipasang di | Lisensi |
|---|---|---|---|
| Alur kerja | [obra/superpowers](https://github.com/obra/superpowers) | plugin, per proyek | MIT |
| Aturan UI | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | plugin, per proyek | MIT |
| Gaya visual | `DESIGN.md` (format dari [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md)) | file di repo | MIT (sumber format) |
| Cek di browser | [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp) | `.mcp.json` di repo | Apache-2.0 |
| Hemat konteks (opsional) | [mksglu/context-mode](https://github.com/mksglu/context-mode) | plugin, per laptop | Elastic 2.0 |
| Animasi (opsional) | [Jakubantalik/transitions.dev](https://github.com/Jakubantalik/transitions.dev) | skill, per proyek | campuran, lihat PASANG.md |

`CLAUDE.md` mengikat semuanya jadi satu urutan. Bagian terpenting: agen
tidak boleh bilang selesai sebelum membuka app di Playwright pada lebar
1366px dan 390px, klik alur utamanya, dan cek error console.

## Lapisan 2: GitLab CI

| Job | Alat | Kalau ketemu masalah |
|---|---|---|
| `keamanan:rahasia` | gitleaks v8.30.1 | **Gagal**, deploy tertahan |
| `keamanan:kode` | semgrep 1.190.0, ruleset JS/TS/React/Python | Oranye (peringatan) |
| `keamanan:dependensi` | trivy 0.77.0, library + Dockerfile/K8s | Oranye (peringatan) |

- Di **MR**: gitleaks cuma scan commit MR, semgrep cuma lapor temuan baru.
  Jadi temuan lama tidak bikin MR baru ikut merah.
- Di **branch utama**: gitleaks scan seluruh riwayat git.
- Hasil muncul di tab **Tests** pipeline (gitleaks, semgrep) dan widget
  **Code Quality** MR (trivy). Dua-duanya ada di GitLab Free. Widget SAST
  khusus Ultimate, tapi file laporannya tetap tersimpan.
- Setelah temuan lama beres, ubah `allow_failure: true` jadi `false` di job
  semgrep dan trivy supaya ikut memblokir.

## Cara pakai singkat

1. Baca `PASANG.md`, jalankan `pasang-paket.ps1` ke folder proyek.
2. Pasang plugin di Claude Code (2 perintah per plugin).
3. Tambah `include: - local: ci/keamanan.gitlab-ci.yml` di `.gitlab-ci.yml` proyek.
4. Push. Kalau `keamanan:rahasia` merah di pipeline pertama, itu rahasia lama
   di riwayat git: cabut atau ganti dulu nilainya.

## Hal yang perlu kamu putuskan

- **Repo kantor.** Paket ini aman disalin, tapi memasang CI baru dan plugin
  di boilerplate kantor sebaiknya sepengetahuan DevOps dan atasanmu, apalagi kalau
  runner kantor tidak boleh keluar internet (semgrep.dev, mirror.gcr.io).
- **context-mode** memasang hook yang mencegat output tool di laptopmu.
  Lisensinya bukan open source murni (Elastic 2.0). Opsional.
- **superpowers** cukup keras: skill test-driven-development-nya bisa
  menghapus kode yang ditulis sebelum test. Bagus untuk fitur baru, bisa
  mengganggu untuk perbaikan kecil. CLAUDE.md sudah membolehkan rencana
  singkat untuk perubahan kecil.
