#!/usr/bin/env bash
# Copy the contents of template/ into a project without overwriting existing files.
# Usage:
#   bash install-pack.sh /path/to/project                # all agents
#   bash install-pack.sh /path/to/project codex,cursor   # only these agents
# Agents: claude, codex, cursor, copilot, gemini, opencode, all.
# AGENTS.md (the shared rules) is always copied.
set -euo pipefail
PROJECT="${1:?usage: bash install-pack.sh <project-folder> [agents]}"
AGENTS="${2:-all}"
TEMPLATE="$(cd "$(dirname "$0")" && pwd)/template"
[ -d "$PROJECT" ] || { echo "Project folder not found: $PROJECT" >&2; exit 1; }

ALL="claude,codex,cursor,copilot,gemini,opencode"
[ "$AGENTS" = "all" ] && AGENTS="$ALL"
IFS=',' read -r -a CHOSEN <<< "$AGENTS"
for a in "${CHOSEN[@]}"; do
  case ",$ALL," in *",$a,"*) ;; *) echo "Unknown agent: $a (use $ALL or all)" >&2; exit 2 ;; esac
done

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
  local o; o=$(owners "$1"); [ -z "$o" ] && return 0
  for x in $o; do for c in "${CHOSEN[@]}"; do [ "$x" = "$c" ] && return 0; done; done
  return 1
}

copied=(); skipped=()
while IFS= read -r -d '' f; do
  rel="${f#"$TEMPLATE"/}"
  [ "$rel" = ".gitignore.additions" ] && continue
  wanted "$rel" || continue
  if [ -e "$PROJECT/$rel" ]; then skipped+=("$rel"); else
    mkdir -p "$(dirname "$PROJECT/$rel")"; cp "$f" "$PROJECT/$rel"; copied+=("$rel"); fi
done < <(find "$TEMPLATE" -type f -print0 | sort -z)

gi="$PROJECT/.gitignore"; touch "$gi"; added=()
# No newline at the end of the file: add one first. Otherwise the first new line
# (.env) sticks to the old last line and .env is NOT ignored.
if [ -n "$(tail -c 1 "$gi")" ]; then echo >> "$gi"; fi
while IFS= read -r line; do
  line="${line%$'\r'}"   # Windows checkouts may have CRLF line endings
  [ -z "$line" ] && continue; case "$line" in \#*) continue ;; esac
  grep -qxF -- "$line" "$gi" || { echo "$line" >> "$gi"; added+=("$line"); }
done < "$TEMPLATE/.gitignore.additions"

echo "Agents: ${CHOSEN[*]}"
echo "Copied:"; for f in "${copied[@]}"; do echo "  $f"; done
if [ ${#skipped[@]} -gt 0 ]; then echo "Already there, NOT overwritten (merge by hand):"; for f in "${skipped[@]}"; do echo "  $f"; done; fi
if [ ${#added[@]} -gt 0 ]; then echo "New .gitignore lines: ${added[*]}"; fi
echo "Next: install the skills for your agent, see AGENT-SUPPORT.md in the repo root."
