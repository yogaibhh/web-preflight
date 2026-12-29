#!/usr/bin/env bash
# Puts a scan result on the run page. Findings show as a warning.
#   report.sh <name> <exit code> <output file>
set -euo pipefail
name=$1 code=$2 file=$3

{
  if [ "$code" -eq 0 ]; then echo "### $name: no findings"; else echo "### $name: findings"; fi
  echo '```text'
  head -c 60000 "$file"
  echo '```'
} >> "$GITHUB_STEP_SUMMARY"

# Turns lines into one annotation. %0A is a line break there.
annotate() { head -c 3500 | sed 's/%/%25/g' | tr -d '\r' | awk '{printf "%s%%0A", $0}'; }

if [ "$code" -eq 0 ]; then
  # Show how much was checked, so an empty scan does not pass for a clean one.
  checked=$(grep -iE 'commits scanned|rules on [0-9]+ files|number of language-specific files|detected config files|detected os|findings from [0-9]+|no findings to report|audit: zizmor.*completed|^(performance|accessibility|best-practices) ' "$file" || echo "The tool did not say how much it checked.")
  echo "::notice title=$name::No findings%0A$(annotate <<< "$checked")"
else
  # Log lines start with a time stamp. Leave them out if there is anything else.
  found=$(grep -vE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T|^[[:space:]]*$' "$file" || cat "$file")
  echo "::warning title=$name::$(annotate <<< "$found")"
fi
