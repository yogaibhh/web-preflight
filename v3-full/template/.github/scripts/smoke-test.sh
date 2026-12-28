#!/usr/bin/env bash
# Starts the real image the way production runs it and checks what it serves.
#   smoke-test.sh <image> <commit>
set -euo pipefail
image=$1 commit=$2
failed=0
containers=()
trap 'docker rm -f "${containers[@]}" > /dev/null 2>&1 || true' EXIT

pass() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; echo "::error title=Smoke test::$1"; failed=1; }
# has <name> <expected text> <actual text>
has() { case "$3" in *"$2"*) pass "$1" ;; *) fail "$1: expected '$2', got '$(printf %s "$3" | tr '\r\n' '  ' | head -c 300)'" ;; esac; }
status() { curl -s -o /dev/null -w '%{http_code}' "$1"; }
header() { curl -sI "$1" | tr -d '\r' | grep -i "^$2:" || true; }

# start <name> <port> <API_URL>: read-only and without extra rights, like docker-compose.yml.
start() {
  containers+=("$1")
  docker run -d --name "$1" --read-only --tmpfs /tmp --tmpfs /var/cache/nginx --tmpfs /var/run --cap-drop ALL \
    --security-opt no-new-privileges:true -e API_URL="$3" -p "127.0.0.1:$2:8080" "$image" > /dev/null
  for _ in $(seq 30); do
    [ "$(status "http://127.0.0.1:$2/healthz" || true)" = 200 ] && return
    sleep 1
  done
  docker logs "$1"
  fail "$1 did not answer on /healthz within 30 seconds"
  exit 1
}

start plain 8081 ""
start with-api 8082 "https://api.example.com/v1"
plain=http://127.0.0.1:8081
with_api=http://127.0.0.1:8082
home=$(curl -s $plain/ | tr '\r\n' '  ')

has "home page is HTML" "<html" "$home"
if [ "$(curl -s $plain/a-page-of-the-app | tr '\r\n' '  ')" = "$home" ]; then pass "unknown path opens the app"; else fail "unknown path does not open the app"; fi
has "version is this commit" "$commit" "$(curl -s $plain/version.txt)"
has "hidden files are blocked" 404 "$(status $plain/.env)"
has "missing asset is a 404" 404 "$(status $plain/assets/none.js)"

# The CSP blocks scripts inside the HTML. Blocks with JSON are data, not scripts.
inline=$(grep -oiE '<script[^>]*>' <<< "$home" | grep -viE '[[:space:]]src=|json' || true)
if [ -z "$inline" ]; then pass "no inline scripts"; else fail "the CSP blocks this inline script, move it to a file: $inline"; fi

paths=(/)
asset=$(grep -oE '/assets/[^"]*\.js' <<< "$home" | head -1 || true)
if [ -n "$asset" ]; then
  has "app script loads" 200 "$(status "$plain$asset")"
  has "app script is cached" "immutable" "$(header "$plain$asset" cache-control)"
  paths+=("$asset")
else
  echo "skip  the home page has no script in /assets/"
fi
if [ "$(status $plain/sw.js)" = 200 ]; then
  has "service worker is not cached" "no-cache" "$(header $plain/sw.js cache-control)"
  paths+=(/sw.js)
else
  echo "skip  the app has no /sw.js"
fi

for path in "${paths[@]}"; do
  has "CSP on $path" "script-src 'self'" "$(header "$plain$path" content-security-policy)"
  has "nosniff on $path" "nosniff" "$(header "$plain$path" x-content-type-options)"
done
has "only the API host is added to the CSP" "https://api.example.com" "$(header $with_api/ content-security-policy)"
has "config.js carries API_URL" 'apiUrl: "https://api.example.com/v1"' "$(curl -s $with_api/config.js)"
has "does not run as root" "uid=101" "$(docker exec plain id)"

exit "$failed"
