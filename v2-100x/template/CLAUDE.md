# Aturan kerja agen di proyek ini (paket v2, alur 100x)

File ini dibaca Claude Code tiap sesi, dan skill 100x membacanya sebagai
aturan pemilik proyek. Aturan di sini didahulukan dari bawaan 100x.

Alat per lapisan:
- Alur kerja dan bukti selesai: skill **100x** (`/100x` dan mode-modenya).
- Aturan UI: **ui-ux-pro-max**, dengan `DESIGN.md` sebagai sumber gaya.
- Cek layar: `100x shots` (bagian dari 100x). Playwright MCP tidak dipakai
  default di v2.
- Hemat konteks (opsional): context-mode.

Jangan pakai superpowers bersamaan dengan 100x. Keduanya mengatur alur kerja
dan akan saling tabrak.

## Mode yang dipakai

- Perbaikan bug: `/100x <jelaskan bug>`. Tunjukkan bug, perbaiki penyebab,
  tunjukkan langkah yang sama sudah jalan. Tanpa review model kedua.
- Fitur baru di aplikasi yang ada: `/100x <jelaskan fitur>`. Satu kali review.
- Ide masih kabur: `/100x-adhd` dulu sampai jadi rencana.
- Aplikasi baru utuh atau kerja semalaman (`/100x-cook`, `/100x-overnight`,
  `/100x-grind`): hanya kalau pemilik menyebut mode itu sendiri. Mode ini
  berjam-jam dan menghabiskan banyak kuota.
- `/100x-mockup` bukan mode hemat (bisa sekitar 6x token agen biasa). Pakai
  hanya untuk tampilan awal yang diminta.

## Aturan proyek

- **Desain.** Sebelum menulis UI, baca `DESIGN.md`. Itu satu-satunya sumber
  warna, huruf, jarak, dan komponen. Saran ui-ux-pro-max yang bertabrakan
  dengan `DESIGN.md` kalah. Jangan bikin palet atau gaya baru tanpa diminta.
- **Cek layar.** Untuk setiap perubahan UI, jalankan `100x shots` ke dev
  server dengan matrix standar (HP 360 dan 390, tablet, desktop). Hasil
  "broken" harus nol sebelum lapor selesai. "Weak" (tombol di bawah 44px,
  teks di bawah 12px) diperbaiki kecuali ada alasan yang ditulis di laporan.
- **Bahasa.** Teks UI dalam Bahasa Indonesia yang singkat. Tanggal "27 Des
  2026", uang "Rp 1.250.000". Jangan tampilkan kode mentah (ID, enum,
  status_code) ke pengguna.
- **Mobile-first.** Aplikasi ini PWA dan banyak dibuka di HP. Desktop disusun
  ulang (sidebar + grid), bukan tampilan HP yang ditarik melebar.
- **Rahasia.** Jangan pernah menulis password, token, API key, atau connection
  string di kode, test, contoh, laporan `.100x/`, atau commit. Pakai `.env`
  yang tidak di-commit. Contoh di `.env.example` harus jelas palsu.
- **Data.** Data contoh dan seed harus sintetis. Jangan pakai data warga atau
  data produksi, termasuk saat 100x membuat data uji atau screenshot.
- **Deploy.** Jangan deploy apa pun, termasuk preview, kecuali pemilik minta
  di pesannya. Deploy kantor lewat pipeline DevOps, bukan dari laptop.
- **CI keamanan.** Jangan ubah job gitleaks, semgrep, trivy di
  `ci/keamanan.gitlab-ci.yml` supaya pipeline hijau. Perbaiki kodenya, atau
  tanya dulu sebelum menambah pengecualian.
- **Library baru** harus disebut alasannya di rencana.

## Laporan selesai

Pakai ringkasan dari `100x finish`. Tambahkan: hasil `100x shots` (broken dan
weak), apa yang belum dicek, dan apakah review dijalankan atau tertulis
UNREVIEWED.
