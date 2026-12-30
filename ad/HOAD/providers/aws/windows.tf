"dc01" = {
  name               = "dc01"
  domain             = "mint.local"
  windows_sku        = "2019-Datacenter"
  instance_type      = "t3.medium"
  private_ip_address = "{{ip_range}}.10"
  password           = "r0b1YS-sDenAm_u8eROl"
}
"dc02" = {
  name               = "dc02"
  domain             = "bank.local"
  windows_sku        = "2025-Datacenter"
  instance_type      = "t3.medium"
  private_ip_address = "{{ip_range}}.11"
  password           = "sWzg3Y-EAF1mP_JwjY5F"
}
"srv01" = {
  name               = "srv01"
  domain             = "mint.local"
  windows_sku        = "2019-Datacenter"
  instance_type      = "t3.medium"
  private_ip_address = "{{ip_range}}.21"
  password           = "U5SOLG-zlSfrj_Tn97ow"
}
