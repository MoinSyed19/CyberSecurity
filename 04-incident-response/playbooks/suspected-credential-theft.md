# Playbook: Suspected Credential Theft

**Triggers:** Kerberoasting indicators (rule 100012, 100013), password spraying (100011),
honeypot account use (100018), or an unexpected member added to a privileged group
(4728/4732).

**Severity:** High to Critical depending on the account involved.

---

## 1. Triage — target 5 minutes

- [ ] Validate the alert: account, source address, host, timestamp
- [ ] Confirm it is not a duplicate of an open incident
- [ ] Identify the source account's normal working hours and usual location
- [ ] Identify the source workstation and address; is it a known admin machine?
- [ ] Determine how many accounts are involved
- [ ] Start a timeline document now, not later

## 2. Containment — target 15 minutes

- [ ] Disable the compromised account
- [ ] Revoke active sessions and refresh tokens
- [ ] Reset the password on every affected service account
- [ ] Isolate the source workstation
- [ ] Escalate to the incident lead before taking any action with business impact

**Note on krbtgt:** if the Kerberos Key Distribution Center account itself may be
compromised, reset the `krbtgt` password **twice**, with a replication interval between.
One reset leaves existing tickets valid; two invalidates every ticket in the domain. This
is disruptive and needs authorisation, so raise it with the incident lead rather than
acting alone.

## 3. Investigation

- [ ] Pull all event 4769 (service ticket requests) for affected accounts, 24 hours back
- [ ] Check 4771 for pre-authentication failures and status 0x18
- [ ] Check for new group memberships: 4728, 4732, 4756
- [ ] Check for new accounts: 4720
- [ ] Check for ACL changes: 5136, 4662
- [ ] Check for new services and scheduled tasks: 7045
- [ ] Search for the attacker's source across all logs, not just authentication

## 4. Eradication

- [ ] Remove any accounts or group memberships the attacker added
- [ ] Remove persistence: services, scheduled tasks, ACL entries
- [ ] Fix the weakness that allowed the initial access
- [ ] Rotate every credential the attacker could have touched

## 5. Recovery

- [ ] Re-enable accounts with new credentials and MFA verified
- [ ] Monitor affected accounts closely for 72 hours
- [ ] Confirm no further ticket anomalies

## 6. Post-incident — within 24 hours

- [ ] Complete the incident report
- [ ] Tune the detection if it fired late or noisily
- [ ] Audit for the same misconfiguration elsewhere in the directory
- [ ] Update this playbook with what you learned
