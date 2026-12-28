# Paket web agen v2: alur kerja 100x

Versi kedua dari paket lapisan 1-2. Bedanya cuma di lapisan alur kerja:
**superpowers diganti [DeadInternetStudios/100x-engineer-skill](https://github.com/DeadInternetStudios/100x-engineer-skill)**
(MIT, rilis 0.2.0, masih beta). Desain dan CI keamanan sama persis dengan v1.

## v1 atau v2?

| | v1 (superpowers) | v2 (100x) |
|---|---|---|
| Alur kerja | brainstorming, rencana, TDD, review | ukur besar tugas, bangun, buktikan, judge model kedua |
| Bukti selesai | agen cek sendiri lewat Playwright MCP (aturan di CLAUDE.md) | `100x shots` cek 6 ukuran layar otomatis + kuitansi bukti + judge terpisah |
| Review | review oleh agen yang sama | judge dari model berbeda (contoh: Sonnet bangun, Opus menilai) |
| Laporan | ringkasan di chat | `.100x/REPORT.html` dengan screenshot dan temuan judge |
| Pemasangan | 1 perintah plugin | alat CLI (npm, cek SHA-256) + tautan skill + Playwright sendiri |
| Butuh | Claude Code | Node 22+, Git for Windows, Claude Code |
| Biaya kuota | sedang | perbaikan bug ringan; fitur 1 review; `/100x-cook` dan overnight berat (berjam-jam) |
| Kalau kuota habis di tengah | mulai lagi | `/100x-continue` lanjut dari `.100x/STATE.md` |
| Kematangan | stabil, banyak dipakai | beta, satu pembuat |
| Risiko | TDD-nya bisa menghapus kode yang ditulis sebelum test | bawaan deploy preview otomatis (paket ini menyuruh mematikannya), watchdog terjadwal di mode overnight |

Saranku: **v2 untuk proyek pribadi dan POC** yang hasilnya mau ditunjukkan
(laporan + screenshot + judge cocok untuk demo). **v1 untuk repo kantor**
dulu, karena lebih ringan dan lebih matang. Jangan pasang dua-duanya di satu
proyek.

## Mode 100x yang hemat kuota

| Tugas | Ketik | Beban |
|---|---|---|
| Perbaiki bug | `/100x <bug>` | Ringan, tanpa review model kedua |
| Fitur kecil | `/100x <fitur>` | Satu review |
| Ide masih kabur | `/100x-adhd` | Tanya jawab, belum membangun |
| Tanpa model kedua | `/100x-solo` | Satu chat, menilai sendiri, laporan tertulis UNREVIEWED |
| Aplikasi utuh | `/100x-cook` | Berat, bisa berjam-jam. Hindari di paket Pro |
| Tampilan awal cepat | `/100x-mockup` | Cepat tapi **bukan** hemat (sekitar 6x token agen biasa menurut uji pembuatnya) |

Plus `100x config preset lite --global` supaya run panjang tetap ringan.

## Isi

```
v2-100x/
├─ README.md            ini
├─ PASANG.md            langkah pasang di Windows PowerShell
├─ pasang-paket.ps1     salin template ke proyek tanpa menimpa file lama
├─ template/            disalin ke root proyek
│  ├─ CLAUDE.md          aturan proyek untuk alur 100x (mode, desain, shots, rahasia, deploy)
│  ├─ DESIGN.md          sama dengan v1
│  ├─ .claude/settings.json  ui-ux-pro-max aktif, superpowers dimatikan untuk proyek ini
│  ├─ .gitlab-ci.yml, ci/keamanan.gitlab-ci.yml  sama dengan v1
│  ├─ .gitleaks.toml, .semgrepignore, .trivyignore  sama dengan v1
│  └─ .gitignore.tambahan  v1 + .100x/ dan 100x-shots/
├─ opsional/.mcp.json   Playwright MCP kalau masih mau eksplorasi manual
└─ uji/HASIL-UJI-v2.md  apa yang sudah dan belum diuji
```

Hasil uji CI (gitleaks, semgrep, trivy) ada di paket v1, file `uji/HASIL-UJI.md`,
karena file CI-nya identik.
