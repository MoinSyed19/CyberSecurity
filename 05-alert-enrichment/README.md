# Alert Enrichment Automation

A Python script that reads alerts from a SIEM, enriches the source addresses with threat
intelligence, and prints a triage summary — removing a repetitive manual step from every
single alert.

## The problem

Every alert required the same few checks by hand: look up the source address, check its
reputation, note the country, decide whether to escalate. Doing that manually for every
alert is slow, and easy to skip when several alerts arrive at once.

## What it does

1. Pulls recent alerts from the Wazuh API
2. Extracts every unique source address
3. Checks each one against AbuseIPDB
4. Prints a readable summary with the abuse score, country, report count and a verdict

Example output:

```
Mini SOC alert enrichment
==============================================================================
Fetched 24 alert(s).
Found 3 unique source address(es). Checking each one.
------------------------------------------------------------------------------
192.168.56.30    score   0/100  reports    0  unknown  no reports
203.0.113.44     score  87/100  reports  142  RU       SUSPICIOUS - escalate
198.51.100.9     score  12/100  reports    3  US       low risk
------------------------------------------------------------------------------
1 address(es) need attention:
  203.0.113.44  score 87/100  -> review the related alerts before acting

Remember: this script only reports. Blocking and account changes need
a human to approve them.
```

## The design decision that matters

**The script deliberately takes no destructive action.** It does not block addresses, does
not disable accounts, and does not close alerts. It gathers and it suggests; a person
decides.

The reason is that automation cannot tell the difference between a real attack and a false
positive, and a false positive that automatically blocks an address or disables an account
becomes an outage the analyst caused. Automation should own the reversible, low-impact
steps, and leave anything with real business impact to a human.

This is the difference between automation that helps and automation that causes incidents
of its own.

## Setup

1. `pip install requests`
2. Register at AbuseIPDB for a free API key
3. Create a `.env` file beside the script:

```
ABUSEIPDB_KEY=your_key_here
WAZUH_USER=admin
WAZUH_PASS=your_wazuh_password
```

4. Confirm `.env` is in `.gitignore`. **Never commit an API key.**
5. Run `python3 enrich_alerts.py`

To run it on a schedule, add to `crontab -e`:

```
*/5 * * * * /usr/bin/python3 /home/user/enrich_alerts.py
```

## Files

- `enrich_alerts.py` — the script
- `.gitignore` — excludes the `.env` file

## Safety

The API key is read from a file that is never committed. The script makes outbound calls to
AbuseIPDB and the local Wazuh API only; it takes no action against any host.
