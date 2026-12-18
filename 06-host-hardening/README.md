# Host Hardening to CIS Benchmarks

Scripted hardening for Windows and Linux, applying CIS Benchmark controls and measuring the
compliance improvement with CIS-CAT Lite.

## Why script it

Clicking through the same settings on every machine is slow, and the result drifts. A
script applies the same baseline every time and can be re-run on a fresh machine in
minutes.

Configuration drift — a machine slowly stopping matching its approved baseline — is one of
the ways hardened systems quietly become unhardened. A script you can re-run is how you
detect and correct it.

## The ten controls applied

| # | Control | Why |
|---|---|---|
| 1 | Disable SMBv1 | Obsolete protocol with known remote exploits |
| 2 | Enable Defender real-time protection | Baseline malware defence |
| 3 | Enable audit policy for logons and process creation | Without this there is no evidence to investigate |
| 4 | Disable unnecessary services | Every running service is attack surface |
| 5 | Account lockout after 5 attempts | Slows brute force |
| 6 | Minimum password length and complexity | Makes offline cracking expensive |
| 7 | Firewall on for all profiles | Blocks unsolicited inbound traffic |
| 8 | Block anonymous SMB access | Removes a common enumeration path |
| 9 | Enable PowerShell script block logging | Records what scripts actually ran |
| 10 | Screen lock timeout | Limits unattended session risk |

## Measuring it

CIS-CAT Lite scores a machine against its official benchmark. The score was recorded before
and after hardening, so the improvement is a number rather than an impression.

Running the score before the change is the part people skip, and it is the part that makes
the result provable.

## Files

- `windows/harden.ps1` — Windows controls, run in an elevated PowerShell window
- `linux/harden.sh` — Ubuntu controls, run with `sudo bash harden.sh`

Both scripts are commented line by line, and each change names the control it implements.

## Safety

Read a hardening script before running it. These scripts change firewall rules, disable
services and enforce password policy. On a lab machine that is fine; on a machine you rely
on, check each line first, and always have a snapshot or backup before you start.
