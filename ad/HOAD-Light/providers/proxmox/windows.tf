"dc01" = {
  name               = "DC01"
  desc               = "DC01 - HOAD-Light PRINTROOM - windows server 2019 - {{ip_range}}.10"
  cores              = 2
  memory             = 4096
  clone              = "WinServer2019_x64"
  dns                = "{{ip_range}}.1"
  ip                 = "{{ip_range}}.10/24"
  gateway            = "{{ip_range}}.1"
}
"srv01" = {
  name               = "SRV01"
  desc               = "SRV01 - HOAD-Light CONTROLROOM - windows server 2019 - {{ip_range}}.21"
  cores              = 2
  memory             = 4096
  clone              = "WinServer2019_x64"
  dns                = "{{ip_range}}.1"
  ip                 = "{{ip_range}}.21/24"
  gateway            = "{{ip_range}}.1"
}
