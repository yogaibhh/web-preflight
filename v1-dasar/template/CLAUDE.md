# Aturan kerja agen di proyek ini

File ini dibaca Claude Code tiap sesi. Isinya urutan kerja dan aturan proyek.
Skill yang dipakai: superpowers (alur kerja), ui-ux-pro-max (aturan UI),
Playwright MCP (cek di browser), context-mode (hemat konteks, opsional).
Satu alat per lapisan. Jangan pasang skill lain yang tugasnya sama.

## Urutan kerja (wajib, untuk setiap fitur atau perbaikan)

1. **Rencana.** Pakai alur superpowers: brainstorming lalu writing-plans.
   Untuk perubahan kecil (typo, ganti teks, satu warna) cukup rencana 2-3 baris.
2. **Desain.** Sebelum menulis UI, baca `DESIGN.md`. Itu satu-satunya sumber
   warna, huruf, jarak, dan komponen. Pakai ui-ux-pro-max untuk aturan UX
   (aksesibilitas, form, state kosong, error), tapi kalau saran ui-ux-pro-max
   bertabrakan dengan `DESIGN.md`, yang menang `DESIGN.md`.
   Jangan bikin palet atau gaya baru tanpa diminta.
3. **Kode.** Test dulu (test-driven-development dari superpowers), lalu kode.
   Commit kecil-kecil dengan pesan yang jelas.
4. **Cek sendiri di browser.** Jalankan app (`npm run dev`), lalu pakai
   Playwright MCP:
   - Lebar desktop: `browser_resize` ke 1366x768.
   - Lebar HP: `browser_resize` ke 390x844.
   - Di dua lebar itu, klik alur utama fitur dari awal sampai selesai,
     ambil snapshot, cek tidak ada teks kepotong, elemen tumpuk, atau tombol
     di bawah 44px di HP.
   - Baca error console (`browser_console_messages`). Error merah = belum selesai.
   - Simpan screenshot hanya kalau perlu ditunjukkan, di folder `.playwright-mcp/`.
5. **Review.** Jalankan requesting-code-review dari superpowers untuk seluruh
   branch, perbaiki temuan kritis.
6. Baru bilang selesai. Laporan akhir: apa yang berubah, hasil test, hasil cek
   browser desktop dan HP, dan hal yang belum dicek.

Jangan bilang "selesai" atau "sudah jalan" kalau langkah 4 belum dilakukan.

## Aturan proyek

- Teks UI dalam Bahasa Indonesia yang singkat. Tanggal ditulis "27 Des 2026",
  uang "Rp 1.250.000". Jangan tampilkan kode mentah (ID, enum, status_code)
  ke pengguna; pakai label manusia.
- Mobile-first. Aplikasi ini PWA dan banyak dibuka di HP.
- Jangan pernah menulis rahasia (password, token, API key, connection string)
  di kode, test, contoh, atau commit. Pakai variabel lingkungan dan `.env`
  yang tidak di-commit. Contoh nilai di `.env.example` harus palsu dan jelas
  palsu (`ganti-dengan-token-asli`).
- Data contoh dan seed harus sintetis. Jangan pakai data warga atau data
  produksi.
- Jangan ubah `.gitlab-ci.yml` bagian keamanan (gitleaks, semgrep, trivy)
  untuk membuat pipeline hijau. Kalau ada temuan, perbaiki kodenya atau
  tanyakan dulu sebelum menambah pengecualian.
- Jangan pasang library baru tanpa menyebut alasannya di rencana.

## Hemat konteks

Kalau context-mode terpasang, pakai tool-nya untuk output panjang (log build,
hasil test, isi file besar) supaya konteks tidak penuh. Kalau tidak terpasang,
batasi output sendiri (`| tail -50`, filter error saja).
