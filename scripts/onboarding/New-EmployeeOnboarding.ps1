# New-EmployeeOnboarding.ps1
# Creates AD users from a CSV, places them in department OUs, adds them to department groups.

param(
    [string]$CsvPath = "C:\Lab\employees.csv",
    [switch]$Live
)

$DryRun = -not $Live    # preview by default; -Live makes real changes
$baseOU   = "OU=Departments,OU=Company,DC=corp,DC=test"
$groupOU  = "OU=Security Groups,OU=Company,DC=corp,DC=test"
$domain   = "corp.test"
$validDepartments = @("Administration", "Finance", "HR", "IT")

$tempPassword = Read-Host -AsSecureString "Enter the temporary password for new accounts"
$employees    = Import-Csv -Path $csvPath

$created = 0; $skipped = 0; $failed = 0
$seen = @{}

foreach ($emp in $employees) {
    $first = [string]$emp.FirstName
    $last  = [string]$emp.LastName
    $sam   = ([string]$emp.Username).Trim()
    $dept  = ([string]$emp.Department).Trim()
    $title = [string]$emp.JobTitle

    # Check 1: required fields
    if ([string]::IsNullOrWhiteSpace($first) -or [string]::IsNullOrWhiteSpace($last) -or
        [string]::IsNullOrWhiteSpace($sam)   -or [string]::IsNullOrWhiteSpace($dept)) {
        Write-Warning "Row skipped: missing required field ($first $last)"
        $failed++; continue
    }

    # Check 2: valid department
    if ($validDepartments -notcontains $dept) {
        Write-Warning "$sam : unknown department '$dept'"
        $failed++; continue
    }

    # Check 3: duplicate username inside the CSV
    if ($seen.ContainsKey($sam.ToLower())) {
        Write-Warning "$sam : duplicate username in CSV"
        $failed++; continue
    }
    $seen[$sam.ToLower()] = $true

    # Check 4: already exists in AD
    if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
        Write-Host "$sam : already exists, skipping" -ForegroundColor Yellow
        $skipped++; continue
    }

    # Check 5: target OU exists
    $ouPath = "OU=$dept,$baseOU"
    try { Get-ADOrganizationalUnit -Identity $ouPath -ErrorAction Stop | Out-Null }
    catch {
        Write-Warning "$sam : OU not found ($ouPath)"
        $failed++; continue
    }

    $group = "GG_Dept_$dept"

    if ($DryRun) {
        Write-Host "[DRY RUN] Would create $sam ($first $last) in $dept and add to $group" -ForegroundColor Cyan
        $created++; continue
    }

    try {
        $params = @{
            Name                  = "$first $last"
            GivenName             = $first
            Surname               = $last
            SamAccountName        = $sam
            UserPrincipalName     = "$sam@$domain"
            Title                 = $title
            Department            = $dept
            Path                  = $ouPath
            AccountPassword       = $tempPassword
            Enabled               = $true
            ChangePasswordAtLogon = $true
        }
        New-ADUser @params -ErrorAction Stop
        Add-ADGroupMember -Identity $group -Members $sam -ErrorAction Stop
        Write-Host "$sam : created and added to $group" -ForegroundColor Green
        $created++
    }
    catch {
        Write-Warning "$sam : failed - $($_.Exception.Message)"
        $failed++
    }
}

Write-Host "`nSummary: $created created, $skipped skipped, $failed failed" -ForegroundColor White
