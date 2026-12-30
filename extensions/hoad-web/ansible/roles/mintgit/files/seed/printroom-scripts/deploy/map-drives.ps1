# Map the print room shares on the operator consoles
# Run once per console after a reinstall.

$cred = Get-Credential -Message "Print room account"

New-PSDrive -Name "P" -PSProvider FileSystem -Root "\\printroom.mint.local\NETLOGON" -Credential $cred -Persist
Write-Host "Print room drives mapped."
