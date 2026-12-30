# svc_printing: constrained delegation with protocol transition to CIFS on CONTROLROOM
# https://www.thehacker.recipes/ad/movement/kerberos/delegations/constrained#with-protocol-transition
Get-ADUser -Identity "svc_printing" | Set-ADAccountControl -TrustedToAuthForDelegation $true
Set-ADUser -Identity "svc_printing" -Replace @{'msDS-AllowedToDelegateTo'=@('CIFS/controlroom.mint.local','CIFS/controlroom')}
