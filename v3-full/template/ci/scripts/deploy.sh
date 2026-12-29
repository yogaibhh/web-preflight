#!/bin/sh
# =====================================================================
# Deploy an image to Coolify or Dokploy through their API.
#   sh deploy.sh <staging|production> <image:tag>
#
# Reads these from the environment. GitLab passes its CI/CD variables along,
# on GitHub the workflow lists them under `env:`.
#   DEPLOY_TARGET            coolify | dokploy
#   Coolify:  COOLIFY_URL, COOLIFY_TOKEN,
#             COOLIFY_APP_UUID_STAGING, COOLIFY_APP_UUID_PRODUCTION
#   Dokploy:  DOKPLOY_URL, DOKPLOY_API_KEY,
#             DOKPLOY_APP_ID_STAGING, DOKPLOY_APP_ID_PRODUCTION
#
# The app in Coolify/Dokploy must be of type "Docker Image". For a private image,
# the server needs a login for the registry (GitLab Container Registry or ghcr.io).
# =====================================================================
set -eu

ENVIRONMENT="${1:?usage: deploy.sh <staging|production> <image:tag>}"
IMAGE_REF="${2:?usage: deploy.sh <staging|production> <image:tag>}"
case "$ENVIRONMENT" in staging|production) ;; *) echo "Environment must be staging or production" >&2; exit 2 ;; esac

IMAGE_NAME="${IMAGE_REF%:*}"
IMAGE_TAG="${IMAGE_REF##*:}"
SUFFIX=$(echo "$ENVIRONMENT" | tr '[:lower:]' '[:upper:]')

get_var() { eval "printf '%s' \"\${$1:-}\""; }
require() { v=$(get_var "$1"); [ -n "$v" ] || { echo "Variable $1 is not set. Add it to the CI/CD variables of this repo." >&2; exit 2; }; printf '%s' "$v"; }

call() { # method url data header...
  method=$1; url=$2; data=$3; shift 3
  code=$(curl -sS -o /tmp/response.json -w '%{http_code}' -X "$method" "$url" \
    -H "Content-Type: application/json" -H "Accept: application/json" "$@" \
    ${data:+--data "$data"}) || { echo "Could not reach $url" >&2; exit 1; }
  case "$code" in 2??) ;; *) echo "API answered HTTP $code for $method $url" >&2; head -c 500 /tmp/response.json >&2; echo >&2; exit 1 ;; esac
}

echo "Deploying $IMAGE_REF to $ENVIRONMENT via ${DEPLOY_TARGET:-?}"
case "${DEPLOY_TARGET:-}" in
  coolify)
    URL=$(require COOLIFY_URL); TOKEN=$(require COOLIFY_TOKEN); APP=$(require "COOLIFY_APP_UUID_$SUFFIX")
    URL="${URL%/}"
    call PATCH "$URL/api/v1/applications/$APP" \
      "{\"docker_registry_image_name\":\"$IMAGE_NAME\",\"docker_registry_image_tag\":\"$IMAGE_TAG\"}" \
      -H "Authorization: Bearer $TOKEN"
    # force=true: without it, Coolify answers 200 but skips this version while an
    # older deployment of the same app is still running. Nothing is rebuilt.
    call POST "$URL/api/v1/deploy?uuid=$APP&force=true" "" -H "Authorization: Bearer $TOKEN"
    # A refused deployment is also a 200, but then there is no deployment_uuid.
    grep -q '"deployment_uuid" *: *"' /tmp/response.json || {
      echo "Coolify did not start a deployment:" >&2; head -c 500 /tmp/response.json >&2; echo >&2; exit 1; }
    ;;
  dokploy)
    URL=$(require DOKPLOY_URL); KEY=$(require DOKPLOY_API_KEY); APP=$(require "DOKPLOY_APP_ID_$SUFFIX")
    URL="${URL%/}"
    call POST "$URL/api/application.update" \
      "{\"applicationId\":\"$APP\",\"dockerImage\":\"$IMAGE_REF\"}" -H "x-api-key: $KEY"
    call POST "$URL/api/application.deploy" \
      "{\"applicationId\":\"$APP\",\"title\":\"CI $ENVIRONMENT $IMAGE_TAG\"}" -H "x-api-key: $KEY"
    ;;
  *)
    echo "DEPLOY_TARGET must be coolify or dokploy. Company projects: use your DevOps pipeline and leave this variable empty." >&2
    exit 2 ;;
esac
echo "Deploy request accepted. Now checking the live version."
