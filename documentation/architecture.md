# Architecture

This document shows how the SMB IT Infrastructure Lab is put together.

## Overview

The lab simulates the IT environment of a fictional company with about 20 employees. A single Windows Server acts as the domain controller, DNS server, and file server. Everything runs inside VirtualBox on a Windows 11 laptop.

The everyday laptop is not joined to the lab domain. All domain testing stays isolated inside the lab.

## Components

| Component | Details |
|---|---|
| Host | Windows 11, 8 GB RAM |
| Virtualization | Oracle VirtualBox |
| Server | Windows Server 2022 Evaluation, hostname SRV-DC01 |
| Server resources | 3 GB RAM, 2 virtual CPUs, 50 GB dynamically allocated disk |
| Roles | Active Directory Domain Services, DNS, file shares |
| Domain | corp.test (NetBIOS name CORP) |

Only one virtual machine runs at a time, because of the host's memory limit. Services were added only as the hardware allowed.

## Network

The server has two network adapters.

| Adapter | Type | Address | Purpose |
|---|---|---|---|
| Adapter 1 | NAT | 10.0.2.15 (DHCP) | Internet access for the server |
| Adapter 2 | Internal network `LAB-INT` | 192.168.10.10 (static) | Isolated network for future lab machines |

The internal adapter has a static address, because other machines will need a fixed address to reach the domain controller. It has no default gateway on purpose, so traffic to the internet only uses the NAT adapter.

## Active Directory design

- One forest and one domain, `corp.test`, at Windows Server 2016 functional level
- A `Company` OU containing `Departments`, `Security Groups`, `Workstations`, `Servers`, `Service Accounts`, and `Disabled Users`
- Four department OUs: Administration, Finance, HR, IT
- Four global security groups, one per department, named `GG_Dept_<Department>`

See [active-directory-structure.md](active-directory-structure.md) for details.

## How access works

```
User account  ->  Department OU       (decides which Group Policy applies)
      |
      +-------->  Department group    (decides which shared folder is accessible)
```

- The OU a user is placed in decides which user Group Policy applies.
- The security group a user belongs to decides which department folder they can open.
- Permissions are given to groups, never to individual people. Moving someone between departments means changing their OU and group, and nothing else.

## Automation

PowerShell scripts handle the account lifecycle:

- **Onboarding** creates users from a CSV, places them in the right OU, and adds them to the right group. It previews by default.
- **Offboarding** disables the account, removes department groups, records the date and reason, and moves the account to `Disabled Users`.

Accounts are disabled, not deleted, so access can be restored.

## Services built on top

| Service | Summary | Document |
|---|---|---|
| File shares | One share per department, restricted by NTFS permissions | [file-shares.md](file-shares.md) |
| Group Policy | One user GPO and one computer GPO | [group-policy.md](group-policy.md) |

## Design decisions

- **Shares on the domain controller.** Production environments use a separate file server. Here one VM is all the hardware allows.
- **Share permissions open, NTFS permissions strict.** Restrictions are managed in one layer only.
- **Disable, don't delete.** Keeps the account's identity and audit trail, and allows reversal.
- **Dry-run by default.** Scripts preview changes unless told otherwise.

## Limitations

- No domain-joined client computer exists yet, so the effects of Group Policy and file share access were tested with simulation tools, not from a real user session.
- There is a single domain controller, so there is no redundancy.
- The server runs an evaluation license.
