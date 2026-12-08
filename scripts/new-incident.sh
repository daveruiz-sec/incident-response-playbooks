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
date_utc="$(date -u +%Y-%m-%dT%H:%MZ)"
dir="${INCIDENT_DIR:-$root/incidents}"
mkdir -p "$dir"
file="$dir/${id}-${playbook}.md"

if [[ -e "$file" ]]; then
  echo "refusing to overwrite $file" >&2
  exit 1
fi

# Literal replacement. Sed would treat &, \, and newlines in the title as syntax.
python3 - "$root/templates/incident-record.md" "$file" "$id" "$title" "$date_utc" "$playbook" <<'PY'
import pathlib
import re
import sys

src, dest, incident_id, title, date, playbook = sys.argv[1:]
text = pathlib.Path(src).read_text()
replacements = {
    "ID": incident_id,
    "TITLE": title,
    "DATE": date,
    "PLAYBOOK": playbook,
}
text = re.sub(
    r"\{\{(ID|TITLE|DATE|PLAYBOOK)\}\}",
    lambda match: replacements[match.group(1)],
    text,
)
pathlib.Path(dest).write_text(text)
PY

echo "$file"
