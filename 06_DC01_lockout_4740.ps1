# 06_DC01_lockout_4740  -  IN DC01, NACHDEM du auf CL01 5x ein falsches Kennwort fuer anna.berger eingegeben hast
Get-ADUser anna.berger -Properties LockedOut, BadLogonCount | Format-List Name, LockedOut, BadLogonCount
Search-ADAccount -LockedOut | Format-Table Name, SamAccountName

# Ereignis 4740 = "A user account was locked out" (Security-Log am DC)
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 5 |
    ForEach-Object { [pscustomobject]@{
        Zeit    = $_.TimeCreated
        Konto   = $_.Properties[0].Value
        Quelle  = $_.Properties[1].Value   # Caller Computer Name -> hier: CL01
    } } | Format-Table -AutoSize

# Entsperren (wie im Ticket)
Unlock-ADAccount -Identity anna.berger
