# GOAD open issue triage

Snapshot: 122 open issues on Orange-Cyberdefense/GOAD, checked against `upstream/main` at `74af01e` on 2026-12-29.

**Verdicts**

- `solvable-here`: a code, config or docs change in this repo fixes it.
- `not-applicable`: already fixed on `main`, caused by the reporter's environment, a usage question, or a feature request.
- `needs-info`: the cause can't be established from the report and the code.

**Evidence**

- `reproduced`: the fault was triggered locally, without building a lab.
- `code`: the fault is visible in the source, but was not triggered.
- `unverified`: plausible fix, but confirming it needs VMs, Windows, VMware or a cloud account. These PRs should be drafts.

No lab was built for this triage. `./goad.sh -t check -l GOAD-Light -p virtualbox` passes on clean `upstream/main`.

## Status after the second pass

The fork's `main` matches upstream `74af01e` plus six upstream PRs: 513 (#510), 514 (#493), 533 (#534), 459 (#352), 535 (#444) and 518 (no issue).

Not merged:

- Upstream PR 531 (#521) removes the WinRM memory fix added by upstream PR 524.
- Upstream PR 473 (#472) pins AWS image IDs again, and they expire.

Pull requests on the fork:

| Issue | Fork PR | State |
|---|---|---|
| #510 | 1 | ready for review |
| #496 | 2 | ready for review |
| #495 | 3 | ready for review |
| #379 | 4 | ready for review |
| #534 | 5 | ready for review |
| #355 | 6 | ready for review |
| #479 | 7 | ready for review |
| #472 | 9 | draft, needs a real deployment |
| #404 | 10 | draft, needs a real deployment |
| #494 | 11 | draft, needs a real deployment |
| #218 | 12 | draft, needs a real deployment |
| #466 | 13 | draft, needs a real deployment |
| #334 | 14 | draft, needs a real deployment |
| #63 | 15 | draft, needs a real deployment |
| #433 | 16 | ready for review |
| #392 | 17 | ready for review |
| #13 | 18 | ready for review |
| #446 | 19 | ready for review |
| none (AWS extensions rejected by Terraform) | 8 | ready for review |

Fixed by the merged upstream PRs alone: #493, #352 and #444 (not tested on VMware).

The `needs-info` issues were not changed by this pass.

The pinned ansible-core 2.18 officially supports Python 3.11 to 3.13. Ansible 2.21 rejects the text conditions GOAD uses, such as `two_adapters`, so moving to it needs separate work and a lab run.

## Solvable here: original plan

### A. Install blockers and Python environment

| Issue | Summary | Evidence | Files | Planned fix | Upstream PR |
|---|---|---|---|---|---|
| #510 | First run crashes on Python 3.14 while creating `~/.goad/goad.ini` | reproduced | `goad/config.py` | Write the file with `delimiters=("=",)`. Also build it before opening the file: today the crash leaves a truncated `goad.ini`, and the next run accepts it with almost every setting missing. | #513 (first part only) |
| #446 | Guacamole role `geerlingguy.mysql` not found after install | code | `goad.sh` | The role is already in the requirements, but `goad.sh` ignores pip and ansible-galaxy failures and never retries once the venv folder exists. Stop on failure and retry an incomplete install on the next run. | none |
| #496 | `'NoneType' object has no attribute 'install'` when `workspace/` is missing | code | `goad/instance.py`, `goad.py` | Create `workspace/` if missing, log the real error, and stop when instance creation fails. | none |
| #495 | WSL: Ansible ignores `ansible.cfg` in a world-writable folder, so roles are not found | reproduced | `goad/command/cmd.py` | Set `ANSIBLE_CONFIG` to the playbook folder's `ansible.cfg` when it exists. Also covers #478 and #501. | none |
| #379 | `-a` fails with "expected one argument" | reproduced | `goad.py` | Make `-a` a flag (`store_true`) and adjust the `is not None` test. Maintainer confirmed the bug. | none |
| #493 | Windows: `is_in_path() takes 2 positional arguments but 3 were given` | code | `goad/command/windows.py` | Add the `show_log` parameter the base class has. | #514, #509 |
| #534 | Windows: 64-bit VMware Workstation not detected | code | `goad/command/windows.py`, `goad/command/wsl.py` | Check both Program Files folders. WSL has the same hardcoded path. | #533 (Windows only) |

### B. Extensions and provisioning

| Issue | Summary | Evidence | Files | Planned fix | Upstream PR |
|---|---|---|---|---|---|
| #355 | ELK: Ansible uses SSH on port 5985 | reproduced (variable precedence) | `extensions/{elk,wazuh,guacamole,lx01}/inventory`, `ad/DRACARYS/providers/*/inventory` | Set `ansible_port=22` on Linux hosts, so uncommenting `ansible_port=5985` in `globalsettings.ini` no longer applies to them. Also covers #356. | none |
| #352 | Wazuh extension fails on the provisioning VM: `sshpass` missing | code | `scripts/setup_local_jumpbox.sh` | Install `sshpass`, as the AWS, Azure and Proxmox scripts do. | #459 |
| #494 | LAPS: `Invalid type PSObject, mayContain` | unverified | `ansible/roles/laps/dc/library/win_ad_object.ps1` | Cast each entry to string in the module. Also covers #449, where a user confirms this fix. | none |
| #218 | `DnsServer` module missing on DC02 | unverified | `ansible/roles/child_domain/tasks/main.yml` | Ensure the DNS feature is installed, as `domain_controller` does, and fail when the promotion fails. Today a failed promotion can go unnoticed until SRV02 fails to join. Also covers the `dnscmd` failure in #362. | none |
| #479 | VirtualBox: `Could not rename the directory` when grouping VMs | reproduced | `template/provider/virtualbox/Vagrantfile`, `goad/instance.py` | All instances share the `/GOAD` group, so a leftover folder blocks the next build. Use one group per instance. | none |
| #444 | VMware on Windows: hangs at `fix_ip.ps1` | unverified | `vagrant/fix_ip.ps1` | Apply the IP change outside the WinRM session it interrupts. Needs a VMware tester. | #535 |
| #466 | SCCM: cannot convert `logonFlags` | unverified | `ansible/roles/sccm/config/boundary/tasks/main.yml` | Drop the empty `logon_flags=`. The pinned ansible-core 2.18.0 appears to accept it, so this probably affects other versions. | none |
| #334 | SCCM on AWS/Azure: WSUS login failed for `goadmin` | unverified | `ad/SCCM/data/config.json` | Add `SCCMLAB\goadmin` to the SQL sysadmins. | none |
| #472 | AWS: Windows AMIs no longer exist | unverified | `ad/*/providers/aws/windows.tf`, `extensions/*/providers/aws/windows.tf`, `template/provider/aws/` | Look up the latest Amazon AMI by name instead of pinning IDs that expire. Also covers #364. Needs an AWS tester. | #473 (pins new IDs) |

### C. Low priority and docs

| Issue | Summary | Evidence | Files | Planned fix | Upstream PR |
|---|---|---|---|---|---|
| #404 | Proxmox: `start` and `stop` act on every VM in the pool | code | `goad/provider/terraform/proxmox.py` | Limit both to the VMs of the instance. Needs a Proxmox tester. | none |
| #63 | PowerShellGet install needs `-SkipPublisherCheck` | unverified | `ansible/roles/common/tasks/main.yml` | Add the switch. This role runs on every provider. | none |
| #433 | Docs: how to log in to ELK and Wazuh | code | `docs/mkdocs/docs/extensions/{elk,wazuh}.md` | Document the Wazuh URL and where its password is stored, and that Kibana has no login. | none |
| #392 | Docs: json gem conflict when installing Vagrant plugins | code | `docs/mkdocs/docs/troobleshoot.md` | Add the reporter's solution. | none |
| #13 | Docs: macOS `fork()` crash | code | `docs/mkdocs/docs/troobleshoot.md` | Document `OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES`. | none |

### Covered by another branch

| Issue | Summary | Verdict | Covered by |
|---|---|---|---|
| #501 | Guacamole: `linux/tomcat` role not found on WSL | solvable-here | #495: the role exists in `ansible/roles`; likely the same ignored config |
| #478 | WSL: `common` role not found for WS01 | solvable-here | #495 |
| #449 | LAPS attributes fail | solvable-here | #494 |
| #364 | AWS: hardcoded AMI IDs invalid | solvable-here | #472 |
| #362 | SRV02 fails to join after `dnscmd` error on DC02 | solvable-here | #218 (the `dnscmd` part) |
| #356 | Wazuh: SSH on port 5985 | solvable-here | #355 |

## Not applicable

### Already fixed on main

| Issue | Summary | Why |
|---|---|---|
| #527 | SSMS install hangs on SRV02 | #524 pins SSMS 18, merged after this report |
| #525 | SSMS install hangs on GOAD-Light | #524 |
| #522 | SQL Server 2019 installer 404 | #524; the new URL responds |
| #521 | SQL Server 2019 installer hangs | #524 changes the installer URL and memory quota, tested by its author on VirtualBox. #531 is a fallback if it still hangs. |
| #448 | SQL Server install fails | Same role, reworked by #524; retest before reopening |
| #447 | `win_domain` replaced | Still provided by the pinned ansible.windows 2.5.0 |
| #423 | WS01 on Ludus wants a 21H2 template | Now uses 22H2 |
| #411 | Azure: deprecated Windows version | Now `latest` |
| #406 | Azure: deprecated image | Now `latest` |
| #273 | `_AnsiblePathHookFinder` error | Old Ansible on Python 3.12; `requirements_311.yml` handles this |
| #255 | VMware setup over headless SSH | GUI option is now commented out |
| #112 | Add a Linux machine to the domain | `lx01` extension exists |

### Environment

| Issue | Summary | Why |
|---|---|---|
| #523 | Ludus Debian 11 router fails | Ludus template, not GOAD |
| #500 | Permission denied on vagrant-utility certificate | Windows file permissions |
| #497 | VMware routing and WinRM 5986 guide | Host routing; troubleshooting notes |
| #469 | VMware vmnet conflict | Range clashes with VirtualBox; answered by the maintainer |
| #457 | NuGet provider not found | Expired Microsoft certificate, or VMs without DNS |
| #432 | Vagrant box URL redirect blocked | Company firewall; the box still downloads |
| #368 | Ludus error 500 | Proxmox certificate or slow host |
| #361 | Vagrant download error 429 | Vagrant Cloud rate limit |
| #357 | PowerShell Gallery unavailable | Network access from the VMs |
| #346 | `vmware_desktop` provider not found | Missing Vagrant plugin |
| #341 | Ludus async timeout | Wrong API address or a Ludus bug fixed there |
| #338 | ESXi guest operations not ready | VMware Tools version on the host |
| #322 | SRV02 fails to join (WSL, Windows 11) | DNS on the host's adapters, per the maintainer |
| #315 | Gathering facts takes days | VirtualBox on top of Hyper-V |
| #310 | PowerShellGet task fails | VMs without internet access |
| #260 | `xDnsServer` module not found | VMs without internet access or DNS |
| #177 | Proxmox provisioning errors | pfSense DNS rules |

### Questions, walkthroughs and notes

| Issue | Summary | Why |
|---|---|---|
| #532 | HOAD community lab | Announcement |
| #424 | How to duplicate WS01 | Question |
| #416 | How to run a single task | Question |
| #412 | No LLMNR traffic in Azure | Azure does not support multicast |
| #391 | `vagrant up` in the provider folder fails | Unsupported; use `goad.py` |
| #389 | ESC8 Kerberos relay steps | External walkthrough |
| #382 | ESXi credentials location | Solved by the reporter |
| #381 | Antivirus updates over time | Expected Windows behaviour |
| #353 | "A box must be specified" | Same as #391; solved by the reporter |
| #339 | Run playbooks on exported VMs | Question |
| #316 | Proxmox guide part 3 | External blog post, written for v2 |
| #295 | Unconstrained delegation coercion | Walkthrough help |
| #280 | `No module named 'rich'` on Windows | Dependencies not installed; thread moved to other problems |
| #269 | Workstation cannot request a certificate | Custom machine |
| #231 | Common setup errors | v2 walkthrough |

### Feature requests

| Issue | Summary | Why |
|---|---|---|
| #511 | Configure VMnet natively | Feature |
| #428 | ELK on Proxmox | Feature |
| #426 | Extensions on ESXi | Feature, upstream PR #443 |
| #419 | QEMU/KVM support | Feature, upstream PR #475 |
| #408 | Elastic Security with EDR | Feature |
| #407 | Choose the lab install folder | Feature |
| #405 | Default config as a file | Feature |
| #395 | Combined SCCM and GOAD lab | Feature |
| #385 | Hyper-V support | Feature, upstream PR #517 |
| #363 | List of community labs | Feature |
| #351 | XCP-ng support | Feature |
| #237 | Libvirt support | Feature, upstream PR #475 |
| #15 | Velociraptor in ELK | Feature, related upstream PR #491 |

## Needs info

| Issue | Summary | What is missing |
|---|---|---|
| #536 | VirtualBox network config and outdated Wazuh agents | No logs. The pinned Wazuh 4.8.2 files still download. |
| #492 | Stuck at WinRM negotiate (nested VirtualBox) | Console state of DC01; result outside nested virtualization |
| #465 | ADCS revocation server offline | Whether it happens on a fresh lab |
| #463 | Wazuh agent not downloaded on SRV01 | Error text; the URL responds |
| #458 | Provisioning VM private key not found | Logs; Vagrant box version |
| #450 | Provisioning VM stops responding | Host resources, VM logs |
| #437 | Duplicate SIDs break domain join (Proxmox, Ludus) | Which template build causes it; the proposed sysprep step is risky |
| #434 | Provisioning VM SSH authentication failure | Whether it persists with the box now pinned for VMware |
| #418 | Proxmox: `admin_password` fails | Error is only a screenshot |
| #417 | Exchange setup crashes | Whether a rerun succeeds |
| #415 | ADCS error | Error is only a screenshot |
| #413 | No `private_key` (VMware on Windows) | Same as #434 |
| #402 | VMX file not found in box | Box name and version |
| #401 | Provisioning SSH key not found | Same as #434 |
| #400 | Forest install exits with 54 | Error is only a screenshot |
| #394 | DC blue screen 0xc00002e2 | Cause unknown, random |
| #388 | Provisioning VM closes SSH | Logs; a static host IP fixed it for one user |
| #387 | Stuck at WinRM negotiate (nested VirtualBox) | Same as #492 |
| #383 | ESXi adapter gets no static IP | Whether a rerun fixes it |
| #370 | DC01 stuck at loading | Host details |
| #369 | `ActiveDirectoryDSC` not found, then SRV02 cannot join | Likely VM DNS; needs logs |
| #367 | `vagrant-vmware-utility` reported missing | Output of `systemctl status vagrant-vmware-utility` |
| #365 | Global catalog record missing for the child domain | Whether it happens on a fresh lab |
| #343 | VirtualBox box file not found | Which box; the current ones are listed on Vagrant Cloud |
| #336 | VMware forwards ports to the wrong adapter | Random; likely in the Vagrant VMware plugin |
| #314 | Anonymous SAMRPC no longer works on Azure | Maintainer decision on lab content |
| #313 | Provisioning VM SSH timeouts | Several different causes in one thread |
| #311 | ELK: SSH connection fails | Whether `sshpass` was installed |
| #305 | SRV02 cannot join | DC02 promotion logs; #218 would make this failure visible |
| #292 | WSL: permissions on the Vagrant key | Maintainer wants to automate it; needs a WSL tester |
| #284 | NHA does not restart after disabling the vagrant user | Design decision: Vagrant needs a login to detect boot |
| #278 | SRV02 and SRV03 cannot join | DC logs; see #305 |
| #271 | Trust task: failed to become Administrator | Cause unknown; a rebuild fixed it for some |
| #259 | NHA: SQL Server does not start | Whether it persists after #524 |
| #223 | Defender sample setting fails | Whether it still happens |
| #213 | SRV02 cannot join | Several causes; see #437 and #305 |
| #202 | WinRM timeout on the first VM | Same as #492 |
| #98 | WinRM HTTPS unreachable | Several different causes in one thread |

## Found during triage, no issue filed

- `box[:forwarded_port] do` in the Vagrant templates is missing `.each`, so explicit port forwards are never applied (reproduced in Ruby). Adding `.each` alone would give every Linux VM host port 2210, so it also needs `auto_correct`. Upstream PR #488 covers part of this.
- `check_vagrant_plugin` returns `None` for a missing optional plugin, so the VirtualBox check counts as failed. Nothing uses that result today. Fixed by upstream PR 518, now merged in the fork.
- `-d proxmox` has no effect: `goad/config.py` sets `proxmox_enabled_enabled`.

## Local VirtualBox edits

Saved on the local branch `wip/local-virtualbox-edits`. They match no open issue:

- **DRACARYS:** RAM lowered from 3000 to 2000 MB (Windows) and 1000 MB (Linux). A host-specific choice.
- **GOAD-Light:**
  - Uses the `jborean93/WindowsServer2019` box, without a version, and 2000 MB for DC01.
  - Comments out DC02 and SRV02, which breaks the lab for anyone else.
  - Adds a second `Vagrant.configure` block. GOAD inserts this file into a template that already defines the VMs, so the block is redundant.
