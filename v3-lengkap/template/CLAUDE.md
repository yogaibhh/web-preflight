# Aturan kerja agen di proyek ini

File ini dibaca Claude Code tiap sesi. Isinya urutan kerja dan aturan proyek.
Skill yang dipakai: superpowers (alur kerja), ui-ux-pro-max (aturan UX),
Modern Web Guidance (cara menulis HTML/CSS/JS modern), Playwright MCP (cek di
browser), context-mode (hemat konteks, opsional).
Satu alat per lapisan. Jangan pasang skill lain yang tugasnya sama.

## Siapa yang menang kalau sarannya bertabrakan

| Soal | Yang menang |
|---|---|
| Tampilan: warna, huruf, jarak, radius, bentuk komponen, durasi animasi | `DESIGN.md` |
| Pengalaman pakai: aksesibilitas, form, state kosong, error, alur | ui-ux-pro-max |
| Cara menulisnya: elemen dan API bawaan browser (dialog, popover, View Transitions, container query, validasi form native, performa INP) | Modern Web Guidance |

Contoh: modal ditulis dengan `<dialog>` sesuai Modern Web Guidance, isinya
mengikuti aturan UX ui-ux-pro-max, dan warnanya dari `DESIGN.md`.
Kalau Modern Web Guidance menyarankan fitur yang belum didukung semua browser,
ikuti cara fallback di panduannya. Aplikasi harus tetap jalan di Chrome
Android versi lama yang umum dipakai pegawai.

## Urutan kerja (wajib, untuk setiap fitur atau perbaikan)

1. **Rencana.** Pakai alur superpowers: brainstorming lalu writing-plans.
   Untuk perubahan kecil (typo, ganti teks, satu warna) cukup rencana 2-3 baris.
2. **Desain.** Sebelum menulis UI, baca `DESIGN.md`. Itu satu-satunya sumber
   warna, huruf, jarak, dan komponen. Pakai ui-ux-pro-max untuk aturan UX
   (aksesibilitas, form, state kosong, error), tapi kalau saran ui-ux-pro-max
   bertabrakan dengan `DESIGN.md`, yang menang `DESIGN.md`.
   Jangan bikin palet atau gaya baru tanpa diminta.
   Untuk tiap komponen atau pola UI (modal, tooltip, tabel, form, mode gelap,
   animasi transisi), cari dulu di Modern Web Guidance (`search`, lalu
   `retrieve`) sebelum menulis kode atau menambah library. Animasi dan
   transisi pakai CSS dan View Transitions bawaan browser, tanpa library
   animasi, dan hormati `prefers-reduced-motion`.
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
- Jangan ubah `.gitlab-ci.yml` bagian keamanan (gitleaks, semgrep, trivy,
  legacy-scan) untuk membuat pipeline hijau. Kalau ada temuan, perbaiki kodenya atau
  tanyakan dulu sebelum menambah pengecualian.
- Jangan pasang library baru tanpa menyebut alasannya di rencana. Cek dulu
  di Modern Web Guidance apakah browser sudah punya fitur bawaannya.
- `legacy-scan` hanya dijalankan kalau pemilik minta modernisasi kode secara
  umum. Temuan job `keamanan:web-modern` di MR adalah saran: cek kriteria
  Keep/Drop tiap temuan dulu, jangan diubah semua secara otomatis.
- Jangan hapus `.mwgrc`. Isinya mematikan telemetri Modern Web Guidance.

## Hemat konteks

Kalau context-mode terpasang, pakai tool-nya untuk output panjang (log build,
hasil test, isi file besar) supaya konteks tidak penuh. Kalau tidak terpasang,
batasi output sendiri (`| tail -50`, filter error saja).

## Rilis dan produksi (paket v3)

- Alur rilis ada di `PANDUAN.md`. Agen tidak membuat tag rilis, tidak
  men-deploy, dan tidak menekan job manual di pipeline. Itu tugas pemilik.
- Jangan ubah `ci/`, `Dockerfile`, `nginx/`, atau `renovate.json` kecuali
  diminta. Kalau perlu diubah, jelaskan alasannya di rencana.
- Variabel `VITE_*` masuk ke JavaScript di browser dan terbaca publik.
  Jangan pernah menaruh rahasia di sana.
- Fitur baru harus tetap lolos `/healthz` dan tidak melanggar CSP di
  `nginx/keamanan-header.conf`. Kalau butuh domain API baru, tambahkan di
  `connect-src` dan sebutkan di laporan.
- Untuk fitur AI: tambahkan kasus uji di `promptfooconfig.yaml` (termasuk
  satu percobaan prompt injection) sebelum bilang selesai.

## Alternatif alur kerja

Paket ini memakai superpowers. Kalau pemilik memilih 100x (lihat paket v2),
ganti bagian "Urutan kerja" dengan `CLAUDE.md` dari v2 dan matikan
superpowers. Jangan pakai keduanya bersamaan.
