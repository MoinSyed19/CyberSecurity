# =====================================================================
# Remediate every finding from the AD attack simulation
# Run as DOMAIN\Administrator on the domain controller, elevated.
# =====================================================================

$Root = "OU=LabCorp,DC=lab,DC=local"

# --- 1. Unique password per user ------------------------------------
# The spray succeeded because every account shared one password.
Write-Host "1. Rotating to unique passwords per account" -ForegroundColor Cyan
foreach ($u in (Get-ADUser -Filter * -SearchBase "OU=Employees,$Root")) {
    $newPass = -join ((33..126) | Get-Random -Count 18 | ForEach-Object {[char]$_})
    Set-ADAccountPassword -Identity $u -NewPassword (ConvertTo-SecureString $newPass -AsPlainText -Force) -Reset
    Write-Host "   Rotated: $($u.SamAccountName)"
}

# --- 2. Service account: strong password, AES only ------------------
Write-Host "2. Hardening the service account" -ForegroundColor Cyan
$strong = -join ((33..126) | Get-Random -Count 32 | ForEach-Object {[char]$_})
Set-ADAccountPassword -Identity "svc-sql" -NewPassword (ConvertTo-SecureString $strong -AsPlainText -Force) -Reset
Set-ADUser -Identity "svc-sql" -Replace @{'msDS-SupportedEncryptionTypes' = 24}   # AES only
Set-ADUser -Identity "svc-sql" -PasswordNeverExpires $false
Write-Host "   svc-sql: strong password, AES required, expiry re-enabled"

# --- 3. Re-enable Kerberos pre-authentication ----------------------
Write-Host "3. Re-enabling pre-authentication" -ForegroundColor Cyan
Set-ADAccountControl -Identity "ohaddad" -DoesNotRequirePreAuth $false

Write-Host "   Audit: any account still without pre-authentication?"
Get-ADUser -Filter * -Properties DoesNotRequirePreAuth |
    Where-Object { $_.DoesNotRequirePreAuth -eq $true } |
    Select-Object Name, SamAccountName | Format-Table

# --- 4. Remove the ACL escalation path -----------------------------
Write-Host "4. Removing the ACL escalation path" -ForegroundColor Cyan
$target = Get-ADGroup -Identity "IT-Admins"
$acl = Get-Acl "AD:$($target.DistinguishedName)"
$identity = New-Object System.Security.Principal.NTAccount("LAB", "Helpdesk-Operators")

foreach ($rule in @($acl.Access | Where-Object { $_.IdentityReference -eq $identity })) {
    $acl.RemoveAccessRule($rule) | Out-Null
    Write-Host "   Removed rule"
}
Set-Acl "AD:$($target.DistinguishedName)" $acl

# --- 5. Deploy a honeypot account ----------------------------------
Write-Host "5. Deploying honeypot account" -ForegroundColor Cyan
if (-not (Get-ADUser -Filter "SamAccountName -eq 'svc-backup-legacy'" -ErrorAction SilentlyContinue)) {
    $hpPass = -join ((33..126) | Get-Random -Count 40 | ForEach-Object {[char]$_})
    New-ADUser -Name "svc-backup-legacy" -SamAccountName "svc-backup-legacy" `
        -Path "OU=ServiceAccounts,$Root" `
        -AccountPassword (ConvertTo-SecureString $hpPass -AsPlainText -Force) `
        -Enabled $true `
        -Description "Decoy account. No legitimate use. Any activity is suspicious."
    Write-Host "   Created. Alert on ANY authentication attempt against it."
}

Write-Host "`n===== Remediation complete =====" -ForegroundColor Cyan
Write-Host "Re-run each attack to confirm the fixes hold:"
Write-Host "  Spray:         crackmapexec smb <dc-ip> -u users.txt -p 'LabCorp2026!'"
Write-Host "  Kerberoast:    impacket-GetUserSPNs lab.local/msantos:<pass> -dc-ip <dc-ip> -request"
Write-Host "  AS-REP roast:  impacket-GetNPUsers lab.local/ -usersfile users.txt -dc-ip <dc-ip> -no-pass"
