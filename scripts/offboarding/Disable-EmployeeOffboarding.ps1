# Disable-EmployeeOffboarding.ps1
# Offboards users: disable, remove from department groups, stamp Description, move to Disabled Users OU.

$DryRun        = $true    # $true = report only, $false = actually offboard
$leavers       = @("pdomingo")    # usernames to offboard
$reason        = "Offboarding test"
$disabledOU    = "OU=Disabled Users,OU=Company,DC=corp,DC=test"
$protected     = @("Administrator", "krbtgt", "Guest")

$date = Get-Date -Format "yyyy-MM-dd"
$done = 0; $skipped = 0; $failed = 0

foreach ($sam in $leavers) {
    $sam = $sam.Trim()

    # Check 1: protected account
    if ($protected -contains $sam) {
        Write-Warning "$sam : protected account, refusing"
        $failed++; continue
    }

    # Check 2: exists in AD
    $user = Get-ADUser -Filter "SamAccountName -eq '$sam'" -Properties Enabled, MemberOf
    if (-not $user) {
        Write-Warning "$sam : not found in AD"
        $failed++; continue
    }

    # Check 3: already disabled
    if (-not $user.Enabled) {
        Write-Host "$sam : already disabled, skipping" -ForegroundColor Yellow
        $skipped++; continue
    }

    # Find the department groups this user is in
    $deptGroups = @($user.MemberOf | Where-Object { $_ -like "CN=GG_Dept_*" })

    if ($DryRun) {
        Write-Host "[DRY RUN] Would disable $sam, remove from $($deptGroups.Count) dept group(s), move to Disabled Users" -ForegroundColor Cyan
        $done++; continue
    }

    try {
        Disable-ADAccount -Identity $user -ErrorAction Stop
        foreach ($g in $deptGroups) {
            Remove-ADGroupMember -Identity $g -Members $user -Confirm:$false -ErrorAction Stop
        }
        Set-ADUser -Identity $user -Description "Disabled $date - $reason" -ErrorAction Stop
        Move-ADObject -Identity $user.DistinguishedName -TargetPath $disabledOU -ErrorAction Stop
        Write-Host "$sam : offboarded" -ForegroundColor Green
        $done++
    }
    catch {
        Write-Warning "$sam : failed - $($_.Exception.Message)"
        $failed++
    }
}

Write-Host "`nSummary: $done offboarded, $skipped skipped, $failed failed" -ForegroundColor White
