# 04_DC01_partC  -  IN DC01 (als LAB\Administrator angemeldet): DHCP, OUs, Testbenutzer
Install-WindowsFeature DHCP -IncludeManagementTools
Add-DhcpServerInDC -DnsName "dc01.lab.local" -IPAddress 10.10.10.10
Add-DhcpServerv4Scope -Name "LAB-Clients" -StartRange 10.10.10.100 -EndRange 10.10.10.150 -SubnetMask 255.255.255.0
Set-DhcpServerv4OptionValue -ScopeId 10.10.10.0 -DnsServer 10.10.10.10 -DnsDomain "lab.local"
# Server-Manager-Hinweis "DHCP-Konfiguration abschliessen" ausblenden
Set-ItemProperty -Path HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12 -Name ConfigurationState -Value 2

# OU-Struktur
New-ADOrganizationalUnit -Name "LAB" -Path "DC=lab,DC=local"
New-ADOrganizationalUnit -Name "Staff"     -Path "OU=LAB,DC=lab,DC=local"
New-ADOrganizationalUnit -Name "Computers" -Path "OU=LAB,DC=lab,DC=local"
New-ADGroup -Name "GG-Staff" -GroupScope Global -Path "OU=Staff,OU=LAB,DC=lab,DC=local"

# Testbenutzer (ein gemeinsames Startkennwort, wird abgefragt)
$pw = Read-Host "Startkennwort fuer Testbenutzer" -AsSecureString
foreach ($u in "anna.berger","max.huber") {
    $g,$s = $u.Split(".")
    New-ADUser -Name "$g $s" -SamAccountName $u -UserPrincipalName "$u@lab.local" `
        -Path "OU=Staff,OU=LAB,DC=lab,DC=local" -AccountPassword $pw -Enabled $true
    Add-ADGroupMember -Identity "GG-Staff" -Members $u
}
# Neue Computer automatisch in OU=Computers statt im Standardcontainer
redircmp "OU=Computers,OU=LAB,DC=lab,DC=local"
Get-ADUser -Filter * -SearchBase "OU=LAB,DC=lab,DC=local" | Format-Table Name, SamAccountName, Enabled
