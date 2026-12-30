# HOAD-Light (Heist of Active Directory)

3 vms, 1 forest, 1 domain : HOAD without `bank.local`. Created by [Javier Olmedo](https://github.com/JavierOlmedo), under GPL-3.0.

- Original project : [https://github.com/JavierOlmedo/HOAD](https://github.com/JavierOlmedo/HOAD). Imported from version 2026.12.4 (commit `dd1e7e8`).
- Documentation : [docs/mkdocs/docs/labs/HOAD.md](../../docs/mkdocs/docs/labs/HOAD.md)

Changes made for GOAD :

- the installation script is replaced by the lists in `playbooks.yml`
- the Ludus router is set by GOAD for every lab
- the Windows images on AWS are looked up by GOAD
- `ansible_port=22` is set on the Linux machine
