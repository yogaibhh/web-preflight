---
version: alpha
name: hijau-layanan-publik
description: Gaya visual aplikasi layanan publik pemerintah daerah (tema contoh, silakan ganti warnanya). Satu hijau tua sebagai warna merek, permukaan putih dan abu kehijauan, huruf sans yang mudah dibaca, kartu membulat, teks sedikit. Dibuat untuk PWA yang lebih sering dibuka di HP daripada di laptop, dan untuk dasbor pegawai di desktop.
source: Struktur file mengikuti format DESIGN.md dari VoltAgent/awesome-design-md (MIT), diadaptasi dari analisis gaya Wise. Warna, ukuran, dan aturan di bawah sudah diganti untuk aplikasi layanan publik.

colors:
  primary: "#1B5E37"
  on-primary: "#FFFFFF"
  primary-hover: "#154A2B"
  primary-soft: "#E6F2EA"
  primary-line: "#B8D9C3"
  accent: "#E0B83A"
  on-accent: "#13201A"
  ink: "#13201A"
  body: "#3F4A44"
  mute: "#5C6660"
  canvas: "#FFFFFF"
  canvas-soft: "#F3F6F4"
  border: "#D9E0DB"
  info: "#1F5FAD"
  info-bg: "#E8F0FB"
  warning: "#8A5A00"
  warning-bg: "#FFF4DB"
  negative: "#B42318"
  negative-bg: "#FDECEA"
  positive: "#145C32"
  positive-bg: "#E3F4E8"

typography:
  font-family: Inter, "Segoe UI", Roboto, system-ui, sans-serif
  angka: '"Inter", system-ui, sans-serif; font-variant-numeric: tabular-nums'
  display:
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.4px
  title:
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
  subtitle:
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
  body:
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
  body-sm:
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
  caption:
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
  stat:
    fontSize: 32px
    fontWeight: 700
    lineHeight: 40px
  button:
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px

rounded:
  sm: 8px
  md: 12px
  lg: 16px
  pill: 9999px

spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  2xl: 32px
  3xl: 48px

breakpoints:
  hp: 360px
  tablet: 768px
  desktop: 1024px
  lebar: 1280px

components:
  top-bar:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    height: 56px
  bottom-nav-hp:
    backgroundColor: "{colors.canvas}"
    activeColor: "{colors.primary}"
    inactiveColor: "{colors.mute}"
    height: 64px
    maxItems: 5
  sidebar-desktop:
    backgroundColor: "{colors.canvas}"
    activeBackground: "{colors.primary-soft}"
    activeText: "{colors.primary}"
    width: 248px
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    hoverBackground: "{colors.primary-hover}"
    rounded: "{rounded.md}"
    minHeight: 44px
    padding: "{spacing.md} {spacing.xl}"
  button-secondary:
    backgroundColor: "{colors.primary-soft}"
    textColor: "{colors.primary}"
    rounded: "{rounded.md}"
    minHeight: 44px
  button-ghost:
    backgroundColor: transparent
    textColor: "{colors.primary}"
    borderColor: "{colors.primary-line}"
    rounded: "{rounded.md}"
    minHeight: 44px
  button-danger:
    backgroundColor: "{colors.negative}"
    textColor: "#FFFFFF"
    rounded: "{rounded.md}"
    minHeight: 44px
  text-input:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    borderColor: "{colors.border}"
    focusBorder: "{colors.primary}"
    rounded: "{rounded.sm}"
    minHeight: 44px
  card:
    backgroundColor: "{colors.canvas}"
    borderColor: "{colors.border}"
    rounded: "{rounded.lg}"
    padding: "{spacing.lg}"
  stat-tile:
    backgroundColor: "{colors.canvas}"
    labelColor: "{colors.mute}"
    valueColor: "{colors.ink}"
    typography: "{typography.stat}"
    rounded: "{rounded.lg}"
  table:
    headerBackground: "{colors.canvas-soft}"
    headerText: "{colors.body}"
    rowBorder: "{colors.border}"
    rowHover: "{colors.canvas-soft}"
  badge-status:
    rounded: "{rounded.pill}"
    typography: "{typography.caption}"
    padding: "{spacing.xs} {spacing.md}"
    variants:
      diajukan: { backgroundColor: "{colors.info-bg}", textColor: "{colors.info}" }
      diproses: { backgroundColor: "{colors.warning-bg}", textColor: "{colors.warning}" }
      selesai: { backgroundColor: "{colors.positive-bg}", textColor: "{colors.positive}" }
      ditolak: { backgroundColor: "{colors.negative-bg}", textColor: "{colors.negative}" }
---

## Gambaran

Aplikasi pemerintahan yang dipakai dua jenis orang: warga atau petugas lapangan
di HP, dan pegawai OPD di laptop kantor. Tampilannya harus tenang, jelas, dan
cepat dipahami. Satu warna merek (hijau tua `#1B5E37`), sisanya putih dan abu
kehijauan. Kuning emas (`accent`) hanya untuk sorotan kecil, misalnya penanda
"baru" atau satu angka penting, jangan untuk tombol utama.

## Warna

- **Merek:** `primary` untuk top bar, tombol utama, tautan, dan item menu aktif.
  `primary-soft` untuk latar item aktif dan tombol sekunder.
- **Permukaan:** `canvas` putih untuk kartu dan form, `canvas-soft` untuk latar
  halaman dan header tabel.
- **Teks:** `ink` untuk judul dan angka, `body` untuk paragraf, `mute` untuk
  label dan keterangan kecil.
- **Status:** biru (`info`) diajukan, oranye tua (`warning`) diproses, hijau
  (`positive`) selesai, merah (`negative`) ditolak atau error. Status selalu
  pakai teks juga, jangan cuma warna.
- Semua pasangan teks dan latar di atas lolos kontras WCAG AA (minimal 4.5:1).
  Jangan menurunkan kontras demi "lebih lembut".

## Huruf

- Inter, jatuh ke Segoe UI di Windows dan Roboto di Android.
- Angka di dasbor dan tabel pakai `tabular-nums` supaya kolom rata.
- Maksimal tiga ukuran di satu layar HP. Jangan pakai huruf di bawah 12px.

## Tata letak

- Grid jarak kelipatan 4px.
- **HP (360-767px):** satu kolom, top bar 56px, navigasi bawah 64px dengan
  maksimal 5 item, tombol utama melebar penuh di bawah form.
- **Tablet (768-1023px):** dua kolom kartu, navigasi bawah masih boleh.
- **Desktop (1024px ke atas):** sidebar kiri 248px, konten maksimal 1280px,
  dasbor pakai grid kartu statistik 4 kolom lalu tabel atau grafik.
- Desktop bukan tampilan HP yang ditarik melebar. Susun ulang jadi
  sidebar + grid.
- Target sentuh minimal 44x44px.

## Bentuk dan kedalaman

- Sudut: 8px input, 12px tombol, 16px kartu, pill untuk badge.
- Bayangan tipis saja (`0 1px 2px rgba(19,32,26,0.06)`) untuk kartu. Modal boleh
  `0 8px 24px rgba(19,32,26,0.16)`.
- Garis tepi `border` 1px lebih diutamakan daripada bayangan tebal.

## Komponen

- **Tombol:** satu tombol utama per layar. Aksi berbahaya (hapus, tolak) pakai
  `button-danger` dan selalu minta konfirmasi.
- **Form:** label di atas input, bukan placeholder sebagai label. Pesan error
  di bawah input, warna `negative`, kalimat yang bilang cara memperbaiki.
- **Kartu statistik:** label kecil di atas (`mute`), angka besar (`stat`), lalu
  perubahan dibanding periode lalu kalau ada.
- **Tabel:** di HP berubah jadi daftar kartu. Kolom aksi paling kanan.
- **State kosong:** satu kalimat apa yang terjadi + satu tombol aksi.
- **Loading:** skeleton, bukan spinner di tengah layar kosong.

## Animasi

Seperlunya: 150-250ms, ease-out, untuk buka-tutup panel, modal, dan perubahan
status. Hormati `prefers-reduced-motion`. Tulis dengan fitur bawaan browser
(CSS transition, `@starting-style`, View Transitions) sesuai Modern Web
Guidance, tanpa library animasi. Pakai durasi dan easing yang sama di semua
layar.

## Lakukan

- Tulis label singkat: "Ajukan", "Simpan", "Lihat detail".
- Tanggal "27 Des 2026", jam "14.30 WIB", uang "Rp 1.250.000".
- Tampilkan nama, bukan kode (nama OPD, bukan `opd_id`).
- Cek tampilan di 390px dan 1366px sebelum bilang selesai.

## Jangan

- Jangan tambah warna merek kedua, gradasi, atau glassmorphism.
- Jangan pakai teks penjelasan panjang di atas form. Kalau perlu, satu kalimat.
- Jangan pakai logo atau lambang daerah buatan sendiri. Kalau butuh logo resmi,
  pakai file yang diberikan klien.
- Jangan sembunyikan status hanya dengan warna.
