# Launch a print run on the intaglio presses
# Usage: .\print-run.ps1 -Series 2017 -Denomination 50 -Sheets 1000

param(
    [Parameter(Mandatory = $true)][int]$Series,
    [Parameter(Mandatory = $true)][int]$Denomination,
    [int]$Sheets = 1000
)

$spec = "\\printroom.mint.local\NETLOGON\print\series-$Series\$Denomination.json"
if (-not (Test-Path $spec)) {
    Write-Error "No print specification for series $Series, note $Denomination"
    exit 1
}

$job = [ordered]@{
    series       = $Series
    denomination = $Denomination
    sheets       = $Sheets
    notesPerSheet = 40
    requestedBy  = $env:USERNAME
    requestedAt  = (Get-Date).ToString("s")
}
$job | ConvertTo-Json | Set-Content -Path "C:\printroom\queue\$([guid]::NewGuid()).json"
Write-Host "Print run queued: $Sheets sheets of $Denomination (series $Series)."
