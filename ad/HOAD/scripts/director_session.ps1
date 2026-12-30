# The Director's session on CONTROLROOM (arturo.roman)
# A long-running task keeps a logon session of Arturo open, so his credentials stay in LSASS.
# It starts at boot and is relaunched every 5 minutes if it ever stops.

$taskName = "DirectorDailyReport"
$user     = "MINT\arturo.roman"
$password = "VOyeWN-MBq7pt_rVZG3I"
$command  = 'while ($true) { Get-ChildItem \\printroom.mint.local\NETLOGON | Out-Null; Start-Sleep -Seconds 300 }'

# Arturo needs "Log on as a batch job" to run a stored-password task
function Grant-BatchLogon([string]$Account) {
    $sid = (New-Object System.Security.Principal.NTAccount($Account)).Translate([System.Security.Principal.SecurityIdentifier]).Value
    $export = Join-Path $env:TEMP "hoad_rights_export.inf"
    $import = Join-Path $env:TEMP "hoad_rights_import.inf"
    $db     = Join-Path $env:TEMP "hoad_rights.sdb"
    secedit /export /cfg $export /areas USER_RIGHTS | Out-Null
    $line = Get-Content $export | Where-Object { $_ -like "SeBatchLogonRight*" }
    $current = ""
    if ($line) { $current = ($line -split "=", 2)[1].Trim() }
    if ($current -match [regex]::Escape("*$sid")) { return }
    $value = if ($current) { "$current,*$sid" } else { "*$sid" }
    $inf = @"
[Unicode]
Unicode=yes
[Version]
signature="`$CHICAGO`$"
Revision=1
[Privilege Rights]
SeBatchLogonRight = $value
"@
    Set-Content -Path $import -Value $inf -Encoding Unicode
    secedit /configure /db $db /cfg $import /areas USER_RIGHTS | Out-Null
    Remove-Item $export, $import, $db -Force -ErrorAction SilentlyContinue
}

Grant-BatchLogon $user

$action   = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -Command `"$command`""
$triggers = @(
    (New-ScheduledTaskTrigger -AtStartup),
    (New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5))
)
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -DontStopOnIdleEnd -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Seconds 0)

if (Get-ScheduledTask | Where-Object { $_.TaskName -like $taskName }) {
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
}
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $triggers -User $user -Password $password -Settings $settings | Out-Null
Start-ScheduledTask -TaskName $taskName
