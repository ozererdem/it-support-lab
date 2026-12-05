# 03_DC01_partB  -  IN DC01: AD DS + DNS installieren, neue Gesamtstruktur (Forest) lab.local
# Fragt nach dem DSRM-Kennwort (Wiederherstellungsmodus) - merk es dir! VM startet danach neu.
Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools
Install-ADDSForest -DomainName "lab.local" -DomainNetbiosName "LAB" -InstallDns `
    -SafeModeAdministratorPassword (Read-Host "DSRM-Kennwort" -AsSecureString) -Force
