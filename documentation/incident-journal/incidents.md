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
