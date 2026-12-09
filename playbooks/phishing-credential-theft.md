# Playbook: phishing and credential theft

**Trigger:** user report, mail-gateway alert, impossible-travel sign-in, MFA fatigue prompts.
**Default severity:** SEV3, SEV2 if a credential was entered or an unusual sign-in succeeded.

## 1. Triage
- [ ] Collect the original message (as `.eml`/with headers), URLs, attachments (do not open on a normal workstation).
- [ ] Identify recipients across the organization (mail search). Who clicked? Who entered credentials?

## 2. Contain
- [ ] Block sender, domains and URLs at mail gateway, proxy and DNS. Pull the message from all mailboxes.
- [ ] For users who entered credentials: reset the password, revoke sessions and refresh tokens, review MFA devices and mailbox rules (forwarding and delete rules are a common persistence trick).
- [ ] Review OAuth app grants added during the window; revoke unknown ones.

## 3. Investigate
- [ ] Sign-in logs for the affected users: new IPs/ASNs, new devices, legacy protocols, successful MFA from odd locations.
- [ ] Mail activity: sent items, inbox rules, forwarding, data access in cloud storage.
- [ ] Look for follow-on business email compromise (payment-change requests).

## 4. Recover and improve
- [ ] Notify affected users with plain-language guidance.
- [ ] Move toward phishing-resistant MFA (FIDO2/passkeys); remove SMS where possible.
- [ ] Feed indicators into detection; use the sample in the next awareness exercise.
