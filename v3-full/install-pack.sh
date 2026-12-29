#!/usr/bin/env bash
# Copy the contents of template/ into a project without overwriting existing files.
# Usage:
#   bash install-pack.sh /path/to/project                     # all agents
#   bash install-pack.sh /path/to/project codex,cursor        # only these agents
#   bash install-pack.sh /path/to/project claude --api --ai   # plus the API and AI files
#   bash install-pack.sh /path/to/project claude --ci github  # pick the pipeline yourself
# Agents: claude, codex, cursor, copilot, gemini, opencode, all.
# AGENTS.md (the shared rules) is always copied.
#   --api   the app calls an API: adds public/config.js, .env.example, and Dockerfile.api
#   --ai    the app has an AI feature: adds the promptfoo files, on GitLab also garak
#   --ci    github or gitlab. Without it: github if the project's origin is on
#           github.com, otherwise gitlab
set -euo pipefail
USAGE="usage: bash install-pack.sh <project-folder> [agents] [--api] [--ai] [--ci github|gitlab]"
API=no; AI=no; CI_HOST=""; ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --api) API=yes ;;
    --ai) AI=yes ;;
    --ci) CI_HOST="${2:?$USAGE}"; shift ;;
    --*) echo "Unknown option: $1" >&2; echo "$USAGE" >&2; exit 2 ;;
    *) ARGS+=("$1") ;;
  esac
  shift
done
PROJECT="${ARGS[0]:?$USAGE}"
AGENTS="${ARGS[1]:-all}"
TEMPLATE="$(cd "$(dirname "$0")" && pwd)/template"
[ -d "$PROJECT" ] || { echo "Project folder not found: $PROJECT" >&2; exit 1; }

ALL="claude,codex,cursor,copilot,gemini,opencode"
[ "$AGENTS" = "all" ] && AGENTS="$ALL"
IFS=',' read -r -a CHOSEN <<< "$AGENTS"
for a in "${CHOSEN[@]}"; do
  case ",$ALL," in *",$a,"*) ;; *) echo "Unknown agent: $a (use $ALL or all)" >&2; exit 2 ;; esac
done

case "$CI_HOST" in
  gitlab) ;;
  github) [ -d "$TEMPLATE/.github" ] || { echo "This version only has a GitLab pipeline. Use v3-full for GitHub Actions." >&2; exit 2; } ;;
  "")
    CI_HOST=gitlab
    if [ -d "$TEMPLATE/.github" ]; then
      case "$(git -C "$PROJECT" remote get-url origin 2>/dev/null || true)" in *github.com[:/]*) CI_HOST=github ;; esac
    fi ;;
  *) echo "Unknown --ci value: $CI_HOST (use github or gitlab)" >&2; exit 2 ;;
esac

# Which agents own a file. Empty = shared file, always copied.
owners() {
  case "$1" in
    CLAUDE.md|.claude/*) echo "claude" ;;
    .mcp.json) echo "claude copilot" ;;
    .cursor/*) echo "cursor" ;;
    .gemini/*) echo "gemini" ;;
    .codex/*) echo "codex" ;;
    opencode.json) echo "opencode" ;;
    *) echo "" ;;
  esac
}
wanted() {
  case "$1" in
    .gitignore.additions|.gitattributes.additions) return 1 ;;
    Dockerfile.api|public/config.js|.env.example) [ "$API" = yes ]; return ;;
    promptfooconfig.yaml|prompts/*) [ "$AI" = yes ]; return ;;
    security/garak-rest.json) [ "$AI" = yes ] && [ "$CI_HOST" = gitlab ]; return ;;   # used by ci/staging-tests
    .gitlab-ci.yml|.gitlab/*|ci/*|security/zap-rules.tsv) [ "$CI_HOST" = gitlab ]; return ;;
    .github/*) [ "$CI_HOST" = github ]; return ;;
  esac
  local o; o=$(owners "$1"); [ -z "$o" ] && return 0
  for x in $o; do for c in "${CHOSEN[@]}"; do [ "$x" = "$c" ] && return 0; done; done
  return 1
}

copied=(); skipped=()
while IFS= read -r -d '' f; do
  rel="${f#"$TEMPLATE"/}"
  wanted "$rel" || continue
  if [ -e "$PROJECT/$rel" ]; then skipped+=("$rel"); else
    mkdir -p "$(dirname "$PROJECT/$rel")"; cp "$f" "$PROJECT/$rel"; copied+=("$rel"); fi
done < <(find "$TEMPLATE" -type f -print0 | sort -z)

# add_lines <file name>: add the lines of <file name>.additions that are not there yet.
add_lines() {
  local target="$PROJECT/$1" source="$TEMPLATE/$1.additions" line added=()
  [ -f "$source" ] || return 0
  touch "$target"
  # No newline at the end of the file: add one first. Otherwise the first new line
  # (.env) sticks to the old last line and .env is NOT ignored.
  if [ -n "$(tail -c 1 "$target")" ]; then echo >> "$target"; fi
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"   # Windows checkouts may have CRLF line endings
    [ -z "$line" ] && continue; case "$line" in \#*) continue ;; esac
    # "dist" already covers "dist/". Existing lines may end in CR too.
    if tr -d '\r' < "$target" | grep -qxF -e "$line" -e "${line%/}"; then continue; fi
    echo "$line" >> "$target"; added+=("$line")
  done < "$source"
  if [ ${#added[@]} -gt 0 ]; then echo "New $1 lines: ${added[*]}"; fi
}

echo "Agents: ${CHOSEN[*]}"
echo "Pipeline: $CI_HOST"
echo "Copied:"; for f in ${copied[@]+"${copied[@]}"}; do echo "  $f"; done
if [ ${#skipped[@]} -gt 0 ]; then echo "Already there, NOT overwritten (merge by hand):"; for f in "${skipped[@]}"; do echo "  $f"; done; fi
add_lines .gitignore
add_lines .gitattributes
if [ -d "$TEMPLATE/.github" ]; then
  [ "$API" = yes ] || echo "Left out: API files. The app calls an API? Run again with --api."
  [ "$AI" = yes ] || echo "Left out: AI test files. The app has an AI feature? Run again with --ai."
fi
echo "Next: fill in DESIGN.md and the project rules in AGENTS.md, both are only a start."
echo "Then install the skills for your agent, see AGENT-SUPPORT.md in the repo root."
echo "To get later changes of the pack: git pull, then node update.mjs <project-folder>, both in the repo root."
