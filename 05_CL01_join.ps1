# 05_CL01_join  -  IN DER VM CL01 (Windows 11), PowerShell als Administrator
# CL01 bekommt die IP per DHCP vom DC01. Erst pruefen:
ipconfig /all          # erwartet: 10.10.10.1xx, DNS 10.10.10.10
nslookup lab.local     # muss 10.10.10.10 liefern
# Domaenenbeitritt (fragt nach LAB\Administrator-Kennwort), danach Neustart
Add-Computer -DomainName "lab.local" -NewName "CL01" -Credential "LAB\Administrator" -Restart
