# Active Directory Domain Build & Attack Simulation

A Windows domain built from scratch, deliberately misconfigured in the ways real
environments are misconfigured, attacked with the techniques that exploit those
misconfigurations, then fixed and retested.

## Why this project

Almost every large enterprise breach involves Active Directory. An attacker gets one
ordinary account, then abuses AD to reach domain administrator. This project builds that
exact situation and then closes it.

## What was built

**1. The domain.** `lab.local` with:

- 16 user accounts across five departments (IT, Finance, HR, Sales, Support)
- 6 security groups controlling access
- A nine-OU structure for organisation and Group Policy targeting
- Department-scoped NTFS file shares
- Domain-level password and lockout policy
- Two Group Policy Objects for workstation and service-account hardening

**2. The structure.** An OU is a container for organising and applying policy. A group is a
container for granting access. Confusing the two is the most common AD mistake, so both
were built and tested separately.

**3. Deliberate weaknesses.** Three misconfigurations were built on purpose, because
attacking a correctly configured environment teaches nothing:

- A service account with a registered SPN and a weak password (Kerberoasting target)
- An account with Kerberos pre-authentication disabled (AS-REP roasting target)
- An ACL allowing a helpdesk group to modify membership of an administrative group

## Attacks run

| Attack | Technique | Tool | Result |
|---|---|---|---|
| Password spraying | T1110.003 | CrackMapExec | Succeeded — all accounts used the same password |
| Kerberoasting | T1558.003 | Impacket GetUserSPNs | Succeeded — service account password cracked in seconds |
| AS-REP roasting | T1558.004 | Impacket GetNPUsers | Succeeded — password recovered with no credentials supplied |
| Domain enumeration | T1087.002 | ldapsearch, BloodHound | Succeeded — full attack path to Domain Admin mapped |
| ACL abuse | T1098 | PowerShell | Succeeded — helpdesk user added himself to IT-Admins |

## Detections written

Seven AD-specific detections were added to the SIEM:

| Rule | Detects | ATT&CK | Why it works |
|---|---|---|---|
| 11 | Password spraying | T1110.003 | Many accounts, few failures each, one source |
| 12 | Kerberoasting volume | T1558.003 | Burst of service ticket requests (event 4769) |
| 13 | Kerberoasting encryption | T1558.003 | RC4 encryption requested on a service ticket |
| 14 | AS-REP roasting | T1558.004 | Pre-authentication not required (event 4771, status 0x18) |
| 15 | Privileged group change | T1098 | Events 4728, 4732, 4756 |
| 16 | Directory object modified | T1098 | Events 5136, 4662 — the signature of ACL abuse |
| 17 | Password never expires | T1098 | Event 4738 on an account with an SPN |

**Rule 13 is the important one.** Rather than counting how many tickets were requested —
which legitimate software sometimes triggers in bulk — it alerts on **RC4 encryption on a
service ticket request**. Attackers request RC4 because it cracks in minutes while AES
takes far longer, and modern Windows clients negotiate AES automatically. So RC4 service
ticket requests are almost never legitimate, which makes the rule both precise and quiet.

That is the difference between counting events and looking for the choice the attacker has
to make.

## Remediation and retest

| Finding | Fix applied | Retest result |
|---|---|---|
| Shared password across all accounts | Rotated to unique 18-character passwords per user | Spray returned zero hits |
| Kerberoastable service account | Migrated to a group Managed Service Account; required AES; re-enabled expiry | Hash returned but did not crack |
| Pre-authentication disabled | Re-enabled; audited for other accounts with the same setting | AS-REP attack failed |
| ACL escalation path | Removed the Helpdesk-Operations write consent on IT-Admins | Access denied |
| No decoy account | Deployed a honeypot account with an alert on any use | Zero false positives |

## Files

- `scripts/build-domain.ps1` — creates the OU structure, groups and user accounts
- `scripts/create-shares.ps1` — department file shares with NTFS permissions
- `scripts/create-gpos.ps1` — the two Group Policy Objects
- `scripts/remediate.ps1` — all five fixes
- `rules/ad-detections.xml` — the seven detection rules
- `findings/ad-attack-results.csv` — attack-versus-detection results

## Safety

Every attack ran against my own isolated lab domain. Impacket and BloodHound are
indistinguishable from a real intrusion and were never pointed at any system I did not own.
