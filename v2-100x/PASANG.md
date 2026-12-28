# Cara pasang paket v2 (alur 100x) di Windows PowerShell

Perintah 100x di bawah disalin dari dokumen pasang resmi rilis **0.2.0**
(27 Des 2026). 100x masih **beta**. Yang diawali `/` diketik di Claude Code,
sisanya di PowerShell.

## 0. Prasyarat

```powershell
node -v          # minimal v22 untuk 100x (v24.15+ kalau mau context-mode)
git --version    # Git for Windows wajib: 100x menjalankan perintah judge lewat sh.exe-nya
python --version # dipakai skrip pencarian ui-ux-pro-max
claude --version
```

## 1. Kalau sudah pasang paket v1: matikan superpowers

100x dan superpowers sama-sama mengatur alur kerja. Pakai salah satu.
Di Claude Code:

```
/plugin uninstall
```

lalu pilih `superpowers`. Kalau masih mau simpan untuk proyek lain, pakai
`/plugin disable`. File `.claude\settings.json` di paket v2 juga mematikan
superpowers khusus untuk proyek ini.

## 2. Pasang alat 100x (sekali per laptop)

Unduh rilis, cek SHA-256, baru pasang. Kalau checksum tidak cocok, tidak ada
yang terpasang.

```powershell
cd $env:TEMP
curl.exe -fsSLO https://github.com/DeadInternetStudios/100x-engineer-skill/releases/download/v0.2.0/100x-engineer-skill-0.2.0.tgz
if ((Get-FileHash .\100x-engineer-skill-0.2.0.tgz -Algorithm SHA256).Hash -eq 'cac676c7317f21c1a6bfa846460b706181edfcc3fbe3ac9e8b719312a50d8ed1') { npm install -g .\100x-engineer-skill-0.2.0.tgz; if ($LASTEXITCODE -eq 0) { 100x install } } else { Write-Error 'The checksum does not match. Nothing was installed.' }
```

Claude Code membaca skill dari folder sendiri (`~\.claude\skills`), jadi
tautkan juga ke sana:

```powershell
100x install --also claude
100x browsers      # Playwright + Chromium untuk 100x shots, versi dan hash dikunci
100x doctor        # semua harus ok, kecuali "judge" sampai langkah 4 selesai
```

## 3. Atur supaya hemat dan aman (sekali per laptop)

```powershell
100x config preset lite --global          # 1 polish pass, maks 2 ronde judge
100x config set deploy.preview off --global
```

- `lite`: run jangka panjang tetap ringan. Model dan pengecekan bukti tidak berubah.
- `deploy.preview off`: bawaan 100x adalah deploy preview otomatis kalau
  proyek punya setup deploy dan kamu sedang login ke platformnya. Untuk
  repo kantor, matikan.

## 4. Pilih model builder dan judge

Buka Claude Code di folder proyek, lalu:

```
/100x-setup
```

Jawab paket langganan kamu (Pro, Max, atau Ultra). Standar dari 100x:

| Paket | Builder | Judge | Preset |
|---|---|---|---|
| Pro | Sonnet | Opus | lite |
| Max | Opus | Fable | standard |
| Ultra | Opus (max) | Fable | standard |

Sebut paketnya, 100x tidak mendeteksi sendiri. Di Pro, preset lite
otomatis nyala. Judge harus model yang beda dari builder.

## 5. Salin template ke proyek

```powershell
cd C:\Users\kamu\Downloads\paket-web-agen-v2
powershell -ExecutionPolicy Bypass -File .\pasang-paket.ps1 -Proyek "C:\kerja\nama-proyek"
```

Skrip tidak menimpa file yang sudah ada. Gabungkan manual yang dilewati:

- `.gitlab-ci.yml` sudah ada: tambahkan

  ```yaml
  include:
    - local: ci/keamanan.gitlab-ci.yml
  ```

  dan pastikan `test` ada di daftar `stages:`.
- `CLAUDE.md` sudah ada: tempel bagian "Mode yang dipakai" dan "Aturan proyek".
- `.claude\settings.json` sudah ada: tambahkan isi `extraKnownMarketplaces`
  dan `enabledPlugins` dari paket.

## 6. Skill desain: ui-ux-pro-max

Sama dengan v1:

```
/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
/plugin install ui-ux-pro-max@ui-ux-pro-max-skill
```

## 7. Opsional

- **context-mode** (hemat konteks, Node 24.15+, lisensi Elastic 2.0):

  ```powershell
  claude plugin marketplace add mksglu/context-mode
  claude plugin install context-mode@context-mode
  ```

- **Playwright MCP** untuk eksplorasi manual di browser: salin
  `opsional\.mcp.json` ke root proyek. Tidak wajib, karena 100x sudah
  punya `100x shots` untuk cek layar. Tiap server MCP menambah daftar tool
  di konteks setiap sesi.
- **transitions.dev**: `npx skills add Jakubantalik/transitions.dev -s transitions-dev`

## 8. Cek

```
/plugin
```

`ui-ux-pro-max` aktif, `superpowers` mati. Lalu coba satu perbaikan kecil:

```
/100x tombol Simpan di halaman profil tidak menyimpan nomor HP
```

Kalau benar terpasang, agen menunjukkan bug-nya dulu, memperbaiki, lalu
menjalankan langkah yang sama lagi dan menulis bukti.

## 9. Kalau berhenti karena batas kuota

Progres tersimpan di `.100x\STATE.md`. Setelah kuota reset, di folder yang
sama:

```
/100x-continue
```

## Catatan

- `/100x-overnight` memasang "watchdog" terjadwal di laptop supaya run
  semalaman tidak berhenti. Matikan dengan `100x config set watchdog.mode off`
  kalau tidak mau ada tugas terjadwal.
- 100x menyimpan kerja di `.100x\` (otomatis dikeluarkan dari git) dan
  `verify\ledger.tsv`.
- GitLab CI (lapisan 2) sama persis dengan v1. Lihat langkah 8 di PASANG.md v1.
