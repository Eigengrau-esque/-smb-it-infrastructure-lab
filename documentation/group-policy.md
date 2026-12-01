# Group Policy

This document describes the Group Policy configuration for the SMB IT Infrastructure Lab.

## How it is used

Group Policy applies rules automatically to users and computers in the domain. A Group Policy Object (GPO) is a named bundle of settings. It takes effect when it is linked to an OU, and it then applies to everything inside that OU.

Because each department has its own OU, a GPO can give one department rules without affecting the others.

## Naming convention

GPOs are named `<TYPE>-<Target>-<Purpose>`:

- `USR` means the GPO holds user settings
- The target is who it applies to
- The purpose is what it does

## GPOs

| GPO | Linked to | Type | Purpose |
|---|---|---|---|
| USR-Finance-Restrictions | OU=Finance,OU=Departments,OU=Company,DC=corp,DC=test | User settings | Restrictions for Finance department users |

The two default policies (Default Domain Policy and Default Domain Controllers Policy) were left unchanged.

## Settings in USR-Finance-Restrictions

| Setting | Value |
|---|---|
| Prohibit access to Control Panel and PC settings | Enabled |

This is stored as the registry value `NoControlPanel = 1` under `HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer`.

## How it was set up

```powershell
New-GPO -Name "USR-Finance-Restrictions" -Comment "Restrictions for Finance department users"

New-GPLink -Name "USR-Finance-Restrictions" -Target "OU=Finance,OU=Departments,OU=Company,DC=corp,DC=test"

Set-GPRegistryValue -Name "USR-Finance-Restrictions" -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -ValueName "NoControlPanel" -Type DWord -Value 1
```

## Verification

- `Get-GPInheritance` confirmed the GPO is linked to the Finance OU, enabled, and first in link order.
- The Settings tab in Group Policy Management shows the policy as Enabled.
- Group Policy Modeling was used to simulate logins:
  - `csantos` (Finance) receives USR-Finance-Restrictions.
  - `kalvarez` (IT) does not receive it.

## Limitations

- Testing was done with Group Policy Modeling because the lab runs a single VM. The restriction has not yet been observed on a Windows client joined to the domain. This is planned as a future test.
- The GPO currently applies to the Finance department only.
