#!/usr/bin/env bash
# Runs the deploy steps of the GitHub workflows against a local registry and a fake
# Coolify/Dokploy: staging, a release by tag, a rollback, and everything that must fail.
# Needs Linux with Docker, Python, and yq.
#   bash tests/test-deploy.sh
set -Eeuo pipefail
trap 'echo "::error title=Deploy test::Line $LINENO stopped the test: $BASH_COMMAND"' ERR
pack=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
app=$work/app
server=http://127.0.0.1:18099
staging=http://127.0.0.1:18081
production=http://127.0.0.1:18082
cleanup() {
  [ -z "${server_pid:-}" ] || kill "$server_pid" 2> /dev/null || true
  docker rm -f test-registry app-staging app-production > /dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

# The settings a person fills in on GitHub. Only what a step lists under "env" reaches it.
declare -A setting=(
  [vars.DEPLOY_TARGET]=coolify
  [vars.STAGING_URL]=$staging
  [vars.PRODUCTION_URL]=$production
  [vars.COOLIFY_URL]=$server/
  [secrets.COOLIFY_TOKEN]="1|coolify-test-token"
  [vars.COOLIFY_APP_UUID_STAGING]=app-staging
  [vars.COOLIFY_APP_UUID_PRODUCTION]=app-production
  [vars.DOKPLOY_URL]=$server
  [secrets.DOKPLOY_API_KEY]=dokploy-test-key
  [vars.DOKPLOY_APP_ID_STAGING]=app-staging
  [vars.DOKPLOY_APP_ID_PRODUCTION]=app-production
  [github.token]=test
)

# run_job <workflow> <job> [step name]: the "run" steps in the shell GitHub uses, each with
# only its own "env" and what earlier steps wrote to GITHUB_ENV.
run_job() {
  local file=.github/workflows/$1.yml job=$2 only=${3:-} count i line name value
  count=$(yq ".jobs.$job.steps | length" "$file")
  [ "$count" -gt 0 ] || { echo "There is no job $job in $file." >&2; return 1; }
  export GITHUB_ENV=$work/github.env
  : > "$GITHUB_ENV"
  setting[github.sha]=$GITHUB_SHA
  for ((i = 0; i < count; i++)); do
    yq -e ".jobs.$job.steps[$i].run" "$file" > "$work/step.sh" 2> /dev/null || continue
    name=$(yq ".jobs.$job.steps[$i].name" "$file")
    [ -z "$only" ] || [ "$only" = "$name" ] || continue
    local step_env=(REGISTRY=localhost:5000)
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      value=${line#*=}
      while [[ $value =~ \$\{\{\ *([A-Za-z._]+)\ *\}\} ]]; do
        value=${value/"${BASH_REMATCH[0]}"/"${setting[${BASH_REMATCH[1]}]?"unknown expression in $file: ${BASH_REMATCH[1]}"}"}
      done
      step_env+=("${line%%=*}=$value")
    done < <(yq "(.jobs.$job.env // {}) * (.jobs.$job.steps[$i].env // {}) | to_entries | .[] | .key + \"=\" + .value" "$file")
    while IFS= read -r line; do step_env+=("$line"); done < "$GITHUB_ENV"
    echo "--- $job: $name"
    env "${step_env[@]}" bash -e "$work/step.sh" || return 1
  done
}
pass() { echo "ok    $1"; }
# The last lines also go on the run page, where everyone can read them.
fail() {
  echo "FAIL  $1"; sed 's/^::/ /' "$work/out.txt" | tail -40; cat "$work/server.log"
  echo "::error title=Deploy test::$1%0A$(tail -8 "$work/out.txt" "$work/server.log" | sed 's/%/%25/g' | tr -d '\r' | awk '{printf "%s%%0A", $0}')"
  exit 1
}
# must_pass <what> <command...> and must_fail <what> <expected text> <command...>
must_pass() { local what=$1; shift; if "$@" > "$work/out.txt" 2>&1; then pass "$what"; else fail "$what"; fi; }
must_fail() {
  local what=$1 text=$2; shift 2
  if "$@" > "$work/out.txt" 2>&1; then fail "$what: it passed"; fi
  grep -qF "$text" "$work/out.txt" || fail "$what: it failed for another reason"
  pass "$what"
}
serves() { [ "$(curl -s "$1/version.txt")" = "$2" ] || { : > "$work/out.txt"; fail "$3: $1 serves '$(curl -s "$1/version.txt")', not $2"; }; pass "$3"; }

# commit <message>: a new version on main, with the image that the pipeline's image job makes.
commit() {
  git switch -q main
  echo "$1" >> notes.txt; git add -A; git commit -qm "$1"
  GITHUB_SHA=$(git rev-parse HEAD); GITHUB_REF_TYPE=branch; GITHUB_REF_NAME=main
  export GITHUB_SHA GITHUB_REF_TYPE GITHUB_REF_NAME
}
image() {
  docker build -q -t "app:$GITHUB_SHA" --build-arg GIT_SHA="$GITHUB_SHA" -f "$work/Dockerfile" "$work" > "$work/out.txt" 2>&1 || fail "the test image builds"
  IMAGE=app:$GITHUB_SHA run_job pipeline image "Save the image" > /dev/null
  docker rmi "app:$GITHUB_SHA" > /dev/null
}
# on_tag <tag>: what GitHub sets when a workflow is started on a tag.
on_tag() {
  git switch -q --detach "$1"
  GITHUB_SHA=$(git rev-parse "$1"); GITHUB_REF_TYPE=tag; GITHUB_REF_NAME=$1
  export GITHUB_SHA GITHUB_REF_TYPE GITHUB_REF_NAME
}

mkdir "$app"; cd "$app"
git init -q -b main
git config user.name test; git config user.email test@example.com
bash "$pack/v3-full/install-pack.sh" "$app" claude --ci github > /dev/null
echo image.tar >> .gitignore
git add -A; git commit -qm "Install the pack"
# A stand-in for the app: only the two addresses that a deploy looks at.
cat > "$work/Dockerfile" <<'DOCKERFILE'
FROM nginx/nginx-unprivileged:1.30.9-alpine
ARG GIT_SHA
USER root
RUN echo ok > /usr/share/nginx/html/healthz && echo "$GIT_SHA" > /usr/share/nginx/html/version.txt
USER 101
DOCKERFILE

docker run -d --name test-registry -p 127.0.0.1:5000:5000 registry:3.1.0 > /dev/null
python3 "$pack/tests/fake-deploy-server.py" 18099 > "$work/server.log" 2>&1 &
server_pid=$!
up() { curl -s "http://127.0.0.1:5000/v2/" > /dev/null && curl -s "$server" > /dev/null; }
for _ in $(seq 20); do up && break; kill -0 "$server_pid" 2> /dev/null || break; sleep 1; done
up || { echo "The registry or the fake server did not start:"; cat "$work/server.log"; exit 1; }
# An image name must be lower case, a GitHub name does not have to be.
export GITHUB_REPOSITORY=Example/My-App GITHUB_ACTOR=someone

commit "First version"; first=$GITHUB_SHA; image
must_pass "a push deploys to staging" run_job pipeline staging
serves $staging "$first" "staging runs the first version"
git tag v1.0.0

commit "Second version"; second=$GITHUB_SHA; image
must_pass "the next push replaces it" run_job pipeline staging
serves $staging "$second" "staging runs the second version"
git tag -a v1.1.0 -m "A tag with its own message"

on_tag v1.0.0
must_pass "a tag releases to production" run_job production production
serves $production "$first" "production runs v1.0.0"
serves $staging "$second" "staging is left alone"
on_tag v1.1.0
must_pass "a tag with a message works too" run_job production production
serves $production "$second" "production runs v1.1.0"
on_tag v1.0.0
must_pass "an older tag rolls back" run_job production production
serves $production "$first" "production is back on v1.0.0"

commit "Never built"
must_fail "production refuses a branch" "is not a version tag" run_job production production
git tag nightly; on_tag nightly
must_fail "production refuses another kind of tag" "is not a version tag" run_job production production
git tag v1.2.0; on_tag v1.2.0
must_fail "production refuses a commit that was never on staging" "There is no image for v1.2.0" run_job production production
on_tag v1.1.0
setting[secrets.COOLIFY_TOKEN]=wrong
must_fail "a wrong token stops the release" "HTTP 401" run_job production production
setting[secrets.COOLIFY_TOKEN]=""
must_fail "a missing token is named" "Variable COOLIFY_TOKEN is not set" run_job production production
setting[secrets.COOLIFY_TOKEN]="1|coolify-test-token"
setting[vars.COOLIFY_APP_UUID_PRODUCTION]=app-locked
must_fail "a refused deployment is not a success" "Unauthorized to deploy this application" run_job production production
setting[vars.COOLIFY_APP_UUID_PRODUCTION]=app-production
serves $production "$first" "production still runs v1.0.0 after all of that"
must_fail "an old version that stays up is not a success" "FAILED: after 1 seconds" \
  sh .github/scripts/health-check.sh $production "$second" 1

setting[vars.DEPLOY_TARGET]=dokploy
must_pass "Dokploy: a tag releases to production" run_job production production
serves $production "$second" "Dokploy: production runs v1.1.0"
echo "All deploy checks passed."
