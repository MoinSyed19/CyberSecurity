# Incident Response Exercises

Three full incident-response exercises run against the lab, following the six-phase NIST
SP 800-61 lifecycle, with evidence collection, hash verification and written playbooks.

## The lifecycle

1. **Preparation** — tools, contacts and playbooks ready beforehand
2. **Detection and analysis** — notice it, determine scope and severity
3. **Containment** — stop the spread
4. **Eradication** — remove the cause, not just the symptom
5. **Recovery** — restore and monitor
6. **Post-incident** — write it up and change something

## The three incidents

**A — Ransomware.** An Atomic Red Team test simulated mass file encryption. Detected in the
SIEM, the machine was cut off the network, evidence collected, and the snapshot restored.

**B — Phishing to credential theft.** A fake login page was hosted in the lab and used to
capture a simulated credential submission. The login was detected, the account disabled,
sessions revoked, and mailbox rules inspected for persistence.

**C — Web compromise.** A vulnerable web application was exploited through a known
weakness. The uploaded backdoor was located in the Apache access log, the entry point
identified, and persistence removed.

## Evidence handling

The four things that make evidence trustworthy:

**Order of volatility** — memory and network connections were captured before disk, because
they disappear the moment a machine powers off. Disk before archives.

**Chain of custody** — a written record of who handled each artefact, when, and why.

**Hash verification** — every artefact was hashed with SHA-256 at collection and again
before analysis, so any alteration would be provable.

**Write blockers** — used where a disk image was taken, so the source was never modified.

## What went wrong

**The first timeline was wrong.** One machine's clock had drifted about twenty minutes, so
events appeared in the wrong order and an action looked like it preceded its own cause.
Fix: enabled NTP on every host and rebuilt the timeline.

That mistake is worth more than a clean exercise, because it is the error real
investigations make. If two machines disagree about the time, every conclusion built on
their timestamps is unreliable and nothing on the screen tells you so.

## Files

- `incidents/` — three reports following the six-phase structure
- `playbooks/` — three reusable response playbooks with time targets
- `evidence/` — chain-of-custody records with SHA-256 hashes
- `templates/` — blank report and playbook templates

## Safety

The incidents were staged deliberately against lab machines. Evidence collection used
memory dumps and disk images of my own virtual machines only.
