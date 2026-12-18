# Cybersecurity Projects

Hands-on security work, built in an isolated home lab. Each project is documented
with the scripts, the findings, and the things that went wrong.

**Moin Parvez Syed** · [LinkedIn](https://linkedin.com/in/moin-syed-645428171) · moinsyed0019@gmail.com · Ahmedabad, India

---

## What's here

| Project | Focus | Tools |
|---|---|---|
| [Home SOC Lab](projects/01-home-soc-lab) | SIEM deployment, detection engineering | Wazuh, Splunk, Sysmon, Atomic Red Team |
| [Active Directory](projects/02-active-directory) | Domain build, attack simulation, hardening | Windows Server, Impacket, BloodHound |
| [Vulnerability Assessment](projects/03-vulnerability-assessment) | Scanning, prioritisation, remediation | Nessus, OpenVAS, Trivy |
| [Incident Response](projects/04-incident-response) | IR lifecycle, forensics, playbooks | Volatility, NIST SP 800-61 |
| [Alert Enrichment](projects/05-alert-enrichment) | Automation | Python, Wazuh API, AbuseIPDB |
| [Host Hardening](projects/06-host-hardening) | CIS Benchmark compliance | PowerShell, Bash, CIS-CAT Lite |

## Results

- **17** detection rules written, each mapped to a MITRE ATT&CK technique
- **15** attack techniques simulated to test those rules
- **3** full incident-response exercises completed
- **2** vulnerability scans compared (authenticated vs unauthenticated)
- **2** operating systems hardened with before-and-after scoring

## Frameworks used

MITRE ATT&CK · NIST CSF 2.0 · NIST SP 800-61 · CIS Controls v8 · CIS Benchmarks · OWASP Top 10

## Skills demonstrated

Splunk (SPL) · Wazuh · Elastic · CrowdStrike · Sysmon · Windows Event Logs · Active Directory
· Group Policy · Kerberos · Nessus · CVSS · Python · PowerShell · Bash · Linux · VirtualBox

## What went wrong

Not everything worked, and those parts are written up rather than hidden:

- My password-spraying rule missed a slow attack — the detection window was tuned for
  fast, noisy attacks, so a patient attacker was invisible. I widened it and retested.
- My first incident timeline was wrong because one machine's clock had drifted twenty
  minutes. I enabled NTP everywhere and rebuilt it.
- My unauthenticated vulnerability scan found roughly half of what the authenticated
  scan found. Scanning from outside is blind; that comparison is now part of my method.

## Safety

Every project runs inside isolated virtual machines on a private host-only network with no
route to the internet. No production system, employer system or third-party system has been
involved. Tools such as Impacket and BloodHound are indistinguishable from a real
intrusion and were run only against my own lab domain.

## Currently

Studying for CompTIA Security+.


