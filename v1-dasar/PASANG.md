# Cara pasang di Windows (PowerShell)

Semua perintah di bawah dicek dari README resmi tiap repo pada 27 Des 2026.
Yang diawali `/` diketik di dalam Claude Code, sisanya di PowerShell.

## 0. Prasyarat (sekali saja per laptop)

```powershell
node -v      # minimal v20 untuk Playwright MCP; v24.15+ kalau mau context-mode
python --version   # dipakai skrip pencarian ui-ux-pro-max
git --version      # Git for Windows, wajib untuk context-mode
claude --version
```

Kalau Node kurang dari 24.15 dan kamu mau context-mode, upgrade dulu
(misal `winget install OpenJS.NodeJS`). Tanpa context-mode, Node 20/22 cukup.

## 1. Salin isi folder `template/` ke root proyek

Pakai skrip yang ikut di paket. Skrip ini **tidak menimpa** file yang sudah
ada, dan cuma menambah baris `.gitignore` yang belum ada.

```powershell
cd C:\Users\kamu\Downloads\paket-web-agen
powershell -ExecutionPolicy Bypass -File .\pasang-paket.ps1 -Proyek "C:\kerja\nama-proyek"
```

Skrip menampilkan daftar file yang dilewati karena sudah ada. Gabungkan manual:

- **`.gitlab-ci.yml` sudah ada** (paling sering): jangan ditimpa, tambahkan ini
  di file yang ada:

  ```yaml
  include:
    - local: ci/keamanan.gitlab-ci.yml
  ```

  Kalau file itu punya daftar `stages:` sendiri, pastikan ada `test`.
- **`CLAUDE.md` sudah ada**: tempel bagian "Urutan kerja" dan "Aturan proyek"
  ke file yang ada.
- **`.claude\settings.json` sudah ada**: tambahkan isi `extraKnownMarketplaces`,
  `enabledPlugins`, dan `enabledMcpjsonServers` dari paket.

## 2. Skill alur kerja: superpowers

Di dalam Claude Code (buka di folder proyek):

```
/plugin install superpowers@claude-plugins-official
```

## 3. Skill desain: ui-ux-pro-max

```
/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
/plugin install ui-ux-pro-max@ui-ux-pro-max-skill
```

Kalau gagal dengan pesan "symbolic link", pakai jalur CLI dari PowerShell:

```powershell
npx ui-ux-pro-max-cli init --ai claude
```

Catatan: file `.claude\settings.json` di paket sudah mendaftarkan dua plugin
ini untuk proyek. Teman satu tim yang membuka proyek akan ditawari pasang
setelah mereka menerima dialog "trust this folder".

## 4. Cek browser: Playwright MCP

Tidak perlu perintah. `.mcp.json` di root proyek sudah berisi server
`playwright`. Saat pertama buka `claude` di folder proyek:

1. Terima dialog trust folder.
2. Setujui server `playwright` kalau ditanya.
3. Cek: `claude mcp get playwright` harus menunjukkan connected.

Playwright MCP memakai Google Chrome yang terpasang di laptop. Kalau tidak ada
Chrome, tambahkan `"--browser=msedge"` di `args` dalam `.mcp.json` (Edge
selalu ada di Windows).

Kalau statusnya gagal start dengan error seperti `spawn npx ENOENT`, ganti
bagian server di `.mcp.json` jadi:

```json
"playwright": {
  "command": "cmd",
  "args": ["/c", "npx", "-y", "@playwright/mcp@0.0.88", "--isolated", "--viewport-size=1366x768", "--output-dir=.playwright-mcp"]
}
```

## 5. Hemat konteks: context-mode (opsional, per laptop)

Pasang di user kamu, bukan di proyek, karena plugin ini memasang hook yang
mencegat output tool dan butuh Node 24.15+.

```powershell
claude plugin marketplace add mksglu/context-mode
claude plugin install context-mode@context-mode
```

Restart Claude Code, lalu ketik `/ctx-doctor`. Semua cek harus PASS.

Lisensinya Elastic License 2.0: bebas dipakai, termasuk untuk kerja kantor,
tapi tidak boleh dijual lagi sebagai layanan hosted.

## 6. Animasi: transitions.dev (opsional, per proyek)

Pasang hanya kalau proyeknya memang butuh animasi UI:

```powershell
npx skills add Jakubantalik/transitions.dev -s transitions-dev
```

Lisensi: transisi dan skill boleh dipakai di proyek pribadi dan komersial.
Yang dilarang cuma menyebarkan ulang library-nya sebagai kit transisi
tandingan. CLI-nya MIT. 15 transisi Pro butuh akun berbayar, tidak dipakai di sini.

## 7. Cek semuanya

Di Claude Code:

```
/plugin
/mcp
```

`superpowers`, `ui-ux-pro-max` (dan `context-mode` kalau dipasang) harus muncul
di daftar plugin, `playwright` harus connected di `/mcp`.

Tes singkat: minta "tambah halaman profil sederhana". Kalau benar terpasang,
agen akan mulai dengan pertanyaan rencana (brainstorming), baca `DESIGN.md`,
dan di akhir membuka browser untuk cek di lebar 1366 dan 390.

## 8. GitLab CI

Push ke GitLab. Pipeline pertama di branch utama akan:

- **keamanan:rahasia** (gitleaks): scan seluruh riwayat git. Kalau merah,
  ada rahasia yang pernah ke-commit. Cabut atau ganti dulu rahasianya,
  baru putuskan perlu bersihkan riwayat atau cukup dicatat di `.gitleaks.toml`.
- **keamanan:kode** (semgrep) dan **keamanan:dependensi** (trivy): oranye
  kalau ada temuan. Tidak memblokir.

Runner butuh akses internet ke `semgrep.dev` (ruleset) dan `mirror.gcr.io`
atau `ghcr.io` (database celah trivy). Kalau runner kantor diblokir ke sana,
tanya DevOps dulu.
