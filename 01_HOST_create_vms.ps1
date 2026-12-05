# 01_HOST_create_vms.ps1  -  Hyper-V host (Windows 11 Pro), PowerShell als Administrator
# Prompt muss sein:  PS C:\Windows\system32>
# Erstellt den internen Switch "LAB-LAN" (Host-vNIC 10.10.10.1, physische Netzwerkkarte bleibt unveraendert)
# und die VMs DC01 (Windows Server 2025) und CL01 (Windows 11 Enterprise).
# Stand: 05.12.2026 - so im Lab tatsaechlich verwendet.

# >>> Pfade zu den ISOs anpassen <<<
$ServerIso = "$env:USERPROFILE\Downloads\SERVER_EVAL_x64FRE_en-us.iso"
$ClientIso = "$env:USERPROFILE\Downloads\CLIENTENTERPRISEEVAL_OEMRET_x64FRE_en-us.iso"
$VmRoot    = "C:\ProgramData\Microsoft\Windows\Hyper-V"

# Interner Switch: VMs + Host sehen sich, kein Zugriff aufs Heimnetz
if (-not (Get-VMSwitch -Name "LAB-LAN" -ErrorAction SilentlyContinue)) {
    New-VMSwitch -Name "LAB-LAN" -SwitchType Internal
    $hostNic = Get-NetAdapter | Where-Object Name -like "*LAB-LAN*"
    New-NetIPAddress -InterfaceIndex $hostNic.ifIndex -IPAddress 10.10.10.1 -PrefixLength 24
}

function New-LabVM($Name, $Iso, $RamGB, $DiskGB, [switch]$Tpm) {
    New-VM -Name $Name -Generation 2 -MemoryStartupBytes ($RamGB*1GB) `
        -NewVHDPath "$VmRoot\$Name\$Name.vhdx" -NewVHDSizeBytes ($DiskGB*1GB) `
        -SwitchName "LAB-LAN" | Out-Null
    Set-VMProcessor -VMName $Name -Count 2
    Set-VM -VMName $Name -AutomaticCheckpointsEnabled $false
    Add-VMDvdDrive -VMName $Name -Path $Iso
    Set-VMFirmware -VMName $Name -FirstBootDevice (Get-VMDvdDrive -VMName $Name)
    if ($Tpm) {   # Windows 11 braucht TPM
        Set-VMKeyProtector -VMName $Name -NewLocalKeyProtector
        Enable-VMTPM -VMName $Name
    }
    Write-Host "VM $Name erstellt." -ForegroundColor Green
}

New-LabVM -Name "DC01" -Iso $ServerIso -RamGB 4 -DiskGB 60
New-LabVM -Name "CL01" -Iso $ClientIso -RamGB 4 -DiskGB 64 -Tpm

# Lab-Erfahrung: CL01 bootete erst mit deaktiviertem Secure Boot vom ISO
Set-VMFirmware CL01 -EnableSecureBoot Off

Get-VM DC01, CL01 | Format-Table Name, State, MemoryStartup
# Starten:  Start-VM CL01; vmconnect.exe localhost CL01
# "Press any key to boot from CD or DVD" erscheint nur kurz -> sofort eine Taste druecken,
# sonst landet die VM im PXE-Boot ("Start PXE over IPv4").
