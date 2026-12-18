# Lab architecture

## Network

Host-only network with no route to the internet. Virtual machines can reach each other and
the host; nothing outside can reach them.

```
+-------------------------------------------------------+
|  Host-only network                                    |
|                                                       |
|  Kali Linux          attacker                         |
|  Windows 11          victim endpoint                  |
|  Ubuntu Server       web server (Apache)              |
|  Windows Server      Active Directory domain controller|
|  Ubuntu Server       SIEM host (Wazuh)                |
+-------------------------------------------------------+
```

## Why host-only

A host-only adapter creates a private network that only the host and its virtual machines
can see. There is no gateway to the internet, so deliberately vulnerable services cannot
be reached from outside, and any malware run in the lab cannot call home.

This is the single most important safety decision in the whole lab.

## Log flow

```
Windows 11  --+-- Wazuh agent + Sysmon --+
Windows Server+-+ Wazuh agent           +--> Wazuh manager (SIEM)
Ubuntu Server --+ Wazuh agent ----------+         |
                                                  v
                                          Indexer + Dashboard
```

## Machine inventory

| Host | Role | OS | Notes |
|---|---|---|---|
| Kali | Attacker | Kali Linux | No agent; seen from the targets' side instead |
| Win11 | Victim | Windows 11 | Sysmon installed for process telemetry |
| Web | Victim | Ubuntu Server | Apache, access and error logs forwarded |
| DC-01 | Directory | Windows Server | Kerberos and account-management events |
| SIEM | Monitoring | Ubuntu Server | Wazuh manager, indexer and dashboard |

## Snapshots

A snapshot named `clean-install` was taken on every machine before any attack. A snapshot
is a full save point: if a machine is wrecked, it is restored in seconds rather than
rebuilt.
