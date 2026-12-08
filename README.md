# Incident Response Playbooks

[![CI](https://github.com/daveruiz-sec/incident-response-playbooks/actions/workflows/ci.yml/badge.svg)](https://github.com/daveruiz-sec/incident-response-playbooks/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Practical, cloud-first incident response playbooks, templates and helper scripts. Written to be copied into a
team wiki and adapted, not admired. All content is generic; there are no company-specific details.

Each playbook follows the same arc: **triage → preserve evidence → contain → investigate → eradicate and recover →
communicate → prevent recurrence**, with checkboxes so it can be used live during an incident.

## Playbooks

| Playbook | Use when |
|---|---|
| [Exposed or compromised AWS access key](playbooks/exposed-aws-access-key.md) | Key in a repo or paste, GuardDuty credential finding, odd API activity |
| [Publicly exposed cloud storage](playbooks/public-storage-exposure.md) | Public bucket report or finding |
| [Compromised cloud workload](playbooks/compromised-cloud-workload.md) | VM/container shows C2, mining, or backdoor findings |
| [Critical vulnerability in widely used software](playbooks/critical-vulnerability-response.md) | Public exploit for software you may run |
| [Phishing and credential theft](playbooks/phishing-credential-theft.md) | User report, impossible travel, MFA fatigue |

## Supporting material

* [Severity matrix and roles](docs/severity-and-roles.md)
* [Evidence handling checklist](docs/evidence-handling.md)
* Templates: [incident record](templates/incident-record.md), [postmortem](templates/postmortem.md), [stakeholder update](templates/stakeholder-update.md)

## Helper scripts

| Script | What it does | Safety |
|---|---|---|
| [`scripts/triage-access-key.sh`](scripts/triage-access-key.sh) | Collects last-used info, owner permissions and recent CloudTrail activity for an access key | Read-only AWS calls; writes git-ignored `triage/` |
| [`scripts/contain-access-key.sh`](scripts/contain-access-key.sh) | Deactivates the key and attaches a deny-all quarantine policy to the user | **Dry-run by default**; `--apply` to act |
| [`scripts/new-incident.sh`](scripts/new-incident.sh) | Creates a timestamped incident record from the template | Writes to git-ignored `incidents/` |

```bash
scripts/new-incident.sh exposed-key "Key found in public repo"
scripts/triage-access-key.sh AKIAEXAMPLEEXAMPLE12
scripts/contain-access-key.sh --user alice --key AKIAEXAMPLEEXAMPLE12          # preview
scripts/contain-access-key.sh --user alice --key AKIAEXAMPLEEXAMPLE12 --apply  # act
```

## Tests

```bash
bash tests/test_scripts.sh     # stubs the AWS CLI; no credentials needed
python tests/check_links.py    # no broken relative links
```

## Using these for real

Keep real incident records and triage evidence out of this repository (`incidents/` and `triage/` are git-ignored).
Review each step against your own environment, legal obligations and tooling before relying on it.

## License

[MIT](LICENSE)
