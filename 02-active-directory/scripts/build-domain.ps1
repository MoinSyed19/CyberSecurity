# =====================================================================
# Build the LabCorp Active Directory structure
# Run as DOMAIN\Administrator on the domain controller, elevated.
#
# Creates: 9 OUs, 6 security groups, 16 users, 1 service account
# =====================================================================

$Root = "OU=LabCorp,DC=lab,DC=local"

# --- 1. Organizational Units ----------------------------------------
$ous = @(
    "$Root",
    "OU=Employees,$Root",
    "OU=IT,OU=Employees,$Root",
    "OU=Finance,OU=Employees,$Root",
    "OU=HR,OU=Employees,$Root",
    "OU=Sales,OU=Employees,$Root",
    "OU=Support,OU=Employees,$Root",
    "OU=Servers,$Root",
    "OU=Workstations,$Root",
    "OU=ServiceAccounts,$Root"
)

foreach ($ou in $ous) {
    $name = ($ou -split ',')[0] -replace '^OU=', ''
    $parent = $ou -replace '^OU=[^,]+,', ''
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ou'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $name -Path $parent -ProtectedFromAccidentalDeletion $false
        Write-Host "Created OU: $ou" -ForegroundColor Green
    }
}

# --- 2. Security groups ---------------------------------------------
$groups = @{
    "IT-Admins"          = "OU=IT,OU=Employees,$Root"
    "Finance-Team"       = "OU=Finance,OU=Employees,$Root"
    "HR-Team"            = "OU=HR,OU=Employees,$Root"
    "Sales-Team"         = "OU=Sales,OU=Employees,$Root"
    "Support-Team"       = "OU=Support,OU=Employees,$Root"
    "Helpdesk-Operators" = "OU=Support,OU=Employees,$Root"
}

foreach ($g in $groups.GetEnumerator()) {
    if (-not (Get-ADGroup -Filter "Name -eq '$($g.Key)'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $g.Key -GroupScope Global -GroupCategory Security -Path $g.Value
        Write-Host "Created group: $($g.Key)" -ForegroundColor Green
    }
}

# --- 3. User accounts -----------------------------------------------
# NOTE: one password for every account is a deliberate weakness. It is
# what makes the password-spraying attack in the findings succeed.
$password = ConvertTo-SecureString "LabCorp2026!" -AsPlainText -Force

$users = @(
    @{n="Alex Turner";     s="aturner";     d="IT";      t="IT Support Engineer";   g="IT-Admins"},
    @{n="Priya Raman";     s="praman";      d="IT";      t="Systems Administrator"; g="IT-Admins"},
    @{n="Daniel Okafor";   s="dokafor";     d="IT";      t="Network Engineer";      g="IT-Admins"},
    @{n="Maria Santos";    s="msantos";     d="Finance"; t="Finance Manager";       g="Finance-Team"},
    @{n="James Whitfield"; s="jwhitfield";  d="Finance"; t="Accountant";            g="Finance-Team"},
    @{n="Aiko Tanaka";     s="atanaka";     d="Finance"; t="Financial Analyst";     g="Finance-Team"},
    @{n="Rebecca Nwosu";   s="rnwosu";      d="HR";      t="HR Manager";            g="HR-Team"},
    @{n="Tomas Berg";      s="tberg";       d="HR";      t="Recruiter";             g="HR-Team"},
    @{n="Chloe Bennett";   s="cbennett";    d="Sales";   t="Sales Director";        g="Sales-Team"},
    @{n="Omar Haddad";     s="ohaddad";     d="Sales";   t="Account Executive";     g="Sales-Team"},
    @{n="Lucia Ferrari";   s="lferrari";    d="Sales";   t="Sales Operations";      g="Sales-Team"},
    @{n="Ben Carter";      s="bcarter";     d="Support"; t="Helpdesk Analyst";      g="Support-Team"},
    @{n="Nina Kovalenko";  s="nkovalenko";  d="Support"; t="Helpdesk Analyst";      g="Support-Team"},
    @{n="Samuel Adeyemi";  s="sadeyemi";    d="Support"; t="Support Specialist";    g="Support-Team"},
    @{n="Hannah Liu";      s="hliu";        d="Support"; t="Support Specialist";    g="Support-Team"}
)

foreach ($u in $users) {
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($u.s)'" -ErrorAction SilentlyContinue)) {
        New-ADUser -Name $u.n -SamAccountName $u.s `
            -UserPrincipalName "$($u.s)@lab.local" -DisplayName $u.n `
            -Title $u.t -Department $u.d `
            -Path "OU=$($u.d),OU=Employees,$Root" `
            -AccountPassword $password -Enabled $true -ChangePasswordAtLogon $false
        Add-ADGroupMember -Identity $u.g -Members $u.s
        Write-Host "Created user: $($u.n) in $($u.d)" -ForegroundColor Green
    }
}

# --- 4. Service account (the Kerberoasting target) ------------------
# SPN registered and weak password: deliberate, for the attack in Stage 5.
if (-not (Get-ADUser -Filter "SamAccountName -eq 'svc-sql'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name "SQL Service Account" -SamAccountName "svc-sql" `
        -UserPrincipalName "svc-sql@lab.local" `
        -Path "OU=ServiceAccounts,$Root" `
        -AccountPassword (ConvertTo-SecureString "Summer2020" -AsPlainText -Force) `
        -Enabled $true -PasswordNeverExpires $true
    Set-ADUser -Identity "svc-sql" -ServicePrincipalNames @{Add="MSSQLSvc/dc-01.lab.local:1433"}
    Write-Host "Created service account svc-sql with SPN (weak by design)" -ForegroundColor Yellow
}

Write-Host "`n===== Build complete =====" -ForegroundColor Cyan
Write-Host "Users:  $((Get-ADUser -Filter * -SearchBase $Root).Count)"
Write-Host "Groups: $((Get-ADGroup -Filter * -SearchBase $Root).Count)"
Write-Host "OUs:    $((Get-ADOrganizationalUnit -Filter * -SearchBase $Root).Count)"
