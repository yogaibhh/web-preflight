#!/usr/bin/env bash
# Makes a fresh Vite app, installs the pack in it, and runs the steps of the
# GitHub pipeline that the pack ships. Needs Linux with Docker, Node, and yq.
#   bash tests/test-pipeline.sh app image
#   bash tests/test-pipeline.sh secrets code dependencies workflows unused modern-web prompt
set -euo pipefail
pack=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
app=$work/app
git config --global user.name > /dev/null || git config --global user.name test
git config --global user.email > /dev/null || git config --global user.email test@example.com

cd "$work"
npm create --yes vite@9.4.2 app -- --template react-ts --no-interactive < /dev/null
cd "$app"
npm install --no-audit --no-fund
git init -q -b main
git remote add origin https://github.com/example/app.git
bash "$pack/v3-full/install-pack.sh" "$app" all --api --ai
sed -i 's|</head>|  <script src="/config.js"></script>\n  </head>|' index.html
git add -A
git commit -qm "Sample app with the pack"

workflow=.github/workflows/pipeline.yml
eval "$(yq '.env | to_entries | .[] | select(.value | test("\{\{") | not) | "export " + .key + "=\"" + .value + "\""' "$workflow")"
export BASE_SHA="" ANTHROPIC_API_KEY="" OPENAI_API_KEY="" DISABLE_TELEMETRY=1
export GITHUB_STEP_SUMMARY=${GITHUB_STEP_SUMMARY:-$work/summary.md}
use_commit() { HEAD_SHA=$(git rev-parse HEAD); GITHUB_SHA=$HEAD_SHA; IMAGE=app:$HEAD_SHA; export HEAD_SHA GITHUB_SHA IMAGE; }

# run_job <job>: every "run" step, in the same shell GitHub uses.
run_job() {
  local count i
  count=$(yq ".jobs.$1.steps | length" "$workflow")
  [ "$count" -gt 0 ] || { echo "There is no job $1 in the workflow." >&2; return 1; }
  for ((i = 0; i < count; i++)); do
    yq -e ".jobs.$1.steps[$i].run" "$workflow" > "$work/step.sh" 2> /dev/null || continue
    echo "--- $1: $(head -1 "$work/step.sh")"
    bash -e "$work/step.sh" || return 1
  done
}
# must_fail <job> <expected text> <what it proves>
must_fail() {
  if run_job "$1" > "$work/out.txt" 2>&1; then echo "FAIL  $3: the job passed"; tail -20 "$work/out.txt"; exit 1; fi
  grep -q "$2" "$work/out.txt" || { echo "FAIL  $3: it failed for another reason"; tail -40 "$work/out.txt" | sed 's/^::/ /'; exit 1; }
  echo "ok    $3"
}
# must_warn <job> <expected text> <what it proves>: the job passes, with a warning on the run page.
must_warn() {
  run_job "$1" > "$work/out.txt" 2>&1 || { echo "FAIL  $3: the job stopped"; tail -40 "$work/out.txt" | sed 's/^::/ /'; exit 1; }
  grep '^::warning' "$work/out.txt" | grep -q "$2" || { echo "FAIL  $3: no warning about it"; tail -40 "$work/out.txt" | sed 's/^::/ /'; exit 1; }
  echo "ok    $3"
}
# no_warning <name> <file>: a new app with the pack starts clean.
no_warning() {
  if grep "^::warning title=$1" "$2"; then echo "FAIL  $1 warns about a new app"; exit 1; fi
  echo "ok    $1 has nothing to say about a new app"
}

use_commit
for job in "$@"; do run_job "$job" 2>&1 | tee "$work/$job.txt"; echo "ok    $job"; done
rm -f image.tar   # for the staging job, see test-deploy.sh

for job in "$@"; do
  case $job in
    secrets)
      # Made here, so there is no key in this repo that looks real.
      echo "const key = \"AKIA$(head -c 4000 /dev/urandom | tr -dc 'A-Z2-7' | head -c 16)\"" > src/leak.ts
      git add -A && git commit -qm "Leak a key" && use_commit
      must_fail secrets "leaks found" "a leaked key stops the pipeline"
      git reset -q --hard HEAD~1 && use_commit ;;
    workflows)
      no_warning zizmor "$work/workflows.txt"
      printf 'on: issues\njobs:\n  greet:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo "${{ github.event.issue.title }}"\n' > .github/workflows/greet.yml
      must_warn workflows "template-injection" "a workflow that runs an issue title as code gets a warning"
      rm .github/workflows/greet.yml ;;
    unused)
      no_warning knip "$work/unused.txt"
      echo 'export const old = 1' > src/old.ts
      must_warn unused "src/old.ts" "a file that nothing uses gets a warning"
      rm src/old.ts ;;
    image)
      # Vite's own start page has text with too little contrast.
      grep '^::warning title=Lighthouse' "$work/image.txt" | grep -q "contrast ratio" || { echo "FAIL  Lighthouse says nothing about the contrast"; exit 1; }
      echo "ok    text with too little contrast gets a warning"
      # The GitLab job does the same against staging. Here "staging" is the image from above.
      docker run -d --name gitlab-staging -e API_URL="" -p 127.0.0.1:8084:8080 "$IMAGE" > /dev/null
      gitlab=$pack/v3-full/template/ci/staging-tests.gitlab-ci.yml
      yq '.["staging-test:lighthouse"].script[]' "$gitlab" > "$work/lighthouse.sh"
      code=0
      docker run --quiet --rm --network host -v "$pack/v3-full/template/ci:/app/ci:ro" -v "$work/lighthouse.sh:/lighthouse.sh:ro" -w /app \
        -e STAGING_URL=http://127.0.0.1:8084 -e CHROME_PATH="$(yq '.["staging-test:lighthouse"].variables.CHROME_PATH' "$gitlab")" \
        "$(yq '.["staging-test:lighthouse"].image' "$gitlab")" bash -e /lighthouse.sh > "$work/gitlab.txt" 2>&1 || code=$?
      docker rm -f gitlab-staging > /dev/null
      { [ "${code}" = 10 ] && grep -q "contrast ratio" "$work/gitlab.txt"; } || { echo "FAIL  the GitLab Lighthouse job ended with $code"; tail -30 "$work/gitlab.txt"; exit 1; }
      echo "ok    the GitLab Lighthouse job says the same"
      sed -i 's|</head>|  <script>console.log("inline")</script>\n  </head>|' index.html
      git add -A && git commit -qm "Add an inline script" && use_commit
      must_fail image "the CSP blocks this inline script" "an inline script stops the pipeline"
      git reset -q --hard HEAD~1 && use_commit ;;
  esac
done
