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
| 2a | `plasma-apply-lookandfeel -a` registers the applied theme as the light or dark default | REFUTED | `lab/v2/results/x2-pair.txt`: after `-a dark` then `-a light` only `LookAndFeelPackage` changed; `DefaultLightLookAndFeel` and `DefaultDarkLookAndFeel` stayed absent (kcfg defaults `org.kde.breeze.desktop` / `org.kde.breezedark.desktop`). Source: kcms/lookandfeel/tool/lnftool.cpp:104-112 |
| 2b | Choosing a theme on the System Settings Global Theme page updates the Default key of the theme's kind | REFUTED (source) | static page sets only `lookAndFeelPackage` (kcms/lookandfeel/ui/StaticLookAndFeel.qml:90-93, kcm.cpp:481-496). The Default keys are written only by the day/night selector (ui/LookAndFeelSelector.qml:72-78) and by the Quick Settings page pickers (plasma-desktop/kcms/landingpage/ui/main.qml:55,80) |
| 2c | `--keep-auto` keeps automatic mode; without it automatic mode is switched off | CONFIRMED | x2-pair.txt: `AutomaticLookAndFeel=true` survived `-a ID --keep-auto` (also `-k`, any position) and was removed by a plain `-a ID` |
| 2d | With automatic mode on and the pair not registered, Plasma switches to Breeze / Breeze Dark | CONFIRMED (live) | `lab/v2/results/x23-live.txt` run 2A: Bezel dark was replaced by `org.kde.breeze.desktop` the moment `AutomaticLookAndFeel=true` was notified, then `org.kde.breezedark.desktop` at "night" |
| 2e | Writing the two Default keys with `--notify` makes the automatic schedule switch between the two Bezel themes live, no logout | CONFIRMED (live) | x23-live.txt run 2B, 2C: kded6 module `lookandfeelautoswitcher` applied `…bezelv2.light` at once, `…bezelv2.dark` after the schedule was moved to night, and back; also with the default wait-for-idle setting |
| 2f | The quick Dark Mode switch (Brightness and Color applet) toggles between the two Bezel themes once the pair is registered | CONFIRMED (logic driven through the applet's QML singleton) | `lab/v2/results/x2-toggle.txt`; powerdevil applets/brightness/plugin/darkmodecontrol.cpp:54-80. Unregistered: the switch shows "off" while Bezel dark is active and turning it on applies **Breeze Dark** |
| 3a | `~/.config/kdedefaults/package` is rewritten on every apply | CONFIRMED | x23-live.txt run 3: exactly one `CLOSE_WRITE` per `plasma-apply-lookandfeel` call, for the same theme, a different theme, `--resetLayout`, `--keep-auto` and the automatic switch; none for `plasma-apply-colorscheme` |
| 3b | `kdeglobals [KDE] LookAndFeelPackage` always holds the active theme id | PARTLY | the key is removed when the theme is the built-in default `org.kde.breeze.desktop` (x2-pair.txt); `kdedefaults/package` always holds the id |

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
## 2. Light/dark pairing

Scripts: `lab/v2/x2-pair.sh` (offscreen), `lab/v2/x23-live.sh` (session with `kded6`), `lab/v2/x2-toggle.sh` + `toggle.qml`. Outputs: `lab/v2/results/x2-pair.txt`, `x23-live.txt`, `x2-toggle.txt`.

**Keys after each command** (user file `~/.config/kdeglobals [KDE]`, tested offscreen):

| Command | `LookAndFeelPackage` | `DefaultLightLookAndFeel` | `DefaultDarkLookAndFeel` | `AutomaticLookAndFeel` |
|---|---|---|---|---|
| fresh profile | absent | absent | absent | absent |
| `plasma-apply-lookandfeel -a org.example.bezelv2.dark` | …bezelv2.dark | absent | absent | absent |
| `… -a org.example.bezelv2.light` | …bezelv2.light | absent | absent | absent |
| `… -a org.kde.breeze.desktop` | **absent** (equals the kcfg default) | absent | absent | absent |
| `AutomaticLookAndFeel=true` by hand, then `… -a DARK` | …bezelv2.dark | absent | absent | **absent** (switched off) |
| the same, then `… -a LIGHT --keep-auto` (also `-k`, flag before or after `-a`) | …bezelv2.light | absent | absent | true |

The defaults of the two Default keys exist only in the kcfg (`lookandfeelsettings.kcfg:12-19`); `kreadconfig6` returns an empty string for them on a fresh profile.

**Who reads and writes the keys in 6.8.4** (`grep -rl DefaultDarkLookAndFeel /usr/lib /usr/share` in the rig, plus source):

| Component | Reads | Writes |
|---|---|---|
| kded6 module `lookandfeelautoswitcher` (plasma-workspace/kcms/lookandfeel/kded/lookandfeelautoswitcher.cpp) | all three keys, through KConfigWatcher (needs the `ConfigChanged` D-Bus signal, i.e. `--notify`) | `LookAndFeelPackage` |
| `startplasma` at login (startkde/startplasma.cpp:369-407) | the same, plus the saved schedule | `LookAndFeelPackage` |
| System Settings → Global Theme, static mode | `LookAndFeelPackage` | `LookAndFeelPackage`, `AutomaticLookAndFeel`; **never the Default keys** |
| System Settings → Global Theme, "Switch to Dark Mode at Night" on (ui/DayNightLookAndFeel.qml, LookAndFeelSelector.qml) | Default keys; the picker lists only themes of the matching variant or of unknown variant | the Default key of the box that was clicked |
| System Settings → Quick Settings (plasma-desktop/kcms/landingpage/ui/main.qml:38-124, landingpage.cpp:199-214) | all | Light / Dark boxes set `LookAndFeelPackage` to the Default key and run `plasma-apply-lookandfeel -a`; each box can re-pick its theme (writes the Default key) |
| Brightness and Color applet, Dark Mode switch (powerdevil applets/brightness/plugin/darkmodecontrol.cpp, identical in tag v6.8.4) | `darkMode = (LookAndFeelPackage == DefaultDarkLookAndFeel)`; reloads on `ConfigChanged` for group `KDE` | runs `plasma-apply-lookandfeel -a <DefaultDark or DefaultLight>` **without** `--keep-auto` |

A theme's variant is decided from its colour scheme: `qGray([Colors:Window] BackgroundNormal) < 192` is dark, otherwise light; no resolvable scheme is "unknown" (libklookandfeel/klookandfeel.cpp:63-83).

**Live automatic switching** (`x23-live.sh`; kded6 started by the session helper, `org.kde.kded6.loadSecondPhase` called as `startplasma` does, `knighttimed` D-Bus-activated). The day/night change was driven through `~/.config/knighttimerc`: `[General] Source=Times`, `[Times] SunriseStart`, `SunsetStart` (format `hh:mm:ss`; a value such as `12,5,0` is silently ignored), `TransitionDuration=60`, each written with `kwriteconfig6 --notify`; the daemon watches the file (knighttime/src/daemon/kdarklightmanager.cpp:78-82).

| Step | Theme applied by the auto-switcher (kded6 log) | `kdedefaults/package` afterwards |
|---|---|---|
| Bezel dark active, Default keys unset, `AutomaticLookAndFeel=true --notify`, schedule = day | `org.kde.breeze.desktop` | org.kde.breeze.desktop |
| schedule moved to night | `org.kde.breezedark.desktop` | org.kde.breezedark.desktop |
| schedule = day, `DefaultLightLookAndFeel=…bezelv2.light --notify` | `org.example.bezelv2.light`, at once | …bezelv2.light |
| `DefaultDarkLookAndFeel=…bezelv2.dark --notify` | nothing to do (day) | …bezelv2.light |
| schedule moved to night | `org.example.bezelv2.dark` | …bezelv2.dark |
| schedule moved to day | `org.example.bezelv2.light` | …bezelv2.light |
| `plasma-apply-lookandfeel -a DARK --keep-auto` during the day | (manual) dark stays until the schedule is next evaluated, then light is re-applied | |
| `plasma-apply-lookandfeel -a DARK` without the flag | automatic mode off ("Disabling automatic theme switching"); later schedule changes ignored | …bezelv2.dark |
| default idle setting (`AutomaticLookAndFeelOnIdle` unset = true, 5 s), schedule moved to night | "Attempting to update the global theme on idleness" → `…bezelv2.dark` within 12 s | …bezelv2.dark |

The automatic switch applies `AppearanceSettings` only, never the layout (lookandfeelautoswitcher.cpp:135).

**Dark Mode switch** (`x2-toggle.sh`, the applet's `DarkModeControl` singleton driven from a QML script):

| State | `darkMode` shown | "other theme" | Result of flipping the switch |
|---|---|---|---|
| Bezel dark active, pair not registered | **false** | Breeze Dark | applies `org.kde.breezedark.desktop`; flipping back applies `org.kde.breeze.desktop` |
| Bezel dark active, pair registered | true | Bezel V2 Light | applies `…bezelv2.light`; flipping back applies `…bezelv2.dark` |
| the same with `AutomaticLookAndFeel=true` | true | Bezel V2 Light | applies light **and removes `AutomaticLookAndFeel`** (stock behaviour of the switch) |

**Commands for the installer (all tested).**

```sh
# register the pair; --notify makes kded6, the Dark Mode switch and an open System Settings page re-read the keys
kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel --notify org.example.bezelv2.light
kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel  --notify org.example.bezelv2.dark
# apply the variant the user asked for, without cancelling a day/night schedule the user already uses
plasma-apply-lookandfeel -a org.example.bezelv2.dark --keep-auto
```

Order and side effects: if `AutomaticLookAndFeel` is already `true`, the first `kwriteconfig6 --notify` makes the auto-switcher apply the scheduled Bezel variant immediately, and a manual `--keep-auto` apply of the other variant is overridden at the next schedule evaluation. The installer should therefore read `AutomaticLookAndFeel` first and, when it is `true`, skip its own `-a` (or tell the user the schedule decides). Do not write `AutomaticLookAndFeel` yourself: turning it on is the user's choice. Undo: restore the two Default keys to their recorded user-layer state (absent → `--delete --notify`), then apply the restored theme.

Not tested: a real sunrise/sunset transition by clock (only schedule changes), the login path in `startplasma`, and the System Settings pages themselves (source only).

## 3. `~/.config/kdedefaults/package` as a signal

Measured with `inotifywait -m -e modify -e close_write -e moved_to -e create -e delete` on `~/.config/kdedefaults` and `~/.config` inside the live session (`x23-live.sh`, output `x23-live.txt`, run 3 and the per-step `inotify:` lines).

| Action | `kdedefaults/package` | `kdedefaults/kdeglobals` | `~/.config/kdeglobals` |
|---|---|---|---|
| first apply of a theme | CREATE, 1 MODIFY, 1 CLOSE_WRITE | 2 MOVED_TO | 2 MOVED_TO |
| same theme applied again | 2 MODIFY (truncate + write), **1 CLOSE_WRITE** | 0 | 3 MOVED_TO |
| different theme | 2 MODIFY, **1 CLOSE_WRITE** | 2 MOVED_TO | 4 MOVED_TO |
| `--resetLayout` (same theme) | 1 to 2 MODIFY, **1 CLOSE_WRITE** | 0 | 3 MOVED_TO |
| `--keep-auto`, different theme | 2 MODIFY, **1 CLOSE_WRITE** | 2 MOVED_TO | 4 MOVED_TO |
| automatic switch by kded6 | 1 to 2 MODIFY, **1 CLOSE_WRITE** per switch | 1 to 2 MOVED_TO | 1 to 5 MOVED_TO |
| `plasma-apply-colorscheme BreezeDark` | none | none | 1 MOVED_TO |

Facts behind the table: the file is written with a plain `QFile` open-truncate-write at the end of `KLookAndFeelManager::save()`, after every other default has been written (libklookandfeel/klookandfeelmanager.cpp:548-550); it contains the id with no trailing newline; it is written only when the package has a `contents/defaults` file (the write sits inside that `if`, :436-554); `startplasma` rewrites it at login when the id differs (startkde/startplasma.cpp:439-445). KConfig files are replaced by rename (`MOVED_TO`), so a watch on the file inode of `kdeglobals` would be lost after the first write; `package` keeps its inode.

Which source to read for "the active Global Theme":

| Source | Behaviour |
|---|---|
| `kdedefaults/package` | always the id of the last theme whose defaults were written, including `org.kde.breeze.desktop`; empty or missing on a profile where no theme was ever applied and no Plasma login happened |
| `kdeglobals [KDE] LookAndFeelPackage` (user file) | **absent** when the active theme equals the compiled default `org.kde.breeze.desktop` |
| `kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop` | correct in every tested state, and follows a distribution default set in `/etc/xdg/kdeglobals` |

Verdict: usable, with care. A watch on the **directory** `~/.config/kdedefaults` for `CLOSE_WRITE` of `package` fires exactly once per apply and fires last, so extras can follow the selected theme from it. It also fires when the same theme is re-applied, so the handler must be idempotent, and it must debounce (the truncate makes the file momentarily empty: read on `CLOSE_WRITE`, not on `MODIFY`). It does not fire when only a colour scheme or Plasma Style is changed by hand, which is the desired behaviour. Read the id from the file itself in the handler and cross-check with the `kreadconfig6` form above. A lighter alternative that needs no watcher process: subscribe to the D-Bus signal `org.kde.kconfig.notify.ConfigChanged` on path `/kdeglobals` for group `KDE`, key `LookAndFeelPackage`; every apply route writes that key through KConfig with notification (tool: lnftool.cpp:108-109 via the generated settings class; auto-switcher: :129-130). That signal was seen in the run-1 monitor for group `KDE`, but which key names it carried was not broken down, so treat the D-Bus route as plausible, not measured.
## Corrections to the research files


## New findings that change the design

1. **An existing accent colour silently replaces Bezel's orange.** A user who ever picked an accent on the Colours page, or enabled "accent from wallpaper", gets their colour in every accent role when Bezel Dark/Light is applied, by any route (command line, System Settings, automatic day/night switch). The Global Theme cannot prevent this. The extras tool needs an explicit, reversible "use Bezel's accent" step: record, then delete `kdeglobals [General] AccentColor` and `accentColorFromWallpaper` with `--notify`, then re-apply the Global Theme (section 1). It should be a visible choice, because it removes a preference the user set.
2. **`plasma-apply-colorscheme --accent-color` changes behaviour inside the 6.8 series.** Up to 6.8.4 it is a one-off tint that persists nothing; from commit 6a53e64c (2026-12-16, next 6.8 release and 6.9) it writes `AccentColor`, `LastUsedCustomAccentColor` and `accentColorFromWallpaper=false`. Bezel should not call it at all; write the keys with `kwriteconfig6` and re-apply the theme instead.
3. **`plasma-apply-colorscheme NAME` is a no-op when NAME is already the current scheme**, so it cannot refresh colours after an accent change or after an update of the `.colors` file. The refresh command is `plasma-apply-lookandfeel -a ID` (sections 1 and 5).
4. **The pair must be registered by Bezel's tool; nothing in Plasma does it.** Neither `plasma-apply-lookandfeel` nor the Global Theme page writes `DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel`. Until they point at the Bezel ids, three stock controls throw the user out of Bezel into Breeze: the Dark Mode switch in the Brightness and Color applet, the Light/Dark boxes on the Quick Settings page, and "Switch to Dark Mode at Night". Registration is two `kwriteconfig6 --notify` calls and works live (section 2). This belongs in the default install path, not in optional extras.
5. **The system tray Dark Mode switch exists in 6.8 and is the most likely way users will flip modes.** It reports "dark" only when `LookAndFeelPackage == DefaultDarkLookAndFeel`, so with an unregistered pair it shows "off" on Bezel Dark. It also cancels automatic mode every time it is used (it calls `plasma-apply-lookandfeel -a` without `--keep-auto`).
6. **Extras that differ between Bezel Light and Bezel Dark (Konsole and Kate colours, wallpaper) must follow theme switches made by those controls.** They all end in one `KLookAndFeelManager::save()`, which rewrites `~/.config/kdedefaults/package` exactly once, last. A directory watch on `CLOSE_WRITE` of that file is a workable trigger (section 3); the design needs either such a follower (a systemd user path unit or a small autostart watcher) or extras that are mode-independent.
7. **Always pass `--keep-auto` when the installer applies a theme**, otherwise it silently disables a day/night schedule the user had switched on; and skip the apply when `AutomaticLookAndFeel` is already `true`, because the auto-switcher applies the scheduled variant as soon as the pair is registered.

## Still open

