# Langfuse (lapisan 6): lacak kualitas dan biaya fitur AI

Langfuse mencatat setiap panggilan LLM: prompt, jawaban, lama, token, biaya,
dan skor. Dipakai untuk fitur AI seperti asisten hukum atau ringkasan aduan.

## Kebutuhan server

Minimal 4 vCPU dan 16 GB RAM (ClickHouse + Postgres + Redis + MinIO +
2 layanan Langfuse). Jangan satu server dengan aplikasi produksi kecil.

## Pasang

```bash
cd server/langfuse
sh buat-env.sh https://langfuse.domainmu.id     # rahasia acak, .env izin 600
# opsional: ganti LANGFUSE_IMAGE_TAG di .env ke versi persis
docker compose up -d
docker compose ps                               # semua healthy
```

Lalu arahkan domain ke `127.0.0.1:3000` lewat reverse proxy HTTPS.
Pendaftaran akun dimatikan (`AUTH_DISABLE_SIGNUP`). Buat akun admin pertama
dengan mengisi `LANGFUSE_INIT_USER_EMAIL`, `LANGFUSE_INIT_USER_NAME`,
`LANGFUSE_INIT_USER_PASSWORD` di `.env` sekali, jalankan, lalu hapus dari `.env`.

## Data pribadi

Prompt dan jawaban tersimpan utuh di Langfuse. Untuk aplikasi pemerintah:
- samarkan NIK, NPWP, nomor HP sebelum dikirim (misal lewat topeng),
- atur retensi data di pengaturan proyek Langfuse,
- simpan di server dalam negeri sesuai kebijakan instansi.

## Cadangan

Volume `langfuse_postgres_data` dan `langfuse_clickhouse_data` berisi semua
data. Backup terjadwal (misal `pg_dump` harian) sebelum dipakai serius.
