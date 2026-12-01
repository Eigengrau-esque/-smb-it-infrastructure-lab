# File Shares and Permissions

This document describes the department file shares on SRV-DC01 and how access to them is controlled.

## Design

Each department has its own shared folder. Only members of that department's security group can work in it. Permissions are given to groups, never to individual users, so when an employee joins, moves, or leaves, only their group membership changes.

The shares are hosted on the domain controller because the lab runs on one VM at a time. In a production environment, shares would normally live on a separate file server.

## Folders and shares

| Share | Local path | Group with access |
|---|---|---|
| Administration | C:\Shares\Administration | GG_Dept_Administration |
| Finance | C:\Shares\Finance | GG_Dept_Finance |
| HR | C:\Shares\HR | GG_Dept_HR |
| IT | C:\Shares\IT | GG_Dept_IT |

## Two layers of permissions

| Layer | Setting |
|---|---|
| Share permissions | Full Control for Authenticated Users (the outer gate is open to any logged-in domain user) |
| NTFS permissions | The real restriction, set on each folder |

When both layers apply, the stricter one wins, so keeping the share layer open and restricting with NTFS means permissions are managed in one place.

## NTFS permissions on each folder

| Account | Access |
|---|---|
| SYSTEM | Full Control |
| BUILTIN\Administrators | Full Control |
| Matching GG_Dept group | Modify |

Inheritance from the parent folder is removed, so no other users or groups have access. The permissions apply to files and subfolders created later.

## How it was set up

The folders were created with `New-Item`, shared with `New-SmbShare`, and secured with `icacls`:

```powershell
foreach ($d in "Administration","Finance","HR","IT") {
    New-Item -ItemType Directory -Path "C:\Shares\$d" -Force
    New-SmbShare -Name $d -Path "C:\Shares\$d" -FullAccess "Authenticated Users"
    icacls "C:\Shares\$d" /inheritance:r
    icacls "C:\Shares\$d" /grant "SYSTEM:(OI)(CI)F" "BUILTIN\Administrators:(OI)(CI)F" "CORP\GG_Dept_${d}:(OI)(CI)M"
}
```

## Verification

- `icacls` was used to confirm that each folder lists only SYSTEM, Administrators, and its own department group.
- The Effective Access tool in Windows was used to test the Finance folder:
  - `csantos` (Finance) has Modify-level access.
  - `kalvarez` (IT) has no access.

## Notes

- Accounts are given access only through group membership. Moving a user out of a department group removes their access to that department's folder.
- Testing was done with the Effective Access tool because the lab runs a single VM. Logging in from a client computer is planned for a later phase.
