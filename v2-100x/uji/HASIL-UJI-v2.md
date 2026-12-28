# Hasil uji v2 (27 Des 2026, sandbox cloud Linux)

## Yang sudah diuji

- **Unduh dan cek rilis:** file `100x-engineer-skill-0.2.0.tgz` dari halaman
  rilis GitHub, SHA-256 cocok dengan yang tertulis di dokumen pasang resmi.
- **Pasang:** `npm install -g` lalu `100x install --also claude` membuat 14
  tautan skill di `~/.claude/skills` (13 mode 100x + unslop-text).
  `100x doctor`: 25 dari 27 cek ok. Dua sisanya memang menunggu langkah
  berikutnya: judge belum dipilih (`/100x-setup`) dan Chromium belum ada.
- **Preset:** `100x config preset lite --global` dan
  `100x config set deploy.preview off --global` jalan, tersimpan di config.
- **Cek layar (`100x shots`):** halaman uji dengan tabel 900px dan tombol
  28px berhuruf 11px. Hasil: 4 broken (layout meluber di HP 360, 390,
  landscape, tablet) dan 8 weak (tombol di bawah 44px, teks di bawah 12px)
  di 6 ukuran layar, dalam 5,6 detik. Ini yang dulu jadi tugas Playwright
  MCP di v1, makanya MCP jadi opsional di v2.
  Catatan: Chromium untuk uji ini diambil dari image resmi Playwright 1.65.1,
  karena unduhan browser diblokir di sandbox. Di laptop, `100x browsers`
  yang mengunduhnya.
- **Bentrok nama skill:** 14 skill 100x tidak ada yang sama namanya dengan
  ui-ux-pro-max, Playwright MCP, atau context-mode. Bentrok yang nyata
  hanya dengan superpowers (dua-duanya mengatur alur kerja), jadi superpowers
  dimatikan di `.claude/settings.json`.
- **CLAUDE.md:** 100x membaca `CLAUDE.md` proyek dan mendahulukannya dari
  aturan bawaannya (tertulis di SKILL.md-nya). CLAUDE.md v2 tidak melarang
  subagent atau model kedua, jadi tidak menghalangi judge.
- **`pasang-paket.ps1`:** jalan di PowerShell 7, tidak menimpa
  `.gitlab-ci.yml` yang sudah ada.

## Yang BELUM diuji

- **Run 100x sungguhan di Claude Code** (`/100x`, judge, `100x finish`,
  REPORT.html). Itu memakai kuota akunmu, jadi tidak aku jalankan.
- **Windows:** pasang, junction skill, `sh.exe` Git for Windows, dan
  `100x browsers`. Pembuatnya sendiri menulis Windows belum diukur untuk
  beberapa jalur pasang.
- Judge lintas vendor (Claude + Codex) belum pernah berhasil menurut
  dokumennya sendiri. Paket ini memakai judge model Claude saja.
