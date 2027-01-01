# Verification A: rig experiments

Verified against: Plasma 6.8.4 · Checked: 2027-01-01

Method: every run below was made in the Arch chroot rig of `../10-lab-notes.md` (plasma-workspace 6.8.4-1, kwin 6.8.4-3, KConfig 6.33.0, Qt 6.12.1), as the unprivileged user `lab`, with a fresh `HOME` per experiment and `XDG_CONFIG_DIRS=$HOME/.config/kdedefaults:/etc/xdg` as `startplasma` sets it. "Offscreen" means `QT_QPA_PLATFORM=offscreen` on a private session bus; "session" means `kwin_wayland --virtual` + `plasmashell` (+ `kded6` where stated) through `lab/rig/session.sh`. KWin cannot composite on this host, so nothing below is a statement about pixels.
Scripts and trimmed outputs: `../lab/v2/` (`mkfix.sh` builds the fixtures: Global Themes `org.example.bezelv2.dark` / `.light`, colour schemes `BezelV2Dark` / `BezelV2Light` = Breeze with the accent replaced by orange 255,120,0, Plasma Style `bezelv2`, wallpaper package `BezelV2`). Source paths are relative to the KDE checkout (plasma repositories on branch Plasma/6.8, frameworks on master). Where the branch differs from the 6.8.4 tag this is said explicitly.
Status while this file is being written: sections appear as each experiment finishes; an experiment without a section has not been run yet.

## Verdicts

| id | claim | verdict | evidence |
|---|---|---|---|
| 1a | A user's existing accent colour overrides the accent designed into a Global Theme's colour scheme | CONFIRMED | `lab/v2/results/x1-accent.txt` 1b, 1e: with `kdeglobals [General] AccentColor` present, `plasma-apply-lookandfeel -a` wrote the user's colour into every `DecorationFocus`, `DecorationHover`, `ForegroundActive`, `ForegroundLink` and a derived `[Colors:Selection] BackgroundNormal`; the scheme's orange appeared nowhere. Cause: kcms/colors/colorsapplicator.cpp:127-137, called from libklookandfeel/klookandfeelmanager.cpp:220 |
| 1b | Deleting `AccentColor` (and `accentColorFromWallpaper`) before applying the theme makes the designed accent show | CONFIRMED | x1-accent.txt 1c, 1e; live with kded6 + plasmashell in `x1-live.txt`. `LastUsedCustomAccentColor` has no effect on the result and can stay |
| 1c | `plasma-apply-colorscheme NAME` can be used to refresh the colours after clearing the accent | REFUTED | x1-accent.txt 1b: "The requested theme "BezelV2Dark" is already set…", exit 0, nothing rewritten (plasma-apply-colorscheme.cpp:78-80). Re-running `plasma-apply-lookandfeel -a ID` is what rewrites the colours |
| 1d | `plasma-apply-colorscheme --accent-color` persists the accent as a setting | REFUTED for 6.8.4, true from the next 6.8 release | 6.8.4 binary: colours tinted, no `AccentColor`, no `LastUsedCustomAccentColor`, `accentColorFromWallpaper` left as it was (x1-accent.txt 1a, 1f). The four lines that persist the keys were added to branch Plasma/6.8 on 2026-12-16 (commit 6a53e64c), after tag v6.8.4 |
| 1e | With accent-from-wallpaper on, a later wallpaper colour event re-tints the theme; with the key cleared it is ignored | CONFIRMED (event simulated) | x1-live.txt: `setAccentColor` on `org.kde.plasmashell.accentColor` rewrote `AccentColor` and all accent roles while the key was `true`, and did nothing after the key was deleted (accentColorService.cpp:36-37). A real wallpaper-derived colour could not be produced headless |

## 1. Accent colour versus a theme

Scripts: `lab/v2/x1-accent.sh` (offscreen), `lab/v2/x1-live.sh` (session with `kded6`). Outputs: `lab/v2/results/x1-accent.txt`, `x1-live.txt`.

**Mechanism (source).** `KLookAndFeelManager::setColors()` calls `applyScheme(colorFile, kdeglobals, Notify)` without an accent argument (libklookandfeel/klookandfeelmanager.cpp:210-230). `applyScheme()` then reads `kdeglobals [General] AccentColor` through the normal config cascade and treats it as an accent when the key exists and is not transparent (kcms/colors/colorsapplicator.cpp:127-137). With an accent it overwrites `ForegroundActive`, `ForegroundLink`, `DecorationFocus`, `DecorationHover` in all seven colour sets and derives `[Colors:Selection] BackgroundNormal/BackgroundAlternate/ForegroundNormal/ForegroundInactive` and `[Colors:Button] BackgroundAlternate` (colorsapplicator.cpp:178-245). The Global Theme never touches the three accent keys themselves.

**Results (all tested, theme scheme accent = 255,120,0, dark).**

| Profile before `plasma-apply-lookandfeel -a org.example.bezelv2.dark` | `[Colors:View] DecorationFocus` | `[Colors:Selection] BackgroundNormal` | `[Colors:View] ForegroundLink` | Accent keys afterwards |
|---|---|---|---|---|
| no accent keys | 255,120,0 | 255,120,0 | 255,170,90 | none |
| `AccentColor=146,110,228`, `LastUsedCustomAccentColor=146,110,228` | **146,110,228** | **108,83,166** | **146,110,228** | unchanged |
| the same, `AccentColor` deleted first | 255,120,0 | 255,120,0 | 255,170,90 | `LastUsedCustomAccentColor` still there, harmless |
| `accentColorFromWallpaper=true`, `AccentColor=34,139,34` | **34,139,34** | **29,103,31** | **57,233,57** | unchanged |
| the same, both keys deleted first | 255,120,0 | 255,120,0 | 255,170,90 | none |
| `AccentColor=0,0,0,0` (transparent) | 255,120,0 | 255,120,0 | 255,170,90 | key kept |
| `AccentColor=` (empty value) | **`invalid`** | 5,6,7 | 0,0,0 | broken colours: never write an empty value |

Further observations:
- After the theme is applied, deleting `AccentColor` and running `plasma-apply-colorscheme BezelV2Dark` changes nothing: the tool prints "already set" and exits 0. Running `plasma-apply-lookandfeel -a ID` again rewrites all colour groups from the scheme file.
- Live session (`kded6` module `plasma_accentcolor_service` loaded, `org.kde.plasmashell.accentColor` on the bus): calling `setAccentColor(0xffc05a1a)`, which is the call plasmashell makes when a wallpaper colour arrives (shell/desktopview.cpp:579-586), rewrote `AccentColor=192,90,26` and re-tinted everything while `accentColorFromWallpaper=true`. After `kwriteconfig6 … --key accentColorFromWallpaper --delete --notify` and a re-apply, the same call was ignored and the colours stayed orange. plasmashell watches that key through KConfigWatcher (shell/shellcorona.cpp:1823-1831), which is why `--notify` matters. GTK followed: `gtk-3.0/colors.css` had `theme_selected_bg_color_breeze #ff7800`.
- Not tested: a real wallpaper-derived colour. In the headless session `org.kde.PlasmaShell.color` returned 0 and no colour event arrived after `plasma-apply-wallpaperimage` (no rendering).

**What `plasma-apply-colorscheme --accent-color` persists.** On 6.8.4: nothing but the tinted colour groups. No `AccentColor`, no `LastUsedCustomAccentColor`; an existing `accentColorFromWallpaper=true` stays `true`; an rgb triple (`34,139,34`) is rejected ("Invalid accent color", exit 255), hex and SVG names are accepted. The next plain scheme change (`plasma-apply-colorscheme BreezeDark`) wipes the tint. The lab notes explained this as "set in memory but not written"; the real reason is that the 6.8.4 tag does not contain the code at all:

```
$ diff <(curl https://invent.kde.org/plasma/plasma-workspace/-/raw/v6.8.4/kcms/colors/plasma-apply-colorscheme.cpp) SRC/plasma-workspace/kcms/colors/plasma-apply-colorscheme.cpp
146a147,149
>             settings->setAccentColor(QColor(accentColor));
>             settings->setLastUsedCustomAccentColor(QColor(accentColor));
>             settings->setAccentColorFromWallpaper(false);
147a151
>             settings->save();
```

The commit is 6a53e64c "plasma-apply-colorscheme: switch to a custom accent color with -a" (2026-12-16, branch Plasma/6.8; also on master). From the first release that contains it, the command will write the three keys. Bezel must therefore not depend on either behaviour.

**Installer sequence (tested, version-independent).**

```sh
# 1. record the USER-layer state of three keys (functions in section 4): present/absent + value
#    kdeglobals [General] AccentColor, accentColorFromWallpaper   (LastUsedCustomAccentColor: leave untouched)
# 2. clear them, with a change notification so plasmashell stops its wallpaper colour engine
kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper --delete --notify ''
kwriteconfig6 --file kdeglobals --group General --key AccentColor --delete --notify ''
# 3. apply (or re-apply) the Global Theme; this is what rewrites the colour groups
plasma-apply-lookandfeel -a org.example.bezelv2.dark
```

Undo: write the recorded keys back (`kwriteconfig6 … --notify`), then re-apply the Global Theme or colour scheme that is being restored; `applyScheme()` picks the restored `AccentColor` up by itself. Do not use `--accent-color` for the undo (different side effects before and after 6a53e64c). If `accentColorFromWallpaper` is restored to `true`, plasmashell re-enables its colour engine on the notification and the next wallpaper colour event re-tints.

Verdict: the claim that a Global Theme's designed accent shows for every user is false unless the installer clears `AccentColor` and `accentColorFromWallpaper` first. Applying the theme from System Settings (without Bezel's tool) on a profile with a custom accent gives the user's accent, not Bezel's; this is stock Plasma behaviour and arguably what such a user expects, so the extras tool should ask or at least report it.
## Corrections to the research files


## New findings that change the design

1. **An existing accent colour silently replaces Bezel's orange.** A user who ever picked an accent on the Colours page, or enabled "accent from wallpaper", gets their colour in every accent role when Bezel Dark/Light is applied, by any route (command line, System Settings, automatic day/night switch). The Global Theme cannot prevent this. The extras tool needs an explicit, reversible "use Bezel's accent" step: record, then delete `kdeglobals [General] AccentColor` and `accentColorFromWallpaper` with `--notify`, then re-apply the Global Theme (section 1). It should be a visible choice, because it removes a preference the user set.
2. **`plasma-apply-colorscheme --accent-color` changes behaviour inside the 6.8 series.** Up to 6.8.4 it is a one-off tint that persists nothing; from commit 6a53e64c (2026-12-16, next 6.8 release and 6.9) it writes `AccentColor`, `LastUsedCustomAccentColor` and `accentColorFromWallpaper=false`. Bezel should not call it at all; write the keys with `kwriteconfig6` and re-apply the theme instead.
3. **`plasma-apply-colorscheme NAME` is a no-op when NAME is already the current scheme**, so it cannot refresh colours after an accent change or after an update of the `.colors` file. The refresh command is `plasma-apply-lookandfeel -a ID` (sections 1 and 5).

## Still open

