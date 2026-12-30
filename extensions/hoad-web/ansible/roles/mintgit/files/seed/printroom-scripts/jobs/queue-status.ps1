# Show the print queue of the print room
$queue = "C:\printroom\queue"
if (-not (Test-Path $queue)) {
    Write-Host "Queue folder not found."
    exit 0
}
Get-ChildItem $queue -Filter *.json |
    ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json } |
    Sort-Object requestedAt |
    Format-Table series, denomination, sheets, requestedBy, requestedAt -AutoSize
