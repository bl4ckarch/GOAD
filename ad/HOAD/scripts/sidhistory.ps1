# The Bank accepts SID history from users of The Mint across the forest trust
# (trusting forest: bank.local, trusted forest: mint.local)
netdom trust bank.local /d:mint.local /enablesidhistory:yes
