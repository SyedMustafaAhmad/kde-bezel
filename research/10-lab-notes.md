# Lab notes: hands-on tests against a real Plasma 6.8.4 userland

Verified against: Plasma 6.8.4 (KDE Frameworks 6.33.0, Qt 6.12.1; Arch Linux packages as of 2027-01-01) · Researched: 2027-01-01

Evidence tags used below: **[tested]** run in the rig described in section 1; **[source]** read in current source (paths relative to SRC, branch Plasma/6.8, frameworks master); **[inferred]** concluded from source without a run; **[untested]** could not be run here, with the reason.
Scripts, test packages, raw outputs and two screenshots are in `research/lab/` (index in the last section).

## Key takeaways for Bezel

1. **A Global Theme is a fixed whitelist plus a layout script. It is not a general settings carrier.** From `contents/defaults`, `plasma-apply-lookandfeel` applied exactly: colour scheme, widget style, icon theme, Plasma Style, cursor theme, six fonts, window-switcher layout, decoration plugin + theme, border size, splash theme. Every other key put in the file (animation speed, KWin effects, cursor size, accent colour, lock screen, single-click) was silently ignored. [tested]
2. **The whitelisted values are written to `~/.config/kdedefaults/*`, and the user's own values for those keys are deleted** so the new defaults show through. A user's custom font, border size or cursor theme is wiped each time the theme is applied, if the theme sets that key. Keys outside the whitelist are left alone. [tested]
3. **Panels, titlebar buttons, window placement and "borderless when maximised" only change when the layout is reset** (`--resetLayout` on the command line). In System Settings the layout boxes are unticked by default when a theme also carries appearance settings (plasma-workspace/kcms/lookandfeel/kcm.cpp:533-541 [source]). A reset deletes all existing panels and desktop widgets. [tested]
4. **The layout script is the only in-package escape hatch.** Inside it, `ConfigFile("kwinrc")` and friends wrote arbitrary keys to arbitrary config files (kwinrc, kdeglobals `AnimationDurationFactor`, a private marker file). A `…-prelayout.js` script also runs. Both run only on layout reset or first login, and they send no change notification. [tested]
5. **Switching back to Breeze does not undo Bezel.** Keys that Breeze's own defaults do not mention stayed behind: all fonts, border size, titlebar button layout, window switcher, window placement, borderless-maximised. Bezel needs its own uninstall/restore step. [tested]
6. **Plasma validates almost nothing.** A theme naming a missing icon theme, cursor theme, Plasma Style, decoration, window switcher or splash is applied with exit code 0 and no message; only the widget style and colour scheme are checked. All Bezel components must be on disk before the Global Theme is applied. [tested]
7. **Ship real `.colors` files, not only the bundled `contents/colors`.** The bundled file is applied, but the Colours page then warns "The color scheme '…' is not installed. Selecting the default theme instead." (screenshot `lab/screenshots/kcm-colors-bundled-scheme-warning.png`). [tested]
8. **Ship `contents/previews/preview.png`.** Without it the theme's tile in System Settings shows Breeze's screenshot, because missing files fall back to the Breeze package (screenshot `lab/screenshots/kcm-global-theme-with-test-theme.png`). [tested]
9. **Packaging rules that bite:** `metadata.json` must contain `"KPackageStructure": "Plasma/LookAndFeel"` or the theme installs but is never listed; `kpackagetool6` must be given `-t`; `-i` fails if the package exists and `-u` fails if it does not; a plain `cp -r` into the user data directory is byte-for-byte equivalent to `kpackagetool6 -i` (there is no registry). [tested]
10. **Wallpapers must be copied, not installed with `kpackagetool6`** (`-t Wallpaper/Images -i` put the package in `~/.local/share/NAME/`, the wrong place). Files must be named `WIDTHxHEIGHT.ext`; a file without a size in its name is invisible. SVG is supported and is rasterised at the screen's pixel size. [tested + source]
11. **Wallpaper choice is "nearest aspect ratio first, then width", with a trap:** equal distances are broken by file name order, so shipping 1920x1080 and 3840x2160 gives a 2560x1440 screen the 1080p file upscaled. KDE's own default ships only three large files (5120x2880, 7680x2160, 1440x2960). For Framework's 3:2 and 16:10 panels a matching-aspect file is required or the 16:9 file is cropped. [tested]
12. **Aurorae in 6.8 is selected with `library=org.kde.kwin.aurorae.v2` and `theme=__aurorae__svg__NAME`** in `kwinrc [org.kde.kdecoration2]`. The theme is a plain directory `aurorae/themes/NAME/` with `metadata.desktop`. Plasma 6.8 ships no Aurorae theme of its own. [tested]
13. **Every panel property Bezel needs is scriptable and was read back:** location, height, floating, length mode, alignment, min/max length, offset, hiding, opacity, widgets and their config, wallpaper plugin and image. Sizes are in logical pixels (a 2256x1504 panel at 150 % reports 1504x1003). Invalid strings fall back silently and a missing widget leaves a broken placeholder in the panel. [tested]
14. **`kwriteconfig6 --notify` is what makes a running session react:** it emits `org.kde.kconfig.notify.ConfigChanged`; without the flag nothing is emitted. This is the building block for the "beyond theming" part of an installer. [tested]
15. **GTK follows automatically.** With `kded6` running, applying the theme rewrote `gtk-3.0/settings.ini`, `gtk-4.0`, `colors.css` and `xsettingsd.conf` with Bezel's colours, icons, cursor, font and button layout. [tested]
16. **Headless testing works for logic, not yet for full-desktop pixels on this host.** `kwin_wayland --virtual` plus `plasmashell` ran and all scripting and config tests above were done in it. KWin 6.8 cannot composite without a DRM render node or `/dev/udmabuf`, and `plasmashell` cannot run without KWin, so no desktop screenshot was possible on this kernel. Screenshots of System Settings pages were automated with labwc + grim. [tested]
17. **HiDPI must be emulated with `kscreen-doctor output.Virtual-0.scale.1.5`**, not with `kwin_wayland --scale`, which only multiplies the mode size. [tested]
18. **Plasma 6.8 has a native light/dark pair.** The Global Theme page has a "Switch to Dark Mode at Night" toggle, stored as `AutomaticLookAndFeel`, `DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel` in `kdeglobals [KDE]` (plasma-workspace/kcms/lookandfeel/lookandfeelsettings.kcfg:8-30 [source]; toggle visible in the screenshot [tested]). Bezel Light and Bezel Dark can be registered as that pair. Not exercised end to end. [untested]

## 1. The rig

| Item | Value |
|---|---|
| Host | Ubuntu 24.04 virtual machine, root, 4 cores, 15 GiB RAM, kernel 6.18 without `CONFIG_MODULES`, `CONFIG_DRM`, `CONFIG_UDMABUF` (from `/proc/config.gz`) |
| Userland under test | Arch Linux bootstrap chroot, `archlinux-bootstrap-x86_64.tar.zst` of 2027.01.01 from https://geo.mirror.pkgbuild.com/iso/latest/, sha256 `6f1a49a4032e737ef5b48e7b111a12046d5599f8069844b8caf4cbf573985297` verified against the published `sha256sums.txt` |
| Isolation | `lab/rig/rig.sh`: `unshare --mount --pid --fork --kill-child` then `chroot`; all mounts and processes vanish when the command exits; tests run as an unprivileged user `lab` (uid 1000) with a fresh `HOME` per experiment |
| Installed (`pacman -Q`) | plasma-workspace 6.8.4-1, plasma-desktop 6.8.4-2, kwin 6.8.4-3, libplasma 6.8.4-1, breeze 6.8.4-1, aurorae 6.8.4-1, kdecoration 6.8.4-1, kscreenlocker 6.8.4-1, plasma-login-manager 6.8.4-1, kde-gtk-config 6.8.4-1, plasma-sdk 6.8.4-1, union 6.8.4-1, spectacle 6.8.4, sddm 0.21.0-7, sddm-kcm 6.8.4-1, kpackage / kconfig / kcolorscheme / ksvg / breeze-icons 6.33.0-1, qt6-base 6.12.1-2, qt6-declarative 6.12.1-1, mesa 26.3.3, konsole 26.12.0 (full list: `lab/e1/results/versions.txt`) |
| Not available in Arch on this date | `kwin-x11`, `plasma-x11-session` (`pacman -Si` → not found), consistent with an X11-free Plasma 6.8 [tested] |

What the rig can and cannot do:

| Capability | Status | Evidence |
|---|---|---|
| Command-line tools with `QT_QPA_PLATFORM=offscreen` on a private session bus | works | E1, E2, E5, E6 |
| `kwin_wayland --virtual` as Wayland server, `plasmashell`, `kded6`, `kactivitymanagerd`, D-Bus scripting | works | E3 |
| KWin compositing (any rendering, effects, decorations on screen) | **fails**: `kwin_core: Found no render device!` → `The used windowing system requires compositing` | kwin log; kwin/src/compositor.cpp:256-264 and kwin/src/core/gpumanager.cpp:79-92 [source]: the only software path needs `/dev/udmabuf`; the virtual backend supports OpenGL only (kwin/src/backends/virtual/virtual_backend.cpp:39-41) |
| Full-desktop screenshots | **not possible on this kernel** | follows from the row above |
| `plasmashell` on a non-KWin compositor (labwc) | **fails**: `Did not find a valid screen to place a new panel … org.kde.KWin was not provided`, then segfault | E3, section 4.6 |
| Screenshots of ordinary KDE windows (System Settings modules) without GPU | works: labwc headless + pixman + `QT_QUICK_BACKEND=software` + grim | two PNGs in `lab/screenshots/` |

Three things were needed to make the headless session usable, each found the hard way [tested]:
- `QT_FORCE_STDERR_LOGGING=1`: Arch's Qt logs to the journal, so log files stay empty without it.
- `dbus-update-activation-environment --all` after `WAYLAND_DISPLAY` is set, otherwise D-Bus-activated helpers (kactivitymanagerd, kded6, portals) abort and `plasmashell` never creates a layout (0 panels, 0 desktops).
- `XDG_CONFIG_DIRS=$HOME/.config/kdedefaults:/etc/xdg`, which is what `startplasma` does (plasma-workspace/startkde/startplasma.cpp:421-428 [source]); without it the values a Global Theme writes are never read.

## 2. E1: installed layouts (stock Plasma 6.8.4)

Raw listings: `lab/e1/results/trees-trimmed.txt`, `help.txt`, `lists.txt`. Collected by `lab/e1/collect-e1.sh`. All [tested] unless tagged.

### 2.1 Where each component lives

| Component | System path | What stock Plasma ships there |
|---|---|---|
| Global Themes | `/usr/share/plasma/look-and-feel/ID/` | `org.kde.breeze.desktop`, `org.kde.breezedark.desktop`, `org.kde.breezetwilight.desktop` |
| Plasma Styles | `/usr/share/plasma/desktoptheme/NAME/` | `default` (all SVGs), `breeze-dark`, `breeze-light` (three files each) |
| Colour schemes | `/usr/share/color-schemes/NAME.colors` | `BreezeClassic`, `BreezeDark`, `BreezeLight` |
| Wallpapers | `/usr/share/wallpapers/NAME/` | `Next` only (display name "Hanabi") |
| Layout templates | `/usr/share/plasma/layout-templates/ID/` | `org.kde.plasma.desktop.defaultPanel`, `.emptyPanel`, `.appmenubar` |
| Shell package | `/usr/share/plasma/shells/org.kde.plasma.desktop/` | desktop and panel views, **lock screen** (`contents/lockscreen/*.qml`), **logout screen** (`contents/logout/*.qml`), `contents/defaults`, update scripts |
| Window decoration plugins | `/usr/lib/qt6/plugins/org.kde.kdecoration3/` | `org.kde.breeze.so`, `org.kde.kwin.aurorae.so`, `org.kde.kwin.aurorae.v2.so` |
| Aurorae themes | `/usr/share/aurorae/themes/NAME/` | **directory absent**: no stock Aurorae theme |
| QML decorations | `/usr/share/kwin/decorations/ID/` | `kwin4_decoration_qml_plastik` |
| Window switchers | `/usr/share/kwin/tabbox/` | `thumbnail_grid` |
| Widget styles | `/usr/lib/qt6/plugins/styles/` and `/usr/share/kstyle/themes/*.themerc` | `breeze6.so`, `UnionWidgetsStyle.so`; themerc for breeze, union and Qt built-ins |
| Icon themes | `/usr/share/icons/NAME/index.theme` | `breeze`, `breeze-dark` (plus hicolor, Adwaita) |
| Cursor themes | `/usr/share/icons/NAME/cursors` + `cursors_scalable` | `breeze_cursors` (named "Breeze Dark"), `Breeze_Light` |
| SDDM themes | `/usr/share/sddm/themes/NAME/` | `breeze` (owned by the plasma-desktop package), plus SDDM's own elarun, maldives, maya |
| Plasma Login Manager | none | package contains binaries, units, PAM files and a settings module, **no theme directory** (`pacman -Ql plasma-login-manager`) |
| Boot splash | `/usr/share/plymouth/themes/breeze/`, `breeze-text/` | script theme with PNG frames |
| GTK theme | `/usr/share/themes/Breeze`, `Breeze-Dark` | from breeze-gtk |
| Sound theme | `/usr/share/sounds/ocean/` | index.theme + `.oga` files |

Owning packages (`pacman -Qo`) [tested]: Global Themes ← plasma-workspace; Plasma Style `default` ← libplasma; colour schemes and the `Next` wallpaper ← breeze; cursors ← breeze-cursors; layout templates and the SDDM `breeze` theme ← plasma-desktop; `thumbnail_grid` and `kwin-applywindowdecoration` ← kwin.

### 2.2 Stock Global Theme package

```
org.kde.breeze.desktop/
  metadata.json                                   17.8 kB (mostly translations)
  contents/defaults                               341 B
  contents/layouts/org.kde.plasma.desktop-layout.js   220 B
  contents/previews/preview.png                   134 kB
  contents/previews/fullscreenpreview.jpg         157 kB
  contents/previews/lockscreen.png, splash.png
  contents/splash/Splash.qml                      3.4 kB (90 non-blank lines)
  contents/splash/images/{busywidget,kde,plasma}.svgz
org.kde.breezedark.desktop/ and org.kde.breezetwilight.desktop/
  metadata.json, contents/defaults, contents/layouts/…-layout.js, contents/previews/{preview.png,fullscreenpreview.jpg}
```

`metadata.json` (translations removed):

```json
{
    "KPackageStructure": "Plasma/LookAndFeel",
    "KPlugin": {
        "Authors": [ { "Email": "plasma-devel@kde.org", "Name": "KDE Visual Design Group" } ],
        "Category": "",
        "Description": "Breeze by the KDE VDG",
        "Id": "org.kde.breeze.desktop",
        "License": "GPLv2+",
        "Name": "Breeze",
        "Website": "https://www.kde.org"
    },
    "Keywords": "Desktop;Workspace;Appearance;Look and Feel;Logout;Lock;Suspend;Shutdown;Hibernate;"
}
```

`contents/defaults` of Breeze (Breeze Dark differs only in `ColorScheme=BreezeDark` and `Theme=breeze-dark`; Breeze Twilight is the light scheme with `[plasmarc][Theme] name=breeze-dark`):

```ini
[kdeglobals][KDE]
widgetStyle=Breeze
[kdeglobals][General]
ColorScheme=BreezeLight
[kdeglobals][Icons]
Theme=breeze
[plasmarc][Theme]
name=default
[Wallpaper]
Image=Next
[kcminputrc][Mouse]
cursorTheme=breeze_cursors
[kwinrc][org.kde.kdecoration2]
library=org.kde.breeze
theme=Breeze
[ksplashrc][KSplash]
Theme=org.kde.breeze.desktop
```

The stock layout script is five lines: `loadTemplate("org.kde.plasma.desktop.defaultPanel")` and a loop setting `wallpaperPlugin = 'org.kde.image'` on each desktop. The template (`/usr/share/plasma/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js`, 2.7 kB) creates one panel of height `2 * Math.ceil(gridUnit * 2.5 / 2)`, caps its width at a 21:9 aspect using `screenGeometry()`, and adds kickoff, pager, icontasks, marginsseparator, (kimpanel for some languages), systemtray, digitalclock, showdesktop.

Files a Global Theme may contain in 6.8 (plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:26-49 [source]): `contents/defaults`, `contents/layouts/` (with `layouts/defaults`), `contents/plasmoidsetupscripts/`, `contents/colors`, `contents/previews/{preview.png,fullscreenpreview.jpg,lockscreen.png,splash.png,windowswitcher.png}`, `contents/logout/Logout.qml`, `contents/splash/Splash.qml`, `contents/windowswitcher/WindowSwitcher.qml`. There is no lock-screen, OSD or desktop-switcher slot any more; the lock screen lives in the shell package (table above). Any file missing from a package is taken from `org.kde.breeze.desktop` (same file, lines 52-61 [source]; confirmed by the preview fallback in the screenshot [tested]).

### 2.3 Plasma Style, colour scheme, wallpaper, login theme

| Item | Files and content |
|---|---|
| Plasma Style `default` | `metadata.json`, `plasmarc`, `dialogs/background.svgz`, `widgets/*.svgz` (42 files: panel-background, background, tooltip, button, tasks, switch, slider, scrollbar, …), `icons/*.svgz` (66 files), variants `opaque/` (3 files), `solid/` and `translucent/` (4 files each) holding only `dialogs/background`, `widgets/panel-background`, `widgets/tooltip` and, except in `opaque/`, `widgets/background` |
| Plasma Style `breeze-dark`, `breeze-light` | only `metadata.json`, `plasmarc`, `colors` (a full colour scheme file); every SVG is inherited from `default` |
| Style `metadata.json` | `{"KPlugin": {"Id": "default", "Name": "Breeze", "Version": "6.30.0", "License": "LGPL", "EnabledByDefault": true, …}, "X-Plasma-API": "5.0"}`. No `KPackageStructure` key. `breeze-light` also declares `"Id": "default"` (stock quirk) |
| Style `plasmarc` | `[Wallpaper] defaultWallpaperTheme=Next, defaultFileSuffix=.png, defaultWidth=1920, defaultHeight=1080`; `[AdaptiveTransparency] enabled=true` |
| Colour scheme `BreezeDark.colors` | groups and key counts: `[ColorEffects:Disabled]` 7, `[ColorEffects:Inactive]` 9, `[Colors:Button]`, `[Colors:Complementary]`, `[Colors:Header]`, `[Colors:Header][Inactive]`, `[Colors:Selection]`, `[Colors:Tooltip]`, `[Colors:View]`, `[Colors:Window]` 12 each, `[General]` (`ColorScheme=BreezeDark`, `Name=Breeze Dark`, `shadeSortColumn=true`, translations), `[KDE] contrast=4`, `[WM]` 6 |
| Wallpaper `Next` | `metadata.json` = `{"KPlugin": {"Authors": […], "Id": "Next", "License": "CC-BY-SA-4.0", "Name": "Hanabi"}}`; `contents/images/{1440x2960,5120x2880,7680x2160}.png` (2.6, 8.1, 8.8 MB); `contents/images_dark/` with the same three names. PNG only, no SVG, nothing below 5K for landscape |
| SDDM theme `breeze` | `Main.qml`, `Login.qml`, `Background.qml`, `SessionButton.qml`, `KeyboardButton.qml`, `VirtualKeyboard.qml`, `QtVirtualKeyboard.qml`, `default-logo.svg`, `faces/.face.icon`, `preview.png`, `metadata.desktop`, `theme.conf` |
| SDDM `theme.conf` | `[General] showlogo=hidden, showClock=true, logo=/usr/share/sddm/themes/breeze/default-logo.svg, type=image, color=#1d99f3, fontSize=10, background=/usr/share/wallpapers/Next/contents/images/5120x2880.png, needsFullUserModel=false` |
| SDDM `metadata.desktop` | `[SddmGreeterTheme] Name=Breeze, Type=sddm-theme, MainScript=Main.qml, ConfigFile=theme.conf, Theme-Id=breeze, Theme-API=2.0, QtVersion=6` |
| Icon theme index | `[Icon Theme] Name=Breeze, Inherits=hicolor, FollowsColorScheme=true, DesktopDefault=48, ToolbarDefault=22, SmallDefault=16, …`; directories actions, apps, applets, categories, devices, emblems, emotes, mimetypes, places, preferences, status, animations |
| Shell `contents/defaults` | `[Desktop] Containment=org.kde.plasma.folder, RuntimePlatform=Desktop`; `[Panel] Containment=org.kde.panel, ToolBox=org.kde.paneltoolbox`; containment mouse actions |

### 2.4 Package types and tools

`kpackagetool6 --list-types` (type → install root below a data directory):

| Type | Root | Type | Root |
|---|---|---|---|
| Plasma/LookAndFeel | `plasma/look-and-feel/` | KWin/Aurorae | `aurorae/themes/` |
| Plasma/Theme | `plasma/desktoptheme/` | KWin/Decoration | `kwin/decorations/` |
| Plasma/LayoutTemplate | `plasma/layout-templates/` | KWin/Effect | `kwin/effects/` |
| Plasma/Wallpaper (plugins, not images) | `plasma/wallpapers/` | KWin/Script | `kwin/scripts/` |
| Plasma/Applet | `plasma/plasmoids/` | KWin/WindowSwitcher | `kwin/tabbox/` |
| Plasma/Shell | `plasma/shells/` | Wallpaper/Images | *(empty root, see E5)* |
| Plasma/Generic, KPackage/Generic, KPackage/GenericQML | `plasma/packages/`, `kpackage/packages/`, `kpackage/genericqml/` | KSysguard/SensorFace, Plasma/ContainmentActions | `ksysguard/sensorfaces/`, `plasma/containmentactions/` |

Command-line tools present in 6.8.4 (full `--help` texts in `lab/e1/results/help.txt`):

| Tool | Options that matter | Behaviour seen |
|---|---|---|
| `plasma-apply-lookandfeel` | `-l/--list`, `-a/--apply ID-or-path`, `--resetLayout`, `-k/--keep-auto` ("Prevent --apply from disabling the automatic mode") | lists ids; always exit 0 on apply, even with missing components (E2) |
| `plasma-apply-colorscheme` | `NAME`, `-l/--list-schemes`, `-a/--accent-color COLOR` | unknown name → exit 255 and the list of valid names |
| `plasma-apply-desktoptheme` | `NAME`, `--list-themes` | unknown name → exit 255 |
| `plasma-apply-cursortheme` | `NAME`, `--list-themes`, `--size N` | lists `Breeze Dark [breeze_cursors]`, `Breeze Light [Breeze_Light]` |
| `plasma-apply-wallpaperimage` | `FILE-or-package-dir`, `-f/--fill-mode MODE` | see E4 |
| `/usr/lib/kwin-applywindowdecoration` | `THEME-or-path`, `--list-themes` | see E6 |
| `/usr/lib/plasma-changeicons` | *(exists; not exercised)* | |
| `kwriteconfig6` / `kreadconfig6` | `--file --group (repeatable) --key --type --delete --notify` / `--default`, `--dump` | see E6 |
| `kscreen-doctor` | `-o`, `-j`, `output.NAME.scale.N`, `.rotation.X`, `.mode.M`, `.addCustomMode.W.H.mHz.full` | works against the virtual output (E3) |
| `kpackagetool6` | `-t TYPE`, `-i`, `-u`, `-r`, `-l`, `-s`, `-g`, `-p ROOT` | see E5 |
| also installed | `lookandfeeltool` (old name), `lookandfeelexplorer` (plasma-sdk), `sddmthemeinstaller` (sddm-kcm) | not exercised |

## 3. E2: Global Theme apply semantics (CORE)

Method [tested]: fresh `HOME`; test theme `lab/testpkgs/lookandfeel/org.example.bezeltest.dark` (standard keys, deliberately non-standard keys, bundled `contents/colors`, `layouts/defaults`, layout and pre-layout scripts, splash); snapshot `~/.config` and `~/.local/share` before and after each step and diff. Run once without a shell (`lab/e2/run-e2.sh`, offscreen, private bus) and once inside the live headless session (`lab/e3/run-e3.sh`). Diffs: `lab/e2/results/`.

### 3.1 What is written, where, and when

| Key in the package | Written to | Applied by | Notes |
|---|---|---|---|
| `defaults` `[kdeglobals][General] ColorScheme` | `kdedefaults/kdeglobals [General] ColorScheme` **and** the whole scheme is copied into `~/.config/kdeglobals` (`[Colors:*]`, `[ColorEffects:*]`, `[WM]`, `[General] ColorSchemeHash`, `[KDE] contrast`, `frameContrast`) | apply | source of colours: `contents/colors` if present, else `color-schemes/NAME.colors` looked up by name |
| `contents/colors` (bundled scheme) | as above | apply | works even when no scheme of that name is installed; see 3.6 for the side effect |
| `[kdeglobals][KDE] widgetStyle` | `kdedefaults/kdeglobals [KDE] widgetStyle` | apply | skipped if the style plugin cannot be created |
| `[kdeglobals][Icons] Theme` | `kdedefaults/kdeglobals [Icons] Theme` | apply | |
| `[kdeglobals][General] font, fixed, smallestReadableFont, toolBarFont, menuFont` | `kdedefaults/kdeglobals [General]` | apply | all five plus the next row are handled as one "Fonts" item |
| `[kdeglobals][WM] activeFont` | `kdedefaults/kdeglobals [WM] activeFont` | apply | |
| `[plasmarc][Theme] name` | `kdedefaults/plasmarc [Theme] name` | apply | |
| `[kcminputrc][Mouse] cursorTheme` | `kdedefaults/kcminputrc [Mouse] cursorTheme` | apply | |
| `[kwinrc][WindowSwitcher] LayoutName` | `kdedefaults/kwinrc [TabBox] LayoutName` | apply | note the group rename |
| `[kwinrc][org.kde.kdecoration2] library, theme` (+ optional `NoPlugin`) | `kdedefaults/kwinrc [org.kde.kdecoration2] library, theme, NoPlugin` | apply | `NoPlugin=false` is always written |
| `[kwinrc][org.kde.kdecoration2] BorderSize` | `kdedefaults/kwinrc [org.kde.kdecoration2] BorderSize` | apply | |
| `[ksplashrc][KSplash] Theme` | `kdedefaults/ksplashrc [KSplash] Theme` and `Engine=KSplashQML` | apply | `Engine` is forced; the package's value is ignored. If `Theme` is absent the theme id is written instead (klookandfeelmanager.cpp:536-546 [source]); a package without its own `Splash.qml` then shows Breeze's through the package fallback [inferred] |
| *(always)* | `kdedefaults/package` = theme id; `~/.config/kdeglobals [KDE] LookAndFeelPackage` = theme id (key removed again when the id is the built-in default `org.kde.breeze.desktop`) | apply | |
| `[kwinrc][Windows] Placement` | `kdedefaults/kwinrc [Windows] Placement` | **only with `--resetLayout`** | counted as layout, not appearance |
| `layouts/defaults` `[kwinrc][org.kde.kdecoration2] ButtonsOnLeft, ButtonsOnRight` | `kdedefaults/kwinrc [org.kde.kdecoration2]` | **only with `--resetLayout`** | the same keys in `contents/defaults` are ignored |
| `layouts/defaults` `[kwinrc][Windows] BorderlessMaximizedWindows` | `kdedefaults/kwinrc [Windows]` | **only with `--resetLayout`** | |
| `layouts/org.kde.plasma.desktop-prelayout.js`, `…-layout.js` | run by plasmashell; `plasma-org.kde.plasma.desktop-appletsrc` is emptied first | **only with `--resetLayout`** and a running plasmashell | E3 |
| `[Wallpaper] Image` | nothing is written | read by plasmashell as the *default* wallpaper | took effect only after a layout reset (E4) |

Source for the whitelist: plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:67-105 (which keys make a theme "provide" an item) and :393-561 (`save`); the flag groups are in klookandfeelmanager.h:33-56 (`AppearanceSettings` = colours, widget style, decoration, icons, Plasma Style, cursors, fonts, window switcher, splash, wallpaper, border size; `LayoutSettings` = desktop layout, titlebar layout, window placement). The command-line tool uses `AppearanceSettings`, plus `LayoutSettings` with `--resetLayout` (plasma-workspace/kcms/lookandfeel/tool/lnftool.cpp:99-103). [source] The tested behaviour matches line for line.

### 3.2 Keys that were ignored

Present in the test package, found nowhere after apply, with or without `--resetLayout` [tested]:

| Key | Intent |
|---|---|
| `[kdeglobals][KDE] AnimationDurationFactor=0.5` | animation speed |
| `[kdeglobals][KDE] SingleClick=true` | click behaviour |
| `[kdeglobals][General] AccentColor=255,120,0` | accent colour |
| `[kdeglobals][General] TerminalApplication=konsole` | default application |
| `[kcminputrc][Mouse] cursorSize=36` | cursor size |
| `[kwinrc][Plugins] blurEnabled=true`, `wobblywindowsEnabled=true` | KWin effects |
| `[kwinrc][Effect-overview] BorderActivate=9` | effect setting |
| `[kscreenlockerrc][Greeter][Wallpaper][org.kde.image][General] Image=…` and `[kscreenlockerrc][Daemon] Timeout=7` | lock screen |
| `[ksplashrc][KSplash] Engine=none` | overwritten with `KSplashQML` |
| `[kwinrc][org.kde.kdecoration2] ButtonsOnLeft/Right`, `[kwinrc][Windows] BorderlessMaximizedWindows` placed in `contents/defaults` | honoured only from `layouts/defaults` |

### 3.3 The user's own settings are reverted for whitelisted keys

Test T20 in `lab/e5/results/report.txt` [tested]: user-level values were written first, then the theme was applied.

| User file and key before apply | After `-a ID` | After `-a ID --resetLayout` |
|---|---|---|
| `kdeglobals [General] font`, `ColorScheme`; `[Icons] Theme`; `[KDE] widgetStyle` | removed | removed |
| `kwinrc [org.kde.kdecoration2] BorderSize`, `theme`; `[TabBox] LayoutName` | removed | removed |
| `kcminputrc [Mouse] cursorTheme`; `plasmarc [Theme] name`; `ksplashrc [KSplash] Theme`, `Engine` | removed | removed |
| `kwinrc [org.kde.kdecoration2] ButtonsOnLeft` | kept | removed |
| `kdeglobals [KDE] AnimationDurationFactor`; `kwinrc [Plugins] blurEnabled`; `kcminputrc [Mouse] cursorSize` (not whitelisted) | kept | kept |

Mechanism: the value is written to the `kdedefaults` file, then the user-level key is reverted to default (klookandfeelmanager.cpp:345-359 [source]). Consequence: if Bezel's `defaults` lists fonts, applying Bezel discards the user's font choice; if it does not list them, fonts are untouched.

### 3.4 Missing components

Variant `broken` of `lab/e2/run-e2.sh` (every reference points at something that does not exist) [tested]:

| Reference | Result |
|---|---|
| `widgetStyle=NoSuchStyle` | not written (checked with `QStyleFactory`, klookandfeelmanager.cpp:192-198) |
| `ColorScheme=NoSuchScheme`, no `contents/colors` | not written, colours unchanged |
| icon theme, cursor theme, Plasma Style, decoration `library`/`theme`, `LayoutName`, splash `Theme` | **written as given** to `kdedefaults` |
| exit status and output | exit 0, no warning (only unrelated `xrdb` noise) |

### 3.5 Reversibility

After applying the test theme with `--resetLayout` and then `plasma-apply-lookandfeel -a org.kde.breeze.desktop --resetLayout` [tested] (`lab/e2/results/kpackagetool.00-fresh--05-breeze-reset.config.diff`):

| Restored to Breeze | Left behind in `~/.config/kdedefaults` |
|---|---|
| colours (`ColorScheme=BreezeLight` and the colour groups), icon theme, widget style, cursor theme, Plasma Style, splash theme, decoration `library`/`theme`, `package` | `kdeglobals`: `font`, `fixed`, `smallestReadableFont`, `toolBarFont`, `menuFont`, `[WM] activeFont` |
| panels (in the live session the stock panel came back) | `kwinrc`: `[TabBox] LayoutName`, `[Windows] Placement`, `BorderlessMaximizedWindows`, `[org.kde.kdecoration2] BorderSize`, `ButtonsOnLeft`, `ButtonsOnRight` |
| | keys written by the layout script (`kwinrc [Plugins] bezeltestWrittenByLayoutScript`, the marker file) |

Reason: Breeze's `defaults` does not contain those keys, so nothing overwrites them. In the live session the stale button layout was visible in the regenerated GTK settings (`gtk-decoration-layout=close,minimize,maximize:icon` persisted).

### 3.6 Extra effects seen only in the live session

[tested] in the headless session (`lab/e3/results/`):

| Observation | Detail |
|---|---|
| Fonts apply live | `gridUnit` reported by the scripting API went from 18 to 20 right after apply (11 pt font) |
| GTK is regenerated by `kded6` (module GtkConfig) | `gtk-3.0/settings.ini`: `gtk-application-prefer-dark-theme=true`, `gtk-icon-theme-name=breeze-dark`, `gtk-cursor-theme-name=Breeze_Light`, `gtk-font-name=Noto Sans, 11`, `gtk-decoration-layout=close,minimize,maximize:icon`; `gtk-3.0/colors.css`: `theme_bg_color_breeze #181818`, `theme_selected_bg_color_breeze #ff7800` (the test scheme); also `gtk-4.0/`, `xsettingsd/xsettingsd.conf`. Reverted live when Breeze was re-applied |
| Wallpaper switches to its dark set | with the stock wallpaper and no layout reset, plasmashell opened `Next/contents/images_dark/5120x2880.png` as soon as the dark scheme was active |
| Bundled colours without an installed scheme | System Settings → Colours shows a warning banner and selects the default scheme (screenshot); pressing Apply there would replace Bezel's colours |
| Missing preview | the tile shows Breeze's preview image (screenshot) |
| Noise | `plasma-apply-lookandfeel` prints `/usr/bin/xrdb: No such file or directory` and `xcb_connect() failed` on a system without X; harmless |

### 3.7 Install method makes no difference

[tested] `kpackagetool6 -t Plasma/LookAndFeel -i DIR`, the same with a `.tar.gz` of the directory, and `cp -r DIR ~/.local/share/plasma/look-and-feel/ID` all produced the same seven files and nothing else under `~/.local/share` or `~/.config`; the applied configuration was identical (`diff -r` clean).

### 3.8 Related behaviour read from source only

- At login `startplasma` puts `~/.config/kdedefaults` first in `XDG_CONFIG_DIRS` and re-writes the defaults only when `kdedefaults/package` differs from the configured theme id (plasma-workspace/startkde/startplasma.cpp:421-445). An updated Bezel package with the same id therefore does not refresh `kdedefaults` at login; it has to be re-applied. [inferred]
- Selecting a theme in System Settings pre-selects the theme's contents **minus** all layout items when the theme has appearance items (kcms/lookandfeel/kcm.cpp:533-541); the layout boxes are "Desktop layout" and "Titlebar Buttons layout" with the warning "Applying a Desktop layout will delete the current…" (kcms/lookandfeel/ui/MoreOptions.qml:24-55). The page uses the same manager as the command-line tool (kcm.cpp:494). [source]
- Store installs go through KPackage: `Uncompress=kpackage`, `KPackageStructure=Plasma/LookAndFeel`, category "Global Themes (Plasma 6)", `ContentWarning=Executables` (kcms/lookandfeel/lookandfeel.knsrc:63-67). [source]
- Deleting a theme from the page also removes files it referenced, including the wallpaper named in `[Wallpaper] Image` when it lives in the user's wallpaper directory (klookandfeelmanager.cpp:563-650). [source, untested]
- A per-widget hook exists: `contents/plasmoidsetupscripts/PLUGINID.js` is run when that widget is created (plasma-workspace/shell/shellcorona.cpp:1723). [source, untested]

## 4. E3: headless session and layout scripting (CORE)

### 4.1 How the session is started

`lab/rig/session.sh NAME WIDTHxHEIGHT[@SCALE] SCRIPT` runs, as an unprivileged user inside the chroot: `dbus-run-session` → `kwin_wayland --virtual --width W --height H --no-lockscreen --no-global-shortcuts --socket wayland-rig` → `dbus-update-activation-environment --all` → optional `kded6` → `plasmashell --no-respawn` → the test script. One run takes 25 to 40 seconds. KWin serves Wayland and D-Bus but does not composite on this host (section 1), so everything below is logic and configuration, not pixels. [tested]

A fresh profile at 2256x1504 gives this stock Plasma 6.8.4 layout (`lab/e3/results/2256x1504.00-panels.txt`) [tested]:

| Property | Value |
|---|---|
| Panels | one; `location=bottom`, `height=46` (= `2*ceil(gridUnit*2.5/2)` with `gridUnit=18`), `floating=true`, `lengthMode=fill`, `hiding=none`, `opacity=adaptive` |
| Widgets | kickoff, pager, icontasks, marginsseparator, systemtray, digitalclock, showdesktop |
| Desktop | containment `org.kde.plasma.folder`, wallpaper plugin `org.kde.image`, `Image` unset (the default wallpaper is resolved at run time) |
| Files created | `plasma-org.kde.plasma.desktop-appletsrc` (containments, applets), `plasmashellrc` (`[PlasmaViews][Panel N]`: `floating`, `panelLengthMode`, `panelOpacity`, `panelVisibility`, `alignment`; `[…][Defaults] thickness`), `kwinrc`, `kwinoutputconfig.json`, `kactivitymanagerdrc`, `kglobalshortcutsrc`, and with kded6 the GTK files |

### 4.2 Applying the test theme

[tested] (`lab/e3/results/2256x1504.*`):

| Step | Result |
|---|---|
| `plasma-apply-lookandfeel -a org.example.bezeltest.dark` | panel untouched (same id, same widgets); colours, fonts etc. as in section 3 |
| same with `--resetLayout` | old panel gone; `…-prelayout.js` ran, then `…-layout.js` (marker file written by both); two panels exist exactly as scripted: top bar `height=28 floating=false lengthMode=fill opacity=opaque` with kickoff, spacer, digitalclock (configured), spacer, systemtray; dock `location=bottom height=56 floating=true lengthMode=fit alignment=center hiding=dodgewindows opacity=translucent` with icontasks and two launchers |
| layout script writing other files | `~/.config/kwinrc [Plugins] bezeltestWrittenByLayoutScript=true` present; marker file `~/.config/bezeltest-markerrc` present |
| `plasmashellrc` afterwards | new `[PlasmaViews][Panel 19]` and `[Panel 33]` groups; the group of the deleted stock panel (`[Panel 2]`) is left behind as clutter |
| `org.kde.PlasmaShell.dumpCurrentLayoutJS` | returns a 119-line script (`var plasma = getApiVersion(1); var layout = {…}; plasma.loadSerializedLayout(layout);`): a hand-built layout can be exported and used as a starting point for Bezel's layout script |
| `-a org.kde.breeze.desktop --resetLayout` | stock single panel is back |

What happens on reset is in plasma-workspace/shell/shellcorona.cpp:678-702 (every group of the applets file is deleted, then the shell reloads) and :1081-1147 (pre-layout script, then `layouts/<shell>-layout.js`, else the shell's own default). [source]

### 4.3 Screen geometry seen by the layout script

The test layout script classifies the screen and narrows the top bar on ultrawide screens. Results per virtual output [tested] (`lab/e3/results/geometry-runs.txt`):

| Output (pixel mode @ scale) | `screenGeometry(0)` | Script branch | Top bar | Dock |
|---|---|---|---|---|
| 2256x1504 @ 1 | 2256x1504 | normal | fill, length 2256 | fit, centred, length 144 |
| 2256x1504 @ 1.5 (Framework 13 at 150 %) | **1504x1003** | normal | fill, length 1504 | fit |
| 2880x1920 @ 2 (Framework 13 2.8K at 200 %) | **1440x960** | normal | fill, length 1440 | fit |
| 2560x1600 @ 1.25 (Framework 16 at 125 %) | **2048x1280** | normal | fill, length 2048 | fit |
| 3440x1440 @ 1 | 3440x1440 | ultrawide | `lengthMode=custom`, min = max = 2560, centred | fit |
| 5120x1440 @ 1 | 5120x1440 | ultrawide | custom, 2560 | fit |
| 1080x1920 @ 1 | 1080x1920 | portrait | fill, length 1080 | fit |

The scale factors are illustrative, not a statement about what each device defaults to. Conclusions: the scripting API works in **logical pixels**; `panel.height` is therefore scale-independent; a script can branch on aspect ratio exactly like the stock template does; `gridUnit` depends on the font (18 with the stock 10 pt font, 20 with 11 pt).

### 4.4 Scripting API checks through `qdbus6 org.kde.plasmashell /PlasmaShell evaluateScript`

[tested] (`lab/e3/results/2256x1504.03-scripting.txt`):

| Call | Result |
|---|---|
| set on an existing panel: `location="left"`, `height=64`, `floating=true`, `lengthMode="custom"`, `alignment="right"`, `minimumLength=400`, `maximumLength=900`, `offset=20`, `hiding="autohide"`, `opacity="translucent"` | all read back as set; `formFactor` became `vertical` |
| invalid strings | `location="bogus"` → `floating` (the panel is detached from its edge); `hiding` → `none`; `opacity` → `adaptive`; `lengthMode` → `fill`. No error |
| `hiding="windowsgobelow"` | accepted by the setter (plasma-workspace/shell/scripting/panel.cpp:330 [source]) but the getter reports `none` |
| valid values (panel.cpp [source]) | location: top, bottom, left, right, floating; alignment: left, center, right; lengthMode: fill, fit, custom; hiding: none, autohide, dodgewindows, windowsgobelow; opacity: adaptive, opaque, translucent |
| `panel.addWidget("org.kde.plasma.digitalclock")` then `currentConfigGroup=["Appearance"]`, `writeConfig(…)` | widget object with `id`, `type`; `configKeys` lists the written keys |
| `panel.addWidget("org.example.does.not.exist")` | **returns an object and the panel now contains a broken entry**; plasmashell logs `error when loading applet … package format is invalid` |
| `desktops()[0].addWidget("org.kde.plasma.analogclock", 100, 100, 300, 300)` | works |
| `d.wallpaperPlugin="org.kde.image"`; `d.currentConfigGroup=["Wallpaper","org.kde.image","General"]`; `d.writeConfig("Image","file:///…/BezelTestSvg/")`; `writeConfig("FillMode",2)` | read back as set; `org.kde.color` with `Color=16,16,16` also works |
| `knownWallpaperPlugins()` | keys `Image`, `Plain Color`, `Slideshow` |
| `ConfigFile("kdeglobals")`, `.group="KDE"`, `.writeEntry("AnimationDurationFactor", 0.5)` | written to `~/.config/kdeglobals`; `ConfigFile("kwinrc","Plugins").writeEntry("blurEnabled", true)` written to `~/.config/kwinrc` |
| `loadTemplate("org.kde.plasma.desktop.emptyPanel")` | `true`, one more panel |
| helpers | `applicationExists("org.kde.konsole.desktop")` true; `defaultApplication("browser")` false (none installed); `userDataPath("config")`; `activities().length` 1; `immutability()` `mutable`; `languageId` `en`; `gridUnit`; `screenCount` |
| syntax error in the script | D-Bus error reply carrying `SyntaxError: Expected token …`; nothing applied |

The same `evaluateScript` entry point is what `plasma-apply-wallpaperimage` uses, and it is available to any installer script while plasmashell runs.

### 4.5 Emulating Framework displays on the virtual output

[tested] (`lab/e3/outputs.sh`):

| Action | `kscreen-doctor -o` afterwards |
|---|---|
| `kwin_wayland --virtual --width 2256 --height 1504` | mode 2256x1504@60, geometry 2256x1504, scale 1 |
| the same plus `--scale 1.5` | mode **3384x2256**, geometry 3384x2256, scale **1** (the option multiplies the mode; kwin/src/main_wayland.cpp:551-559) |
| `kscreen-doctor output.Virtual-0.scale.1.5` on the 2256x1504 output | geometry 1504x1003, scale 1.5 |
| `output.Virtual-0.scale.2` | geometry 1128x752 |
| `output.Virtual-0.rotation.right` | geometry 752x1128 |
| `output.Virtual-0.addCustomMode.1920.1080.60000.full` | a second mode `1920x1080@59.96` appears |

The settings are stored per output in `~/.config/kwinoutputconfig.json`. Scale is a per-output, per-user setting owned by KWin; a theme cannot and should not set it.

### 4.6 Screenshots

| Route | Result |
|---|---|
| KWin compositing on this host | impossible, no render device (section 1) |
| `spectacle -b -n -f -o FILE` or the `org.kde.KWin.ScreenShot2` interface | [untested] needs compositing. The installed `org.kde.spectacle.desktop` carries `X-KDE-DBUS-Restricted-Interfaces=org.kde.KWin.ScreenShot2`, so Spectacle's background mode is the authorised caller |
| `plasmashell` on labwc (wlroots headless, pixman) | [tested] fails: no screen without KWin, then segfault |
| System Settings modules on labwc + `grim` | [tested] works: `kcmshell6 kcm_lookandfeel` and `kcmshell6 kcm_colors` rendered with the Qt Quick software backend at 1600x1000, 86 kB and 96 kB PNG (`lab/rig/session-wlroots.sh`, `lab/e3/shot-apps.sh`). Window frames in these shots are labwc's, not KWin's |

## 5. E4: wallpapers

Test packages are generated by `lab/testpkgs/make-test-wallpapers.sh` (flat-colour PNGs with their size printed on them, and small SVGs). Selection was obtained from the real plugin by instantiating its `MediaProxy` QML type with a target size (`lab/e4/pick.qml`), and cross-checked with a standalone reproduction of the algorithm (`lab/e4/pick_repro.py`). Full output: `lab/e4/results/picks.txt`.

### 5.1 Which file is used

Package `BezelTest`, light set: 1080x1920, 1920x1080, 2560x1600, 2880x1920, 3440x1440, 3840x2160, 5120x2880 (PNG). [tested] The device column is indicative; the authoritative panel list is in `02-framework-hardware-targets.md`.

| Screen (pixels) | Typical device | File chosen | Comment |
|---|---|---|---|
| 2256x1504 | Framework 13 | 2880x1920 | same 3:2 aspect wins over everything else |
| 2880x1920 | Framework 13 2.8K | 2880x1920 | exact |
| 2560x1600 | Framework 16 | 2560x1600 | exact |
| 1920x1200 | Framework 12 | 2560x1600 | same 16:10 aspect |
| 1920x1080 | external | 1920x1080 | exact |
| 2560x1440 | external | **1920x1080** | tie with 3840x2160 (both distance 1280); first file name wins, so the smaller file is upscaled |
| 3840x2160 | external | 3840x2160 | exact |
| 3440x1440 | ultrawide | 3440x1440 | exact |
| 5120x1440 | super-ultrawide | 3440x1440 | nearest aspect |
| 1080x1920 | rotated | 1080x1920 | exact |
| 1504x2256 | Framework 13 rotated | 1080x1920 | nearest aspect, upscaled |
| 1024x768 | odd 4:3 | 2880x1920 | nearest aspect (3:2) |
| 1366x768 | old laptop | 1920x1080 | |
| 7680x4320 | 8K | 5120x2880 | largest 16:9 |

Stock wallpaper `Next` (1440x2960, 5120x2880, 7680x2160): every landscape size above picks 5120x2880 except 5120x1440 (7680x2160); both portrait sizes pick 1440x2960. [tested]

The rule (plasma-workspace/wallpapers/image/plugin/finder/packagefinder.cpp:25-34 and :178-228 [source], reproduced exactly by `pick_repro.py` [tested]):

```
distance = |candidate_aspect - screen_aspect| * 25000 + width_delta
width_delta = candidate_width - screen_width            if the candidate is at least as wide
            = (screen_width - candidate_width) * 2      if it has to be scaled up
lowest distance wins; on a tie the first directory entry (alphabetical) wins
only files whose base name is WIDTHxHEIGHT are candidates
```

A 0.04 difference in aspect ratio costs as much as 1000 pixels of width, so aspect ratio dominates. The target size is the view size times the device pixel ratio, i.e. physical pixels (plasma-workspace/wallpapers/image/imagepackage/contents/ui/main.qml:81 [source]); the 150 %, 200 % and 125 % session runs chose the same files as the unscaled ones [tested]. The chosen file is then drawn with the configured fill mode; the default crops to fill.

### 5.2 Dark variants, SVG, odd names

| Question | Answer | Evidence |
|---|---|---|
| Is `contents/images_dark/` used? | Yes, automatically when the active colour scheme is dark; it is chosen with the same rule among the dark files only. With dark files 1920x1080, 2880x1920, 5120x2880 a 2560x1600 screen got 2880x1920 (no 16:10 dark file) and a 1080x1920 screen got 2880x1920 (no portrait dark file) | [tested] strace of plasmashell in the session runs |
| Does the dark set have to mirror the light set? | Not technically, but each set is searched on its own, so a size missing from the dark set changes the crop in dark mode | [tested] |
| Is an SVG inside a package used? | Yes, if it is named `WIDTHxHEIGHT.svg`. It competes by that nominal size. When it wins, the plugin switches to an `image://package/get?dir=…&targetWidth=…&targetHeight=…&darkMode=…` source | [tested] `BezelTestSvg`: 3000x2000.svg chosen for all 3:2, 16:10, 4:3 and portrait sizes; the 5120x2880 PNG for 16:9 and wider |
| Is the SVG rendered at native resolution? | Yes by code: it is rasterised with `QSvgRenderer` at `defaultSize().scaled(requestedSize, Qt::KeepAspectRatioByExpanding)`, i.e. large enough to cover the screen, then cropped | plasma-workspace/wallpapers/image/plugin/transientimage.cpp:268-271 [source]; pixels not inspected [untested] |
| A package with a single `5120x2880.svg` | chosen for every size tested, from 1024x768 to 7680x4320 | [tested] `BezelTestOneSvg` |
| SVG named `base.svg` (no size) | ignored; the package resolves to `images/` and the plugin logs "Unknown or unsupported background type" | [tested] `BezelTestSvgNoSize` |
| Loose SVG or PNG file | used directly as `file://…` | [tested] |

### 5.3 Setting the wallpaper

| Method | Result |
|---|---|
| `plasma-apply-wallpaperimage /abs/path/to/PackageDir` (with or without trailing slash) | "Successfully set the wallpaper for all desktops to the KPackage based …"; config `Image=file:///abs/path/to/PackageDir` |
| `plasma-apply-wallpaperimage BezelTest` (bare name of an installed package) | **exit 1**, "does not exist, or we cannot identify it as a wallpaper", despite the help text |
| single `.svg`, single `.png` | accepted, `Image=file:///…` |
| `--fill-mode preserveAspectFit` | `FillMode=1` |
| non-existent path | exit 1 |
| Global Theme `[Wallpaper] Image=BezelTest` with the package in `~/.local/share/wallpapers/BezelTest/` | not applied by a plain apply; after `--resetLayout` plasmashell opened `BezelTest/contents/images_dark/2880x1920.png`, i.e. it became the default wallpaper of the new desktop containment, with `Image` still unset in the config |
| scripting (`writeConfig("Image", …)`) | section 4.4 |

The default-wallpaper lookup is: `[Wallpaper] Image` of the active Global Theme → `wallpapers/NAME` in the data directories → otherwise the Plasma Style's `plasmarc [Wallpaper] defaultWallpaperTheme` (plasma-workspace/wallpapers/defaultwallpaper.cpp:13-40 [source]). All tested on Plasma 6.8.4.

## 6. E5: packaging details

`lab/e5/run-e5.sh`, report in `lab/e5/results/report.txt`. All [tested] with kpackagetool6 from KPackage 6.33.

| Case | Result |
|---|---|
| `metadata.json` without `KPackageStructure`, installed with `-t Plasma/LookAndFeel` | installs, but `plasma-apply-lookandfeel --list` skips it with "KPackageStructure of … does not match requested format Plasma/LookAndFeel". The key is mandatory for Global Themes |
| no `-t`, metadata has `KPackageStructure` | installed as a generic package in `~/.local/share/kpackage/generic/ID/`. The tool does not read the type from the metadata |
| `KPlugin.Id` differs from the source directory name | installed under the **Id** |
| no `KPlugin.Id` | "Package plugin id not specified", exit 4 |
| `X-KPackage-Dependencies: ["kns://doesnotexist.knsrc/example.org/1"]` | "couldn't find knsrc file" → "Could not install dependency", exit 4, nothing installed. Dependencies are `kns://<knsrc file>/<provider>/<content id>` URLs resolved by `/usr/lib/kf6/kpackagehandlers/knshandler` (kpackage/src/kpackage/private/packagejobthread.cpp:303-317 [source]); only `sddmtheme.knsrc` is treated as optional |
| `-i` when already installed (same or higher version) | "… already exists", exit 4 |
| `-u` with a higher version that drops one file and adds one | old tree replaced: dropped file gone, new file present |
| `-u` with the same version, `-u` with a **lower** version | both succeed (reinstall, downgrade) |
| `-u` when not installed | "Plugin … is not installed", exit 2 |
| `--show ID`, `--list` | name, description, plugin id, author, path; list of user-installed ids |
| `-r ID` | directory removed; nothing else to clean up |
| `-r` of an id that is not installed | "Could not delete package from: /usr/share/plasma/look-and-feel/org.kde.breeze.desktop/", exit 7: the unknown id resolved to the Breeze fallback. Harmless as a user; **not tried as root with `-g`** |
| package put in place with `cp -r` | listed by `--list`, removable with `-r`; indistinguishable from an installed one |
| `-t Plasma/Theme -i` of a style without `KPackageStructure` | installs to `~/.local/share/plasma/desktoptheme/ID/` and is offered by `plasma-apply-desktoptheme`; `kpackagetool6 -t Plasma/Theme --list` shows nothing (stock styles behave the same) |
| `-t Wallpaper/Images -i /path/BezelTest` | installs to **`~/.local/share/BezelTest/`** (this type has an empty install root): wrong place, the wallpaper is not found there |
| `-t KWin/Aurorae -i` of a theme with `decoration.svg` | refused: "Could not find required file "decoration" … should be QList("decoration.svgz")" |
| every successful `-i` | prints a harmless `could not send signal … /KPackage/` D-Bus warning when the package type has no signal path |

Installer idiom that follows from this: `kpackagetool6 -t TYPE -u DIR || kpackagetool6 -t TYPE -i DIR` (or test for the directory first); copy wallpapers, colour schemes and Aurorae themes as plain files.

## 7. E6: small checks

### 7.1 Colour scheme and accent

[tested] (T18 in the E5 report)

| Step | Result |
|---|---|
| copy `BezelTestUser.colors` to `~/.local/share/color-schemes/` | listed at once by `plasma-apply-colorscheme --list-schemes` under the file's base name |
| `plasma-apply-colorscheme BezelTestUser` | `~/.config/kdeglobals [General] ColorScheme=BezelTestUser` and `ColorSchemeHash`, all colour groups copied in. Written to the user file, not to `kdedefaults` |
| `plasma-apply-colorscheme /some/path/BezelTestUser.colors` | only the last path component is used |
| unknown name | exit 255 with the list of valid names |
| `plasma-apply-colorscheme --accent-color '#ff7800'` (with or without a scheme name) | "Successfully applied the accent color"; in `kdeglobals` every `DecorationFocus`, `DecorationHover`, `ForegroundActive`, `ForegroundLink` became `255,120,0`; `[Colors:Selection] BackgroundNormal` became a derived `183,88,4`; groups `[Colors:Complementary]` and `[Colors:Tooltip]` appeared |
| accent persistence | no key containing "accent" exists anywhere in `~/.config` after that command, neither in the shell-less run nor in the live session with plasmashell and kded6 (`lab/e6/live-accent-anim.sh`); `plasma-apply-colorscheme BreezeDark` afterwards restored plain Breeze Dark. The Colours page stores its accent as `kdeglobals [General] AccentColor`, `LastUsedCustomAccentColor`, `accentColorFromWallpaper` (plasma-workspace/kcms/colors/colorssettings.kcfg:8-22 [source]); the command-line tool sets those in memory (kcms/colors/plasma-apply-colorscheme.cpp:131-150 [source]) but they did not reach the file. A command-line accent is therefore a one-off tint, not a setting the Colours page will show |

### 7.2 Minimal Plasma Style

[tested] A style consisting of `metadata.json` and `widgets/panel-background.svg` (`lab/testpkgs/desktoptheme/bezeltest-min`) installs, is listed, and `plasma-apply-desktoptheme bezeltest-min` writes `~/.config/plasmarc [Theme] name=bezeltest-min` (user file). An unknown name exits 255.
Fallback for every image the style does not ship is by code: the image set falls back to the set named `default` (ksvg/src/ksvg/imageset.cpp:169-206 and ksvg/src/ksvg/private/imageset_p.cpp:624 [source]), which is also how the stock `breeze-dark` and `breeze-light` styles work with three files each [tested: their file lists]. A direct run-time probe of the fallback did not work outside plasmashell and is recorded as not done. [untested]

### 7.3 `kwriteconfig6 --notify`

[tested] with `dbus-monitor` (T19):

| Command | Signal on the session bus |
|---|---|
| `kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled --type bool true` | none |
| the same with `--notify` | `signal path=/kwinrc interface=org.kde.kconfig.notify member=ConfigChanged` with `{"Plugins": ["blurEnabled"]}` |
| `kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 0.5` | `path=/kdeglobals … ConfigChanged {"KDE": ["AnimationDurationFactor"]}` |
| `… --delete --notify ''` | the same signal |

Programs that watch their configuration (KConfigWatcher) react to that signal; programs that do not still need their own reload call (for KWin: the `org.kde.KWin.reloadConfig` signal on `/KWin`, which the look-and-feel code itself sends, klookandfeelmanager.cpp:556-560 [source]). KWin watches exactly this animation key: kwin/src/options.cpp:91 reacts to a change notification for `kdeglobals [KDE] AnimationDurationFactor` [source], so the notified write above is the supported way to change animation speed in a running session. The effect inside KWin could not be observed here (its support information prints no animation value) [untested]; which other KWin keys react to the notification and which need `reloadConfig` was not measured.

### 7.4 Selecting an Aurorae theme in 6.8

[tested] (T16, T17)

| Step | Result |
|---|---|
| copy `BezelTestDeco/` (`metadata.desktop`, `BezelTestDecorc`, `decoration.svg`) to `~/.local/share/aurorae/themes/` | `/usr/lib/kwin-applywindowdecoration` lists `Breeze`, `kwin4_decoration_qml_plastik`, `__aurorae__svg__BezelTestDeco` |
| `/usr/lib/kwin-applywindowdecoration __aurorae__svg__BezelTestDeco` | `~/.config/kwinrc`: `[org.kde.kdecoration2]` `library=org.kde.kwin.aurorae.v2`, `theme=__aurorae__svg__BezelTestDeco` |
| the same with the theme's directory path | resolved to the same name |
| `… Breeze` | `library=org.kde.breeze`, `theme=Breeze` |
| unknown name | exit 255 with the list |

Notes: the config group is still called `org.kde.kdecoration2` although the plugin API and plugin directory are `org.kde.kdecoration3`. Discovery of SVG themes is done by the v2 plugin, which requires `metadata.desktop` in each theme directory (aurorae/v2/decorationthemeprovider.cpp:22-45 [source]). The v2 engine first appears in the aurorae repository on 2025-11-18 ("v2: Add svg engine", https://invent.kde.org/plasma/aurorae/-/commits/master/v2), so Plasma releases branched before that date know only `library=org.kde.kwin.aurorae` [inferred from the commit date]. Whether the v1 library still draws `__aurorae__svg__` themes in 6.8 was not tested (no compositing).

## 8. What was not tested, and what rests on source only

| Topic | Status | Why / how to settle |
|---|---|---|
| Anything visual in a real session: blur, panel and dock appearance, floating panel margins, decorations, splash, lock screen, wallpaper crop, SVG wallpaper sharpness | [untested] | KWin cannot composite on this kernel. Needs a machine with a DRM render node or `/dev/udmabuf` |
| Full-desktop screenshots with Spectacle or ScreenShot2 | [untested] | same |
| Plasma Style fallback at run time | [source] only | probe inside a compositing session |
| Applying through the System Settings page instead of the command line | [source]: same manager; layout boxes unticked by default | click through on a real machine |
| Automatic light/dark switching with a Bezel pair | [source] keys only | set the three keys, run the kded module, change the clock |
| Login-time refresh of `kdedefaults` | [inferred] | needs a real login through `startplasma-wayland` (systemd user session) |
| SDDM and Plasma Login Manager theming | file layouts only | both need root and a display manager service |
| `plasmoidsetupscripts`, `contents/logout`, `contents/windowswitcher` slots | [source] only | small follow-up tests |
| `kpackagetool6 -g` (system-wide) paths and the fallback-to-Breeze removal hazard as root | [untested] | try in a disposable root file system |
| Multi-monitor layout reset | [untested] | `kwin_wayland --virtual --output-count 2` |
| Older Plasma versions (6.0 to 6.7) | [untested] | rebuild the rig from dated package snapshots |

## 9. How to rebuild this rig

Everything runs from the repository's `research/lab/` folder. Requirements: Linux host with root, `unshare`, `curl`, `tar`, `zstd`; about 4 GB of disk; outbound HTTPS to an Arch mirror.

```sh
export LAB=/var/tmp/bezel-lab                      # any scratch directory
cd research/lab
# behind a TLS-intercepting proxy: export HTTPS_PROXY=…; export EXTRA_CA=/path/to/proxy-ca.crt
sudo -E rig/00-build-rig.sh                        # bootstrap + pacman; about 10 minutes, 640 MB download
sudo -E rig/rig.sh pacman -Q plasma-workspace      # sanity check: prints the Plasma version in the rig

sudo -E rig/rig.sh /repo/e1/collect-e1.sh                                  # E1 → $LAB/share/e1/
sudo -E rig/rig.sh /repo/e2/run-e2.sh kpackagetool                         # E2 (also: copy, targz, broken) → $LAB/share/e2/
sudo -E rig/rig.sh /repo/e5/run-e5.sh                                      # E5 + E6 → $LAB/share/e5/report.txt
sudo -E rig/rig.sh /usr/bin/env FRESH=1 KDED=1 STRACE=1 PRE=/repo/e3/pre-install.sh \
     /repo/rig/session.sh e3-fw13 2256x1504@1.5 /repo/e3/run-e3.sh fw13 full   # E3 → $LAB/share/e3/fw13/
sudo -E rig/rig.sh /bin/bash -c 'cd /lab && QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qml /repo/e4/pick.qml -- /lab/wp/BezelTest'   # E4
sudo -E rig/rig.sh /usr/bin/env FRESH=1 PRE=/repo/e3/pre-install.sh \
     /repo/rig/session-wlroots.sh shots 1600x1000 /repo/e3/shot-apps.sh apps   # System Settings screenshots → $LAB/share/shots/
```

Inside the rig the repository's `research/lab` is mounted read-only at `/repo` and `$LAB/share` read-write at `/lab`. `rig.sh --root CMD` runs as root (for `pacman`), otherwise as user `lab`.

Caveats: `00-build-rig.sh` was assembled from the commands that were run one by one and has been syntax-checked but not executed end to end as a single script. Arch is a rolling distribution, so rebuilding later gives a newer Plasma; to reproduce 6.8.4 point `MIRROR` at a dated snapshot of the Arch Linux Archive (https://archive.archlinux.org/repos/2027/01/01/) [unverified that the script's `iso/latest` path exists there; the bootstrap tarball may have to come from the regular mirror]. pacman downloads stalled once behind the proxy ("Operation too slow"); the script therefore uses `--disable-download-timeout` and retries.

## 10. How this rig could become Bezel's automated test and screenshot harness

Two tiers, because of the render-device requirement found above.

**Tier 1: runs anywhere, no GPU (everything in it was exercised here).**

| Check | How | Catches |
|---|---|---|
| Package lint | parse every `metadata.json`: `KPackageStructure`, `KPlugin.Id` equals directory name, `Version` bumped; every name referenced in `defaults` exists in the repository | themes that install but are not listed; dangling references that Plasma would accept silently |
| Install, upgrade, remove cycle | `kpackagetool6 -t … -i/-u/-r` in a fresh `HOME`, assert the resulting tree | installer regressions |
| Apply semantics | `plasma-apply-lookandfeel -a org.…bezel.dark [--resetLayout]` offscreen, diff `~/.config/kdedefaults` against a golden file | a key that stopped being honoured after a Plasma update |
| Layout | headless `kwin_wayland --virtual` + `plasmashell` at 2256x1504@1.5, 2880x1920@2, 2560x1600@1.25, 1920x1200, 3440x1440, 1080x1920; read panels back through `evaluateScript` and compare | layout script errors, bad geometry branches, missing widgets (`panel.widgets()` must not contain unknown ids) |
| Wallpaper coverage | `pick.qml` (or `pick_repro.py`) over a list of resolutions; assert the expected file per resolution and that light and dark sets pick the same size | the tie and missing-size traps of section 5 |
| Installer script | run it in a fresh `HOME` inside the session; assert config values and that a second run is a no-op | idempotency |
| Uninstall | run it, assert that `kdedefaults` and user files are back to the pre-install snapshot | the stale keys of section 3.5 |
| Settings-page previews | labwc + grim screenshots of `kcmshell6 kcm_lookandfeel`, `kcm_colors` (and others) | missing preview image, "scheme not installed" banner |

**Tier 2: needs KWin compositing (a runner with `/dev/udmabuf` or a DRM render node; a Framework laptop also qualifies).** Same session script; add `spectacle -b -n -f -o out.png` after applying the theme; loop over the resolution and scale list with `kscreen-doctor`; open a fixed set of windows first (Dolphin, Konsole, System Settings) for README-quality shots; store PNGs as build artefacts and compare against the previous run for review. On such a machine also check `/dev/udmabuf` permissions for the test user. Whether a given hosted CI service provides the device has to be checked there (`ls -l /dev/udmabuf /dev/dri`).

Engineering notes for turning the lab scripts into a harness:
- Keep the namespace wrapper: one command, no leftovers, no root needed inside.
- Build the root file system once per Plasma version and cache it (tarball or container image); the tests themselves take seconds to a minute.
- A container works as well as the chroot as long as it can create a user session bus; nothing here needed systemd.
- Pin the package snapshot date and record `pacman -Q` output with every run; add a second image for the oldest Plasma version Bezel promises to support.
- Set `QT_FORCE_STDERR_LOGGING=1` and collect `kwin.log` / `plasmashell.log` as artefacts.

## Recommendations for Bezel

1. **Treat the Global Theme as the visible entry point, and add a small apply step for everything else.** Bezel Dark / Bezel Light as `Plasma/LookAndFeel` packages cover colours, icons, cursors, Plasma Style, decoration, border size, fonts (optional), window switcher, splash, default wallpaper and, on opt-in, the panel layout. Animation speed, KWin effects, cursor size, accent, lock screen and similar need a script using `kwriteconfig6 --notify`, `plasma-apply-*` and `evaluateScript`. Trade-off: two mechanisms, but each does only what it is reliable at.
2. **Do not rely on the layout script for configuration.** It can write any file, but it runs only when the user ticks "Desktop layout" (and loses their panels), sends no notification, and leaves keys behind. Use it for the panel layout only; keep it short and use only widgets that ship with plasma-desktop/plasma-workspace.
3. **Install real components and reference them by name**: `color-schemes/BezelDark.colors` and `BezelLight.colors`, `plasma/desktoptheme/bezel-*`, `aurorae/themes/Bezel*`, `wallpapers/Bezel/`, icons and cursors if any. Optionally also bundle `contents/colors` (harmless when a scheme of the same name is installed). Install all of them before applying, since nothing is validated.
4. **Decide deliberately which whitelisted keys Bezel sets.** Setting fonts, border size and button layout gives the full look but overrides the user's choices on every apply and survives a switch back to Breeze. A conservative default is to leave fonts and button layout out of `defaults` and offer them in the apply script.
5. **Ship an uninstall/restore command** that removes Bezel's packages and clears the stale `kdedefaults` keys listed in section 3.5 (or re-applies Breeze and then deletes those keys), and undoes what the apply script wrote. Record what was changed at install time.
6. **Wallpaper set for Framework-first, works-everywhere:** either one SVG per orientation named by size (for example `5120x2880.svg` and a portrait file) if the artwork survives cropping, or PNGs at 2880x1920 (3:2), 3840x2400 or 2560x1600 (16:10), 5120x2880 (16:9), 7680x2160 (32:9 and 21:9), 1440x2960 or larger portrait. Never ship small sizes next to large ones of the same aspect; keep light and dark sets identical in sizes; verify with `pick.qml`.
7. **Use the upgrade-or-install idiom and always pass `-t`**; copy wallpapers, colour schemes and Aurorae themes instead of using `kpackagetool6` for them.
8. **Write the decoration selection for 6.8 as `library=org.kde.kwin.aurorae.v2`**, and let the installer pick the library name by Plasma version if older releases are supported (or call `/usr/lib/kwin-applywindowdecoration`, which resolves it itself).
9. **Always include `contents/previews/preview.png` and `fullscreenpreview.jpg`**, produced by the Tier 2 harness.
10. **Adopt Tier 1 of the harness from day one**; it is cheap and would have caught every trap listed in the takeaways.

## Open questions and things to test

1. Visual verification of everything (section 8, first row): needs a compositing machine. First target: a Framework 13 running Plasma 6.8 with the lab packages.
2. Does `library=org.kde.kwin.aurorae` (v1) still render `__aurorae__svg__` themes on 6.8, so that one value works across versions? Test by writing it to `kwinrc` on a real session.
3. Does a hosted CI runner expose `/dev/udmabuf` or a DRM render node to unprivileged or root users? Run `ls -l /dev/udmabuf /dev/dri` there; if yes, run `rig/session.sh` and check `kwin.log` for "Found no render device".
4. Accent colour: `plasma-apply-colorscheme --accent-color` tints the colours but leaves no `AccentColor` setting (section 7.1). Decide whether Bezel's orange lives in the scheme itself (robust, recommended) or is also written as `kdeglobals [General] AccentColor`; and test on a real session whether applying a Global Theme resets an accent the user chose on the Colours page.
5. Which `kwinrc`/`kdeglobals` keys take effect on `ConfigChanged` alone and which need `reloadConfig` or a re-login (blur and other effects, cursor size)? Animation speed is notification-driven by source (section 7.3) but the visible effect still needs confirming.
6. Login behaviour: after updating an installed Bezel package, does anything refresh `kdedefaults` without re-applying? Expected no (section 3.8).
7. Day/night pair: set `AutomaticLookAndFeel=true`, `DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel` to the Bezel ids and confirm the switch and that `--keep-auto` behaves as described.
8. Layout reset with two or more screens and with a user-locked layout (`immutability`).
9. `kpackagetool6 -g -r` with a wrong id as root: does the Breeze fallback get deleted? Test only in a disposable root file system.
10. Qt SVG feature coverage for wallpaper artwork (gradients, filters, masks) at 2256x1504 to 7680x4320, and the time a large SVG takes to rasterise on login.
11. The same E2/E3/E5 suite on the oldest Plasma 6 release Bezel wants to support.

## Files in `research/lab/`

| Path | Content |
|---|---|
| `rig/00-build-rig.sh`, `rig/rig.sh` | build the chroot; run a command in it inside throwaway namespaces |
| `rig/session.sh` | headless KWin + plasmashell session runner (`FRESH`, `KDED`, `STRACE`, `PRE`, `ROTATE`, `NO_SHELL` knobs) |
| `rig/session-wlroots.sh` | labwc + grim fallback for application screenshots |
| `testpkgs/lookandfeel/org.example.bezeltest.dark/` | test Global Theme (standard and non-standard keys, bundled colours, layout scripts, splash) |
| `testpkgs/color-schemes/BezelTestUser.colors`, `testpkgs/desktoptheme/bezeltest-min/`, `testpkgs/aurorae/BezelTestDeco/` | small fixtures for E6 |
| `testpkgs/make-test-wallpapers.sh` | generates the wallpaper fixtures (no images are stored in the repository) |
| `e1/collect-e1.sh`, `e1/results/` | installed layouts, tool help texts, listings, versions |
| `e2/run-e2.sh`, `e2/results/*.diff` | apply semantics without a shell; config diffs for the normal and the broken theme |
| `e3/run-e3.sh`, `e3/pre-install.sh`, `e3/outputs.sh`, `e3/probe.sh`, `e3/shot-apps.sh`, `e3/shot.sh`, `e3/results/` | session experiments, panel read-backs, scripting transcript, geometry runs; `shot.sh` is the plasmashell-on-labwc attempt that fails (kept as a record) |
| `e4/pick.qml`, `e4/pick_repro.py`, `e4/results/picks.txt` | wallpaper selection through the real plugin and the standalone reproduction |
| `e5/run-e5.sh`, `e5/results/report.txt` | packaging, colour scheme, notify, Aurorae and user-override tests (T1 to T20) |
| `e6/svgfallback.qml`, `e6/live-accent-anim.sh` | the Plasma Style fallback probe that did not work outside plasmashell (kept for reference); live-session accent and animation-key check |
| `screenshots/*.png` | Global Theme page with the test theme; Colours page with the "not installed" warning |
