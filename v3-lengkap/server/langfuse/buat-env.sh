#!/bin/sh
# Membuat .env Langfuse dengan rahasia acak. Tidak menimpa .env yang sudah ada.
#   sh buat-env.sh https://langfuse.domainmu.id
set -eu
cd "$(dirname "$0")"
[ -e .env ] && { echo ".env sudah ada, tidak ditimpa." >&2; exit 1; }
URL="${1:?pakai: sh buat-env.sh https://langfuse.domainmu.id}"
acak() { openssl rand -hex "$1"; }
PG=$(acak 24)
umask 077
cat > .env <<ENV
# Dibuat oleh buat-env.sh. JANGAN di-commit, simpan cadangannya di password manager.
LANGFUSE_IMAGE_TAG=4
NEXTAUTH_URL=$URL
NEXTAUTH_SECRET=$(acak 32)
SALT=$(acak 32)
ENCRYPTION_KEY=$(acak 32)
POSTGRES_PASSWORD=$PG
DATABASE_URL=postgresql://postgres:$PG@postgres:5432/postgres
CLICKHOUSE_PASSWORD=$(acak 24)
REDIS_AUTH=$(acak 24)
MINIO_ROOT_PASSWORD=$(acak 24)
ENV
echo "Dibuat .env (izin 600). Ganti LANGFUSE_IMAGE_TAG ke versi persis, misal 4.80.0, sebelum produksi."
