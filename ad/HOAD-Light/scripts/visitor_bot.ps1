# School trip visitor bot (alison.parker)
# Every few minutes the visitor tries to open her share on the print room server,
# but the name is mistyped (PRINTROOMM). DNS fails and Windows falls back to LLMNR and NBT-NS.

$taskName = "SchoolTripSync"
$user     = "MINT\alison.parker"
$password = "bellaciao"
$task     = '/c dir \\PRINTROOMM\trip'
$repeat   = (New-TimeSpan -Minutes 3)

# The visitor account needs "Log on as a batch job" to run a stored-password task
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

$action   = New-ScheduledTaskAction -Execute "cmd.exe" -Argument $task
$trigger  = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval $repeat
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -RunOnlyIfNetworkAvailable -DontStopOnIdleEnd

if (Get-ScheduledTask | Where-Object { $_.TaskName -like $taskName }) {
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
}
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -User $user -Password $password -Settings $settings | Out-Null
