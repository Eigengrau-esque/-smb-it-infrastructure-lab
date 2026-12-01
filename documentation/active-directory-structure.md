# Active Directory Structure

This document describes the Active Directory environment for the SMB IT Infrastructure Lab, a simulated network for a fictional company of about 20 employees.

## Domain

| Setting | Value |
|---|---|
| Domain controller | SRV-DC01 (Windows Server 2022) |
| Domain name | corp.test |
| NetBIOS name | CORP |
| Forest and domain functional level | Windows Server 2016 |
| DNS | Installed on the domain controller |

## Organizational Units (OUs)

```
corp.test
└── Company
    ├── Departments
    │   ├── Administration
    │   ├── Finance
    │   ├── HR
    │   └── IT
    ├── Security Groups
    ├── Workstations
    ├── Servers
    ├── Service Accounts
    └── Disabled Users
```

Each department has its own OU so that Group Policy and permissions can be applied per department later. Disabled Users holds accounts of employees who have left.

## Security Groups

| Group | Scope | Purpose |
|---|---|---|
| GG_Dept_Administration | Global | Administration staff |
| GG_Dept_Finance | Global | Finance staff |
| GG_Dept_HR | Global | HR staff |
| GG_Dept_IT | Global | IT staff |

Permissions will be given to these groups, not to individual users.

## Users

The environment has 20 fictional employees, 5 per department. All were created with a PowerShell script reading a CSV file.

- Each user is placed in the OU of their department.
- Each user is added to their department's group.
- Each new user must change the password at first logon.

## Account Lifecycle

**Onboarding:** `scripts/onboarding/New-EmployeeOnboarding.ps1` checks the CSV data, then creates the account, places it in the correct OU, and adds it to the correct group. It has a dry-run mode that previews changes without making them.

**Offboarding:** `scripts/offboarding/Disable-EmployeeOffboarding.ps1` disables the account, removes it from department groups, records the date and reason in the Description field, and moves it to Disabled Users. Accounts are disabled, not deleted, so they can be restored.

## Notes

- All employee data is fictional.
- No passwords are stored in this repository. The onboarding script asks for a temporary password when it runs.
