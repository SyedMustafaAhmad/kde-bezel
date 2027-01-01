# Why Bezel is the way it is

Research done before and while building Bezel, kept so that the next person (or assistant) does not have to start over.
Start with [`../CLAUDE.md`](../CLAUDE.md) for how to maintain the theme. Nothing in this folder is installed.

## The short answers

- **Is a Plasma theme a full makeover or just colours?** In between. A Global Theme is a fixed list of looks (colours, icons,
  panel style, cursor, window frame, splash) plus an optional panel script. Animation speed, effects and the like are
  ignored, so Bezel adds a small command that follows the theme you pick.
- **Animation speed?** One setting, live, reversible. **Latency?** Plasma 6.8 has no such setting. **Panels?** Possible, but
  Plasma deletes the existing ones, so Bezel asks you to opt in and keeps a copy.
- **How is Plasma versioned?** Three feature releases a year. 6.6 is the long-term release until February 2029; 6.9 is due
  on 2027-02-23.
- **What is Framework about?** Repairable, upgradeable, open: a neutral chassis and parts you swap. Hence one swappable colour.

## Files

| File | Topic |
|---|---|
| `PLAN.md` | The design, with an "As built" section on top |
| `01-framework-brand-and-design.md` | Framework's principles, look, and what may be used |
| `02-framework-hardware-targets.md` | Every display, scaling, touch, colour |
| `03-plasma-theming-layers.md` | Every themable layer and how they interact |
| `04-global-theme-internals.md` | What a Global Theme can set, from the source |
| `05-beyond-theming-configuration.md` | Settings outside theming, and how to change and undo them |
| `06-distribution-install-versioning.md` | Shipping, installing, versions, the KDE Store, licences |
| `07-wallpapers-and-assets.md` | Wallpaper format and selection |
| `08-prior-art.md` | How other themes and vendors do it |
| `09-style-colors-decorations.md` | File formats: colours, Plasma Style, window frames |
| `10-lab-notes.md`, `lab/` | Hands-on tests and the reusable test systems |
| `verification/` | Second pass: `A` experiments, `B` source cross-check, `C` outside facts, `D` visual rig, `E` booted session, `F` Plasma 6.6, `G` vendor defaults, `review-*` plan reviews |

Everything was checked on 2027-01-01 against Plasma 6.8.4 and partly 6.6.7. Claims carry a tag: [source], [docs], [tested],
[community] or [unverified].

## Corrections

The second pass found these errors in files 01 to 10. Trust this list and `verification/` over them.

| File | Says | Correct |
|---|---|---|
| 03, 05 | SDDM is the usual login screen | Plasma Login Manager is the default on Fedora KDE, Bazzite, Aurora, Arch and new CachyOS installs |
| 03, 05, 10 | examples use `qdbus6` | the name differs (`qdbus6`, `qdbus-qt6`, `qdbus`); use `busctl --user` |
| 04, 05 | the light/dark pair keys are new in 6.5 | the two `Default...LookAndFeel` keys exist since 6.0; only automatic switching is from 6.5 |
| 04 | fonts in a theme are applied | only from 6.8.4; earlier versions ignore them |
| 05 | `kwriteconfig6 --delete` undoes a new key | inside a session it masks the lower layer; run it with `XDG_CONFIG_DIRS=/nonexistent` |
| 05 | `--notify` is enough for animation speed | Qt Widgets apps also need the KGlobalSettings `notifyChange` signal |
| 07 | removing linked files with a theme is optional | it always happens, there is no choice |
| 07 | `kpackagetool6` installs wallpapers correctly | it puts them in the wrong folder; copy them |
| 07, 09 | a Plasma Style's default wallpaper works everywhere | only on 6.8; 6.6 and 6.7 fall back to the stock picture (`verification/F`) |
| 09 | no on-disk cache for style graphics | true from Frameworks 6.31; older ones cache in `~/.cache` |
| 10 | KWin cannot draw without a graphics device | it can with the small shim in `lab/visual/` |
