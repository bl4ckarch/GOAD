# BadSuccessor (CVE-2025-53779) on GOLDVAULT, only when the build is still vulnerable.
# VaultOperators can create dMSA objects in OU=Vault. On a patched build this ACL alone
# no longer leads to Domain Admin, so it is not created and the path stays closed.

Import-Module ActiveDirectory

$cv    = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
$build = [int]$cv.CurrentBuildNumber
$ubr   = [int]$cv.UBR
$fixed = 4851   # first fixed build: 10.0.26100.4851 (NVD, hotpatch; the monthly update is 4946)
$ou    = "OU=Vault,DC=bank,DC=local"
$log   = "C:\setup\hoad_badsuccessor.txt"

New-Item -ItemType Directory -Path "C:\setup" -Force | Out-Null

if ($build -ne 26100 -or $ubr -ge $fixed) {
    "BadSuccessor path CLOSED: build 10.0.$build.$ubr is not vulnerable (fixed in 10.0.26100.$fixed). ACL not created." |
        Tee-Object -FilePath $log
    exit 0
}

# schemaIDGUID of the msDS-DelegatedManagedServiceAccount class (read from the schema)
$schemaNC = (Get-ADRootDSE).schemaNamingContext
$dmsa = Get-ADObject -SearchBase $schemaNC -LDAPFilter "(lDAPDisplayName=msDS-DelegatedManagedServiceAccount)" -Properties schemaIDGUID
if (-not $dmsa) {
    "BadSuccessor path CLOSED: the schema has no dMSA class. ACL not created." | Tee-Object -FilePath $log
    exit 0
}
$dmsaGuid = [guid]$dmsa.schemaIDGUID

$sid = (Get-ADGroup -Identity "VaultOperators").SID
$acl = Get-Acl -Path "AD:$ou"
$exists = $acl.Access | Where-Object {
    $aceSid = $null
    try { $aceSid = $_.IdentityReference.Translate([System.Security.Principal.SecurityIdentifier]) } catch {}
    $aceSid -eq $sid -and
    $_.ObjectType -eq $dmsaGuid -and
    ($_.ActiveDirectoryRights -band [System.DirectoryServices.ActiveDirectoryRights]::CreateChild)
}
if (-not $exists) {
    $rule = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
        $sid,
        [System.DirectoryServices.ActiveDirectoryRights]::CreateChild,
        [System.Security.AccessControl.AccessControlType]::Allow,
        $dmsaGuid,
        [System.DirectoryServices.ActiveDirectorySecurityInheritance]::None
    )
    $acl.AddAccessRule($rule)
    Set-Acl -Path "AD:$ou" -AclObject $acl
}

"BadSuccessor path OPEN: build 10.0.$build.$ubr, VaultOperators can create dMSA objects in $ou." |
    Tee-Object -FilePath $log
