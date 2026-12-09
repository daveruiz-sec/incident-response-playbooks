# Evidence handling checklist

- Work from copies. Hash originals (`sha256sum`) and record hash, collector, and time (UTC).
- Store evidence in a restricted, write-once location (object lock or equivalent). Record access.
- Capture volatile data first (memory, network connections, running processes), then disks, then logs.
- Cloud: snapshot volumes, export logs, copy configuration (policies, security groups, IAM) *before* changing them.
- Keep a chain-of-custody log if legal action is possible.
- Never store real incident data, credentials or customer data in this public repository.
