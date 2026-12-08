#!/usr/bin/env bash
# Offline tests for the helper scripts using a stub `aws` on PATH.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/bin"
cat >"$tmp/bin/aws" <<'STUB'
#!/usr/bin/env bash
echo "$*" >>"$AWS_STUB_LOG"
case "$1 $2" in
  "iam get-access-key-last-used")
    if [[ "$*" == *"--output json"* ]]; then
      echo '{"UserName":"alice","AccessKeyLastUsed":{}}'
    else
      echo 'alice'
    fi
    ;;
  *) echo '{}' ;;
esac
STUB
chmod +x "$tmp/bin/aws"
export PATH="$tmp/bin:$PATH" AWS_STUB_LOG="$tmp/aws.log"

fail() { echo "FAIL: $*" >&2; exit 1; }

# 1. contain: dry-run must not call aws
"$root/scripts/contain-access-key.sh" --user alice --key AKIAABCDEFGHIJKLMNOP | grep -q "dry-run" || fail "dry-run output"
[[ ! -s "$AWS_STUB_LOG" ]] || fail "dry-run called aws"

# 2. contain: --apply calls both commands
"$root/scripts/contain-access-key.sh" --user alice --key AKIAABCDEFGHIJKLMNOP --apply >/dev/null
grep -q "update-access-key --user-name alice --access-key-id AKIAABCDEFGHIJKLMNOP --status Inactive" "$AWS_STUB_LOG" || fail "deactivate"
grep -q "put-user-policy" "$AWS_STUB_LOG" || fail "quarantine"

# 3. contain: rejects bad key
if "$root/scripts/contain-access-key.sh" --user alice --key nope >/dev/null 2>&1; then fail "accepted bad key"; fi

# 4. triage collects evidence files and forces JSON regardless of caller config
: >"$AWS_STUB_LOG"
"$root/scripts/triage-access-key.sh" AKIAABCDEFGHIJKLMNOP "$tmp/out" >/dev/null
for f in last-used.json cloudtrail-recent.json attached-policies.json; do [[ -f "$tmp/out/$f" ]] || fail "missing $f"; done
grep -q '"UserName"' "$tmp/out/last-used.json" || fail "last-used not json"
while IFS= read -r line; do
  [[ "$line" == *"--output json"* ]] || fail "missing --output json: $line"
done <"$AWS_STUB_LOG"

# 5. default triage output is under an ignored directory, not the repo root
: >"$AWS_STUB_LOG"
TRIAGE_DIR="$tmp/triage" "$root/scripts/triage-access-key.sh" AKIAABCDEFGHIJKLMNOP >/dev/null
find "$tmp/triage" -name last-used.json | grep -q . || fail "default triage files"
grep -qxF 'triage/' "$root/.gitignore" || fail "gitignore triage/"
grep -qxF '/triage-*/' "$root/.gitignore" || fail "gitignore legacy triage dirs"

# 6. new-incident renders a record and keeps sed metacharacters in the title
title=$'Test | pipe R&D share\\path\nline two'
file="$(INCIDENT_DIR="$tmp/inc" "$root/scripts/new-incident.sh" exposed-key "$title")"
grep -q "^# Incident IR-" "$file" || fail "incident header"
grep -q 'Test | pipe R&D share\\path' "$file" || fail "literal title"
grep -q 'line two' "$file" || fail "newline title"
if grep -q '{{ID}}\|{{DATE}}\|{{PLAYBOOK}}\|{{TITLE}}' "$file"; then fail "placeholder left"; fi

echo "all script tests passed"
