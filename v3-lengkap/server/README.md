# Server produksi (lapisan 6)

| Folder | Fungsi | Jalan di |
|---|---|---|
| `crowdsec/` | Deteksi + blokir IP penyerang | Server aplikasi |
| `uptime-kuma/` | Pantau aplikasi hidup/mati, notif Telegram | Server LAIN (kecil cukup) |
| `langfuse/` | Lacak kualitas dan biaya fitur AI | Server sendiri (16 GB RAM) |

Semua layanan hanya membuka port di `127.0.0.1`. Akses dari luar lewat
reverse proxy HTTPS, bukan port terbuka.

**Server kantor:** semua isi folder ini butuh izin DevOps. Jangan dipasang
diam-diam, walau kamu punya akses SSH.

## Uptime Kuma + Telegram (ringkas)

1. `cd uptime-kuma && docker compose up -d`, arahkan domain ke `127.0.0.1:3001`.
2. Buka, buat akun admin, aktifkan 2FA (Settings > Security).
3. Telegram: chat @BotFather, `/newbot`, simpan token bot. Kirim pesan ke
   bot kamu, lalu di Uptime Kuma: Settings > Notifications > Setup
   Notification > Telegram, isi token, tekan "Auto Get" untuk Chat ID, Test.
4. Tambah monitor per aplikasi:
   - HTTP(s) ke `https://aplikasi/healthz`, interval 60 detik, retry 2.
   - HTTP(s) - Keyword ke halaman utama, kata kunci judul aplikasi.
   - Certificate Expiry: notifikasi 14 hari sebelum SSL habis.
5. Status page publik (opsional) untuk OPD/pengguna.
