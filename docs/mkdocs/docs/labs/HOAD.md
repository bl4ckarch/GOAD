# HOAD

!!! success "Thanks!"
    HOAD (Heist of Active Directory) is a community lab created by [Javier Olmedo](https://github.com/JavierOlmedo). Original project : [https://github.com/JavierOlmedo/HOAD](https://github.com/JavierOlmedo/HOAD)

- A lab inspired by the series *Money Heist* : 4 vms, 2 forests, 2 domains.
- You start outside, without credentials. The goal is domain admin on `mint.local`, and then on `bank.local`.
- `HOAD-Light` only contains `mint.local` (3 vms).

| Machine | IP | Domain | Role | System |
|---|---|---|---|---|
| PRINTROOM (dc01) | `.10` | mint.local | Domain controller | Windows Server 2022 on Ludus, 2019 on the other providers |
| GOLDVAULT (dc02, not in HOAD-Light) | `.11` | bank.local | Domain controller | Windows Server 2025 |
| CONTROLROOM (srv01) | `.21` | mint.local | ADCS, MSSQL and Git server | Windows Server 2022 on Ludus, 2019 on the other providers |
| LOBBY (lx01) | `.31` | mint.local | Web portal | Debian 12 on Ludus, Ubuntu 24.04 on the other providers |

## Main techniques

- AS-REP roasting, kerberoasting, password in a description, password reuse
- MSSQL impersonation, secrets in a git history, vulnerable Gitea
- Linux machine joined to the domain with a privilege escalation
- ACL, constrained delegation, LAPS, gMSA, ADCS ESC1 / ESC4 / ESC8
- Forest trust with SID history

## Status

!!! warning
    The author tested the lab on Ludus. HOAD and HOAD-Light were also installed on VMware Workstation. The other providers have not been deployed yet.

RAM needed : about 15 GB for HOAD, 11 GB for HOAD-Light.

On Ludus the templates `win2022-server-x64-template`, `debian-12-x64-server-template` and, for HOAD only, `win2025-server-x64-tpm-template` must be built (`ludus templates list`).

## Install

`sshpass` is needed on the machine that runs ansible, to connect to LOBBY (already installed on the provisioning vm) :
```bash
sudo apt install sshpass
```

```bash
./goad.sh -t install -l HOAD -p <provider>
# or the light version
./goad.sh -t install -l HOAD-Light -p <provider>
```

The webs are installed with the lab. At the end, check the lab from the goad console (nothing is changed on the machines) :

```
load <instance_id>
provision hoad-verify.yml
```

On VirtualBox and VMware, disable the vagrant user before playing : it is administrator of every machine and its password is known. 
```
load <instance_id>
disable_vagrant
```

Then restart the machines from VirtualBox or VMware, to remove the secrets left in memory. Do not use the `start` and `stop` commands of goad : vagrant can not log in anymore, so they wait until a timeout. Stop the machines from VirtualBox or VMware too.

`enable_vagrant` works on the Windows machines only. On LOBBY use `vagrant ssh <vm_name>` from the `provider` folder of the instance, and then `sudo passwd -u vagrant`.

## Walkthrough (spoilers)

- [hackpuntes.com (EN)](https://hackpuntes.com/posts/labs/hoad/)
- [hackpuntes.com (ES)](https://hackpuntes.com/es/posts/labs/hoad/)

!!! info
    HOAD is a fan project. It is not affiliated with Money Heist / La Casa de Papel, Netflix or Atresmedia.
