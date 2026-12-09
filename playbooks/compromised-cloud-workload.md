# Playbook: compromised cloud workload (VM, container, function)

**Trigger:** GuardDuty `Backdoor:*`, `CryptoCurrency:*`, `Trojan:*`, `UnauthorizedAccess:EC2/*`; EDR alert; outbound traffic to known C2.
**Default severity:** SEV2; SEV1 if the instance role has broad access or production data is reachable.

## 1. Triage
- [ ] Identify the resource, account, owner, environment, instance profile / task role, and network exposure.
- [ ] Read the finding details: remote IP, port, process, direction.
- [ ] Decide **isolate vs. observe**. Default is isolate; observe only with IC approval and a time limit.

## 2. Preserve evidence (before terminating anything)
- [ ] Snapshot the volumes (tag with the incident ID). For memory-sensitive cases, capture memory if you have tooling.
- [ ] Save instance metadata, security groups, running processes if reachable, and VPC Flow Logs for the window.
- [ ] Record the AMI / image digest and the deployment that created it.

## 3. Contain
- [ ] Replace the security groups with a quarantine group that denies all ingress and egress (keep one forensic-access path if needed).
- [ ] Revoke the role's active sessions (deny `aws:TokenIssueTime` before now).
- [ ] Remove the instance from load balancers and auto-scaling (use standby so it is not replaced and destroyed).
- [ ] For containers: cordon the node, kill the pod only after capturing logs and filesystem.

## 4. Investigate
- [ ] Initial access: vulnerable application, exposed management port, stolen credentials, supply chain.
- [ ] What did the role do? CloudTrail for the role session name / instance ID.
- [ ] Lateral movement: other hosts talking to the same C2, shared credentials, shared images.
- [ ] Persistence: cron, systemd units, SSH keys, startup scripts, user data changes.

## 5. Eradicate and recover
- [ ] Rebuild from a known-good image; do not "clean" the compromised host.
- [ ] Patch or fix the initial access vector before redeploying.
- [ ] Rotate every secret that was reachable from the workload.

## 6. Prevent recurrence
- [ ] Enforce IMDSv2, least-privilege instance roles, no public management ports.
- [ ] Add detection for the specific TTPs found. Add a regression test or pipeline check for the initial vulnerability.
