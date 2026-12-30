# gmsaVault: the vault surveillance gMSA
# - VaultSecurity (cesar.gandia) can read its managed password
# - it is a member of Backup Operators, so it can copy the secrets of GOLDVAULT
Import-Module ActiveDirectory

$gmsa = Get-ADServiceAccount -Identity "gmsaVault"
Set-ADServiceAccount -Identity $gmsa -PrincipalsAllowedToRetrieveManagedPassword @("goldvault$", "VaultSecurity")

$members = Get-ADGroupMember -Identity "Backup Operators" | Select-Object -ExpandProperty SamAccountName
if ($members -notcontains $gmsa.SamAccountName) {
    Add-ADGroupMember -Identity "Backup Operators" -Members $gmsa
}
