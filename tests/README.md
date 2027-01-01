# Tests

| File | Needs | Checks |
|---|---|---|
| `lint.py` | Python | `dist/` is fresh; packages are valid; every name a theme refers to exists; text contrast; Plasma Style files are complete |
| `session-test.sh REPO fresh\|custom\|vendor\|auto` | a running Plasma session of a **throwaway user** | install, pick, switch, swap colour, panel on and off, reinstall, leave, uninstall; then compares every setting with the start |
| `booted-test.sh a\|b\|busy` | a booted test system with systemd | that picking a theme alone triggers everything, also across logout, deletion and a busy shell |
| `scene.sh REPO dark\|light [COLOUR] [SCENES]` | the visual rig | takes the pictures for the README, the site and the previews |

`session-test.sh` changes the settings of the account it runs in. Use a test account or the rigs, not your own desktop.

The rigs run a real Plasma without a graphics card:

- Plasma 6.8 (Arch): `research/lab/rig/` builds it, `research/lab/visual/` adds drawing and screenshots
- Plasma 6.6 (Ubuntu 26.04): `research/lab/plasma66/`

Pictures: run `scene.sh` for `dark`, `light`, `wide` and `tall`, put the PNGs into folders of those names, then
`python3 build/pictures.py FOLDER`.
