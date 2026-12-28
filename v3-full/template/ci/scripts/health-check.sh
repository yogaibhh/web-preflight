#!/bin/sh
# =====================================================================
# Wait until the app is healthy AND the version it serves matches this commit.
#   sh ci/scripts/health-check.sh <base-url> <git-sha> [timeout-seconds]
# Fails if the version has not changed within the timeout, so the pipeline
# never reports success while the old version is still running.
# =====================================================================
set -eu
URL="${1:?usage: health-check.sh <url> <git-sha> [seconds]}"; URL="${URL%/}"
SHA="${2:?usage: health-check.sh <url> <git-sha> [seconds]}"
LIMIT="${3:-300}"
start=$(date +%s)
while :; do
  health=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL/healthz" || true)
  version=$(curl -s --max-time 5 "$URL/version.txt" | tr -d '[:space:]' || true)
  if [ "$health" = "200" ] && [ "$version" = "$SHA" ]; then
    echo "OK: $URL is healthy and running $SHA"
    exit 0
  fi
  elapsed=$(( $(date +%s) - start ))
  if [ "$elapsed" -ge "$LIMIT" ]; then
    echo "FAILED: after ${LIMIT} seconds, healthz=$health version='${version:-empty}' (expected $SHA)" >&2
    exit 1
  fi
  echo "Waiting... healthz=$health version='${version:-empty}' (${elapsed}s)"
  sleep 10
done
