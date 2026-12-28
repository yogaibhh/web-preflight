# Langfuse (layer 6): track AI feature quality and cost

Langfuse records every LLM call: prompt, answer, latency, tokens, cost, and
scores. Use it for AI features such as an assistant or complaint summaries.

## Server requirements

At least 4 vCPUs and 16 GB RAM (ClickHouse + Postgres + Redis + MinIO +
2 Langfuse services). Do not share a server with a small production app.

## Install

```bash
cd server/langfuse
sh make-env.sh https://langfuse.yourdomain.com     # random secrets, .env mode 600
# optional: change LANGFUSE_IMAGE_TAG in .env to an exact version
docker compose up -d
docker compose ps                                  # everything healthy
```

Then point the domain at `127.0.0.1:3000` through an HTTPS reverse proxy.
Sign-ups are off (`AUTH_DISABLE_SIGNUP`). Create the first admin account by
setting `LANGFUSE_INIT_USER_EMAIL`, `LANGFUSE_INIT_USER_NAME`,
`LANGFUSE_INIT_USER_PASSWORD` in `.env` once, start it, then remove them
from `.env`.

## Personal data

Prompts and answers are stored in full in Langfuse. For apps that handle
personal data (government apps, for example):
- mask national ID numbers, tax numbers, and phone numbers before sending
  them (e.g. with a PII masking gateway),
- set data retention in the Langfuse project settings,
- host it in the country your data rules require.

## Backups

The `langfuse_postgres_data` and `langfuse_clickhouse_data` volumes hold
all the data. Schedule backups (e.g. a daily `pg_dump`) before relying on it.
