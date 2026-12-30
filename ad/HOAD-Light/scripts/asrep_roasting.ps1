# Ariadna Cascales does not need Kerberos pre-authentication (AS-REP roasting)
Get-ADUser -Identity "ariadna.cascales" | Set-ADAccountControl -DoesNotRequirePreAuth:$true
