#!/usr/bin/env bash
#
# Linux hardening to CIS Benchmark controls (Ubuntu)
# Run with:  sudo bash harden.sh
#
# Read this before running it. Every change is listed and each one comes from
# the CIS Ubuntu Benchmark. Take a snapshot or backup first.

set -euo pipefail
log() { echo "[$(date +%H:%M:%S)] $*"; }

if [[ $EUID -ne 0 ]]; then
    echo "Run this as root: sudo bash harden.sh" >&2
    exit 1
fi

log "Linux hardening starting"

# 1. Keep the system patched
log "1/10 Updating installed packages"
apt-get update -qq
apt-get upgrade -y -qq

# 2. Remove unnecessary network services
log "2/10 Removing unused services"
for svc in telnetd rsh-server tftp; do
    dpkg -l "$svc" &>/dev/null && apt-get remove -y "$svc" || true
done

# 3. Firewall with a default deny
log "3/10 Configuring UFW firewall"
apt-get install -y -qq ufw
ufw --force default deny incoming
ufw --force default allow outgoing
ufw allow 22/tcp   # SSH, so the host stays manageable
ufw --force enable

# 4. Password quality
log "4/10 Setting password policy"
apt-get install -y -qq libpam-pwquality
grep -q '^minlen=' /etc/security/pwquality.conf 2>/dev/null     && sed -i 's/^minlen=.*/minlen=14/' /etc/security/pwquality.conf     || echo "minlen=14" >> /etc/security/pwquality.conf

# 5. Account lockout after failed attempts
log "5/10 Setting account lockout"
if ! grep -q "pam_faillock" /etc/pam.d/common-auth; then
    echo "auth required pam_faillock.so preauth audit deny=5 unlock_time=900" >> /etc/pam.d/common-auth
fi

# 6. Disable password login for root over SSH
log "6/10 Hardening SSH"
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

# 7. Audit logging
log "7/10 Enabling auditd"
apt-get install -y -qq auditd
systemctl enable --now auditd

# 8. Time synchronisation - without it, incident timelines lie
log "8/10 Enabling time synchronisation"
command -v timedatectl &>/dev/null && timedatectl set-ntp true || true

# 9. Persistent logs
log "9/10 Verifying journald persistence"
mkdir -p /var/log/journal
systemd-tmpfiles --create --prefix /var/log/journal 2>/dev/null || true

# 10. Restrict permissions on sensitive files
log "10/10 Restricting permissions on sensitive files"
chmod 600 /etc/shadow
chmod 644 /etc/passwd
chmod 600 /etc/ssh/sshd_config

log "Hardening complete. Restart SSH, then re-run Lynis to see the new score:"
log "    systemctl restart ssh && lynis audit system"
