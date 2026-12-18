# Home SOC Lab — SIEM Deployment & Detection Engineering

An isolated five-machine lab with a central SIEM, ten detection rules mapped to MITRE
ATT&CK, and ten simulated attacks to prove which of those rules actually work.

## The lab

```
Host-only network  (private, no internet route)
  |
  |-- Kali Linux            the attacker
  |-- Windows 11            victim endpoint
  |-- Ubuntu Server         web server
  |-- Windows Server        Active Directory domain controller
  |-- Ubuntu Server         SIEM host (Wazuh)
```

VirtualBox host-only networking keeps every machine off the home network. This is what
makes it safe to run deliberately vulnerable software inside.

## What was built

**1. Log collection.** Wazuh deployed on a dedicated Ubuntu host, with agents forwarding
telemetry from Windows 11, the domain controller and the Linux web server. Sysmon
installed on both Windows machines to capture process creation and network connections,
without which Windows investigations are largely blind.

**2. Detection rules.** Ten rules written in Wazuh's XML format, each mapped to a MITRE
ATT&CK technique:

| # | Detection | ATT&CK | Logic |
|---|---|---|---|
| 1 | Brute force on one account | T1110.001 | 10 failed logons for one account in 5 minutes |
| 2 | Password spraying | T1110.003 | One source IP failing against 10+ accounts |
| 3 | Login success after failures | T1078 | 4625 burst followed by 4624 from the same source |
| 4 | Encoded PowerShell | T1059.001 | Process containing `-enc` or a long base64 argument |
| 5 | New service installed | T1543.003 | Windows event 7045 |
| 6 | Audit log cleared | T1070.001 | Windows event 1102 |
| 7 | New privileged account | T1136.001 | 4720 followed by 4728 or 4732 |
| 8 | Credential dumping | T1003 | Suspicious process accessing LSASS memory |
| 9 | SQL injection | T1190 | SQL keywords in web query strings |
| 10 | Connection to known-bad IP | T1071 | Flow to an address on a threat-intel list |

**3. Validation.** Every rule was tested by running the corresponding attack with Atomic
Red Team, then checking whether it fired and how quickly.

## Attack-versus-detection results

See [`findings/attack-vs-detection.csv`](findings/attack-vs-detection.csv) for the full
table. The important rows are the ones where nothing fired.

## What went wrong

**The password-spraying rule missed a slow attack.** My rule required 20 failed logins
within 5 minutes. When I ran the same attack spread over an hour, the rule produced
nothing — and the attack succeeded completely. The window was tuned to catch a fast,
noisy attack, which meant a patient attacker was invisible.

Fix: widened the window to 30 minutes and lowered the threshold to 8 failed accounts, then
retested both the fast and slow variants to confirm the original case still worked.

**A timeline was wrong because a clock was wrong.** One machine's time drifted by about 20
minutes, which made the incident timeline misleading. Fix: enabled NTP on every host and
rebuilt the timeline.

## Lessons

Test a detection against the cases it was *not* designed for. "It fired when I tried it" is
not evidence that a rule works — it is evidence that the rule works against one specific
version of the attack.

## Files

- `rules/local_rules.xml` — the ten detection rules
- `findings/attack-vs-detection.csv` — test results
- `findings/detection-catalog.csv` — rule catalogue with tuning history
- `docs/lab-architecture.md` — network diagram and machine inventory

## Safety

All attacks were run against my own isolated lab machines. Nothing outside the lab was
ever scanned or tested.
