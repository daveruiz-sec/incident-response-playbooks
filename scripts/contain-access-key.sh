#!/usr/bin/env bash
# Contain a compromised IAM user access key by deactivating it.
# Dry-run by default. Add --apply to make changes.
# Usage: scripts/contain-access-key.sh --user NAME --key AKIA... [--apply]
set -euo pipefail

user=""
key=""
apply=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --user) user="${2:?--user needs a value}"; shift 2 ;;
    --key) key="${2:?--key needs a value}"; shift 2 ;;
    --apply) apply=true; shift ;;
    -h|--help) sed -n '2,5p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [[ -z "$user" || ! "$key" =~ ^AKIA[A-Z0-9]{16}$ ]]; then
  echo "usage: $0 --user NAME --key AKIA... [--apply]" >&2
  exit 2
fi

run() {
  if $apply; then
    echo "+ $*"
    "$@"
  else
    echo "[dry-run] $*"
  fi
}

# Deactivate rather than delete so evidence and usage history are preserved.
run aws iam update-access-key --user-name "$user" --access-key-id "$key" --status Inactive

# Quarantine policy: explicit deny on everything for this user until investigators clear it.
policy='{"Version":"2012-10-17","Statement":[{"Sid":"IncidentQuarantine","Effect":"Deny","Action":"*","Resource":"*"}]}'
run aws iam put-user-policy --user-name "$user" --policy-name IncidentQuarantine --policy-document "$policy"

if ! $apply; then
  echo
  echo "Nothing was changed. Re-run with --apply to contain."
fi
