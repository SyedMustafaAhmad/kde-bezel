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
| 4a | `XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file F --group G --key K --default SENTINEL` tells whether a key is in the user's own file | CONFIRMED | `lab/v2/results/x4-ledger.txt` 4a: user-only and user+default keys return the user value; keys that exist only in `kdedefaults` or in the system directory return the sentinel; an empty value returns an empty string (distinct from the sentinel); nested groups and group names with spaces work. With `--file`, kdeglobals is not merged in (kconfig/src/kreadconfig/kreadconfig.cpp:83) |
| 4b | `kwriteconfig6 --delete` is a correct undo for a key that was absent | REFUTED as written; CONFIRMED with the lower layers hidden | x4-ledger.txt 4b: in the session environment the delete left `BorderSize[$d]` in the user file and the effective value became empty instead of the `kdedefaults` value. With `XDG_CONFIG_DIRS=/nonexistent` the line was removed and the `kdedefaults` value showed again |
| 4c | `kwriteconfig6` refuses immutable keys | CONFIRMED | x4-ledger.txt 4c: exit status 2, no output, nothing written, for `Key[$i]`, a `[Group][$i]`, a file-level `[$i]` in a lower layer, `Key[$i]` in the user's own file, and a read-only user file (kwriteconfig.cpp:77-79) |
| 4d | a write always creates a line in the user file | REFUTED | x4-ledger.txt 4b: writing a value equal to the value coming from a lower layer exits 0 and writes nothing |
| 5a | A scheme's `[Colors:Header][Inactive]` colours are replaced by its `[Colors:Window]` colours when the scheme is applied | CONFIRMED, with one exception | `lab/v2/results/x5-update.txt` 5a: file says `255,0,255`, kdeglobals got `32,35,38` (= Window `BackgroundNormal`) through both `plasma-apply-colorscheme` and a Global Theme. Source: kcms/colors/colorsapplicator.cpp:247-266. Exception: a scheme whose `[General]` has a `TintFactor` key keeps its own values |
| 5a2 | The titlebar colours of a scheme without a `[WM]` group are derived from `[Colors:Header]` | CONFIRMED | same run: without `[WM]`, `inactiveBackground` became the file's Header/Inactive colour (`255,0,255`) and `activeBackground` the Header colour; with `[WM]` the explicit values are copied (colorsapplicator.cpp:287-309) |
| 5b | Re-running `plasma-apply-colorscheme NAME` after editing the installed `NAME.colors` refreshes the colours | REFUTED | x5-update.txt 5b: "already set", exit 0, `DecorationFocus` and `ColorSchemeHash` unchanged, also with a full path. `plasma-apply-lookandfeel -a ID --keep-auto` rewrote colours and hash |
| 5c | One `plasma-apply-lookandfeel -a ID --keep-auto` after replacing the files refreshes colours and changed or added `defaults` keys in the running session | CONFIRMED for colours and defaults; UNCONFIRMED for the Plasma Style | x5-update.txt 5c (diff of kdeglobals and kdedefaults), `x5-live.txt` (signals). A Plasma Style of unchanged name is not reloaded: ksvg/src/ksvg/private/imageset_p.cpp:576-585 returns early when the name is the same |
| 5d | Keys that a new version of the theme no longer sets disappear on re-apply | REFUTED | x5-update.txt 5c: `kdedefaults/kwinrc BorderSize=Large` and `[Icons] Theme=breeze` stayed after the keys were dropped from `contents/defaults` |
| 5e | A re-apply leaves the user's own overrides alone | REFUTED for whitelisted keys | x5-update.txt 5c: a hand-set `kcminputrc [Mouse] cursorTheme` was removed by the re-apply (as in lab notes 3.3) |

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

Verdict: usable, with care. A watch on the **directory** `~/.config/kdedefaults` for `CLOSE_WRITE` of `package` fires exactly once per apply and fires last, so extras can follow the selected theme from it. It also fires when the same theme is re-applied, so the handler must be idempotent, and it must debounce (the truncate makes the file momentarily empty: read on `CLOSE_WRITE`, not on `MODIFY`). It does not fire when only a colour scheme or Plasma Style is changed by hand, which is the desired behaviour. Read the id from the file itself in the handler and cross-check with the `kreadconfig6` form above. A D-Bus alternative was measured in run 5 (`x5-live.txt`): `org.kde.kconfig.notify.ConfigChanged` on path `/kdeglobals` with group `KDE`, key `LookAndFeelPackage` is emitted when the active id changes, but **not** when the same theme is applied again, so it can detect switches and cannot detect re-applies or updates. The file watch covers both.
## 4. Undo ledger probe

Script: `lab/v2/x4-ledger.sh`; candidate functions: `lab/v2/ledger.sh`; output: `lab/v2/results/x4-ledger.txt`. Layers in the test: user file `~/.config/kwinrc`, `~/.config/kdedefaults/kwinrc`, and a stand-in for `/etc/xdg` (`XDG_CONFIG_DIRS=$HOME/.config/kdedefaults:$HOME/sysxdg`). KConfig 6.33.0.

**Reading the user layer.**

| Key in `kwinrc [org.kde.kdecoration2]` | normal read | `XDG_CONFIG_DIRS=/nonexistent … --default @@absent@@` |
|---|---|---|
| only in the user file | `fromuser` | `fromuser` |
| in the user file and in `kdedefaults` | `fromuser` | `fromuser` |
| only in `kdedefaults` | `fromkdedefaults` | `@@absent@@` |
| only in the system directory | `fromsys` | `@@absent@@` |
| in the user file with an empty value (`Empty=`) | empty | empty (not the sentinel) |
| value with leading/trailing spaces (`\s…\s` in the file) | decoded, spaces kept | the same |
| same group and key present only in the user's `kdeglobals` | `@@absent@@` | `@@absent@@` (with `--file`, globals are read only with `--include-globals`) |
| nowhere | `@@absent@@` | `@@absent@@` |
| nested `[Greeter][Wallpaper][org.kde.image][General] Image`, `[PlasmaViews][Panel 2] floating` (one `--group` per level) | | value returned; a missing key in the same nested group gives the sentinel |
| `Key[$d]` tombstone in the user file | | `@@absent@@` (indistinguishable from a missing line) |

Traps found on the way:
- Without `--default`, a missing key and an empty value both print an empty line.
- `--type bool` and `--type num` print **nothing**: the result is the exit status (`bool`: 0 for true, 1 for false; `num`: the number itself; kreadconfig.cpp:131-144). Never pass `--type` when probing, and never treat the exit status of such a call as success/failure.
- An empty `XDG_CONFIG_DIRS=` does not hide anything (Qt falls back to `/etc/xdg`); it has to name a non-existent directory.
- `kreadconfig6 --dump` exists in 6.33 but is recent; do not rely on it for the 6.6 baseline (not checked on older releases).

**Deleting.** `kwriteconfig6 --delete` calls `KConfigGroup::deleteEntry()`. When KConfig knows a value for the key from a lower layer, it writes an explicit tombstone so that the deletion "sticks":

```
$ kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize Large      # kdedefaults has BorderSize=Normal
$ kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize --delete ''
$ grep BorderSize ~/.config/kwinrc
BorderSize[$d]
$ kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize --default @@absent@@
@@absent@@                                    # the Global Theme's value in kdedefaults is now masked
$ XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize --delete ''
$ grep -c BorderSize ~/.config/kwinrc
0                                             # and the effective value is "Normal" again
```

Because every key a Global Theme sets lives in `kdedefaults`, a plain `--delete` in a Plasma session is exactly the wrong undo for the keys Bezel cares about. With the lower layers hidden the line is removed (and an emptied group header with it). Deleting a key that never existed exits 0.

**Writing.** A write of a value equal to the value already coming from a lower layer exits 0 and writes nothing (the merged entry is unchanged, so KConfig has nothing to save); the same write with the lower layers hidden does create the line. Consequence: a setting "written" by the extras tool that happens to equal the theme default is not pinned and will follow a later theme change. That is acceptable, but the ledger must not assume that a successful write means the key is now present.

**Immutable keys.** `kwriteconfig6` returns 2 and prints nothing when the key, its group or the whole file is marked `[$i]` in any layer, including the user's own file, and when the user file is not writable. Writing with the lower layers hidden bypasses the check (exit 0, line written) but has no effect, because the locked value still wins on read; so writes must run in the normal environment.

**Recommended functions** (POSIX sh, tested under dash 0.5.13 in the rig; the file is `lab/v2/ledger.sh`):

```sh
BZ_ABSENT='@@bezel-absent@@'

# bz_read FILE KEY GROUP [SUBGROUP...]  -> 0 + value on stdout if KEY is in the user's own FILE (empty counts), 1 if not
bz_read() {
    bz_f=$1 bz_k=$2; shift 2
    for bz_g do set -- "$@" --group "$bz_g"; shift; done
    bz_v=$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file "$bz_f" "$@" --key "$bz_k" --default "$BZ_ABSENT") || return 2
    [ "$bz_v" = "$BZ_ABSENT" ] && return 1
    printf '%s\n' "$bz_v"
}

# bz_write FILE KEY VALUE GROUP [SUBGROUP...]  -> 0 written (or already effective), 2 immutable / not writable
bz_write() {
    bz_f=$1 bz_k=$2 bz_val=$3; shift 3
    for bz_g do set -- "$@" --group "$bz_g"; shift; done
    kwriteconfig6 --file "$bz_f" "$@" --key "$bz_k" ${BZ_TYPE:+--type "$BZ_TYPE"} --notify -- "$bz_val"
}

# bz_restore FILE KEY present|absent VALUE GROUP [SUBGROUP...]
bz_restore() {
    bz_f=$1 bz_k=$2 bz_state=$3 bz_val=$4; shift 4
    if [ "$bz_state" = present ]; then
        bz_write "$bz_f" "$bz_k" "$bz_val" "$@"
    else
        for bz_g do set -- "$@" --group "$bz_g"; shift; done
        XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file "$bz_f" "$@" --key "$bz_k" --delete --notify ''
    fi
}
```

Test transcript (dash): `bz_read` → `OnlyUser: present 'fromuser'`, `Empty: present ''`, `OnlyDefaults: absent`, nested and spaced groups present; `bz_write` on an immutable key → rc 2; `BZ_TYPE=bool bz_write … yes` → `blurEnabled=true`; a value of `--` is written intact; record → write `BorderSize=Tiny` → `bz_restore … absent` leaves 0 lines in the user file and the effective value is `Normal` from `kdedefaults`; `bz_restore … present '1'` puts `floating=1` back. Both `bz_write` and the hidden-layer delete emitted `org.kde.kconfig.notify.ConfigChanged` on `/kwinrc` (monitor output at the end of the result file).

Ledger rules that follow: record `present|absent` plus the decoded value with `bz_read` before the first change only (never overwrite an existing ledger entry on a second run); treat exit 2 from `bz_write` as "locked by the administrator: skip and report"; store values as data, not as shell code. Limits: a pre-existing `Key[$d]` tombstone is recorded as absent and would not be recreated; concurrent writers are not handled (KConfig rewrites whole files).
## 5. Colour scheme update path

Scripts: `lab/v2/x5-update.sh` (offscreen), `lab/v2/x5-live.sh` (session). Outputs: `lab/v2/results/x5-update.txt`, `x5-live.txt`.

**(a) Header colours.** Variants of the dark test scheme, each with `[Colors:Header][Inactive] BackgroundNormal=255,0,255` in the file; values read back from `~/.config/kdeglobals`:

| Scheme applied | `[Colors:Header][Inactive] BackgroundNormal` | `[Colors:Window] BackgroundNormal` | `[WM] inactiveBackground` | `[WM] activeBackground` |
|---|---|---|---|---|
| unmodified (file: 32,35,38) | 32,35,38 | 32,35,38 | 32,36,40 | 39,44,49 |
| loud Header/Inactive, `[WM]` as in Breeze Dark | **32,35,38** | 32,35,38 | 32,36,40 | 39,44,49 |
| the same through `plasma-apply-lookandfeel` | **32,35,38** | 32,35,38 | 32,36,40 | 39,44,49 |
| loud, `[WM]` group removed from the file | **32,35,38** | 32,35,38 | **255,0,255** | 41,44,48 (= Header) |
| loud, `[WM] inactiveBackground=0,255,0` | **32,35,38** | 32,35,38 | 0,255,0 | 39,44,49 |
| loud, `[General] TintFactor=0` added | 255,0,255 | 32,35,38 | 32,36,40 | 39,44,49 |

So: every key of `[Colors:Header][Inactive]` is overwritten with the same key of `[Colors:Window]` at apply time (the code comment cites bug 516396), unless the scheme declares a `TintFactor`, in which case all `[…][Inactive]` groups are passed through the tint function instead. The window decoration does not read that group; it reads `[WM]`, which is copied from the scheme's `[WM]` group when present and otherwise derived from the **file's** Header colours (including the file's Header/Inactive). Design rule: put the wanted titlebar colours in `[WM]` explicitly, set `[WM] inactiveBackground` and `inactiveBlend` to the Window background, and do not design with a distinct inactive header colour. `TintFactor=0` is not a usable workaround: with a user accent it also rewrites the `[WM]` colours (colorsapplicator.cpp:320-331).

**(b) File changed in place.**

```
applied:                                   DecorationFocus=255,120,0  ColorSchemeHash=556c076d…  sha1(file)=556c076d…
file edited (DecorationFocus=0,200,0):     DecorationFocus=255,120,0  ColorSchemeHash=556c076d…  sha1(file)=a4c53758…
$ plasma-apply-colorscheme BezelV2Dark     → The requested theme "BezelV2Dark" is already set…   [exit 0]   nothing changed
$ plasma-apply-colorscheme /full/path/BezelV2Dark.colors   → the same
$ plasma-apply-lookandfeel -a org.example.bezelv2.dark --keep-auto
                                           DecorationFocus=0,200,0    ColorSchemeHash=a4c53758…  sha1(file)=a4c53758…
```

The stale hash also means the next login would re-apply the colours by itself: `startplasma` compares `ColorSchemeHash` with the SHA-1 of the scheme file and calls `setColors()` when they differ (startkde/startplasma.cpp:446-466). Source only; no login was performed.

**(c) Update of the theme files.** Starting from the applied dark test theme, the package's `defaults` got a changed key (`[kdeglobals][Icons] Theme`), an added key (`[kwinrc][org.kde.kdecoration2] BorderSize=Large`), and the scheme a changed colour.

| Step | Change in `~/.config/kdeglobals` and `~/.config/kdedefaults/*` |
|---|---|
| files replaced, nothing run | none |
| `plasma-apply-lookandfeel -a ID --keep-auto` | kdeglobals: 8 colour lines updated, new hash; kdedefaults/kdeglobals: `[Icons] Theme=breeze`; kdedefaults/kwinrc: `+BorderSize=Large` |
| the two keys removed from `defaults` again, re-apply | **both stale values remain** in kdedefaults |
| user sets `kcminputrc [Mouse] cursorTheme` by hand, re-apply | the user's line is **removed** |

Signals sent by a re-apply of the same, unchanged theme in the live session (dbus-monitor): `ConfigChanged` on `/kdeglobals` (`KDE widgetStyle`; all colour groups and `General`; `Icons Theme`), `/plasmarc` (`Theme name`), `/kcminputrc` (`Mouse cursorTheme`), `/kwinrc` (`org.kde.kdecoration2 theme`, `NoPlugin`), three `org.kde.KGlobalSettings.notifyChange` (style, palette, cursor) and `org.kde.KWin.reloadConfig`. Running applications, KWin and the GTK bridge therefore pick the new values up. `ConfigChanged … KDE LookAndFeelPackage` is sent only when the id actually changes (seen on the dark → light apply, absent on the re-apply), which settles the D-Bus alternative mentioned in section 3: it detects theme changes but not re-applies.

The Plasma Style is the weak spot. plasmashell receives the `plasmarc` notification, but `ImageSetPrivate::setImageSetName()` returns at once when the name has not changed (ksvg/src/ksvg/private/imageset_p.cpp:579-585), so new SVG files under the same style name are not loaded by a re-apply. Not observable here (no rendering); by code the new files are read after plasmashell restarts, or after switching to another style and back.

**Minimal update sequence (tested parts marked).**

```sh
# 1. copy the new files over the old ones (all components first)                                   [tested]
# 2. remove keys the new version no longer sets from the kdedefaults files, by absolute path       [tested: exit 0, other keys kept]
kwriteconfig6 --file "${XDG_CONFIG_HOME:-$HOME/.config}/kdedefaults/kwinrc" --group org.kde.kdecoration2 --key BorderSize --delete ''
# 3. re-apply whichever Bezel theme is active; never drop the day/night schedule                   [tested]
id=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.kde.breeze.desktop)
case $id in org.example.bezelv2.*) plasma-apply-lookandfeel -a "$id" --keep-auto ;; esac
# 4. only if Plasma Style files changed: restart plasmashell (or tell the user to log out and in)  [source only]
#    systemctl --user restart plasma-plasmashell.service   ||   plasmashell --replace &
```

Because step 3 deletes the user's own values for every key the theme sets, an updater that wants to be polite should record those user-layer values with `bz_read` before step 3 and write back the ones that were present (primitives tested in section 4; the combination was not run). Re-applying the accent clearing of section 1 is not needed: the keys stay cleared.
## Corrections to the research files


## New findings that change the design

1. **An existing accent colour silently replaces Bezel's orange.** A user who ever picked an accent on the Colours page, or enabled "accent from wallpaper", gets their colour in every accent role when Bezel Dark/Light is applied, by any route (command line, System Settings, automatic day/night switch). The Global Theme cannot prevent this. The extras tool needs an explicit, reversible "use Bezel's accent" step: record, then delete `kdeglobals [General] AccentColor` and `accentColorFromWallpaper` with `--notify`, then re-apply the Global Theme (section 1). It should be a visible choice, because it removes a preference the user set.
2. **`plasma-apply-colorscheme --accent-color` changes behaviour inside the 6.8 series.** Up to 6.8.4 it is a one-off tint that persists nothing; from commit 6a53e64c (2026-12-16, next 6.8 release and 6.9) it writes `AccentColor`, `LastUsedCustomAccentColor` and `accentColorFromWallpaper=false`. Bezel should not call it at all; write the keys with `kwriteconfig6` and re-apply the theme instead.
3. **`plasma-apply-colorscheme NAME` is a no-op when NAME is already the current scheme**, so it cannot refresh colours after an accent change or after an update of the `.colors` file. The refresh command is `plasma-apply-lookandfeel -a ID` (sections 1 and 5).
4. **The pair must be registered by Bezel's tool; nothing in Plasma does it.** Neither `plasma-apply-lookandfeel` nor the Global Theme page writes `DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel`. Until they point at the Bezel ids, three stock controls throw the user out of Bezel into Breeze: the Dark Mode switch in the Brightness and Color applet, the Light/Dark boxes on the Quick Settings page, and "Switch to Dark Mode at Night". Registration is two `kwriteconfig6 --notify` calls and works live (section 2). This belongs in the default install path, not in optional extras.
5. **The system tray Dark Mode switch exists in 6.8 and is the most likely way users will flip modes.** It reports "dark" only when `LookAndFeelPackage == DefaultDarkLookAndFeel`, so with an unregistered pair it shows "off" on Bezel Dark. It also cancels automatic mode every time it is used (it calls `plasma-apply-lookandfeel -a` without `--keep-auto`).
6. **Extras that differ between Bezel Light and Bezel Dark (Konsole and Kate colours, wallpaper) must follow theme switches made by those controls.** They all end in one `KLookAndFeelManager::save()`, which rewrites `~/.config/kdedefaults/package` exactly once, last. A directory watch on `CLOSE_WRITE` of that file is a workable trigger (section 3); the design needs either such a follower (a systemd user path unit or a small autostart watcher) or extras that are mode-independent.
7. **Always pass `--keep-auto` when the installer applies a theme**, otherwise it silently disables a day/night schedule the user had switched on; and skip the apply when `AutomaticLookAndFeel` is already `true`, because the auto-switcher applies the scheduled variant as soon as the pair is registered.
8. **`kwriteconfig6 --delete` is not a safe undo inside a Plasma session.** It leaves a `Key[$d]` tombstone whenever a lower layer (`kdedefaults`, i.e. every key a Global Theme sets, or `/etc/xdg`) has a value, which masks the theme's value instead of revealing it. The undo must run the delete with `XDG_CONFIG_DIRS=/nonexistent` (section 4, `bz_restore`). The same environment trick is the reliable "is this key the user's own?" probe.
9. **Shell traps in the KConfig tools:** `kreadconfig6 --type bool|num` answers through the exit status and prints nothing; `kwriteconfig6` signals "immutable" only by exit status 2; a write equal to the effective value writes nothing. The extras tool must check exit codes and must not infer "present" from a successful write.
10. **An update needs its own code path; "copy files" is not enough and "re-apply" is not harmless.** Nothing refreshes until `plasma-apply-lookandfeel -a ID --keep-auto` runs (or the user logs in again, which refreshes colours only). That re-apply (a) wipes user overrides of every key in `defaults`, (b) leaves behind keys the new version dropped, and (c) does not reload a Plasma Style whose name is unchanged. The updater therefore has to: snapshot and restore user-layer overrides, delete dropped keys from `~/.config/kdedefaults/*` by absolute path, and restart plasmashell (or ask for a re-login) when Plasma Style files changed. Keeping the set of keys in `defaults` stable across releases avoids (b).
11. **Colour scheme design constraints confirmed by test:** `[Colors:Header][Inactive]` is discarded at apply time (replaced by the Window colours), and the decoration takes its colours from `[WM]`. Bezel's `.colors` files must carry an explicit `[WM]` group consistent with the Window background, or a missing `[WM]` group will resurrect the discarded Header/Inactive colour in inactive titlebars.

## Still open

