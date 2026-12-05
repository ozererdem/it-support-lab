# 02_DC01_partA  -  IN DER VM DC01, PowerShell als Administrator (nach Windows-Installation)
# Statische IP + Name. Danach startet die VM neu.
$nic = Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object -First 1
New-NetIPAddress -InterfaceIndex $nic.ifIndex -IPAddress 10.10.10.10 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceIndex $nic.ifIndex -ServerAddresses 127.0.0.1
Rename-Computer -NewName "DC01" -Restart
