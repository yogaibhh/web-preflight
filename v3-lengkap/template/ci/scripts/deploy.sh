#!/bin/sh
# =====================================================================
# Deploy image ke Coolify atau Dokploy lewat API-nya.
#   sh ci/scripts/deploy.sh <staging|produksi> <image:tag>
#
# Variabel CI/CD yang dibutuhkan (Settings > CI/CD > Variables,
# centang Masked dan Protected untuk token):
#   DEPLOY_TARGET            coolify | dokploy
#   Coolify:  COOLIFY_URL, COOLIFY_TOKEN,
#             COOLIFY_APP_UUID_STAGING, COOLIFY_APP_UUID_PRODUKSI
#   Dokploy:  DOKPLOY_URL, DOKPLOY_API_KEY,
#             DOKPLOY_APP_ID_STAGING, DOKPLOY_APP_ID_PRODUKSI
#
# Aplikasi di Coolify/Dokploy harus bertipe "Docker Image" yang menarik
# image dari GitLab Container Registry (isi kredensial registry di panelnya).
# =====================================================================
set -eu

LINGKUNGAN="${1:?pakai: deploy.sh <staging|produksi> <image:tag>}"
GAMBAR="${2:?pakai: deploy.sh <staging|produksi> <image:tag>}"
case "$LINGKUNGAN" in staging|produksi) ;; *) echo "Lingkungan harus staging atau produksi" >&2; exit 2 ;; esac

NAMA_IMAGE="${GAMBAR%:*}"
TAG_IMAGE="${GAMBAR##*:}"
SUFIKS=$(echo "$LINGKUNGAN" | tr '[:lower:]' '[:upper:]')

ambil() { eval "printf '%s' \"\${$1:-}\""; }
wajib() { v=$(ambil "$1"); [ -n "$v" ] || { echo "Variabel $1 belum diisi di CI/CD Variables" >&2; exit 2; }; printf '%s' "$v"; }

panggil() { # metode url data header...
  metode=$1; url=$2; data=$3; shift 3
  kode=$(curl -sS -o /tmp/respon.json -w '%{http_code}' -X "$metode" "$url" \
    -H "Content-Type: application/json" -H "Accept: application/json" "$@" \
    ${data:+--data "$data"}) || { echo "Gagal menghubungi $url" >&2; exit 1; }
  case "$kode" in 2??) ;; *) echo "API membalas HTTP $kode untuk $metode $url" >&2; head -c 500 /tmp/respon.json >&2; echo >&2; exit 1 ;; esac
}

echo "Deploy $GAMBAR ke $LINGKUNGAN lewat ${DEPLOY_TARGET:-?}"
case "${DEPLOY_TARGET:-}" in
  coolify)
    URL=$(wajib COOLIFY_URL); TOKEN=$(wajib COOLIFY_TOKEN); APP=$(wajib "COOLIFY_APP_UUID_$SUFIKS")
    URL="${URL%/}"
    panggil PATCH "$URL/api/v1/applications/$APP" \
      "{\"docker_registry_image_name\":\"$NAMA_IMAGE\",\"docker_registry_image_tag\":\"$TAG_IMAGE\"}" \
      -H "Authorization: Bearer $TOKEN"
    panggil POST "$URL/api/v1/deploy?uuid=$APP&force=false" "" -H "Authorization: Bearer $TOKEN"
    ;;
  dokploy)
    URL=$(wajib DOKPLOY_URL); KEY=$(wajib DOKPLOY_API_KEY); APP=$(wajib "DOKPLOY_APP_ID_$SUFIKS")
    URL="${URL%/}"
    panggil POST "$URL/api/application.update" \
      "{\"applicationId\":\"$APP\",\"dockerImage\":\"$GAMBAR\"}" -H "x-api-key: $KEY"
    panggil POST "$URL/api/application.deploy" \
      "{\"applicationId\":\"$APP\",\"title\":\"CI $LINGKUNGAN $TAG_IMAGE\"}" -H "x-api-key: $KEY"
    ;;
  *)
    echo "DEPLOY_TARGET harus coolify atau dokploy. Proyek kantor: pakai pipeline DevOps, jangan isi variabel ini." >&2
    exit 2 ;;
esac
echo "Permintaan deploy diterima. Lanjut cek versi yang live."
