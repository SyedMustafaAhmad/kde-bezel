# Bezel: guide for whoever (or whatever) maintains this

## What this is and why

Bezel is an unofficial KDE Plasma theme designed for Framework computers. The idea comes from the hardware: a neutral
chassis (graphite, silver) with **one coloured part you can swap, the bezel**. Framework's values became rules here:

- **Great first.** Fewer parts, polished. An unthemed part is better than a badly themed one.
- **Nothing glued shut.** Every change is recorded and reversible. Uninstall returns the desktop to how it was.
- **Standard tools.** Use Plasma's own mechanisms; no compiled code, no root, no replaced system files.
- **The user's choices win.** Never overwrite a setting the user made.
- **Works on every screen**, tuned for 3:2 and 16:10 panels at 125 to 200 % scale.

The owner wants: a full package rather than just colours, a one-command install with the instructions at the very top of
the README, and "pick Bezel Dark or Bezel Light in System Settings and everything applies".

Hard limits: no Framework logo, gear or wordmark, and no "Framework" in any id or theme name ("designed for Framework
computers" is fine; see `research/01-*`). Ids `bezel.dark` and `bezel.light` are permanent.

## How it is put together

| Part | Where | Notes |
|---|---|---|
| Design tokens | `src/tokens.json` | the only place for colours, radii, accents |
| Generators | `build/*.py` | `palette` (colour maths), `colors` (schemes, Konsole, Kate), `style` (Plasma Style SVGs), `artwork` (wallpaper, mark), `build` (assembles `dist/`), `pictures` (README images, previews), `site` (GitHub Pages) |
| Panel, splash | `src/look-and-feel/` | the panel script is used by `bezel layout` and by the Global Theme |
| Output | `dist/` | **generated and committed**, so a clone installs without build tools. Never edit by hand |
| Command | `bin/bezel` | POSIX sh: install, sync, accent, layout, undo |
| Tests | `tests/` | `lint.py` (no Plasma needed), `session-test.sh` (inside a Plasma session) |
| Why | `research/` | Plasma internals with source references. `PLAN.md` is the design, `verification/` what was tested |

Three mechanisms, each doing only what it is reliable at:

1. **Global Theme** (`contents/defaults`): a fixed list of keys Plasma applies. Anything else in that file is ignored.
   Keep it to exactly the keys stock Breeze sets, or values stay behind when the user leaves.
2. **Extras** (`extras_on` in `bin/bezel`): what a theme cannot carry. A systemd path unit watches
   `~/.config/kdedefaults/package`, which Plasma rewrites after every theme change, and runs `bezel sync`.
3. **Panel** (`bezel layout`): opt-in, after a snapshot, because Plasma deletes existing panels when a layout is applied.

## Build and check

```bash
pip install shapely resvg-py pillow
```
```bash
python3 build/build.py && python3 build/site.py && python3 tests/lint.py
```

Then run the session test on the oldest and newest supported Plasma (`tests/README.md`). Look at real screenshots before
calling a visual change done: the tests cannot see. Raise `VERSION` for every release; Plasma's updater ignores a theme
whose version did not rise.

A release on GitHub carries a zip named `bezel-VERSION.zip`: one folder with `install.sh`, `bin/bezel`, `dist/`, `LICENSE`,
`LICENSES/`, `CHANGELOG.md`, `VERSION` and a short `README.txt`. Install from the unpacked zip once before publishing. The
website is served from `docs/` on `main`.

## Bringing Bezel to a new Plasma version (6.9, 7.0, ...)

1. **Read what changed.** Announcements on kde.org, then diff these files between the last supported and the new branch of
   invent.kde.org. Each one is the source of truth for something here:

   | File | Decides |
   |---|---|
   | `plasma-workspace/libklookandfeel/klookandfeelmanager.cpp` | which keys a Global Theme may set, what is deleted with it |
   | `plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp` | which files a Global Theme may contain |
   | `plasma-workspace/lookandfeel/org.kde.breeze/contents/defaults` | the key list to mirror in `build.py: defaults()` |
   | `plasma-workspace/kcms/lookandfeel/` | the settings page, light/dark pairing, `plasma-apply-lookandfeel` flags |
   | `plasma-workspace/kcms/colors/colorsapplicator.cpp`, `breeze/colors/` | colour scheme groups and keys |
   | `libplasma/src/desktoptheme/breeze/`, `ksvg/` | element ids of the SVGs in `style.py`; new files worth drawing |
   | `plasma-workspace/wallpapers/image/` | wallpaper selection and SVG rendering |
   | `plasma-workspace/shell/scripting/` | the panel API used in `panel.js` and `SHELL_JS` |
   | `breeze/kdecoration/*.kcfg`, `kwin/src/*.kcfg` | extras keys |

2. **Run the tests on it.** Build a rig for the new version (`research/lab/rig`, `research/lab/visual`; swap the packages)
   and run `tests/session-test.sh` for `fresh`, `custom`, `vendor` and `auto`. A failing line names the key that stopped working.
3. **Look at it.** `tests/scene.sh` in the visual rig, both variants, 100 to 200 %.
4. **Fix in `build/` or `bin/bezel`,** rebuild, retest on the oldest supported version too.
5. **Write it down.** Update the version table below, `MIN` in `bin/bezel` if the floor moves, `CHANGELOG.md`, and add
   what you learned to `research/` with the source file and version it applies to.

Watch in particular: **Union**, KDE's CSS-based style engine (in development in 6.8). If it replaces Breeze, generate a
Union style from the same tokens; it would finally allow custom widget shapes without compiled code. For a **major
version**, expect the binary suffixes (`kwriteconfig6`, `plasma-apply-*`) and the package format to move; they are all in
`bin/bezel` and `build.py: meta()`. Keep the tokens, the artwork and the rules.

| Bezel | Plasma tested | Date |
|---|---|---|
| 0.9.1 | 6.6.7, 6.8.4 | 2027-01-01 |

## Traps that cost time

- `kwriteconfig6 --delete` inside a session hides the lower layer's value instead of revealing it. Use `drop()`.
- `plasma-apply-lookandfeel` switches the user's night schedule off unless `--keep-auto` is given.
- `plasma-apply-colorscheme NAME` does nothing if NAME is already active. Re-apply the Global Theme instead.
- A Plasma Style whose name did not change is not re-read: switch to `default` and back (`refresh()`).
- A running shell caches the theme name, so a theme's default wallpaper appears only at next login. Hence the explicit path.
- Deleting a Global Theme in System Settings also deletes the Plasma Style and wallpaper its `defaults` names. So each
  variant has its own Plasma Style, and the shared wallpaper is named only in the style's `plasmarc`.
- A user's accent colour overrides the scheme's. `drop_accent()` clears it only on request.
- Plasma treats a scheme as dark when the window background's `qGray` is below 192.
- Overridden backgrounds need a twin under `solid/`, and `plasmarc` needs `[AdaptiveTransparency] enabled=true`.
- The Qt D-Bus tool has three names across distributions. Use `busctl`.
- systemd stops a unit after five quick starts unless `StartLimitIntervalSec=0`.
- Variables in `bin/bezel` are global (POSIX sh has no `local`). A helper that reused a loop counter once broke `sync`.
- A busy Plasma shell can take seconds to answer. Limit every wait, and look again at the end of `sync`.

## House rules

Plain English in the README, command output and site: short sentences, no jargon, say what happens. Commit generated files
together with their source. Do not add a dependency, a compiled part or a root step without a strong reason.
