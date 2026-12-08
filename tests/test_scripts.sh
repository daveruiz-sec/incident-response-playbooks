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
  "iam get-access-key-last-used") echo '{"UserName":"alice","AccessKeyLastUsed":{}}' ;;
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

# 4. triage collects evidence files
: >"$AWS_STUB_LOG"
"$root/scripts/triage-access-key.sh" AKIAABCDEFGHIJKLMNOP "$tmp/out" >/dev/null
for f in last-used.json cloudtrail-recent.json attached-policies.json; do [[ -f "$tmp/out/$f" ]] || fail "missing $f"; done

# 5. new-incident renders a record with no leftover placeholders for ID/DATE/PLAYBOOK
file="$(INCIDENT_DIR="$tmp/inc" "$root/scripts/new-incident.sh" exposed-key "Test | pipe")"
grep -q "^# Incident IR-" "$file" || fail "incident header"
if grep -q '{{ID}}\|{{DATE}}\|{{PLAYBOOK}}' "$file"; then fail "placeholder left"; fi

echo "all script tests passed"
