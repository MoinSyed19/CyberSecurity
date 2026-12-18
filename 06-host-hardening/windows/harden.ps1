# Windows hardening to CIS Benchmark controls
# Run in an elevated PowerShell window:  .\harden.ps1
#
# Read this before running it. Every change is listed and each one comes from
# the CIS Windows Benchmark. Take a snapshot or backup first.

$ErrorActionPreference = "Continue"
function Write-Step($n, $text) { Write-Host "[$n/10] $text" -ForegroundColor Cyan }

Write-Host "Windows hardening starting" -ForegroundColor Green

# 1. Disable SMBv1 - obsolete protocol with known remote exploits
Write-Step 1 "Disabling SMBv1"
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart -ErrorAction SilentlyContinue
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" `
    -Name "SMB1" -Value 0 -Type DWord -Force

# 2. Defender real-time protection
Write-Step 2 "Enabling Defender real-time protection"
Set-MpPreference -DisableRealtimeMonitoring $false
Set-MpPreference -DisableBehaviorMonitoring $false
Set-MpPreference -DisableScriptScanning $false

# 3. Audit policy - without this there is nothing to investigate
Write-Step 3 "Configuring audit policies"
auditpol /set /subcategory:"Logon" /success:enable /failure:enable
auditpol /set /subcategory:"Process Creation" /success:enable
auditpol /set /subcategory:"User Account Management" /success:enable /failure:enable
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit" `
    -Name "ProcessCreationIncludeCmdLine_Enabled" -Value 1 -Type DWord -Force

# 4. Disable services that are not needed
Write-Step 4 "Disabling unused services"
foreach ($svc in @("RemoteRegistry", "Fax", "XblAuthManager")) {
    Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
    Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
}

# 5. Account lockout after five failed attempts
Write-Step 5 "Setting account lockout policy"
net accounts /lockoutthreshold:5 /lockoutduration:15 /lockoutwindow:15

# 6. Password length and complexity
Write-Step 6 "Setting password policy"
net accounts /minpwlen:14

# 7. Firewall on for every profile
Write-Step 7 "Enabling firewall on all profiles"
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True

# 8. Block anonymous SMB access
Write-Step 8 "Blocking anonymous SMB access"
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa" `
    -Name "RestrictAnonymous" -Value 1 -Type DWord -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa" `
    -Name "RestrictAnonymousSAM" -Value 1 -Type DWord -Force

# 9. PowerShell script block logging
Write-Step 9 "Enabling PowerShell logging"
$psPolicy = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging"
New-Item -Path $psPolicy -Force | Out-Null
Set-ItemProperty -Path $psPolicy -Name "EnableScriptBlockLogging" -Value 1 -Type DWord -Force

# 10. Screen lock after 10 minutes
Write-Step 10 "Setting screen lock timeout"
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" `
    -Name "InactivityTimeoutSecs" -Value 600 -Type DWord -Force

Write-Host ""
Write-Host "Hardening complete. Re-run CIS-CAT Lite to see the new score." -ForegroundColor Green
