# it-support-lab

Hands-on Windows domain lab built on Hyper-V (Windows 11 Pro host) to practise IT support and junior sysadmin tasks.
Built and tested on **05 December 2026**.

## Architecture

| Component | Role | IP |
| --- | --- | --- |
| Hyper-V host | Runs the VMs, internal switch `LAB-LAN` | 10.10.10.1 |
| DC01 | Windows Server 2025 – AD DS, DNS, DHCP, domain `lab.local` (NetBIOS `LAB`) | 10.10.10.10 (static) |
| CL01 | Windows 11 Enterprise – domain member | 10.10.10.100 (DHCP) |

OUs: `LAB` / `Staff` / `Computers` · Group: `GG-Staff` · Test users: `anna.berger`, `max.huber` · New computers redirected to `OU=Computers` with `redircmp`.

## Scripts

| Script | Runs on | What it does |
| --- | --- | --- |
| `01_HOST_create_vms.ps1` | Host | Internal switch + DC01/CL01 VMs (Gen 2, TPM for Windows 11) |
| `02_DC01_partA_rename_ip.ps1` | DC01 | Static IP, DNS, rename |
| `03_DC01_partB_promote.ps1` | DC01 | AD DS + DNS, new forest `lab.local` |
| `04_DC01_partC_dhcp_ous_users.ps1` | DC01 | DHCP scope .100–.150, OUs, group, users, redircmp |
| `05_CL01_join.ps1` | CL01 | Check IP/DNS, join domain |
| `06_DC01_lockout_4740.ps1` | DC01 | Lockout check, Event 4740, unlock |

## Ticket simulation: "My account is locked!"

1. Lockout policy: `Set-ADDefaultDomainPasswordPolicy` – threshold 5, duration 15 min.
2. 5 wrong passwords for `LAB\anna.berger` on CL01 → account locked.
3. `Get-ADUser … LockedOut` → True, BadLogonCount 5.
4. Event **4740** on DC01 → locked at 05.12.2026 19:01:53, caller computer **CL01**.
5. `Unlock-ADAccount` → LockedOut False.

## Health checks

- `net share` → SYSVOL and NETLOGON shared.
- `dcdiag /test:sysvolcheck /test:netlogons` → Connectivity, SysVolCheck, NetLogons passed.

## Troubleshooting log

| Problem | Cause | Fix |
| --- | --- | --- |
| VM boots to PXE, "boot loader failed" | Missed "Press any key to boot from DVD" | Restart, press a key at the prompt |
| Gen 2 VM rejects ISO | Secure Boot template | `Set-VMFirmware CL01 -EnableSecureBoot Off` |
| Console keeps asking to reconnect | Several vmconnect windows for one VM | `Get-Process vmconnect \| Stop-Process`, one window per VM |
| Client shuts down every hour | Evaluation licence expired (old build) | Reinstall with current evaluation ISO (open) |
| "Command not recognized" | Right command, wrong machine | Hyper-V cmdlets on host, AD cmdlets on DC |
| DFSR event 1202 hourly after promotion | DFSR could not read its config from AD at first | Stopped by itself; verified with dcdiag |

## Screenshots

See [`screenshots/`](screenshots/).

## Open items

- [ ] Fix CL01 evaluation licence
- [ ] GPO examples (drive map, password policy per OU)
- [ ] Ubuntu server VM
