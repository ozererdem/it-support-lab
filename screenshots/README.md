# Lab screenshots – it-support-lab

| File | Date | What it proves |
| --- | --- | --- |
| Erdem_lab_01_lockout_4740_DC01.png | 05.12.2026 19:07 | Lockout policy (threshold 5, 15 min) on lab.local; anna.berger locked after 5 bad logons; Event 4740 shows source CL01; account unlocked with Unlock-ADAccount (LockedOut False) |
| Erdem_lab_02_sysvol_netlogon_DC01.png | 05.12.2026 19:08 | net share on DC01: SYSVOL (C:\Windows\SYSVOL\sysvol) and NETLOGON (...\lab.local\SCRIPTS) shared as logon server shares |
| Erdem_lab_03_dcdiag_sysvol_DC01.png | 05.12.2026 19:08 | dcdiag on DC01: passed Connectivity, SysVolCheck, NetLogons |
