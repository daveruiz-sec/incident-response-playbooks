#!/usr/bin/env bash
# Read-only triage for a possibly exposed IAM access key.
# Collects: last-used info, owner permissions, and recent CloudTrail activity.
# Usage: scripts/triage-access-key.sh AKIA... [output-dir]
# Default output directory: <repo>/triage/<key>-<utc> (git-ignored).
# Set TRIAGE_DIR to change the parent of that default.
set -euo pipefail

key_id="${1:-}"
if [[ ! "$key_id" =~ ^(AKIA|ASIA)[A-Z0-9]{16}$ ]]; then
  echo "usage: $0 <ACCESS_KEY_ID> [output-dir]" >&2
  exit 2
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -n "${2:-}" ]]; then
  out="$2"
else
  out="${TRIAGE_DIR:-$root/triage}/${key_id}-$(date -u +%Y%m%dT%H%M%SZ)"
fi
mkdir -p "$out"

echo "Collecting evidence into $out (read-only API calls)"

# --output json overrides a profile set to text, table, or yaml.
aws_json() {
  aws "$@" --output json
}

if [[ "$key_id" == AKIA* ]]; then
  aws_json iam get-access-key-last-used --access-key-id "$key_id" >"$out/last-used.json"
  user="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["UserName"])' "$out/last-used.json")"
  echo "Owner: $user"
  aws_json iam list-access-keys --user-name "$user" >"$out/user-access-keys.json"
  aws_json iam list-attached-user-policies --user-name "$user" >"$out/attached-policies.json"
  aws_json iam list-user-policies --user-name "$user" >"$out/inline-policies.json"
  aws_json iam list-groups-for-user --user-name "$user" >"$out/groups.json"
  aws_json iam list-mfa-devices --user-name "$user" >"$out/mfa-devices.json"
else
  echo "Temporary credential (ASIA*): owner is a role session; inspect CloudTrail userIdentity below."
fi

# CloudTrail event history covers 90 days of management events in the current region.
aws_json cloudtrail lookup-events \
  --lookup-attributes "AttributeKey=AccessKeyId,AttributeValue=${key_id}" \
  --max-results 50 >"$out/cloudtrail-recent.json"

echo "Done. Next: review $out/cloudtrail-recent.json for CreateUser, CreateAccessKey, AttachUserPolicy, RunInstances, GetSecretValue, StopLogging."
