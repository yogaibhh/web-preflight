## Apa yang berubah

<!-- 1-3 kalimat. Kenapa perubahan ini perlu. -->

## Cara mengecek

<!-- Langkah singkat untuk reviewer, atau link screenshot HP dan desktop. -->

## Checklist

- [ ] Pipeline hijau (gitleaks wajib hijau; semgrep/trivy oranye sudah dibaca)
- [ ] Ada test untuk perubahan logika
- [ ] Dicek di lebar HP (390px) dan desktop (1366px)
- [ ] Tidak ada rahasia, data warga, atau data produksi di kode/test/screenshot
- [ ] Kalau ada migrasi database: aman untuk versi lama (lihat PANDUAN bagian rollback)
- [ ] Kalau ada variabel baru: sudah ditambah di `.env.example` dan CI/CD Variables
- [ ] Kalau fitur AI: kasus uji ditambah di `promptfooconfig.yaml`
