#!/usr/bin/env bash
# Create a new incident record from the template in ./incidents/ (git-ignored).
# Usage: scripts/new-incident.sh <playbook-name> [title]
set -euo pipefail

playbook="${1:-}"
title="${2:-Untitled incident}"
if [[ -z "$playbook" ]]; then
  echo "usage: $0 <playbook-name> [title]" >&2
  exit 2
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
stamp="$(date -u +%Y%m%d-%H%M)"
id="IR-${stamp}"
dir="${INCIDENT_DIR:-$root/incidents}"
mkdir -p "$dir"
file="$dir/${id}-${playbook}.md"

if [[ -e "$file" ]]; then
  echo "refusing to overwrite $file" >&2
  exit 1
fi

# Use a delimiter that cannot appear in the substituted values.
sed -e "s|{{ID}}|${id}|g" \
    -e "s|{{TITLE}}|${title//|/-}|g" \
    -e "s|{{DATE}}|$(date -u +%Y-%m-%dT%H:%MZ)|g" \
    -e "s|{{PLAYBOOK}}|${playbook}|g" \
    "$root/templates/incident-record.md" >"$file"

echo "$file"
