# Severity matrix and roles

## Severity

| Sev | Definition | Examples | Response | Update cadence |
|---|---|---|---|---|
| **SEV1** | Confirmed compromise or exposure of sensitive data or production control plane; active attacker | Active use of leaked admin credentials; confirmed data exfiltration; ransomware in production | Page on-call immediately, incident commander (IC) named within 15 min, exec notification | Every 30 min |
| **SEV2** | Likely compromise or serious exposure, contained or not yet confirmed | Public storage bucket with non-public data; critical internet-facing vulnerability with public exploit | Respond within 1 hour, IC named | Every 2 hours |
| **SEV3** | Suspicious activity or policy violation, low confirmed impact | Single phished user with no sign-in success; high CVE with no exploitation evidence | Business hours | Daily |
| **SEV4** | Informational, hygiene | Failed login spikes against a protected endpoint | Backlog | Weekly |

Raise severity freely; lower it only with evidence and note why in the timeline.

## Roles

| Role | Responsibility |
|---|---|
| **Incident commander (IC)** | Owns the incident, assigns work, makes decisions, runs the cadence. Does not do hands-on investigation. |
| **Investigator(s)** | Collect and analyze evidence, build the timeline, answer "what happened" |
| **Responder / containment owner** | Executes containment and recovery actions, with IC approval |
| **Scribe** | Writes the timeline in real time (UTC), records decisions and who made them |
| **Comms lead** | Internal and external updates; the only voice to stakeholders and customers |
| **Legal / privacy** | Consulted for notification obligations; engaged at SEV1/SEV2 with data exposure |

One person may hold several roles in a small team, but name them anyway.

## Principles

1. **Contain before you perfect the investigation**, but preserve evidence first (snapshot, export logs).
2. **Write everything down** with timestamps in UTC.
3. **Least surprise.** Tell stakeholders what you know, what you don't, and when the next update is.
4. **Blameless.** Fix systems and processes, not people.
5. **Close the loop.** No incident is done until follow-ups have owners and due dates.
