# SMB IT Infrastructure Lab

A hands-on lab that simulates the IT infrastructure of a fictional small business with about 20 employees. It is built with Windows Server 2022, Active Directory, DNS, and PowerShell, to practice the work of an IT support or junior system administrator.

All employee data is fictional.

## What is built so far

- A Windows Server 2022 domain controller (`SRV-DC01`) running Active Directory and DNS
- A domain called `corp.test` with an OU structure for four departments
- Department security groups
- PowerShell scripts that create and offboard employee accounts from a CSV file
- Department file shares with permissions controlled by security groups
- Group Policy: one user GPO for Finance and one computer GPO for workstations
- An incident journal with real problems and practice help desk tickets
- An architecture document and screenshots of the running lab

## Environment

| Component | Details |
|---|---|
| Virtualization | Oracle VirtualBox on Windows 11 |
| Server | Windows Server 2022 Evaluation, 3 GB RAM, 2 vCPUs |
| Domain | corp.test (NetBIOS: CORP) |
| Network | Adapter 1 NAT for internet, Adapter 2 internal network `LAB-INT` (192.168.10.0/24) |

## Departments

| Department | Purpose |
|---|---|
| Administration | Office administration and operations |
| Finance | Accounting, payroll, and financial operations |
| HR | Employee management and recruitment |
| IT | Technical support and infrastructure management |

## Repository contents

```
smb-it-infrastructure-lab/
├── README.md
├── documentation/
│   ├── architecture.md
│   ├── active-directory-structure.md
│   ├── file-shares.md
│   └── group-policy.md
├── scripts/
│   ├── onboarding/
│   │   └── New-EmployeeOnboarding.ps1
│   └── offboarding/
│       └── Disable-EmployeeOffboarding.ps1
├── data/
│   ├── employees-sample.csv
│   └── new-hire-sample.csv
├── incident-journal/
│   └── incidents.md
└── screenshots/
```

## Scripts

**New-EmployeeOnboarding.ps1** reads a CSV file, checks each row, and creates the user in the right department OU and group. It skips users that already exist. It previews by default, and adding `-Live` makes real changes. The `-CsvPath` option chooses which CSV file to read.

**Disable-EmployeeOffboarding.ps1** disables an account, removes it from department groups, records the date and reason, and moves it to a Disabled Users OU. It refuses protected accounts and skips accounts that are already disabled.

Both scripts ask for input at run time and never store passwords.

## Roadmap

| Phase | Deliverable | Status |
|---|---|---|
| 1 | Windows Server installation and preparation | Done |
| 2 | Active Directory and DNS | Done |
| 3 | OUs and security groups | Done |
| 4 | Onboarding and offboarding automation | Done |
| 5 | File shares and access permissions | Done |
| 6 | Group Policy | Done |
| 7 | Incident journal and troubleshooting scenarios | Done |
| 8 | Final documentation and presentation | Done |

## Security notes

- Only fictional data is used.
- No passwords, ISO files, virtual disks, or product keys are stored here.

## Screenshots

**Organizational Units** in Active Directory:

![OU structure](screenshots/01-ou-structure.png)

**Users per department**, counted with PowerShell:

![Users by department](screenshots/02-users-by-department.png)

**An offboarded account**, disabled and moved to the Disabled Users OU:

![Offboarded user](screenshots/03-offboarded-user.png)

**Folder permissions** on the Finance share, limited to SYSTEM, Administrators, and the Finance group:

![Share permissions](screenshots/04-share-permissions.png)

**Group Policy Objects** in Group Policy Management:

![Group Policy](screenshots/05-group-policy.png)
