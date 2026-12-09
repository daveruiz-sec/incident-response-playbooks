# Playbook: publicly exposed cloud storage (S3 and equivalents)

**Trigger:** Security Hub / Macie / Config finding, external researcher report, or a scanner reports a public bucket.
**Default severity:** SEV2 if the data is non-public; SEV1 if sensitive data was actually accessed.

## 1. Triage
- [ ] Record bucket name, account, region, owner, and the finding source.
- [ ] Classify the data: what is in it? (sample object listing, tags, owner interview; Macie if available). Public marketing assets are not an incident.
- [ ] Determine *how* it is public: bucket ACL, bucket policy `Principal: "*"`, access point, or Block Public Access disabled.

## 2. Preserve evidence
- [ ] Export the bucket policy, ACL, public-access-block settings and the server access log / CloudTrail data events configuration.
- [ ] Note the exposure window from CloudTrail (`PutBucketPolicy`, `PutBucketAcl`, `DeletePublicAccessBlock`).

## 3. Contain
- [ ] Enable S3 Block Public Access on the bucket and account.
- [ ] Remove the offending policy statement or ACL grant. Do not delete data.
- [ ] Verify with an unauthenticated request that access is denied.

## 4. Assess impact
- [ ] Were objects accessed by unknown principals during the window? Use S3 server access logs or CloudTrail data events, if enabled. If neither was on, state clearly that access cannot be ruled out.
- [ ] Was any data regulated (PII, PHI, CUI, customer data)? Involve legal/privacy to evaluate notification duties.

## 5. Recover and prevent
- [ ] Add the SCP and account-level Block Public Access controls.
- [ ] Turn on data-event logging for sensitive buckets.
- [ ] Add a detection (Config rule `s3-bucket-public-read-prohibited` or Security Hub controls S3.1/S3.2/S3.8) routed to the on-call queue.
- [ ] Postmortem: why could someone make it public, and why didn't a guardrail stop it?
