#!/usr/bin/env bash
# Runs the installers against small sample projects and checks what they copied.
#   bash tests/test-installers.sh sh           # install-pack.sh
#   bash tests/test-installers.sh pwsh         # install-pack.ps1 in PowerShell 7
#   bash tests/test-installers.sh powershell   # install-pack.ps1 in Windows PowerShell 5.1
set -uo pipefail
runner=${1:?usage: test-installers.sh sh|pwsh|powershell}
pack=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
failed=0
pass() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; failed=1; }
native() { if command -v cygpath > /dev/null; then cygpath -w "$1"; else echo "$1"; fi; }

# install <version folder> <project> <agents> [--api] [--ai] [--ci x]: same flags for both scripts.
install() {
  local from=$1 to=$2 agents=$3; shift 3
  if [ "$runner" = sh ]; then bash "$from/install-pack.sh" "$to" "$agents" "$@"; return; fi
  local args=() a
  for a in "$@"; do case "$a" in --api) args+=(-Api) ;; --ai) args+=(-Ai) ;; --ci) args+=(-Ci) ;; *) args+=("$a") ;; esac; done
  "$runner" -NoProfile -ExecutionPolicy Bypass -File "$(native "$from/install-pack.ps1")" \
    -Project "$(native "$to")" -Agent "$agents" ${args[@]+"${args[@]}"}
}
# project <name> [origin]: an empty git project.
project() { mkdir -p "$work/$1"; git -C "$work/$1" init -q; [ -z "${2:-}" ] || git -C "$work/$1" remote add origin "$2"; }
# run <name> <version> <agents> [flags]: install in the background, keep output and exit code.
run() { local name=$1 version=$2; shift 2; { install "$version" "$work/$name" "$@" > "$work/$name.log" 2>&1; echo $? > "$work/$name.code"; } & }
there() { local p=$1 f; shift; for f in "$@"; do if [ -e "$work/$p/$f" ]; then pass "$p has $f"; else fail "$p should have $f"; fi; done; }
absent() { local p=$1 f; shift; for f in "$@"; do if [ -e "$work/$p/$f" ]; then fail "$p should not have $f"; else pass "$p has no $f"; fi; done; }
works() { if [ "$(cat "$work/$1.code")" = 0 ]; then pass "$1 installs"; else fail "$1 stopped with an error"; cat "$work/$1.log"; fi; }
refuses() { if [ "$(cat "$work/$1.code")" != 0 ]; then pass "$1 is refused"; else fail "$1 should be refused"; fi; }

v3=$pack/v3-full
project plain;       run plain "$v3" all
project gl-ai "https://gitlab.com/someone/app.git";   run gl-ai "$v3" codex,cursor --api --ai
project gh-https "https://github.com/someone/app.git"; run gh-https "$v3" claude
project gh-ssh "git@github.com:someone/app.git";       run gh-ssh "$v3" claude --api --ai
project gh-forced "https://github.com/someone/app.git"; run gh-forced "$v3" claude --ci gitlab
project bad-agent;   run bad-agent "$v3" nobody
project bad-ci;      run bad-ci "$v3" claude --ci jenkins
project v1-github;   run v1-github "$pack/v1-basic" claude --ci github
project v1;          printf 'node_modules' > "$work/v1/.gitignore"; run v1 "$pack/v1-basic" claude
project v2;          printf 'node_modules' > "$work/v2/.gitignore"; run v2 "$pack/v2-100x" claude

# A project with its own files: nothing overwritten, no line added twice.
project own; echo mine > "$work/own/AGENTS.md"; printf 'node_modules\r\ndist' > "$work/own/.gitignore"
echo '*.png binary' > "$work/own/.gitattributes"; run own "$v3" claude

# A pack with Windows line endings, for example from an older clone.
cp -r "$v3" "$work/crlf-pack"
find "$work/crlf-pack/template" -type f -exec sed -i 's/\r$//; s/$/\r/' {} +
project from-crlf; git -C "$work/from-crlf" config core.autocrlf false
run from-crlf "$work/crlf-pack" claude --ci gitlab
project from-crlf-gh; git -C "$work/from-crlf-gh" config core.autocrlf false
run from-crlf-gh "$work/crlf-pack" claude --ci github
wait

works plain; works gl-ai; works gh-https; works gh-ssh; works gh-forced; works v1; works v2; works own; works from-crlf; works from-crlf-gh
refuses bad-agent; refuses bad-ci; refuses v1-github
there plain AGENTS.md DESIGN.md knip.json .gitlab-ci.yml ci/scripts/lighthouse-report.mjs ci/scripts/deploy.sh security/zap-rules.tsv CLAUDE.md .cursor/mcp.json nginx/default.conf
absent plain .github Dockerfile.api public .env.example promptfooconfig.yaml prompts security/garak-rest.json .gitignore.additions .gitattributes.additions
there gl-ai Dockerfile.api public/config.js .env.example promptfooconfig.yaml prompts/assistant.txt security/garak-rest.json .codex/config.toml .cursor/mcp.json
absent gl-ai .github CLAUDE.md .gemini opencode.json
there gh-https knip.json .github/scripts/lighthouse-report.mjs .github/workflows/pipeline.yml .github/workflows/production.yml .github/scripts/smoke-test.sh .github/scripts/deploy.sh .github/scripts/health-check.sh .github/pull_request_template.md CLAUDE.md
absent gh-https .gitlab-ci.yml .gitlab ci security public promptfooconfig.yaml .cursor
there gh-ssh .github/workflows/pipeline.yml public/config.js promptfooconfig.yaml
absent gh-ssh ci security
there gh-forced .gitlab-ci.yml; absent gh-forced .github
there v1 .gitlab-ci.yml DESIGN.md; there v2 .gitlab-ci.yml DESIGN.md
absent bad-agent AGENTS.md; absent bad-ci AGENTS.md; absent v1-github AGENTS.md

for p in plain v1 v2 own; do
  if git -C "$work/$p" check-ignore -q .env; then pass "$p ignores .env"; else fail "$p does not ignore .env"; fi
done
[ "$(cat "$work/own/AGENTS.md")" = mine ] && pass "own AGENTS.md is kept" || fail "own AGENTS.md was overwritten"
grep -qx '\*.png binary' "$work/own/.gitattributes" && pass "own .gitattributes line is kept" || fail "own .gitattributes line is gone"
if tr -d '\r' < "$work/own/.gitignore" | grep -qx 'dist/'; then fail "dist/ was added next to dist"; else pass "dist covers dist/"; fi

before=$(cat "$work/own/.gitignore" "$work/own/.gitattributes" | cksum)
run own "$v3" claude; wait; works own
[ "$before" = "$(cat "$work/own/.gitignore" "$work/own/.gitattributes" | cksum)" ] && pass "a second run adds no lines" || fail "a second run changed .gitignore or .gitattributes"

for p in from-crlf from-crlf-gh; do
  git -C "$work/$p" add -A 2> /dev/null
  crlf=$(git -C "$work/$p" ls-files --eol -- '*.sh' 'Dockerfile*' ci nginx .github | grep -v '^i/lf' || true)
  count=$(git -C "$work/$p" ls-files -- '*.sh' | wc -l)
  if [ -z "$crlf" ] && [ "$count" -ge 2 ]; then pass "$p commits Linux line endings"; else fail "$p commits Windows line endings ($count scripts): $crlf"; fi
done

[ "$failed" = 0 ] && echo "All installer checks passed ($runner)."
exit "$failed"
