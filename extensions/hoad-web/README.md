# hoad-web

Extension for the HOAD labs (`HOAD` and `HOAD-Light`). It adds no machine: it installs the webs of the lab on the existing machines.

| Machine | Web | Address |
|---|---|---|
| lx01 (LOBBY) | School Trip Visits, the visitor portal of The Mint (Node.js behind nginx) | `http://visits.mint.local/` |
| srv01 (CONTROLROOM) | Mint Git, the internal Git server of The Mint (Windows service) | `http://git.mint.local:3000/` |

The portal source code lives in `web/schooltrip` of the HOAD repository. `install.sh` copies it into `files/schooltrip` of this extension.

Software is downloaded from its official source, in a pinned version, and checked against its SHA-256 (see `data/config.json`).

Since HOAD 2026.12.3 the webs install with the lab: `install.sh` adds `hoad-web.yml`, which runs this extension's playbook, at the end of the `HOAD` and `HOAD-Light` playbook lists. You do not need `-e hoad-web` any more.

The extension stays for instances made with an older HOAD: from the GOAD console, `install_extension hoad-web`. It works on every provider (the `providers/` folders only tell GOAD so, because it adds no machine).
