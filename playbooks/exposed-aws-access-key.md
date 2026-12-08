# Playbook: exposed or compromised AWS access key

**Trigger:** a key was found in a public repo, paste site, log, or ticket; GuardDuty reports
`UnauthorizedAccess:IAMUser/*` or `InstanceCredentialExfiltration.*`; or unusual API activity appears for an IAM user.
**Default severity:** SEV2, raise to SEV1 if the key has write/admin privileges or shows attacker activity.

## 1. Triage (first 15 minutes)
- [ ] Open an incident record (`scripts/new-incident.sh exposed-key`) and name the IC and scribe.
- [ ] Identify the key (access key ID begins `AKIA` for users, `ASIA` for temporary credentials), the owning user or role, and the account.
- [ ] Is the key active? Last used when, from where, which service? (`scripts/triage-access-key.sh <ACCESS_KEY_ID>`)
- [ ] What permissions does the principal have? Is it admin or can it escalate (`iam:*`, `sts:AssumeRole`, `iam:PassRole`)?

## 2. Preserve evidence
- [ ] Export CloudTrail events for the key for at least the past 90 days (Event history or Athena).
- [ ] Save the finding JSON (GuardDuty / Security Hub) and the exposure location (URL, commit SHA, screenshot).

## 3. Contain
- [ ] **Deactivate** (do not delete yet) the key: `scripts/contain-access-key.sh --user <USER> --key <KEY_ID> --apply`.
- [ ] For temporary credentials from a role, attach a revoke-older-sessions deny policy to the role (`aws:TokenIssueTime` condition) using the console's "Revoke active sessions".
- [ ] If the exposure is in a repository, remove the secret from history and rotate. Assume it is already harvested; deletion alone is not remediation.
- [ ] Block the attacker's source IPs only if they matter for your WAF or edge; do not rely on this as containment.

## 4. Investigate scope
- [ ] Search CloudTrail for every action by the principal after the exposure time. Prioritize: `CreateUser`, `CreateAccessKey`, `AttachUserPolicy`, `PutUserPolicy`, `CreateRole`, `UpdateAssumeRolePolicy`, `RunInstances`, `GetSecretValue`, `GetObject` on sensitive buckets, `StopLogging`, `DeleteTrail`.
- [ ] Look for persistence: new IAM users or keys, new roles with external trust, Lambda functions, EC2 key pairs, new OIDC providers, changed bucket policies.
- [ ] Check other regions, including ones you never use (crypto-mining launches there).
- [ ] Check that logging and detection are still enabled.

## 5. Eradicate and recover
- [ ] Delete all attacker-created resources and credentials; remove inline policies and role trust changes.
- [ ] Rotate the secrets the principal could read (Secrets Manager, SSM parameters, database passwords).
- [ ] Replace the static key with a role, SSO, or OIDC federation. Then delete the old key.
- [ ] Confirm cost anomalies are explained; open an AWS Support case for abuse charges if needed.

## 6. Communicate
- [ ] Update stakeholders on the cadence in `docs/severity-and-roles.md`.
- [ ] Engage legal/privacy if data may have been accessed.

## 7. Prevent recurrence (post-incident)
- [ ] Secret scanning with push protection on all repositories (see the DevSecOps templates).
- [ ] SCP denying `iam:CreateAccessKey` for human users (see `aws-security-guardrails`).
- [ ] Alert on GuardDuty credential findings and on `ConsoleLogin` without MFA.
- [ ] Complete the postmortem within 5 business days (`templates/postmortem.md`).
