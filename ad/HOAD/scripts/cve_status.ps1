# HOAD: which Windows CVE paths are still open on this machine?
# The main attack chain only uses misconfigurations that survive patching.
# Windows CVEs are optional extra paths: this script compares the OS build with the
# first fixed build and writes the result to C:\setup\hoad_cve_status.txt.
#
# Builds: "affected up to (excluding)" of each CVE in NVD, checked on 2026-12-22. When Microsoft
# also shipped a hotpatch, NVD gives its build, which is lower than the monthly update's.

$cv    = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
$build = [int]$cv.CurrentBuildNumber
$ubr   = [int]$cv.UBR
$name  = $env:COMPUTERNAME

# Build 17763 = Windows Server 2019 (every provider but Ludus), 20348 = 2022, 26100 = 2025
$checks = @(
    @{ Cve = "CVE-2025-53779"; Title = "BadSuccessor (dMSA abuse)";                Build = 26100; Fixed = 4851 },
    @{ Cve = "CVE-2025-33073"; Title = "NTLM reflection over SMB";                 Build = 17763; Fixed = 7434 },
    @{ Cve = "CVE-2025-33073"; Title = "NTLM reflection over SMB";                 Build = 20348; Fixed = 3745 },
    @{ Cve = "CVE-2025-33073"; Title = "NTLM reflection over SMB";                 Build = 26100; Fixed = 4270 },
    @{ Cve = "CVE-2024-49019"; Title = "ESC15 (EKUwu, v1 templates)";              Build = 17763; Fixed = 6532 },
    @{ Cve = "CVE-2024-49019"; Title = "ESC15 (EKUwu, v1 templates)";              Build = 20348; Fixed = 2849 },
    @{ Cve = "CVE-2024-49019"; Title = "ESC15 (EKUwu, v1 templates)";              Build = 26100; Fixed = 2314 },
    @{ Cve = "CVE-2026-70229"; Title = "AD DS incorrect authorization (RCE)";      Build = 17763; Fixed = 9376 },
    @{ Cve = "CVE-2026-70229"; Title = "AD DS incorrect authorization (RCE)";      Build = 20348; Fixed = 5761 },
    @{ Cve = "CVE-2026-70229"; Title = "AD DS incorrect authorization (RCE)";      Build = 26100; Fixed = 33650 }
)

$lines = @()
$lines += "HOAD CVE status for $name"
$lines += "OS build 10.0.$build.$ubr, checked $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
$lines += ""
$relevant = $checks | Where-Object { $_.Build -eq $build }
if (-not $relevant) {
    $lines += "No known build data for this OS. Nothing to report."
}
foreach ($c in $relevant) {
    $state = if ($ubr -lt $c.Fixed) { "OPEN   " } else { "patched" }
    $lines += "[$state] $($c.Cve)  $($c.Title)  (fixed in 10.0.$($c.Build).$($c.Fixed), source: NVD)"
}

New-Item -ItemType Directory -Path "C:\setup" -Force | Out-Null
$lines | Set-Content -Path "C:\setup\hoad_cve_status.txt" -Encoding UTF8
$lines | Write-Output
