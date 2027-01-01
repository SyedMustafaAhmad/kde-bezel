# B. Source-code cross-check

Verified against: Plasma 6.8.4 · Checked: 2027-01-01

Method: every claim was re-read in the source trees; nothing in this file was executed against a running session. Verdicts: CONFIRMED (the source says so), REFUTED (the source says otherwise), PARTLY (true with a correction that matters), UNCONFIRMED (could not be settled from source).

Trees. `SRC` = `/tmp/claude-0/s/451550809136/scratchpad/src`: Plasma/6.8 = 6.8.4 (plasma-workspace 445921d, plasma-desktop bc09b58, kwin d898dcc, breeze bc2d86a, aurorae fda7376), Frameworks master. `DL` = `/tmp/claude-0/s/451550809136/scratchpad/dl/verify-src`, shallow clones made for this check: `pw66` and `pw67` (plasma-workspace Plasma/6.6 = 6.6.7 at 1d1ac45, Plasma/6.7 = 6.7.6 at 34390da), `kwin66` (6.6.7, 70838cd), `kwin67`, `breeze66` (6.6.7, 037f97e), `breeze67`, `aurorae66` (d008d8b), `aurorae67` (9bbf38d), `pd66` (plasma-desktop 6.6), `powerdevil66`, `powerdevil67`, `powerdevil68`; `DL/raw` holds single files of older branches fetched from invent.kde.org. Unless a version is named, `repo/path:line` refers to the 6.8 tree; "6.6:" and "6.7:" prefixes refer to the clones.

## Verdicts

| id | claim | verdict | evidence |
|----|-------|---------|----------|
| 1 | Applying a Global Theme writes a fixed list of keys; appearance and layout parts are separate; `plasma-apply-lookandfeel` has `--keep-auto` in 6.6, 6.7 and 6.8 | PARTLY | List confirmed for 6.8 (`plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:67-105, 393-561`). Three things the research does not say: (a) in 6.6 and 6.7 the Fonts group is detected in swapped config groups, so a theme's fonts are not applied there (6.6: `klookandfeelmanager.cpp:150-152`); (b) every package falls back file-by-file to Breeze, so every theme "has" a layout and a splash; (c) 6.6/6.7 also apply `ShellPackage`. Flags `-l/--list`, `-a/--apply`, `-k/--keep-auto`, `--resetLayout` are identical in 6.5, 6.6, 6.7, 6.8 (`kcms/lookandfeel/tool/lnftool.cpp:41-53`). The 6.6 code lives in `libklookandfeel/` too, not in `kcms/lookandfeel/lookandfeelmanager.cpp`. |
| 2 | Apply dialog: "Appearance settings" ticked, "Desktop and window layout" unticked by default; same in 6.6 | CONFIRMED (with two additions) | `kcms/lookandfeel/kcm.cpp:533-542`; `ui/SimpleOptions.qml:31-65`; `ui/MoreOptions.qml:26-33, 68-79`; 6.6 `kcm.cpp:509-518` and the same QML. Additions: with automatic switching on there is no dialog and no layout option at all (`ui/main.qml:60-66`, `ui/DayNightLookAndFeel.qml`); and because of the Breeze fallback the layout box is offered for every theme, even one without a layout. |
| 3 | `DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel`, `AutomaticLookAndFeel` are "Plasma 6.5+"; toggle, schedule and login apply appearance only; a third-party user is thrown to Breeze when the Default keys are unset | PARTLY | The two `Default…` keys are older than 6.5: they are in the Quick Settings schema of Plasma 6.0 and 6.4 (`DL/raw/plasma-desktop-Plasma_6.0-…landingpage_kdeglobalssettings.kcfg:22-26`). Only `AutomaticLookAndFeel` (+ `…OnIdle`, `…IdleInterval`) is new in 6.5 (`DL/raw/plasma-workspace-Plasma_6.5-…lookandfeelsettings.kcfg:12-28`; absent in 6.4). Appearance-only: confirmed for all three paths. Fall to Breeze: confirmed from source (`powerdevil/applets/brightness/plugin/darkmodecontrol.cpp:54-73`). Choosing a theme on the Global Theme page does **not** update either `Default…` key in 6.6, 6.7 or 6.8. |
| 4 | Removing a Global Theme in System Settings also deletes the colour scheme, Plasma Style and wallpaper it names; "remove dependencies" is a choice | PARTLY | The deletions are confirmed (`libklookandfeel/klookandfeelmanager.cpp:563-649`). It is **not a choice**: the dialog has only "Delete Permanently" and "Cancel", and accepting always passes `removeDependencies = true` (`kcms/lookandfeel/ui/ConfirmDeletionDialog.qml:16-32`; identical file in 6.6 and 6.7). The Plasma Style is deleted only when the theme names both a Plasma Style and an icon theme. |
| 5 | Shell update scripts installed under the user's writable data directory are skipped | CONFIRMED | `plasma-workspace/shell/scripting/scriptengine.cpp:286, 292-294` (`if (script.startsWith(localXdgDir)) continue;`); same in 6.6 (`:286, 293`). |
| 6 | Plasma Style rules: per-file fallback to `default`; `solid/` twin needed; `[AdaptiveTransparency] enabled=true` needed; no on-disk SVG cache | PARTLY | First three confirmed for KSvg 6.22 to 6.34 and Plasma 6.6 and 6.8 (`ksvg/src/ksvg/imageset.cpp:152-185`, `ksvg/src/ksvg/private/imageset_p.cpp:624`; `libplasma/src/plasmaquick/dialog.cpp:228-231`, `plasma-desktop/desktoppackage/contents/views/Panel.qml:172,180`; `libplasma/src/plasma/private/theme_p.cpp:333-342`, `plasma-workspace/shell/panelview.cpp:477-482`). **"No on-disk cache" is true only from KDE Frameworks 6.31.** KSvg up to 6.30.0 keeps `~/.cache/plasma_theme_<style>_v<version>.kcache`. The long-term Plasma 6.6 systems ship older Frameworks: Kubuntu 26.04 LTS 6.24.0, openSUSE Leap 16.1 6.25.0, NixOS 26.05 6.26.0. |
| 7 | `breezerc` keys and defaults as listed in 09 (sections 4.2 and 5.2); reload by D-Bus | CONFIRMED | `breeze/kdecoration/breezesettingsdata.kcfg` and `breeze/kstyle/breeze.kcfg` are byte-identical in 6.6, 6.7 and 6.8 (`diff`), so every key exists in 6.6. Reload: signal `/KWin org.kde.KWin.reloadConfig` reaches both KWin (`kwin/src/dbusinterface.cpp:48-49`) and every running Breeze-styled application (`breeze/kstyle/breezestyle.cpp:299`). |
| 8 | KWin loads/unloads effects when `kwinrc [Plugins]` changes (from 6.6); `AnimationDurationFactor` is watched by KWin, Plasma and Breeze; 6.8 has no latency setting | PARTLY | Effect watcher confirmed and dated: present in 6.6, 6.7, 6.8 (`kwin/src/effect/effecthandler.cpp:133-134, 1564-1600`; 6.6 `:152, 1660`), absent in 6.0, 6.3, 6.4, 6.5. No latency option in 6.6, 6.7 or 6.8 (no `LatencyPolicy` anywhere in `kwin/src`). **Breeze does not watch the key**: the widget style and the decoration re-read it only on D-Bus signals (`breeze/kstyle/breezestyle.cpp:277-299, 2073-2090`; `breeze/kdecoration/breezedecoration.cpp:204-210, 372-389`), so `kwriteconfig6 --notify` alone does not reach running Qt Widgets applications. |

## 1. What applying a Global Theme writes

Mechanics (6.8, same in 6.6 and 6.7 unless noted):

- Package keys: `defaults` = `contents/defaults`, `layoutdefaults` = `contents/layouts/defaults`, `layouts` = `contents/layouts/`, `colors` = `contents/colors`, `splashmainscript` = `contents/splash/Splash.qml` (`plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:26-49`).
- **Every package other than Breeze gets `org.kde.breeze.desktop` as fallback package** (`lookandfeel.cpp:54-62`; `kpackage/src/kpackage/package.cpp:294-368, 864-868`). The fallback is per file, not per key. A theme without `contents/defaults` is applied with Breeze's whole defaults file; a theme without `contents/layouts/` still reports a layout (Breeze's); a theme without `contents/splash/` still reports a splash. Breeze ships no `contents/layouts/defaults` and no `contents/colors` (`plasma-workspace/lookandfeel/org.kde.breeze/contents/`), so those two never fall back.
- Each value is written to `~/.config/kdedefaults/<file>` and, in Apply mode, the user's own key in `~/.config/<file>` is deleted with `revertToDefault` (`klookandfeelmanager.cpp:345-358`, path at `:360-363`). In Defaults mode (login) only the kdedefaults file is written.
- A setter returns early on an empty value, so keys a theme does not mention are left as they are (for example `:125, :134, :169, :188, :234, :250`).
- The caller chooses the mask: `plasma-apply-lookandfeel -a` = `AppearanceSettings | BlendChanges`, plus `LayoutSettings` with `--resetLayout` (`tool/lnftool.cpp:98-102`); the settings page = the ticked boxes (`kcm.cpp:494`); the automatic switcher = `AppearanceSettings` (`kded/lookandfeelautoswitcher.cpp:135`); login = `AppearanceSettings` (automatic) or `AllSettings` (static), Defaults mode (`startkde/startplasma.cpp:396, 407, 439-445`).
- Flag values: `klookandfeelmanager.h:32-57`. Appearance = bits 0-11, Layout = bits 16-19.

| # | Key read from the package | Written to (`~/.config/kdedefaults/…`) | Part (flag) | 6.8 file:line (detect / read / write) | 6.6 |
|---|---|---|---|---|---|
| 1 | `defaults`: `[kdeglobals][KDE] widgetStyle` | `kdeglobals [KDE] widgetStyle` | Appearance (WidgetStyle) | `klookandfeelmanager.cpp:84 / 441-447 / 201`. `breeze` is corrected to `Breeze` (`:443`); skipped silently when Qt cannot create the style (`:192-199`) | same (`:139 / 523 / 267`) |
| 2 | `defaults`: `[kdeglobals][General] ColorScheme`, and the file `contents/colors` | `kdeglobals [General] ColorScheme`; in Apply mode the colour groups themselves are merged into the user's `~/.config/kdeglobals` by `applyScheme` | Appearance (Colors) | `:83 / 450-468 / 216-223`. With `contents/colors` the file is used and the name is `ColorScheme` or, if empty, the theme's display name (`:457-462`); without it the scheme file is found by file-name suffix (`:365-391`) and nothing is written when no file matches (`:463-467`) | same (`:138 / 532-551 / 289`) |
| 3 | `defaults`: `[kdeglobals][Icons] Theme` | `kdeglobals [Icons] Theme` | Appearance (Icons) | `:85 / 471-475 / 238` | same (`:140 / 553-556 / 304`) |
| 4 | `defaults`: `[plasmarc][Theme] name` | `plasmarc [Theme] name` | Appearance (PlasmaTheme) | `:87 / 477-481 / 254` | same (`:142 / 559-562 / 342`) |
| 5 | `defaults`: `[kcminputrc][Mouse] cursorTheme` | `kcminputrc [Mouse] cursorTheme`; then `libexec/plasma-setup-xwayland` is started | Appearance (Cursors) | `:89 / 483-487 / 658-662` | same key (`:144 / 565-568 / 876`); 6.6 and 6.7 reload X11 cursors in-process instead of starting the helper |
| 6 | `defaults`: `[kwinrc][WindowSwitcher] LayoutName` | `kwinrc [TabBox] LayoutName` (note the different group) | Appearance (WindowSwitcher) | `:91 / 489-493 / 129` | same (`:146 / 571-574 / 185`) |
| 7 | `defaults`: `[kwinrc][org.kde.kdecoration2] library`, `theme`, `NoPlugin` | `kwinrc [org.kde.kdecoration2] library`, `theme`, `NoPlugin` | Appearance (WindowDecoration) | `:92 / 501-508 / 152-154`. Detected when `library` or `NoPlugin` is present; missing values default to `org.kde.breeze` / `Breeze` / `false` | same keys (`:147 / 589-601 / 218-220`); the default library is a build-time constant (`BREEZE_KDECORATION_PLUGIN_ID`, or Aurorae Plastik when built without the Breeze decoration) |
| 8 | `defaults`: `[kwinrc][org.kde.kdecoration2] BorderSize` | `kwinrc [org.kde.kdecoration2] BorderSize` (`BorderSizeAuto` is never written) | Appearance (BorderSize) | `:93 / 531-535 / 173` | same (`:148 / 625-628 / 239`) |
| 9 | `defaults`: `[kdeglobals][General] font`, `fixed`, `smallestReadableFont`, `toolBarFont`, `menuFont`; `[kdeglobals][WM] activeFont` | the same six keys in `kdeglobals [General]` and `kdeglobals [WM]`; then D-Bus signal `/KDEPlatformTheme refreshFonts` | Appearance (Fonts) | `:95-97 / 510-529 / 263-313` | **differs in 6.6 and 6.7**: the detection reads `[kdeglobals][WM] font…menuFont` and `[kdeglobals][General] activeFont` (groups swapped; 6.6 `:150-152`, 6.7 `:118-120`) while the apply step reads the correct groups (6.6 `:604-614`). A normally written theme never gets the Fonts flag, so **its fonts are not applied on 6.6/6.7** |
| 10 | `defaults`: `[ksplashrc][KSplash] Theme` | `ksplashrc [KSplash] Theme` and `Engine=KSplashQML` | Appearance (SplashScreen) | `:71 / 537-546 / 113-120`. The flag is "a `Splash.qml` exists", always true through the Breeze fallback; when the key is empty the theme's own id is written (`:544`) | same (`:122 / 631-640 / 174-176`) |
| 11 | `defaults`: `[Wallpaper] Image` | nothing | Appearance (Wallpaper, bit 10) | detected at `:88`; no setter exists in `save()`; used only by `remove()` (`:622-635`) and read at run time by `wallpapers/defaultwallpaper.cpp:21-23` | same (`:143`) |
| 12 | `defaults`: `[kwinrc][Windows] Placement` | `kwinrc [Windows] Placement` | **Layout** (WindowPlacement, bit 18) | `:99 / 495-499 / 138` | same (`:154 / 577-580 / 194`) |
| 13 | `layouts/defaults`: `[kwinrc][org.kde.kdecoration2] ButtonsOnLeft`, `ButtonsOnRight` | `kwinrc [org.kde.kdecoration2] ButtonsOnLeft`, `ButtonsOnRight` | Layout (TitlebarLayout) | `:75-78 / 426-429 / 163-164` | same (`:132 / 508-510 / 229-230`) |
| 14 | `layouts/defaults`: `[kwinrc][Windows] BorderlessMaximizedWindows` | `kwinrc [Windows] BorderlessMaximizedWindows`; an empty value is written as `false` | Layout (applied only together with DesktopLayout, Apply mode only) | `:430-434 / 176-184` | same (`:512-515 / 245-249`) |
| 15 | `layouts/` directory (`org.kde.plasma.desktop-prelayout.js`, `org.kde.plasma.desktop-layout.js`) | no config key; D-Bus `org.kde.plasmashell /PlasmaShell loadLookAndFeelDefaultLayout(<id>)`, which deletes every group of `plasma-org.kde.plasma.desktop-appletsrc` and reloads (`shell/shellcorona.cpp:678-704, 1081-1121`) | Layout (DesktopLayout), Apply mode only | `:73 / 410-421` | same (`:124 / 487-497`); 6.6 also imports `layouts/looknfeel.layout.latte` into Latte Dock when that is installed |
| 16 | (none) | `kdedefaults/package` = theme id, whenever a defaults file was found | marker | `:548-550` | same (`:642`) |
| 17 | `defaults`: `[plasmashellrc][Shell] ShellPackage` | not read in 6.8 | — | — | **6.6 and 6.7 only**: written to `plasmashellrc [Shell] ShellPackage`, Layout part (bit 19), then signal `refreshCurrentShell` (6.6 `:155 / 583-586 / 203`) |

After the writes: D-Bus signal `/KWin org.kde.KWin.reloadConfig` when any of rows 6, 7, 8, 12, 13 was applied (`:556-560`). 6.7 and 6.8 first ask KWin for an 800 ms cross-fade (`/org/kde/KWin/BlendChanges start`, `:399-408`) when colours are applied with the `BlendChanges` bit; 6.6 has no such bit. 6.6 and 6.7 end an Apply with `runRdb(…)` (6.6 `:656`); 6.8 does not.

Other readers of a theme's `defaults` (not part of applying): `[Desktop][org.kde.plasma.desktop] Containment` (`shell/shellcorona.cpp:153-154, 2929`), `[Wallpaper] Image` (row 11), and the Task Switcher page listing themes that name a switcher (`kwin/src/kcms/tabbox/main.cpp:147-152`). `kdeglobals [KDE] LookAndFeelPackage` is written by the callers, not by `save()`: `tool/lnftool.cpp:108-109`, the settings page through its settings object, `kded/lookandfeelautoswitcher.cpp:129-130`, and at login `startplasma.cpp:434-437` (6.7 and 6.8 only; 6.6 does not store it at login).

`plasma-apply-lookandfeel` options, read in four branches (`DL/raw/…Plasma_6.5…lnftool.cpp`, 6.6, 6.7, 6.8 `tool/lnftool.cpp:41-53`): `-l, --list`; `-a, --apply <packagename>` (id or absolute path); `-k, --keep-auto` ("Prevent --apply from disabling the automatic mode"); `--resetLayout`; plus the standard `--help`, `--version`. Without `-k` every `-a` writes `AutomaticLookAndFeel=false` (`:104-107`). The only difference across versions is the `BlendChanges` bit added in 6.7 (`:99`).
## 2. The Apply dialog on the Global Theme page

Static mode (`AutomaticLookAndFeel=false`), 6.8:

- Clicking a tile stores the id in the page's settings object and opens a dialog titled "Apply <name>?" with Apply and Cancel (`ui/StaticLookAndFeel.qml:90-93, 109-130`).
- Simple view (`ui/SimpleOptions.qml`): check box "Appearance settings" (`:31-36`) and check box "Desktop and window layout" (`:45-51`, hidden when widgets are locked). When the layout box is ticked a warning appears: "Applying a Desktop layout will delete the current set of desktops, panels, docks, and widgets, replacing them with what the theme specifies." (`:60-65`). A theme that has only one of the two parts shows a bullet label instead of a box.
- Defaults: the selection is reset to "everything the theme contains, minus the whole layout part if the theme has any appearance setting" (`kcm.cpp:533-542`). So Appearance is ticked and Layout is unticked.
- Detailed view, button "Choose what to apply…" (`ui/StaticLookAndFeel.qml:147-160`, `ui/MoreOptions.qml`): "Layout settings": "Desktop layout" (flag `DesktopLayout | WindowPlacement`, `:27-31`) and "Titlebar Buttons layout" (`:32`), both unticked; "Appearance settings": Colors, Application Style, Window Decoration Style, Window Decoration Size, Icons, Plasma Style, Pointers, Fonts, Task Switcher, Splash Screen (`:69-78`), each shown only when the theme provides it and ticked. There is no wallpaper entry.
- Apply calls `KCMLookandFeel::apply()`: save the settings object, then `save(package, selection | BlendChanges)`, but only when automatic switching is off (`kcm.cpp:481-496`).
- The layout box is shown for every third-party theme, because the `DesktopLayout` flag is "the package has a `layouts` directory" and that resolves to Breeze's directory through the fallback (`klookandfeelmanager.cpp:73`; item 1). Ticking it on a theme that ships no layout script resets the desktop to the stock Breeze layout (`shell/shellcorona.cpp:1117-1121` uses the same fallback lookup).
- `resetCheckboxes()` assigns `kcm.selectedItems`, a property that does not exist (the property is `selectedContents`, `kcm.h:128`; `ui/StaticLookAndFeel.qml:34-36`). Read from source only: the selection is therefore really reset only when the selected package id changes (`kcm.cpp:289-301`). Not run.

Automatic mode (`AutomaticLookAndFeel=true`), 6.8: the page is replaced by `ui/DayNightLookAndFeel.qml` (`ui/main.qml:60-66`). It has no grid and no Apply dialog: two boxes "Light" and "Dark" open a chooser limited to themes of that kind or of unknown kind (`ui/LookAndFeelSelector.qml:82-94`) and store `DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel` (`:72-79`); plus "Wait until idleness before switching:" and a seconds box; the ordinary Apply button saves the keys (`DayNightLookAndFeel.qml:16`). The page never calls `save(package, …)` in this mode (`kcm.cpp:493-495`); the switcher module applies `AppearanceSettings` only (`kded/lookandfeelautoswitcher.cpp:135`). **A layout can never be applied while automatic switching is on.** The header switch "Switch to Dark Mode at Night" (`ui/main.qml:20-37`) saves at once when turned off and needs Apply when turned on.

6.6 and 6.7: the same files and logic. Differences found by `diff -rq` against 6.8: the label "Cursors" instead of "Pointers" in 6.6 (`6.6: ui/MoreOptions.qml:76`); "Desktop layout" also covers `ShellPackage` in 6.6 and 6.7 (`:30`); 6.8 adds a reload of the saved settings when the dialog is closed without applying (`ui/StaticLookAndFeel.qml:126-130`); 6.6 applies without the cross-fade bit (`6.6: kcm.cpp:470`).
## 3. Light/dark keys

Which release:

- `kdeglobals [KDE] DefaultLightLookAndFeel` and `DefaultDarkLookAndFeel` exist in Plasma 6.0 and 6.4 in the Quick Settings page (`plasma-desktop/kcms/landingpage/landingpage_kdeglobalssettings.kcfg`, fetched for Plasma/6.0 and Plasma/6.4: lines 22-26), with the same defaults as today (`org.kde.breeze.desktop`, `org.kde.breezedark.desktop`). They are not in the Global Theme page's schema before 6.5 (`plasma-workspace/kcms/lookandfeel/lookandfeelsettings.kcfg` of 6.0 and 6.4 has only `LookAndFeelPackage`).
- `AutomaticLookAndFeel`, `AutomaticLookAndFeelOnIdle`, `AutomaticLookAndFeelIdleInterval` first appear in Plasma 6.5 (same file, Plasma/6.5: lines 20-28; Quick Settings schema of 6.5: line 18). The switcher module and `--keep-auto` also first appear in 6.5 (`kcms/lookandfeel/kded/`, `tool/lnftool.cpp` return 404 on Plasma/6.4).
- The schema is byte-identical in 6.6, 6.7 and 6.8 (`diff` of `lookandfeelsettings.kcfg`).

Who reads and writes the keys in 6.8 (complete `grep` over plasma-workspace, plasma-desktop, kwin, plasma-integration, libplasma, plasma-login-manager, kscreenlocker, plus powerdevil):

| Actor | Reads | Applies | Writes |
|---|---|---|---|
| Quick "Dark Mode" switch, Brightness and Color widget (6.7 and 6.8; **not in 6.6**: `DL/powerdevil66/…/applets/brightness/` has no `DarkModeItem.qml`) | "dark mode is on" = `LookAndFeelPackage == DefaultDarkLookAndFeel` (`powerdevil/applets/brightness/plugin/darkmodecontrol.cpp:73`) | runs `plasma-apply-lookandfeel -a <DefaultDark or DefaultLight>` (`:60-66`): appearance only, no `--keep-auto` | through the tool: `LookAndFeelPackage`, `AutomaticLookAndFeel=false` |
| Quick Settings page, Light / Dark / Automatic boxes (6.6, 6.7, 6.8) | the three keys | on Apply runs `plasma-apply-lookandfeel -a <LookAndFeelPackage>` when automatic is off (`plasma-desktop/kcms/landingpage/landingpage.cpp:199-215`; 6.6 `:202-214`) | box click: `AutomaticLookAndFeel=false` and `LookAndFeelPackage=Default…`; box drop-down: `DefaultLight…`/`DefaultDark…` (`ui/main.qml:49-56, 74-81, 100`) |
| Global Theme page, static mode | `LookAndFeelPackage` | the ticked parts of the clicked theme | `LookAndFeelPackage` only. No code path writes a `Default…` key here (`kcm.cpp:481-496`; the only writers of the two keys in plasma-workspace are `ui/LookAndFeelSelector.qml:74,76`) |
| Global Theme page, automatic mode | the three keys | nothing itself | `DefaultLight…`, `DefaultDark…`, idle keys |
| Automatic schedule, kded module `lookandfeelautoswitcher` | watches exactly `AutomaticLookAndFeel`, `DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel` through KConfigWatcher (`kded/lookandfeelautoswitcher.cpp:38-60`) | when automatic is on: the light or dark id for the current time, `AppearanceSettings`, Apply mode; does nothing if `LookAndFeelPackage` already equals the id (`:121-139`). A change of any of the three keys re-evaluates and applies at once (`:62-96, 167-171`) | `LookAndFeelPackage` (`:129-130`) |
| Login, `startplasma` | the three keys and the stored schedule | automatic on and a schedule stored: `DefaultDark…` or `DefaultLight…`, `AppearanceSettings`; otherwise `LookAndFeelPackage`, `AllSettings`. Both in Defaults mode and only when `~/.config/kdedefaults/package` differs from the chosen id (`startkde/startplasma.cpp:369-408, 432-445`) | 6.7/6.8: `LookAndFeelPackage` (`:434-437`); 6.6: nothing |
| `plasma-apply-lookandfeel -a` | — | appearance (+ layout with `--resetLayout`) | `LookAndFeelPackage`; `AutomaticLookAndFeel=false` unless `-k` (`tool/lnftool.cpp:104-109`). Never a `Default…` key |

Differences in 6.6: the schedule switches at the end of the morning/evening transition instead of its midpoint (`6.6: kded/lookandfeelautoswitcher.cpp:96-113, 138-151` against 6.8 `:98-119, 141-153`), and login does not store `LookAndFeelPackage`.

A user on a third-party theme with the `Default…` keys unset (so they read as Breeze and Breeze Dark), from source:

- Dark Mode switch (6.7+): the switch shows "off" whatever the theme is, because the id is not `org.kde.breezedark.desktop`. Switching it on applies the appearance of **Breeze Dark**; switching it off applies **Breeze**. The third-party theme is gone until re-selected. Automatic mode is also turned off.
- Quick Settings: neither box is highlighted; clicking "Light" or "Dark" applies Breeze or Breeze Dark.
- Turning on "Switch to Dark Mode at Night": at the next evaluation (immediately on Apply) the switcher applies Breeze or Breeze Dark, since `LookAndFeelPackage` equals neither.
- The theme's kind plays no part in any of these paths; kind is used only to filter the choosers (`libklookandfeel/klookandfeel.cpp:63-83`, `ui/LookAndFeelSelector.qml:82-94`).

What an installer must write (all in `~/.config/kdeglobals`, group `[KDE]`):

1. `DefaultLightLookAndFeel=<id of Bezel Light>` and `DefaultDarkLookAndFeel=<id of Bezel Dark>`, the ids being exactly the package directory names. Write the first without `--notify` and the second with `--notify`: each notified write makes the switcher re-read the file and re-evaluate (`kded/lookandfeelautoswitcher.cpp:54-60`), so two notified writes could apply Breeze Dark for a moment at night between them.
2. Do not write `AutomaticLookAndFeel`; read it. If it is `false` or absent, apply with `plasma-apply-lookandfeel -a <id>` (`-k` is harmless). If it is `true`, do not apply a theme: the notified write in step 1 already makes the switcher apply the right one of the pair; an explicit `-a` without `-k` would silently turn the user's schedule off, and with `-k` it could apply the wrong member of the pair until the next transition.
3. Record the previous values of both keys (or "absent") and restore them on uninstall, again with one notified write.
4. Nothing else is needed for the Dark Mode switch and Quick Settings: both read the two keys live (`darkmodecontrol.cpp:23-38`).

Not verifiable from source: that `kwriteconfig6 --notify` reaches the module's watcher in a live session (the lab notes confirm the D-Bus signal is emitted, not this consumer).
## 4. Removal from System Settings

- The delete action is enabled only for packages under the user's data directory and not for the active theme (`ui/StaticLookAndFeel.qml:72-88`; `kcm.cpp:462-463`).
- Dialog: title "Delete Permanently", text "Do you really want to permanently delete this theme?", buttons "Delete Permanently" and "Cancel"; no check box (`ui/ConfirmDeletionDialog.qml:11-33`). Accept calls `kcm.removeRow(pluginId, true)` (`:32`), so the contents mask is always the full contents of the package (`kcm.cpp:381-382`). There is no way in the UI to delete the theme alone. `diff` shows the file is identical in 6.6, 6.7 and 6.8.
- What `KLookAndFeelManager::remove()` deletes (`klookandfeelmanager.cpp:563-649`), each from the values in the theme's own `contents/defaults`:

| Named by | Deleted | Line |
|---|---|---|
| `[kdeglobals][KDE] widgetStyle` | the `*.themerc` file in `~/.local/share/kstyle/themes/` whose `[KDE] WidgetStyle` equals it | `:576-596` |
| `[kdeglobals][General] ColorScheme` | the first `*.colors` file, in any `color-schemes` directory, whose name ends with the normalised scheme name; user directory first. A system file cannot be removed by a normal user | `:598-608`, lookup `:365-391` |
| `[plasmarc][Theme] name`, only if the theme also names `[kdeglobals][Icons] Theme` | the directory `~/.local/share/plasma/desktoptheme/<name>` | `:610-619` |
| `[Wallpaper] Image` | the file or directory `~/.local/share/wallpapers/<Image>` | `:621-635` |
| `[kwinrc][WindowSwitcher] LayoutName` | the directory of every `KWin/WindowSwitcher` package with that id | `:637-646` |
| always | the theme's own package directory | `:648` |

- Not deleted: icon theme, cursor theme, Aurorae theme, fonts, anything under `~/.config` (the kdedefaults values stay).
- 6.6 and 6.7: same list. One difference: they call the colour-scheme lookup even when `ColorScheme` is empty (6.6 `:701-707`); 6.8 guards that (`:602`).

Consequence for two themes that share one colour-independent Plasma Style and one wallpaper package: deleting either theme in System Settings deletes the shared Plasma Style and the shared wallpaper of the other, with no opt-out.
## 5. Shell update scripts under the user's data directory

`ScriptEngine::pendingUpdateScripts()` collects `*.js` from every `plasma/shells/<shell id>/contents/updates` directory on the data path (`plasma-workspace/shell/scripting/scriptengine.cpp:270-277`), skips scripts already listed in `plasmashellrc [Updates] performed` (`:284-290`) and then skips every script whose path starts with `QStandardPaths::writableLocation(GenericDataLocation)`, that is `~/.local/share` (`:286, 292-294`). Called once at shell start (`shell/shellcorona.cpp:1155`). 6.6 has the same two lines (`6.6: scriptengine.cpp:286, 293`). A user-level install therefore cannot use update scripts; a system-wide package can.
## 6. Plasma Style rules

Checked in KSvg master (6.34 development, `SRC/ksvg`), in KSvg release tags fetched from invent.kde.org (`DL/raw-ksvg/v6.NN.0-imageset_p.cpp`, tags 6.0, 6.10, 6.18, 6.20, 6.22 to 6.26, 6.28, 6.30 to 6.33), in libplasma Plasma/6.8 and in `DL/raw/libplasma-66-theme_p.cpp`.

Frameworks actually shipped with Plasma 6.6 on long-term systems (queried 2027-01-01): Kubuntu 26.04 LTS `kf6-ksvg 6.24.0-0ubuntu1` (Launchpad `getPublishedSources`, series resolute); openSUSE Leap 16.1 `kf6-ksvg-6.25.0-bp161.1.2` (download.opensuse.org, Leap 16.1 oss); NixOS 26.05 `ksvg 6.26.0` (`nixpkgs` branch `nixos-26.05`, `pkgs/kde/generated/sources/frameworks.json`). Minimum Frameworks by Plasma release: 6.6 needs 6.22, 6.7 needs 6.26, 6.8 needs 6.30 (`CMakeLists.txt:12` of each plasma-workspace branch).

| Rule | Verdict | Evidence | On Frameworks 6.24 to 6.26 (Plasma 6.6 long-term systems) |
|---|---|---|---|
| A file missing from the style is taken from the `default` style, file by file | CONFIRMED | `ksvg/src/ksvg/imageset.cpp:152-185`; the fallback list is the constant `{default}` (`ksvg/src/ksvg/private/imageset_p.cpp:624`); `[Settings] FallbackTheme` is read by libplasma only for the default-wallpaper chain (`libplasma/src/plasma/private/theme_p.cpp:406-424`) | same code (`v6.24.0 imageset.cpp:169-187`, `v6.24.0 imageset_p.cpp:719`) |
| Each overridden background needs a `solid/` twin | CONFIRMED | `solid/` is a separate path asked for by name: `solid/widgets/panel-background` (`plasma-desktop/desktoppackage/contents/views/Panel.qml:172, 180`), `solid/dialogs/background` and `solid/widgets/tooltip` for windows with the solid-background hint (`libplasma/src/plasmaquick/dialog.cpp:228-235, 752`; `plasmawindow.cpp:203-207`), `solid/widgets/tooltip` in menus, combo boxes and tool tips (`libplasma/src/declarativeimports/plasmacomponents3/Menu.qml:114`, `ToolTip.qml:105`, `ComboBox.qml:283`). Breeze ships exactly four solid files: `solid/dialogs/background.svg`, `solid/widgets/background.svg`, `solid/widgets/panel-background.svg`, `solid/widgets/tooltip.svg` (`libplasma/src/desktoptheme/breeze/solid/`). A style that overrides the plain file only gets Breeze's solid file through the per-file fallback | same lookup |
| `plasmarc` of the style must contain `[AdaptiveTransparency] enabled=true` | CONFIRMED | default is false when the group is absent (`libplasma/src/plasma/private/theme_p.cpp:333-342`); the panel then reports Translucent whatever the user chose (`plasma-workspace/shell/panelview.cpp:477-482`) and the panel settings show the opacity choice disabled (`plasma-desktop/desktoppackage/contents/configuration/PanelConfiguration.qml:464-484`) | same (`DL/raw/libplasma-66-theme_p.cpp:361-368`; `6.6: shell/panelview.cpp:544-550`) |
| No on-disk SVG cache, so the metadata version need not be bumped | **REFUTED for Frameworks up to 6.30; CONFIRMED from 6.31** | master and tags 6.31 to 6.33 use only the in-memory `QPixmapCache` (`ksvg/src/ksvg/private/imageset_p.cpp:172-209`; no `KImageCache` anywhere in `ksvg/src`) | tags 6.22 to 6.30 create `KImageCache("plasma_theme_<style>[_v<version>]")` in `~/.cache` (`v6.24.0 imageset_p.cpp:147-215`). It is discarded when the style's metadata file is newer than the cache file (`:189-205`), replaced when the version in the metadata changes (the version is part of the file name, `:163-186`), and an entry is ignored when the SVG file is newer than the cache (`:607-617`) |

What differs on the older Frameworks, in practice: an updated style whose files keep old modification times (archive extraction or `cp -p`) and whose metadata version is unchanged can be drawn from stale cached pixmaps. Plasma 6.6 still deletes `~/.cache/plasma-svgelements` at login when the colour scheme file changed (`6.6: startkde/startplasma.cpp:447-452`); 6.8 has no such line. Plasma 6.8 itself may run on Frameworks 6.30, which still has the cache.
## 7. Breeze decoration and widget style options

The schema files were compared with `diff` across `DL/breeze66`, `DL/breeze67` and `SRC/breeze`: no difference in either file. The tables in `09-style-colors-decorations.md` sections 4.2 and 5.2 match the schema key for key and default for default.

Decoration, file `~/.config/breezerc` (`breeze/kdecoration/breezesettingsdata.kcfg`):

| Group | Key | Type | Default | In 6.6 |
|---|---|---|---|---|
| `[Common]` | `ShadowStrength` | Int 25..255 | 255 | yes |
| `[Common]` | `ShadowSize` | Enum `ShadowNone`, `ShadowSmall`, `ShadowMedium`, `ShadowLarge`, `ShadowVeryLarge` | `ShadowLarge` | yes |
| `[Common]` | `ShadowColor` | Color | `0, 0, 0` | yes |
| `[Common]` | `OutlineCloseButton` | Bool | false | yes |
| `[Common]` | `OutlineEnabled` | Bool | true | yes (6.5 and 6.4 have `OutlineIntensity` instead: `DL/raw/breeze-Plasma_6.5-breezesettingsdata.kcfg`) |
| `[Common]` | `RoundedCorners` | Bool | true | yes (present from 6.5, absent in 6.4) |
| `[Windeco]` | `BorderSize` | Enum `BorderNone` … `BorderOversized` | `BorderNone` | yes (per-window exceptions only) |
| `[Windeco]` | `TitleAlignment` | Enum `AlignLeft`, `AlignCenter`, `AlignCenterFullWidth`, `AlignRight` | `AlignCenterFullWidth` | yes |
| `[Windeco]` | `ButtonSize` | Enum `ButtonTiny`, `ButtonSmall`, `ButtonDefault`, `ButtonLarge`, `ButtonVeryLarge` | `ButtonDefault` | yes |
| `[Windeco]` | `DrawBorderOnMaximizedWindows` | Bool | false | yes |
| `[Windeco]` | `DrawBackgroundGradient` | Bool | false | yes |
| `[Windeco]` | `HideTitleBar`, `ExceptionType`, `ExceptionPattern`, `Enabled`, `Mask` | exception fields | false, `ExceptionWindowClassName`, empty, true, 0 | yes |

Widget style, same file (`breeze/kstyle/breeze.kcfg`): `[Common]` `ShadowStrength` 255, `ShadowSize` `ShadowLarge`, `ShadowColor` `0, 0, 0`, `OutlineCloseButton` false; `[Style]` `AnimationsEnabled` true, `AnimationSteps` 10, `AnimationsDuration` 100, `StackedWidgetTransitionsEnabled` false, `ProgressBarAnimated` true, `ProgressBarBusyStepDuration` 800, `ScrollBarAddLineButtons` 0, `ScrollBarSubLineButtons` 0, `MnemonicsMode` `MN_AUTO`, `ToolBarDrawItemSeparator` true, `ViewDrawFocusIndicator` true, `SliderDrawTickMarks` true, `ViewDrawTreeBranchLines` true, `ViewInvertSortIndicator` true, `TabBarDrawCenteredTabs` false, `DockWidgetDrawFrame` false, `SidePanelDrawFrame` false, `MenuItemDrawStrongFocus` true, `WindowDragMode` `WD_MINIMAL`, `WindowDragWhiteList` and `WindowDragBlackList` empty, `SplitterProxyEnabled` true, `SplitterProxyWidth` 12, `WidgetExplorerEnabled` false, `DrawWidgetRects` false, `MenuOpacity` 100. All present in 6.6.

Live reload, read in 6.8 and present with the same code in 6.6 and 6.7:

- Decoration (runs inside KWin). The settings file is re-read only in `SettingsProvider::reconfigure()` (`breeze/kdecoration/breezesettingsprovider.cpp:43-55`), which is connected to `KDecoration3::DecorationSettings::reconfigured` (`breezedecoration.cpp:227-229`). KWin emits that at the end of every reconfigure (`kwin/src/decorations/settings.cpp:39, 181`), and a reconfigure is started by the D-Bus **signal** `/KWin org.kde.KWin.reloadConfig` (`kwin/src/dbusinterface.cpp:48-49`; `workspace.cpp:1034-1042`, 200 ms timer) or by the method `org.kde.KWin /KWin reconfigure`. The Breeze settings dialog does exactly this after saving: signal `reloadConfig`, then signal `/BreezeDecoration org.kde.Breeze.Style.reparseConfiguration` (`breeze/kdecoration/config/breezeconfigwidget.cpp:119-129`).
- Widget style (inside every Qt Widgets application). It reloads `breezerc` on any of four D-Bus signals: `/BreezeStyle org.kde.Breeze.Style.reparseConfiguration`, `/BreezeDecoration org.kde.Breeze.Style.reparseConfiguration`, `/KGlobalSettings org.kde.KGlobalSettings.notifyChange`, `/KWin org.kde.KWin.reloadConfig` (`breeze/kstyle/breezestyle.cpp:277-299`; slot `configurationChanged()` `:2063-2070`). Its own dialog sends the first one (`breeze/kstyle/config/breezestyleconfig.cpp:70-75`).
- Neither part watches `breezerc` through KConfig notifications, so `kwriteconfig6 --notify` on `breezerc` does nothing by itself.

Smallest correct recipe for a tool: write the keys with `kwriteconfig6 --file breezerc …`, then emit one signal, `dbus-send --session --type=signal /KWin org.kde.KWin.reloadConfig`. That single signal reloads the decoration and all running Breeze-styled applications.
## 8. KWin effects watcher, animation speed watchers, latency

Effect loading. `EffectsHandler` creates a `KConfigWatcher` on `kwinrc` (`kwin/src/effect/effecthandler.cpp:133-134`). `configChanged()` (`:1564-1600`) acts only on group `Plugins` and on keys ending in `Enabled`; the key minus `Enabled` must be a known effect id; each effect is then unloaded or loaded according to the new value, unloads first. A KConfig notification is required, so the write must use `--notify` (or `KConfig::Notify`). Releases: the watcher exists in `DL/kwin66` (`effecthandler.cpp:152, 1660`) and `DL/kwin67` (`:133, 1567`); the same file on branches Plasma/6.0, 6.3, 6.4 and 6.5 contains neither `KConfigWatcher` nor `configChanged` (`DL/raw/kwin-Plasma_6.N-effecthandler.cpp`, grep count 0). So "from 6.6" is correct. Effect parameters (`[Effect-<id>]` groups) are not covered by the watcher.

`AnimationDurationFactor` (`kdeglobals [KDE]`):

| Consumer | How it learns of a change | Evidence |
|---|---|---|
| KWin | `KConfigWatcher`, group `KDE`, key name match; emits `animationSpeedChanged` | `kwin/src/options.cpp:89-96`; 6.6 `:86-88` |
| Plasma shell and Plasma-styled Qt Quick | `KConfigWatcher` | `libplasma/src/declarativeimports/kirigamiplasmastyle/units.cpp:23-35` |
| Qt Quick applications (desktop style, Breeze style) | `KConfigWatcher` | `qqc2-desktop-style/kirigami-plasmadesktop-integration/animationspeedprovider.cpp:41-47`; `qqc2-breeze-style/kirigami-plasmadesktop-integration/units.cpp:26-42` |
| GTK settings bridge | `KConfigWatcher` in kded | `kde-gtk-config/kded/gtkconfig.cpp:388-393` |
| Breeze widget style (Qt Widgets applications) | **not a watcher**: read in `loadGlobalAnimationSettings()` (`breeze/kstyle/breezestyle.cpp:2073-2090`), which runs only from `configurationChanged()` / `loadConfiguration()`, triggered by the D-Bus signals listed in item 7 (`:277-299`) | same |
| Breeze decoration (shadow fade) | read in `Decoration::reconfigure()` (`breeze/kdecoration/breezedecoration.cpp:372-389`), triggered by `/KGlobalSettings notifyChange` (`:204-210`) or a KWin reconfigure | same |

The Animations page writes the key with a notification and then also broadcasts `/KGlobalSettings org.kde.KGlobalSettings.notifyChange(3, 0)` (`kwin/src/kcms/animations/kcm.cpp:126-140`; same in the Quick Settings page, `plasma-desktop/kcms/landingpage/landingpage.cpp:206-211`). A tool must do both to behave like the page: `kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify <value>` followed by `dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:3 int32:0`. The platform theme has no config watcher of its own (`grep KConfigWatcher plasma-integration/qt6/src/platformtheme` gives nothing); it re-reads kdeglobals on the same `notifyChange` signal (`khintssettings.cpp:198-200, 233-235`).

Latency. `kwin/src/kwin.kcfg` has no latency entry and `grep -rli latencypolicy` over `kwin/src` returns nothing in 6.8, 6.7 and 6.6. There is no compositor settings page (`kwin/src/kcms/` holds animations, decoration, desktop, effects, options, rules, screenedges, scripts, tabbox, virtualkeyboard, xwayland in all three). Confirmed.

## Corrections to the research files

| file | section | what is wrong | what is right |
|------|---------|---------------|---------------|

## New findings that change the design


## Still open

