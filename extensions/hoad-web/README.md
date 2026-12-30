# hoad-web

Extension for the HOAD labs (`HOAD` and `HOAD-Light`). It adds no machine: it installs the webs of the lab on the existing machines.

| Machine | Web | Address |
|---|---|---|
| lx01 (LOBBY) | School Trip Visits, the visitor portal of The Mint (Node.js behind nginx) | `http://visits.mint.local/` |
| srv01 (CONTROLROOM) | Mint Git, the internal Git server of The Mint (Windows service) | `http://git.mint.local:3000/` |

The portal source code is in `files/schooltrip`.

Software is downloaded from its official source, in a pinned version, and checked against its SHA-256 (see `data/config.json`).

The webs are installed with the labs by `ansible/hoad-web.yml`, so there is no need to enable this extension.
