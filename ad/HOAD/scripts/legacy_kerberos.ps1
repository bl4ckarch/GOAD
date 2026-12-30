# Legacy Kerberos encryption on a few old accounts (RC4 still allowed next to AES).
# Recent Windows updates stop assuming RC4 for accounts without msDS-SupportedEncryptionTypes,
# so the value is set explicitly and the roasting paths do not depend on the patch level.
# 0x1C = RC4-HMAC (0x4) + AES128 (0x8) + AES256 (0x10)

Import-Module ActiveDirectory

$legacy = @{
    "mint.local" = @("svc_printing", "ariadna.cascales")
    "bank.local" = @("cesar.gandia")
}

$domain = (Get-ADDomain).DNSRoot
foreach ($account in $legacy[$domain]) {
    Set-ADUser -Identity $account -Replace @{ "msDS-SupportedEncryptionTypes" = 0x1C }
}
