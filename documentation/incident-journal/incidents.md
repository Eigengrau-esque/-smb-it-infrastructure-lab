# Incident Journal

A record of problems met while building this lab, how each was diagnosed, and what was learned. Every entry describes something that actually happened.

---

## INC-001: Could not paste commands into the server VM

**Phase:** Server setup

**Symptom:** Text copied on the Windows 11 host could not be pasted into the Windows Server VM.

**Cause:** VirtualBox Guest Additions were not installed in the VM, so the shared clipboard had nothing to connect to.

**Fix:**
1. Enabled Shared Clipboard in the VM settings.
2. Mounted the Guest Additions CD image.
3. Ran `VBoxWindowsAdditions.exe` as Administrator inside the VM.
4. Restarted the VM.
5. Set Shared Clipboard to Bidirectional.

**Verification:** Copied a PowerShell command on the host and pasted it into the VM successfully.

**Lesson:** Install Guest Additions right after a VM is created. Long scripts are impractical to type by hand.

---

## INC-002: Script "not recognized" when run

**Date:** 2026-11-30
**Phase:** Employee onboarding

**Symptom:** Running `C:\Lab\New-EmployeeOnboarding.ps1` gave the error "The term is not recognized as the name of a cmdlet, function, script file, or operable program."

**Cause:** The script had been pasted into the PowerShell window, which ran it once but never saved it as a file. The path in the error pointed to a file that did not exist.

**Fix:**
1. Listed the folder with `Get-ChildItem C:\Lab` and confirmed the file was missing.
2. Opened `notepad C:\Lab\New-EmployeeOnboarding.ps1` and pasted the script into it.
3. Saved the file and checked that the title bar had no unsaved-changes marker.

**Verification:** `Get-ChildItem C:\Lab` listed the `.ps1` file, and running it produced the expected dry-run output.

**Lesson:** Pasting code into a console is not the same as saving it. When PowerShell says a file is not recognized, check that the file exists first, and then check its name and extension.

---

## INC-003: Offboarding date was one day behind

**Date:** 2026-11-30
**Phase:** Employee offboarding

**Symptom:** The offboarding script stamped an account's Description with a date one day earlier than the local date.

**Cause:** The server VM's clock was set to a US time zone, while the lab is being run in the Philippines (UTC+8). Late in the day in the US, it was already the next day locally.

**Fix:** Changed the VM time zone to match local time:

```powershell
Set-TimeZone -Id "Singapore Standard Time"
```

**Verification:** Group Policy objects created afterward showed creation times that matched the local clock.

**Lesson:** Check the time zone when building a server. Dates in audit records such as offboarding notes depend on it. The domain itself is not affected, because Kerberos works on UTC.

---

## INC-004: Unexpected empty OU found in Group Policy Management

**Date:** 2026-12-01
**Phase:** Group Policy

**Symptom:** Group Policy Management listed an OU named `clear` under `corp.test`. It was not part of the planned structure.

**Cause:** Not confirmed. It was most likely created by accident when a command was entered at the wrong moment.

**Fix:**
1. Confirmed its location and contents with `Get-ADOrganizationalUnit` and `Get-ADObject -SearchBase`. The OU was empty.
2. Removed the accidental-deletion protection with `Set-ADOrganizationalUnit -ProtectedFromAccidentalDeletion $false`.
3. Deleted it with `Remove-ADOrganizationalUnit`.

**Verification:** `Get-ADOrganizationalUnit -Filter "Name -eq 'clear'"` returned nothing, and the OU disappeared from the console after a refresh.

**Lesson:** Check what is inside an object before deleting it. The deletion protection exists so that removing an OU is a deliberate, two-step action.

---
## INC-005: User gets Access Denied on department folder (simulated)

**Date:** 2026-12-01
**Phase:** Troubleshooting scenarios

**Ticket:** A Finance employee (`csantos`) reports that the Finance shared folder worked yesterday but now gives Access Denied.

**Symptom:** Access Denied on `\\SRV-DC01\Finance`.

**Cause:** The user had been removed from the `GG_Dept_Finance` security group. The folder's permissions only allow that group, so without membership he had no access. This was created on purpose with `Remove-ADGroupMember` to practice the diagnosis.

**Diagnosis:** Because access in this lab comes from groups, the first check was the user's group membership:

```powershell
Get-ADPrincipalGroupMembership -Identity csantos | Format-Table Name
```

The result listed only `Domain Users`. `GG_Dept_Finance` was missing.

**Fix:**

```powershell
Add-ADGroupMember -Identity "GG_Dept_Finance" -Members csantos
```

**Verification:**
1. The group check listed both `Domain Users` and `GG_Dept_Finance`.
2. The Effective Access tool on `C:\Shares\Finance` showed Modify-level access for the user again.

**Lesson:** For "Access Denied" tickets, check group membership first, then the folder's permissions. In a real environment, a user keeps the group list from their last sign-in, so after a fix they would need to sign out and back in. That was not tested here because the lab has no domain-joined client yet.

---

## INC-006: New hire needs an account (simulated ticket)

**Date:** 2026-12-01
**Phase:** Troubleshooting scenarios

**Ticket:** HR asks for an account for a new Accounting Clerk in Finance, starting Monday.

**Problem:** The onboarding script always read the full company CSV, so creating one account would have meant editing the script each time. The `$DryRun` setting was also a line in the file that had to be changed by hand, which made it easy to make real changes by mistake.

**Change made:** The top of `New-EmployeeOnboarding.ps1` now takes two options:
- `-CsvPath` chooses which CSV file to read, and defaults to `employees.csv`
- `-Live` must be typed to make real changes, so the script previews by default

**Procedure:**
1. Created a CSV with one row for the new hire.
2. Previewed with `New-EmployeeOnboarding.ps1 -CsvPath C:\Lab\new-hire.csv`.
3. Created the account with the same command plus `-Live`.

**Verification:**
- `Get-ADUser` showed the account enabled, with the correct title and department, in the Finance OU, with a forced password change at first logon.
- `Get-ADPrincipalGroupMembership` showed `Domain Users` and `GG_Dept_Finance`.
- Running the same command a second time reported "already exists, skipping" and created nothing.

**Lesson:** Safe defaults matter in scripts. Making a preview the default, and requiring a deliberate switch for real changes, prevents accidents. A script that can be run twice without causing harm is much easier to trust.

---

## INC-007: User forgot password (simulated ticket)

**Date:** 2026-12-01
**Phase:** Troubleshooting scenarios

**Ticket:** An Administration employee (`smendoza`) reports that she forgot her password and cannot log in.

**Diagnosis:** Checked the account with `Get-ADUser -Properties LockedOut`. The account was enabled and not locked, so the problem was only the forgotten password.

**Fix:**

```powershell
Set-ADAccountPassword -Identity smendoza -Reset -NewPassword (Read-Host -AsSecureString "Enter a new temporary password")
Set-ADUser -Identity smendoza -ChangePasswordAtLogon $true
Unlock-ADAccount -Identity smendoza
```

- `-Reset` sets a new password without needing the old one.
- The password is typed at a hidden prompt, so it never appears on screen or in a file.
- `-ChangePasswordAtLogon` makes the user choose her own password, so IT does not know it.
- `Unlock-ADAccount` clears any lockout and is harmless if there is none.

**Verification:**
- The commands completed without errors.
- `PasswordExpired` showed `True`, so a password change is required at next logon.
- `LockedOut` showed `False` and `Enabled` showed `True`.

**Note:** `PasswordLastSet` appears blank when an account is set to change its password at next logon, so it cannot be used to confirm a reset in that state. A login from a domain-joined client was not tested, because the lab has none yet.

**Lesson:** A real technician confirms the caller's identity before resetting a password, because a reset is also how an attacker takes over an account. Forcing a change at next logon keeps the real password known only to the user.
