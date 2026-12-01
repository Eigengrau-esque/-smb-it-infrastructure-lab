# Group Policy

This document describes the Group Policy configuration for the SMB IT Infrastructure Lab.

## How it is used

Group Policy applies rules automatically to users and computers in the domain. A Group Policy Object (GPO) is a named bundle of settings. It takes effect when it is linked to an OU, and it then applies to everything inside that OU.

There are two kinds of settings:

| Kind | Applies to | Decided by |
|---|---|---|
| User settings | The person, on any computer | The OU the **user** is in |
| Computer settings | The machine, whoever logs in | The OU the **computer** is in |

## Naming convention

GPOs are named `<TYPE>-<Target>-<Purpose>`:

- `USR` means the GPO holds user settings
- `CMP` means the GPO holds computer settings
- The target is who or what it applies to
- The purpose is what it does

## GPOs

| GPO | Type | Linked to | Purpose |
|---|---|---|---|
| USR-Finance-Restrictions | User | OU=Finance,OU=Departments,OU=Company,DC=corp,DC=test | Restrictions for Finance department users |
| CMP-Workstations-LoginBanner | Computer | OU=Workstations,OU=Company,DC=corp,DC=test | Legal notice shown before login |

The two default policies (Default Domain Policy and Default Domain Controllers Policy) were left unchanged.

## Settings

### USR-Finance-Restrictions

| Setting | Value |
|---|---|
| Prohibit access to Control Panel and PC settings | Enabled |

Stored as the registry value `NoControlPanel = 1` under `HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer`.

### CMP-Workstations-LoginBanner

| Setting | Value |
|---|---|
| Message title | Authorized Use Only |
| Message text | This computer is company property. Use is limited to authorized users, and activity may be monitored. |

Stored as the registry values `legalnoticecaption` and `legalnoticetext` under `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System`.

## How they were set up

```powershell
# GPO 1: user settings for Finance
New-GPO -Name "USR-Finance-Restrictions" -Comment "Restrictions for Finance department users"
New-GPLink -Name "USR-Finance-Restrictions" -Target "OU=Finance,OU=Departments,OU=Company,DC=corp,DC=test"
Set-GPRegistryValue -Name "USR-Finance-Restrictions" -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -ValueName "NoControlPanel" -Type DWord -Value 1

# GPO 2: computer settings for workstations
New-GPO -Name "CMP-Workstations-LoginBanner" -Comment "Legal notice shown before login on workstations"
New-GPLink -Name "CMP-Workstations-LoginBanner" -Target "OU=Workstations,OU=Company,DC=corp,DC=test"
Set-GPRegistryValue -Name "CMP-Workstations-LoginBanner" -Key "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "legalnoticecaption" -Type String -Value "Authorized Use Only"
Set-GPRegistryValue -Name "CMP-Workstations-LoginBanner" -Key "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "legalnoticetext" -Type String -Value "This computer is company property. Use is limited to authorized users, and activity may be monitored."
```

## Verification

- `Get-GPInheritance` confirmed each GPO is linked to its OU, enabled, and first in link order.
- `Get-GPRegistryValue` confirmed the registry values are set.
- Group Policy Modeling was used to simulate:
  - `csantos` (Finance) receives USR-Finance-Restrictions, and `kalvarez` (IT) does not.
  - A computer in the Workstations OU receives CMP-Workstations-LoginBanner, and a computer in the Servers OU does not.

## Limitations

- Testing was done with Group Policy Modeling because the lab runs a single VM. The effects (a blocked Control Panel, a login banner) have not yet been observed on a Windows client joined to the domain. This is planned as a future test.
- No computer accounts exist yet in the Workstations OU.
