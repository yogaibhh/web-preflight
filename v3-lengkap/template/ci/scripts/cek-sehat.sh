#!/bin/sh
# =====================================================================
# Tunggu sampai aplikasi sehat DAN versi yang tampil sama dengan commit ini.
#   sh ci/scripts/cek-sehat.sh <url-dasar> <git-sha> [batas-detik]
# Gagal kalau dalam batas waktu versinya belum berganti, supaya pipeline
# tidak bilang sukses padahal yang jalan masih versi lama.
# =====================================================================
set -eu
URL="${1:?pakai: cek-sehat.sh <url> <git-sha> [detik]}"; URL="${URL%/}"
SHA="${2:?pakai: cek-sehat.sh <url> <git-sha> [detik]}"
BATAS="${3:-300}"
mulai=$(date +%s)
while :; do
  sehat=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL/healthz" || true)
  versi=$(curl -s --max-time 5 "$URL/versi.txt" | tr -d '[:space:]' || true)
  if [ "$sehat" = "200" ] && [ "$versi" = "$SHA" ]; then
    echo "OK: $URL sehat dan menjalankan $SHA"
    exit 0
  fi
  lewat=$(( $(date +%s) - mulai ))
  if [ "$lewat" -ge "$BATAS" ]; then
    echo "GAGAL: setelah ${BATAS} detik, healthz=$sehat versi='${versi:-kosong}' (harusnya $SHA)" >&2
    exit 1
  fi
  echo "Menunggu... healthz=$sehat versi='${versi:-kosong}' (${lewat}s)"
  sleep 10
done
