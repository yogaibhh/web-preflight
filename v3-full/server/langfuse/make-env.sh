#!/bin/sh
# Creates the Langfuse .env with random secrets. Never overwrites an existing .env.
#   sh make-env.sh https://langfuse.yourdomain.com
set -eu
cd "$(dirname "$0")"
[ -e .env ] && { echo ".env already exists, not overwriting." >&2; exit 1; }
URL="${1:?usage: sh make-env.sh https://langfuse.yourdomain.com}"
rnd() { openssl rand -hex "$1"; }
PG=$(rnd 24)
umask 077
cat > .env <<ENV
# Created by make-env.sh. NEVER commit it; keep a backup in a password manager.
LANGFUSE_IMAGE_TAG=4
NEXTAUTH_URL=$URL
NEXTAUTH_SECRET=$(rnd 32)
SALT=$(rnd 32)
ENCRYPTION_KEY=$(rnd 32)
POSTGRES_PASSWORD=$PG
DATABASE_URL=postgresql://postgres:$PG@postgres:5432/postgres
CLICKHOUSE_PASSWORD=$(rnd 24)
REDIS_AUTH=$(rnd 24)
MINIO_ROOT_PASSWORD=$(rnd 24)
ENV
echo "Created .env (mode 600). Change LANGFUSE_IMAGE_TAG to an exact version, e.g. 4.80.0, before production."
