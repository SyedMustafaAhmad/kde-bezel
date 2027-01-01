# Plasma theming layers: the complete map of what is themable

Verified against: Plasma 6.8 (branch Plasma/6.8 source, KDE Frameworks master) · Researched: 2027-01-01

> Status: IN PROGRESS. Sections are being filled in as findings are verified. Anything marked TODO is not yet researched.

## Key takeaways for Bezel

- TODO (written last, after the deep dives are verified)

## A. Master table of every layer

TODO

## B. Interaction map: who draws which pixels, and who wins

TODO

## C. Deep dives

### C1. Login screen (SDDM and Plasma Login Manager)

There are two login managers in the Plasma 6.8 world, and they are themed in completely different ways. A theme installer has to detect which one is active (`systemctl is-enabled sddm plasmalogin`, or which of `/etc/sddm.conf.d` and `/etc/plasmalogin.conf` plus the `plasmalogin` system user exists) and branch.

#### C1.1 SDDM (still shipped and supported in 6.8; the only one that accepts third-party themes)

Status in 6.8: `sddm-kcm` is still released as part of Plasma 6.8.4 (`sddm-kcm/CMakeLists.txt:3` `PROJECT_VERSION "6.8.4"`) [source], and the Breeze SDDM theme is still installed by plasma-desktop (`plasma-desktop/CMakeLists.txt:19` `set(INSTALL_SDDM_THEME TRUE)`, installed to `${DATADIR}/sddm/themes/breeze`, lines 259-274) [source]. SDDM itself is not a KDE project (github.com/sddm/sddm); its last tagged release is 0.21.0 [community: SDDM ChangeLog, https://raw.githubusercontent.com/sddm/sddm/develop/ChangeLog].

**Theme structure** (a directory, conventionally `/usr/share/sddm/themes/<id>/`):

| File | Purpose | Evidence |
|---|---|---|
| `metadata.desktop` | Required. Group `[SddmGreeterTheme]` with `Name`, `Description`, `Author`, `License`, `Type=sddm-theme`, `Version`, `Screenshot=preview.png`, `MainScript=Main.qml`, `ConfigFile=theme.conf`, `TranslationsDirectory=translations`, `Theme-Id=<id>`, `Theme-API=2.0`, `QtVersion=6` | `plasma-desktop/sddm-theme/metadata.desktop` [source]; the KCM only lists directories that contain `metadata.desktop` (`sddm-kcm/src/themesmodel.cpp:183`) [source] |
| `QtVersion=6` | Selects the Qt 6 greeter binary (`sddm-greeter-qt6`). Without it SDDM runs the theme in the Qt 5 greeter, where Plasma 6 QML imports do not exist. Mandatory for any Plasma 6 era theme. | SDDM `docs/THEMING.md` ("Themes are run by a Qt 5 built sddm-greeter, unless the QtVersion property ... QtVersion=6") [docs] |
| `Main.qml` | The whole greeter UI in QML. Gets context objects `sddm` (login(), powerOff(), reboot(), suspend()...), `userModel`, `sessionModel`, `screenModel`, `keyboard`, and `config` (the merged theme.conf). | SDDM `docs/THEMING.md` [docs] |
| `theme.conf` | INI, read with QSettings. Free-form keys the theme's QML reads as `config.<key>`. Breeze uses `[General]` `type=image\|color`, `color=#1d99f3`, `background=<path>`, `showClock=true`, `showlogo=hidden\|shown`, `logo=<path>`, `fontSize=10`, `needsFullUserModel=false`. | `plasma-desktop/sddm-theme/theme.conf.cmake` [source] |
| `theme.conf.user` | Same format, same directory, written by System Settings as root. Non-empty values override `theme.conf`. The original `background` stays available to QML as `config.defaultBackground`. | SDDM `src/common/ThemeConfig.cpp` (reads `path + ".user"` and overlays it) [source, SDDM develop branch] |
| `preview.png` | Screenshot shown in System Settings. | `sddm-kcm/src/thememetadata.cpp:82` [source] |

**How the Breeze SDDM theme picks its background.** `Main.qml` feeds `config.type`, `config.color`, `config.background` into `Background.qml`, which shows an `Image` with `fillMode: Image.PreserveAspectCrop` and `sourceSize` bound to the screen size when `type === "image"`, otherwise a solid `Rectangle` (`plasma-desktop/sddm-theme/Main.qml:48-52`, `Background.qml:21-28`) [source]. The shipped default is one fixed file: `background=${KDE_INSTALL_FULL_WALLPAPERDIR}/Next/contents/images/5120x2880.png` (`theme.conf.cmake`) [source]. It is a single image cropped to fill, not a multi-resolution wallpaper package, so a Bezel SDDM theme should point at one large image that survives centre-cropping (see 07-wallpapers-and-assets.md). The Breeze theme's controls are drawn with `org.kde.plasma.components`, `org.kde.kirigami` and `org.kde.breeze.components` using `Kirigami.Theme.colorSet: Kirigami.Theme.Complementary` (`Main.qml:13-27`) [source], which means its colours come from the **sddm user's** `~/.config/kdeglobals` and `plasmarc`, not from the theme directory. That is why the "Apply Plasma Settings" button exists.

**SDDM daemon configuration** (which theme is active):

| File | Group | Key | Meaning | Evidence |
|---|---|---|---|---|
| `/usr/lib/sddm/sddm.conf.d/*.conf` | any | any | Distribution defaults (lowest priority) | `sddm-kcm/src/CMakeLists.txt:3` [source] |
| `/etc/sddm.conf.d/*.conf` | any | any | Admin drop-ins. System Settings writes `/etc/sddm.conf.d/kde_settings.conf` | `sddm-kcm/src/CMakeLists.txt:2`, `sddm-kcm/sddmauthhelper.cpp` (save) [source] |
| `/etc/sddm.conf` | any | any | Highest priority. The KCM deletes a key from here whenever it writes the same key to `kde_settings.conf`, so the old file cannot shadow the new one | `sddm-kcm/sddmauthhelper.cpp` (comment "hierarchically SDDM prefers etc/sddm.conf") [source] |
| any of the above | `[Theme]` | `Current` | Theme directory name | `sddm-kcm/src/sddmkcm.cpp:135` [source] |
| | `[Theme]` | `ThemeDir` | Where themes are searched (default `/usr/share/sddm/themes`) | SDDM `src/common/Configuration.h:53` [source, SDDM] |
| | `[Theme]` | `CursorTheme`, `CursorSize`, `Font` | Greeter cursor and font; written by the KCM's settings sync | `sddm-kcm/src/sddmkcm.cpp:208-239` [source] |
| | `[General]` | `DisplayServer`, `GreeterEnvironment`, `Numlock`, `InputMethod` | Greeter display server etc. Plasma ships an optional drop-in that makes the greeter run on `kwin_wayland` | `plasma-workspace/sddm-wayland-session/` [source] |

**How System Settings installs and applies an SDDM theme** (Colors & Themes > Login Screen (SDDM), module `kcm_sddm`):

1. "Get New..." uses KNewStuff with `sddmtheme.knsrc`: `Categories=SDDM Theme`, `InstallationCommand=sddmthemeinstaller -i %f`, `UninstallCommand=sddmthemeinstaller -u %f` (`sddm-kcm/sddmtheme.knsrc`) [source]. "Install From File" calls the same code path.
2. `sddmthemeinstaller` (and the KCM) call the KAuth action `org.kde.kcontrol.kcmsddm.installtheme` with an open file descriptor of the archive (`sddm-kcm/sddmthemeinstaller.cpp:57-68`) [source]. Every action of the helper has `Policy=auth_admin` (`sddm-kcm/kcm_sddm.actions`) [source], so polkit asks for an administrator password each time.
3. The root helper extracts the archive (zip, tar, compressed tar) into the first existing `sddm/themes` directory found in the XDG data dirs, normally `/usr/share/sddm/themes` (`sddm-kcm/sddmauthhelper.cpp`, `installtheme`) [source]. There is no per-user SDDM theme location: SDDM runs as its own system user and cannot read home directories.
4. Applying (the Apply button) calls `org.kde.kcontrol.kcmsddm.save`, which writes `[Theme] Current=<id>` to `/etc/sddm.conf.d/kde_settings.conf`, and, if the theme has a `ConfigFile`, writes `theme.conf.user` next to it: `type=image` plus `background=<file name>` after **copying the chosen image into the theme directory**, or `type=color`; plus `showClock` (`sddm-kcm/src/sddmkcm.cpp:116-143`, `sddm-kcm/sddmauthhelper.cpp` save) [source].
5. "Apply Plasma Settings..." calls `org.kde.kcontrol.kcmsddm.sync`: it copies the current user's `~/.config/fontconfig/`, `kdeglobals`, `plasmarc`, `kcminputrc`, `kwinoutputconfig.json` and `~/.local/share/kscreen/` into the `sddm` user's home, wipes that user's `~/.cache`, and writes `[Theme] CursorTheme`, `CursorSize`, `Font`, `[General] Numlock`, and `[X11] ServerArguments=-dpi N` to `kde_settings.conf` (`sddm-kcm/src/sddmkcm.cpp:162-299`, `sddm-kcm/sddmauthhelper.cpp` sync) [source]. Consequence: after sync, a Breeze-derived SDDM theme shows the user's colour scheme (including a Bezel colour scheme), Plasma Style, cursor and fonts. Caveat: the copied `kdeglobals` only names the colour scheme and embeds its colours; icon themes, cursor themes and fonts installed only under the user's home are **not** visible to the `sddm` user, so anything the login screen needs must be installed system-wide.

**Scripting it (no GUI):** everything above is plain root file writes, so an installer can do it with one privileged step:

```
# as root (pkexec or sudo):
install -d /usr/share/sddm/themes/bezel         # copy the theme directory here
printf '[Theme]\nCurrent=bezel\n' > /etc/sddm.conf.d/10-bezel.conf   # or kwriteconfig6 --file /etc/sddm.conf.d/kde_settings.conf --group Theme --key Current bezel
```

Writing `kde_settings.conf` directly keeps System Settings in agreement with the installer (the KCM reads and rewrites that file); a separate drop-in sorts before `kde_settings.conf` and would be overridden by it once the user touches the KCM. Test a theme without logging out: `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/bezel` [docs: SDDM THEMING.md gives `sddm-greeter --test --theme`; the `-qt6` binary name and `--test-mode` spelling are [unverified] for the packaged build and should be checked in the lab].

**Can a Global Theme set the SDDM theme?** No, not in 6.8. The Global Theme applier (`plasma-workspace/libklookandfeel/klookandfeelmanager.h:32-56`) has content flags for colours, widget style, window decoration, icons, Plasma Style, cursors, fonts, window switcher, splash, wallpaper, border size, desktop layout, titlebar layout and window placement, and nothing for the login screen [source]; a search of `klookandfeelmanager.cpp` and `kcms/lookandfeel/kcm.cpp` for `sddm` returns nothing [source]. It could not work without root anyway.

#### C1.2 Plasma Login Manager (PLM): new, not themable by third parties

- **What it is.** "Plasma Login provides a display manager for KDE Plasma, forked from SDDM and with a new frontend providing a greeter, wallpaper plugin integration and System Settings module (KCM)" (`plasma-login-manager/README.md`) [source]. It is released with Plasma (`plasma-login-manager/CMakeLists.txt:3` `PROJECT_VERSION "6.8.4"`) [source]. First shipped with Plasma 6.6 (the auth helper has a migration function `adjustPermissionsFromPlasma6_6()` with the comment "Plasma 6.6 ran some things as root. For 6.7 onwards we run them as the plasmalogin user", `plasma-login-manager/src/frontend/kcm/auth/plasmaloginauthhelper.cpp`) [source]. systemd is a hard requirement (`README.md`) [source].
- **Does it replace SDDM?** It is KDE's intended successor, but in 6.8 both exist and the distribution chooses. Fedora KDE switched its default to PLM in Fedora 44 (https://fedoraproject.org/wiki/Changes/PlasmaLoginManager) and CachyOS defaults to it [community: https://itsfoss.com/news/fedora-44-plasma-login-manager/]; Arch packages it as `plasma-login-manager` alongside `sddm` (https://wiki.archlinux.org/title/Plasma_Login_Manager) [community]. Which login manager each Framework-relevant distribution ships by default at 6.8 is an open item for 06-distribution-install-versioning.md and the lab.
- **How it is themed: it is not.** The greeter UI is compiled into the binary: `ecm_add_qml_module(plasma-login-greeter URI "org.kde.plasma.login" ...)` and `window->setSource(QUrl("qrc:/qt/qml/org/kde/plasma/login/Main.qml"))` (`plasma-login-manager/src/frontend/greeter/CMakeLists.txt`, `main.cpp:82`) [source]. There is no theme directory, no `metadata.desktop`, no `Current=` key. Third-party reporting agrees: "does not support arbitrary QML themes like SDDM does" [community: itsfoss link above].
- **What can be changed:**

| What | Where | How | Evidence |
|---|---|---|---|
| Wallpaper plugin | `/etc/plasmalogin.conf` `[Greeter] WallpaperPluginId` (default `org.kde.image`) | System Settings > Login Screen, or write the file as root | `plasma-login-manager/src/frontend/settings/plasmaloginsettingsbase.kcfg`, `plasmaloginsettingsdefaults.cpp:29` [source] |
| Wallpaper image and plugin options | `/etc/plasmalogin.conf` `[Greeter][Wallpaper][<pluginId>][General]` e.g. `Image=file:///var/lib/plasmalogin/wallpapers/<name>` | The KCM's root helper copies the chosen image into `~plasmalogin/wallpapers/` and rewrites the `Image` URL to point there | `plasma-login-manager/src/frontend/kcm/kcm.cpp:92-123`, `auth/plasmaloginauthhelper.cpp` save [source] |
| Show clock | `[Greeter] ShowClock` (default true) | same | kcfg above [source] |
| Distribution defaults | `/usr/lib/plasmalogin/defaults.conf`, `/usr/lib/plasmalogin/plasmalogin.conf.d/`, `/etc/plasmalogin.conf.d/` | lower-priority layers under `/etc/plasmalogin.conf` | `plasma-login-manager/src/frontend/settings/CMakeLists.txt:1-4`, `plasmaloginsettings.cpp` [source] |
| Colours, Plasma Style, fonts, cursor, keyboard layout, locale, display scale | copied from the current user into `~plasmalogin/.config/`: `kdeglobals`, `plasmarc`, `kcminputrc`, `kxkbrc`, `plasma-localerc`, `kwinoutputconfig.json`, `fontconfig/fonts.conf` | "Apply Plasma Settings" in the KCM, KAuth action `org.kde.kcontrol.kcmplasmalogin.sync` (`auth_admin`) | `plasma-login-manager/src/frontend/kcm/kcm.cpp:210-256`, `auth/plasmaloginauthhelper.cpp` sync, `auth/kcm_plasmalogin.actions` [source] |

- **Allowed wallpaper plugins are a hard-coded list** in the settings code: `org.kde.color`, `org.kde.image`, `org.kde.tiled`, `org.kde.haenau`, `org.kde.potd`, `org.kde.hunyango`, `online.knowmad.shaderwallpaper`; slideshow is excluded (`plasma-login-manager/src/frontend/settings/plasmaloginsettings.cpp`, `getWallpaperPlugins`) [source]. A custom Bezel wallpaper plugin would not be offered by the KCM (the Arch wiki documents setting `WallpaperPluginId` by hand as a workaround) [community].
- **Consequence for Bezel.** On PLM systems the achievable login look is: Bezel wallpaper + Bezel colour scheme + Bezel Plasma Style + cursor + fonts, on the stock Breeze greeter layout. That is a coherent result and needs only (a) a root write of the wallpaper config and image copy and (b) the settings sync. There is no D-Bus or CLI front end for the sync; an installer must either replicate the helper's file copies as root (copy the listed files into the `plasmalogin` user's home with correct ownership and clear its `.cache`) or tell the user to press the button.

### C2. Lock screen

**Where the lock screen lives in 6.8.** Not in the Global Theme. The lock screen QML is part of the Plasma **shell package** `org.kde.plasma.desktop`: `plasma-desktop/desktoppackage/contents/lockscreen/` (`LockScreen.qml`, `LockScreenUi.qml`, `MainBlock.qml`, `MediaControls.qml`, `config.qml`, `config.xml`) [source]. The greeter loads it from a `Plasma/Shell` package: `KPackage::PackageLoader::self()->loadPackage("Plasma/Shell")`, `m_mainQmlPath = package.fileUrl("lockscreenmainscript")` (`kscreenlocker/greeter/greeterapp.cpp:502-521`), where `lockscreenmainscript` is defined as `lockscreen/LockScreen.qml` by the shell package structure (`libplasma/src/plasma/packagestructure/shell/shellpackage.cpp:63-64`) [source]. The shell id comes from `plasmashellrc` `[Shell] ShellPackage`, falling back to `$PLASMA_DEFAULT_SHELL` and then `org.kde.plasma.desktop` (`kscreenlocker/settings/shell_integration.cpp`, `defaultShell`) [source]. If the QML fails to load, a built-in fallback (`qrc:/fallbacktheme/LockScreen.qml`) is used so the user is never locked out (`greeterapp.cpp:364-368`) [source].

**Can a look-and-feel package still override the lock screen? No.** This is the most common piece of outdated advice. The Plasma/LookAndFeel package structure in 6.8 defines only `defaults`, `layouts/defaults`, `plasmoidsetupscripts/`, `colors`, `previews/*`, `logout/Logout.qml`, `splash/Splash.qml`, `windowswitcher/WindowSwitcher.qml` and `layouts/` (`plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:19-52`) [source], and even its `logout` entry is vestigial because the logout greeter now loads the shell package too (`plasma-workspace/logout-greeter/main.cpp:85-86`) [source]. The contents of the stock Breeze Global Theme per release, read from the repository tree of each branch (`plasma-workspace/lookandfeel/org.kde.breeze/contents`, via the invent.kde.org API) [source]:

| Plasma branch | Directories inside the Breeze look-and-feel package |
|---|---|
| 6.0 | defaults, layouts, **lockscreen**, **logout**, **osd**, previews, splash, **systemdialog** |
| 6.1, 6.2, 6.3 | defaults, layouts, logout, osd, previews, splash, systemdialog (lock screen moved to the shell package in 6.1) |
| 6.4, 6.5, 6.6 | defaults, layouts, logout, previews, splash, systemdialog (OSD removed) |
| 6.7 | defaults, layouts, logout, previews, splash (system dialog removed) |
| 6.8 | defaults, layouts, previews, splash (logout moved to the shell package) |

So the lock screen, logout screen, OSD and system dialogs that Plasma 5 and early Plasma 6 Global Themes could replace are no longer replaceable by a Global Theme. Replacing them in 6.8 would mean shipping a whole alternative **shell package** (a fork of `org.kde.plasma.desktop` with `X-Plasma-FallbackPackage`) and switching `plasmashellrc [Shell] ShellPackage` to it, which also replaces panel/widget furniture QML and is certain to break on Plasma updates. Not recommended; listed only for completeness.

**What is themable on the lock screen without touching QML:**

| What | File, group, key | Values | Evidence |
|---|---|---|---|
| Wallpaper plugin | `~/.config/kscreenlockerrc` `[Greeter] WallpaperPlugin` | default `org.kde.image`; any installed Plasma/Wallpaper plugin id | `kscreenlocker/settings/kscreenlockersettings.kcfg` [source] |
| Wallpaper image and plugin options | `kscreenlockerrc` `[Greeter][Wallpaper][<pluginId>][General]`, e.g. `Image=`, `FillMode=`, `Color=` (keys are those of the wallpaper plugin's own `config/main.xml`) | image path, file URL, or wallpaper package path | `kscreenlocker/settings/wallpaper_integration.cpp:54` [source] |
| Clock and media controls | `kscreenlockerrc` `[Greeter][LnF][General]` `alwaysShowClock` (true), `hideClockWhenIdle` (false), `showMediaControls` (true) | bool | `kscreenlocker/settings/shell_integration.cpp:51`, `plasma-desktop/desktoppackage/contents/lockscreen/config.xml` [source] |
| Colours, fonts, icons, Plasma Style | follow the user's session settings (the greeter runs as the user and reads `kdeglobals` / `plasmarc`) | n/a | greeter is a normal user process using `PlasmaQuick` and Kirigami [source: `kscreenlocker/greeter/greeterapp.cpp`] |
| Lock behaviour (timeout, grace, lock on resume) | `kscreenlockerrc` `[Daemon]` `Autolock`, `Timeout`, `LockGrace`, `LockOnResume` ... | not theming; see 05-beyond-theming-configuration.md | kcfg above [source] |

**Setting the lock screen wallpaper from a script** (no root, works in 6.8; the greeter is started fresh on every lock and re-reads the file):

```
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General \
              --key Image "file:///home/USER/.local/share/wallpapers/Bezel/"
# optional, if the wallpaper has a letterbox colour:
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key FillMode 2
```

`plasma-apply-wallpaperimage` only changes the desktop wallpaper through the plasmashell scripting interface; there is no `plasma-apply-*` tool for the lock screen [source: no such tool exists in `plasma-workspace/kcms/*` or `plasma-workspace/wallpapers`; check list in section A]. Preview without locking: `/usr/lib/kscreenlocker_greet --testing` (path is `/usr/libexec/` or `/usr/lib/<triplet>/libexec/` on some distributions) (`kscreenlocker/greeter/main.cpp:106`) [source].

**Does a Global Theme set the lock screen wallpaper?** The 6.8 applier has a `Wallpaper` content flag driven by `[Wallpaper] Image=` in the package `defaults`, and no code path that writes `kscreenlockerrc` (`grep -i lock plasma-workspace/libklookandfeel/klookandfeelmanager.cpp` finds nothing relevant) [source]. So the desktop wallpaper can come from the Global Theme; the lock screen wallpaper needs the script above. (Detail of the wallpaper flag: 04-global-theme-internals.md.)

### C3. Splash screen (ksplash)

- **Format.** A splash screen is a **Plasma/LookAndFeel package** that contains `contents/splash/Splash.qml` (package key `splashmainscript`) and optionally `contents/previews/splash.png` (`plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:37,43-44`) [source]. It can therefore live inside the Global Theme package itself (as Breeze does: `plasma-workspace/lookandfeel/org.kde.breeze/contents/splash/`) or be a standalone look-and-feel package that contains nothing but a splash. Install roots: `~/.local/share/plasma/look-and-feel/<id>/` or `/usr/share/plasma/look-and-feel/<id>/`.
- **The QML contract.** The root item gets an integer property `stage` that is advanced 1..6 as the session starts (`plasma-workspace/ksplash/ksplashqml/splashapp.cpp:29-128`); the Breeze splash fades in at stage 2 and fades the spinner at stage 5 (`.../org.kde.breeze/contents/splash/Splash.qml`) [source]. The window is created per screen and sized to the screen, so the QML must lay itself out relative to `parent`/`Kirigami.Units.gridUnit`, never with pixel constants.
- **Selection.** `~/.config/ksplashrc` `[KSplash]` `Theme=<look-and-feel package id>` (default `org.kde.breeze.desktop`) and `Engine=KSplashQML` (or `none` to disable) (`plasma-desktop/kcms/ksplash/splashscreensettings.kcfg`; `plasma-workspace/ksplash/ksplashqml/splashapp.cpp:58-60`) [source]. `startplasma` launches `ksplashqml <Theme>` (`plasma-workspace/startkde/startplasma.cpp:563`) [source]. If `Theme` is unset, ksplashqml falls back to the active Global Theme id from `kdeglobals [KDE] LookAndFeelPackage`, and if the chosen QML fails to load it falls back to the default package (`splashwindow.cpp:89-125`) [source].
- **System Settings page.** Colors & Themes > Splash Screen (`kcm_splashscreen`); lists every look-and-feel package that has a `splashmainscript`, plus "None" (`plasma-desktop/kcms/ksplash/kcm.cpp:158-167`) [source]. KDE Store category "Plasma 6 Splashscreens", installed by KNewStuff as a `Plasma/LookAndFeel` kpackage (`plasma-desktop/kcms/ksplash/ksplash.knsrc`) [source].
- **Global Theme.** Yes, selected automatically: when the applied package contains a splash, the applier writes `ksplashrc [KSplash] Theme=` with the value of `[ksplashrc][KSplash] Theme` from the package `defaults`, or the package's own id if that key is absent, and sets `Engine=KSplashQML` (`plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:108-120, 536-545`) [source]. There is "no way to set none as splash in the l&f" (source comment, line 119).
- **Command line.** `kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.example.bezel.dark` ; test with `ksplashqml --test --window <id>` [unverified flags; the binary accepts a theme id as positional argument per `startplasma.cpp:563`].
- **Light/dark.** The splash is a static QML file inside a package; to get a dark and a light splash, each of the two Global Theme packages carries its own `splash/`.

### C4. Icons

**Format.** A freedesktop icon theme: a directory named after the theme id containing `index.theme` and size/context subdirectories of SVG or PNG files. KDE's loader reads these `[Icon Theme]` keys: `Name`, `Comment`, `Inherits` (list), `Directories`, `ScaledDirectories`, `Hidden`, `Example`, `DisplayDepth`, `FollowsColorScheme`, `KDE-Extensions` (file extensions to look for; default `.png,.svgz,.svg,.xpm`), plus per-directory groups with `Size`, `Scale`, `Context`, `Type`, `MinSize`, `MaxSize` (`kiconthemes/src/kicontheme.cpp:605-640`) [source].

**Search paths.** Every `icons/` directory in the XDG data dirs, then `pixmaps/`, then Qt resources: so `~/.local/share/icons/<id>/` (user) and `/usr/share/icons/<id>/` (system) (`kiconthemes/src/kicontheme.cpp:558-600`) [source]. `~/.icons` is not in KDE's icon search path (it is only used for cursors, see C5); Flatpak also calls it legacy [docs: Flatpak desktop-integration].

**Inheritance and fallback order.** Current theme, then each theme in `Inherits=` recursively, then the Qt fallback theme (`breeze`, forced by `BreezeIcons::initIcons()`), then `hicolor` last (`kiconthemes/src/kiconloader.cpp:511-545`, `kicontheme.cpp:87-92`) [source]. So a tiny theme that ships ten icons and declares `Inherits=breeze,hicolor` is complete: everything it does not ship resolves to Breeze.

**How Breeze icons recolour.** Two conditions, both required:

1. The theme's `index.theme` has `FollowsColorScheme=true` (`kicontheme.cpp:625`; Breeze sets it in `commonthemeinfo.theme.in`, https://invent.kde.org/frameworks/breeze-icons/-/raw/master/icons/commonthemeinfo.theme.in) [source].
2. The SVG contains `<style type="text/css" id="current-color-scheme">` and its shapes use `class="ColorScheme-…"` with `fill:currentColor`.

At load time `KIconLoaderPrivate::processSvg` replaces the **content** of that one `<style id="current-color-scheme">` element with a generated stylesheet and leaves everything else untouched (`kiconthemes/src/kiconloader.cpp:670-712, 721`) [source]. The generated classes are exactly (`kiconthemes/src/kiconcolors.cpp:13-26`) [source]:

| CSS class | Colour it receives (normal state) | Source of the colour |
|---|---|---|
| `.ColorScheme-Text` | window text | `palette.windowText()` |
| `.ColorScheme-Background` | window background | `palette.window()` |
| `.ColorScheme-Highlight` | selection background | `palette.highlight()` |
| `.ColorScheme-HighlightedText` | selection text | `palette.highlightedText()` |
| `.ColorScheme-PositiveText` / `-NeutralText` / `-NegativeText` | semantic colours | `KColorScheme(Window).foreground(...)` |
| `.ColorScheme-Accent` | accent | `palette.accent()` (QPalette::Accent) |

In the selected state Text/Highlight swap and the accent is blended 85/15 with the highlighted-text colour so folders do not vanish on a selection (`kiconcolors.cpp:106-131`) [source].

**Folder colour following the accent.** The full-colour Breeze folder icons paint the folder body with `class="ColorScheme-Accent"` (https://invent.kde.org/frameworks/breeze-icons/-/raw/master/icons/places/64/folder.svg: first `<path … class="ColorScheme-Accent">`, with darker and lighter overlays as semi-transparent black/white) [source], while the 16 px monochrome folder uses `ColorScheme-Text`. So folders follow whatever accent the colour scheme or the user's accent choice yields, with zero work from a theme. A Bezel colour scheme with an orange accent gives orange folders in Dolphin automatically.

**Light and dark.** `breeze` declares `Inherits=hicolor`; `breeze-dark` declares `Inherits=breeze,hicolor` and only contains generated copies whose embedded default stylesheet has light colours (https://invent.kde.org/frameworks/breeze-icons/-/raw/master/icons/breeze-dark.theme.in and `icons/CMakeLists.txt` "generate-symbolic-dark") [source]. KDE apps recolour at runtime and would be fine with plain `breeze` on a dark scheme; `breeze-dark` exists for consumers that do **not** apply the stylesheet (GTK apps, Electron trays, anything using the raw SVG). A dark Global Theme should therefore still select a dark-variant icon theme.

**Applying.** System Settings > Colors & Themes > Icons (`kcm_icons`); it writes `kdeglobals [Icons] Theme=<id>` and notifies running apps. CLI: `/usr/lib/…/libexec/plasma-changeicons <id>` (installed to LIBEXECDIR, not on PATH: `plasma-workspace/kcms/icons/CMakeLists.txt:46`) [source]. Global Theme: yes, `[kdeglobals][Icons] Theme=` in `defaults` (`klookandfeelmanager.cpp:85, 472-474`) [source]. KDE Store category "KDE Icon Theme", installed to `~/.local/share/icons` (`plasma-workspace/kcms/icons/icons.knsrc`) [source]. `kde-gtk-config` then mirrors the name to GTK (`gtk-icon-theme-name`, GSettings `icon-theme`, XSettings `Net/IconThemeName`) (`kde-gtk-config/kded/gtkconfig.cpp:175-182`) [source].

**What shipping a small "Bezel" icon theme would involve.**

```
~/.local/share/icons/Bezel/index.theme
    [Icon Theme]
    Name=Bezel
    Comment=Bezel icons (overrides on top of Breeze)
    Inherits=breeze,hicolor
    FollowsColorScheme=true
    KDE-Extensions=.svg
    Directories=places/64,places/48,places/32,places/22,places/16,apps/48,status/22
    [places/64]
    Size=64
    Context=Places
    Type=Fixed
    ...one group per directory...
~/.local/share/icons/Bezel/places/64/start-here-kde.svg  (launcher logo), folder*.svg, ...
~/.local/share/icons/Bezel-Dark/index.theme   -> Inherits=Bezel,breeze-dark,hicolor
```

- **Lookup is per theme first, then per size, and name fallback happens inside a theme before the next theme is tried** (`kiconthemes/src/kiconloader.cpp:806-845`: for each theme in the chain, `iconPathByName(name, size, MatchBest)`, then the same for the name with its last `-word` removed, and only then the next theme) [source]. Two consequences: (1) if Bezel ships `folder.svg` at 64 px only, a 16 px request gets the 64 px full-colour icon scaled down instead of Breeze's purpose-drawn monochrome 16 px icon, so ship every size Breeze ships for each name you override; (2) if Bezel ships `folder` but not `folder-documents`, `folder-download`, `folder-music` and the rest, those names fall back to Bezel's plain `folder` and never reach Breeze's specific icons, so override whole icon families or none.
- Monochrome icons should use the `current-color-scheme` stylesheet and classes so they recolour; full-colour ones can use `ColorScheme-Accent` to follow the accent.
- The dark variant needs either real dark copies or nothing at all if every shipped SVG uses the stylesheet classes and the theme only needs to look right in KDE apps (GTK apps would then render the light defaults).
- The icons most worth overriding for a branded look: `start-here-kde` and `start-here-kde-plasma` (Kickoff launcher button), `folder*` and the `user-*`/places set, `preferences-system`, `computer`/`computer-laptop`, `distributor-logo-*`. Do not use Framework's logo as the launcher icon without permission (see 01-framework-brand-and-design.md).
- No cache step is required. KDE's loader will use a GTK `icon-theme.cache` file if one exists, but ignores it when it is older than the theme directory (`kiconthemes/src/kicontheme.cpp:192-300`) [source]; so either ship none, or regenerate it with `gtk-update-icon-cache` after every change.
- Risk: low. The icon theme spec and the stylesheet classes have been stable since Plasma 5; `ColorScheme-Accent` is the newest class.

### C5. Cursors

**Two formats coexist in 6.8, in one theme directory:**

| Sub-directory | Format | Who reads it | Evidence |
|---|---|---|---|
| `cursors/` | XCursor binary files (multi-size bitmaps, animation frames), aliases as symlinks | everything: X11, XWayland, GTK, Qt client-side cursors, SDDM | freedesktop/X11 convention |
| `cursors_scalable/` | one directory per cursor: `<name>.svg` (SVG Tiny 1.2; several for animations) + `metadata.json` (array of `{filename, nominal_size, hotspot_x, hotspot_y, delay}`), aliases as symlinks | KWin (Wayland compositor-drawn cursors) and KDE's cursor previews | `breeze/cursors/svg-cursor-format.md`, `breeze/cursors/svg-cursor-format.schema.json`, `kwin/src/utils/svgcursorreader.cpp:27-59,114` [source] |

KWin **prefers** `cursors_scalable` and only falls back to `cursors` when the SVG directory is absent (`kwin/src/utils/cursortheme.cpp:246-249`) [source]. SVG cursors are what make the pointer sharp at fractional scales (150 %, 175 %, 200 % on Framework panels) and at large accessibility sizes, so a Bezel cursor theme should ship both directories, exactly as Breeze does (`breeze/cursors/Breeze/Breeze/{cursors,cursors_scalable,index.theme}`) [source].

**`index.theme`:** `[Icon Theme]` with `Name=`, `Comment=`, `Inherits=<other cursor theme>` (KWin follows `Inherits` for missing cursors: `cursortheme.cpp:250-254`) [source].

**Search paths (KWin):** `$XCURSOR_PATH` if set, otherwise `~/.icons` followed by `<each XDG data dir>/icons` (`kwin/src/utils/cursortheme.cpp:201-222`) [source]. User install: `~/.local/share/icons/<id>/` or `~/.icons/<id>/` (the KDE Store installer uses `~/.icons`: `InstallPath=.icons` in `plasma-workspace/kcms/cursortheme/xcursor/xcursor.knsrc`) [source]. System: `/usr/share/icons/<id>/`. Cursor and icon themes share the `icons/` namespace, so a cursor theme and an icon theme must not use the same directory name unless they are deliberately one directory.

**Applying.** System Settings > Colors & Themes > Cursors; config `kcminputrc [Mouse] cursorTheme=<id>`, `cursorSize=<n>` (`plasma-workspace/kcms/cursortheme/cursorthemesettings.kcfg`) [source]. CLI: `plasma-apply-cursortheme <id>` (on PATH) [source: `kcms/cursortheme/CMakeLists.txt:71`]. Global Theme: yes, `[kcminputrc][Mouse] cursorTheme=` in `defaults` (`klookandfeelmanager.cpp:89, 484-486, 658`) [source]; cursor **size** is not part of the Global Theme. KDE Store category "X11 Mouse Theme" (the name is historical). `kde-gtk-config` mirrors theme and size to GTK (`gtk-cursor-theme-name`, GSettings `cursor-theme`, XSettings `Gtk/CursorThemeName`) [source: `gtkconfig.cpp:202-223`]. The login screen gets it through the SDDM/PLM settings sync (C1), but only if the cursor theme is installed system-wide.

**Build pipeline used by Breeze** (worth copying): author one SVG per cursor at nominal size 24 with an invisible rectangle `id="hotspot"`, render PNGs with Inkscape, run `xcursorgen` for `cursors/`, and deploy the original SVGs plus generated `metadata.json` to `cursors_scalable/` (`breeze/cursors/README.md`, `breeze/cursors/src/`) [source].

**Is a custom cursor worth it?** It is the most labour-intensive asset (about 70 cursor names plus aliases, animated `wait`/`progress`) and the least noticed. Recommendation: v1 selects `breeze_cursors` (dark arrow) for Bezel Light and `Breeze_Light` (light arrow) for Bezel Dark or the reverse by taste; a custom cursor is a later, optional item.

### C6. Fonts

**Can a theme change fonts? Yes, a Global Theme can.** The applier has a `Fonts` content flag, set when the package `defaults` contains any of `[kdeglobals][General] font`, `fixed`, `smallestReadableFont`, `toolBarFont`, `menuFont` or `[kdeglobals][WM] activeFont`, and it writes those six keys (`plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:95-97, 258-313, 511-520`) [source]. Whether the System Settings UI applies the Fonts part by default when the user clicks a Global Theme (as opposed to it being an opt-in checkbox) is covered in 04-global-theme-internals.md.

**Where font settings live:**

| Setting | File, group, key | Default | Evidence |
|---|---|---|---|
| General UI font | `kdeglobals [General] font` | Noto Sans 10 | `plasma-workspace/kcms/fonts/fontssettings.kcfg` [source] |
| Fixed width | `kdeglobals [General] fixed` | Hack 10 | same |
| Small | `kdeglobals [General] smallestReadableFont` | Noto Sans 8 | same |
| Toolbar | `kdeglobals [General] toolBarFont` | Noto Sans 10 | same |
| Menu | `kdeglobals [General] menuFont` | Noto Sans 10 | same |
| Window title | `kdeglobals [WM] activeFont` | Noto Sans 10 | same |
| Anti-aliasing, hinting, sub-pixel | `kdeglobals [General] XftAntialias`, `XftHintStyle`, `XftSubPixel` and the user's `~/.config/fontconfig/fonts.conf` | system | `plasma-workspace/kcms/fonts/fontsaasettings.cpp:172-188`, `kxftconfig.cpp:194-208` [source] |
| Forced DPI (X11 only) | `kcmfonts [General] forceFontDPI` | 0 | `fontsaasettingsbase.kcfg` [source] |

Values are `QFont::toString()` strings, e.g. `font=Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1` (family, point size, pixel size, style hint, weight, …); the field count differs between Qt 5 and Qt 6, so generate the string with Qt 6 or copy it from a machine where the font was set through System Settings [unverified: exact field list; confirm in the lab by setting the font in System Settings and reading `kdeglobals`].

Fonts also propagate to GTK (`gtk-font-name`, GSettings `font-name`, `document-font-name`, `monospace-font-name`) through `kde-gtk-config` (`gtkconfig.cpp:158-173`) [source], and to the login screen through the SDDM/PLM sync (C1).

**Bundling a font for a user-level install: feasible.**

- fontconfig scans `~/.local/share/fonts/` (XDG data home) by default; Plasma's own font installer uses exactly `QStandardPaths::GenericDataLocation + "/fonts/"` for personal fonts (`plasma-workspace/kcms/kfontinst/dbus/Folder.cpp:58`) [source]. Copy the `.ttf`/`.otf` files there and run `fc-cache -f`; no root. Flatpak exposes that directory to sandboxed apps as `/run/host/user-fonts` [docs: https://raw.githubusercontent.com/flatpak/flatpak-docs/master/docs/desktop-integration.rst].
- The login screen cannot see user fonts (different user). If the login screen must use the bundled font, it has to be installed to `/usr/share/fonts` or `/usr/local/share/fonts` as root.
- **Failure mode to design for:** if a Global Theme names a font family that is not installed, fontconfig silently substitutes another family; nothing breaks, but metrics change. So the font must be installed **before** the Global Theme is applied, which a plain "pick it in System Settings" flow cannot guarantee. Either the installer installs the font first, or the Global Theme leaves fonts alone.
- **Licensing.** Only bundle fonts whose licence permits redistribution: SIL Open Font License 1.1 (most open fonts, for example Inter, IBM Plex, Noto, Hack) allows bundling with software provided the licence text and copyright notice travel with the font files and the font is not sold by itself; Reserved Font Names must not be reused for modified versions. Apache-2.0 fonts (Roboto) are also fine. Framework's marketing typeface must be checked before any use: if it is a commercial face it cannot be bundled, and an OFL look-alike has to be chosen instead (see 01-framework-brand-and-design.md) [unverified here: which typeface Framework uses].
- **Recommendation:** do not change fonts in v1 unless the design truly depends on it. Plasma's default (Noto Sans 10) is hinted for the fractional scales Framework panels need, ships everywhere, and covers every script. If Bezel wants a signature face, make it an installer option ("also install and apply the Bezel font"), ship the OFL files in the repository, install to `~/.local/share/fonts/bezel/`, then write the six keys.

### C7. GTK, libadwaita and Flatpak

#### C7.1 What Plasma does for GTK applications (host-installed)

A kded module, `gtkconfig` from `kde-gtk-config`, starts with the session, registers `org.kde.GtkConfig` on the session bus, applies everything once at start-up (`applyAllSettings()`), and then watches `kdeglobals`, `kwinrc`, `kcminputrc` and `breezerc` for changes (`kde-gtk-config/kded/gtkconfig.cpp:36-58`) [source]. It re-applies **all** settings whenever `kdeglobals [KDE] LookAndFeelPackage` changes, i.e. on every Global Theme switch (`gtkconfig.cpp:394-397`) [source]. It writes through five channels:

| Channel | File or store | Used by |
|---|---|---|
| GTK 3 / GTK 4 ini | `~/.config/gtk-3.0/settings.ini`, `~/.config/gtk-4.0/settings.ini`, group `[Settings]` | GTK 3 and 4 apps on start (`config_editor/settings_ini.cpp:51`, `utils.h:14` versions {3,4}) [source] |
| GTK 2 rc | `~/.gtkrc-2.0` (or `$GTK2_RC_FILES`) | GTK 2 apps (`config_editor/gtk2.cpp:40`) [source] |
| GSettings/dconf | schema `org.gnome.desktop.interface` (and `.sound`, `.wm.preferences`, `.peripherals.mouse`) | GTK apps on Wayland, live updates; also what Flatpak reads to choose a GTK theme extension (`config_editor/gsettings.cpp`) [source] |
| XSettings | `~/.config/xsettingsd/xsettingsd.conf`, then SIGHUP or start `xsettingsd` | GTK apps on X11 and XWayland (`config_editor/xsettings.cpp:54-95`) [source] |
| User CSS | `~/.config/gtk-{3,4}.0/gtk.css` gets `@import 'colors.css';` and `~/.config/gtk-{3,4}.0/colors.css` is regenerated | the Breeze GTK theme's colour variables (`config_editor/custom_css.cpp:53-101`) [source] |

What is synchronised (`gtkconfig.cpp:158-386`) [source]:

| Plasma setting | GTK key(s) written |
|---|---|
| GTK theme name (chosen in Application Style > "Configure GNOME/GTK Application Style…", default `Breeze`) | `gtk-theme-name`, GSettings `gtk-theme`, XSettings `Net/ThemeName`; for GTK 2 a `<name>-dark`/`-Dark` sibling is picked when dark is preferred |
| Dark preference | `gtk-application-prefer-dark-theme`, GSettings `color-scheme` = `prefer-dark` or `prefer-light` |
| Colour scheme | `colors.css` with about 90 `@define-color <name>_breeze #rrggbb;` lines |
| Icon theme, cursor theme and size, UI font, fixed font, sound theme | the matching `gtk-*` keys and GSettings |
| Toolbar style, icons on buttons/in menus, scrollbar click behaviour, double-click time, cursor blink, animations on/off | matching keys |
| Title-bar button order; for theme `Breeze` also rendered button images | `gtk-decoration-layout`, GSettings `button-layout`, plus `window_decorations.css` and `assets/` in `~/.config/gtk-{3,4}.0/` |
| X11/XWayland scale | `Gdk/WindowScalingFactor`, `Gdk/UnscaledDPI`, `gtk-xft-dpi` |

Three details that matter for a theme:

1. **Dark or light is decided by one number.** `preferDarkTheme()` returns true when `qGray(kdeglobals [Colors:Window] BackgroundNormal) < 192` (`kde-gtk-config/kded/configvalueprovider.cpp:193-201`) [source]. The portal uses the identical rule for `org.freedesktop.appearance color-scheme` (xdg-desktop-portal-kde `src/settings.cpp:266-280`, Plasma/6.8 branch, https://invent.kde.org/plasma/xdg-desktop-portal-kde/-/raw/Plasma/6.8/src/settings.cpp) and so does Qt's own `Qt::ColorScheme` for KDE apps (`plasma-integration/qt6/src/platformtheme/khintssettings.cpp:471-485`) [source]. Design constraint: Bezel Light's window background must have gray value >= 192 (e.g. #C0C0C0 or lighter; any near-white qualifies) and Bezel Dark's must be < 192, or GTK, libadwaita, Firefox and Chromium will pick the wrong mode.
2. **Colour sync only works with the GTK theme named `Breeze`.** The generated names all end in `_breeze` (`theme_bg_color_breeze`, `theme_selected_bg_color_breeze`, `theme_titlebar_background_breeze`, …: `configvalueprovider.cpp:348-498`) and are consumed only by breeze-gtk's stylesheets (`breeze-gtk/src/_colors.scss:12-56` declares the same names with the comment "KCM'd") [source]. Any other GTK theme ignores `colors.css`. So the cheapest way to get GTK 3/4 apps into Bezel colours is: **do not ship a GTK theme at all; keep GTK theme = Breeze and ship a good KDE colour scheme.** Title bars of GTK client-side-decorated windows take the `Header` colour set if the scheme has one, else the `[WM]` colours (`configvalueprovider.cpp:463-499`) [source].
3. **Live update.** GTK 3 apps reload colours without restart through the `colorreload-gtk-module` GTK module that the daemon adds to `gtk-modules` (`gtkconfig.cpp:353-364`, `custom_css.cpp:104-117`) [source]; GTK 4 has no module support, so GTK 4 apps pick up new colours on next start.

The old "Apply colors to non-Qt applications" X-resources exporter (`krdb`) no longer exists in 6.8: the only remaining `xrdb` call is the XWayland DPI/cursor setup in `plasma-workspace/startkde/plasma-setup-xwayland/main.cpp:88-90` [source]. Pure-X toolkits (Xt, Tk, Motif) are not themed.

#### C7.2 libadwaita applications (GNOME apps, GTK 4 + libadwaita)

- libadwaita ignores the GTK theme name by design, so "Breeze" is not applied and the `_breeze` colour definitions are unused. Neither `breeze-gtk` nor `kde-gtk-config` contains any libadwaita handling (`grep -ri adwaita breeze-gtk/src kde-gtk-config` matches only an unrelated GTK 2 comment) [source].
- What does reach libadwaita: dark/light (GSettings `color-scheme` and the portal), and the **accent colour**: the KDE portal publishes `org.freedesktop.appearance accent-color` as an `(ddd)` RGB tuple taken from `palette().highlight()` (xdg-desktop-portal-kde `src/settings.cpp:287-291`) [source]. libadwaita 1.6 and later follow the portal accent colour [unverified: version number from memory; libadwaita snaps arbitrary accents to its own fixed palette of nine colours, so an orange Bezel accent would appear as libadwaita's orange, not the exact hex]. Also font, icon theme, cursor.
- Result without extra work: libadwaita apps look like stock Adwaita in the right light/dark mode with an approximately matching accent. That is coherent enough and is what every KDE user already sees.
- Optional deeper match (companion step, not a theme feature): append libadwaita named-colour overrides to `~/.config/gtk-4.0/gtk.css` (`@define-color window_bg_color …; @define-color headerbar_bg_color …; @define-color accent_bg_color …;` etc.). GTK 4 always loads the user `gtk.css`, and `kde-gtk-config` only appends its own `@import 'colors.css';` line if missing and otherwise preserves the file's content (`custom_css.cpp:53-76`) [source], so a second `@import 'bezel-adwaita.css';` line survives. Risks: this file is global (applies in light and dark mode alike, so the installer must rewrite it when the user switches Bezel Dark/Light), newer libadwaita prefers CSS variables over `@define-color` [unverified], and GNOME developers consider this unsupported. Treat as an opt-in extra.

#### C7.3 Flatpak applications

| Piece | Reaches the sandbox? | How | Evidence |
|---|---|---|---|
| Dark/light preference, accent colour, reduced motion | Yes | Settings portal `org.freedesktop.appearance` (`color-scheme`, `accent-color`, `reduced-motion`) | xdg-desktop-portal-kde `src/settings.cpp:211-300` [source] |
| KDE colour scheme in Flatpak **Qt/KDE** apps | Yes | Inside a sandbox the KDE platform theme calls the portal `Settings.ReadAll("org.kde.kdeglobals.*")`, rebuilds a temporary KConfig from every `Colors:*` group and creates the palette from it; it also follows live changes | `plasma-integration/qt6/src/platformtheme/khintssettings.cpp:69-77, 427-446, 526-541`; the portal exports **all** groups and keys of `kdeglobals` under `org.kde.kdeglobals.<Group>` (`settings.cpp:396-425`) [source] |
| Widget style in Flatpak Qt apps | Only if the style exists inside the runtime | `org.kde.Platform` ships Breeze; other styles need an `org.kde.KStyle.<Name>` extension from Flathub (Kvantum has one). A compiled style installed on the host (Klassy, Darkly) does not exist in the sandbox, so the app falls back down the list breeze, oxygen, fusion | Flatpak docs "Instructions for Qt themes" [docs]; fallback list `khintssettings.cpp:98-114` [source] |
| GTK theme in Flatpak GTK 3 apps | Only as an extension | Flatpak reads the host's GSettings `gtk-theme` (which `kde-gtk-config` sets) and auto-installs the matching `org.gtk.Gtk3theme.<Name>` extension if the remote has it; `Breeze` and `Breeze-Dark` exist on Flathub, a private "Bezel" GTK theme would not | Flatpak docs "Instructions for Gtk themes" [docs]; [unverified: current Flathub contents] |
| KDE colours in Flatpak **GTK** apps | **No, by default** | `colors.css` lives in `~/.config/gtk-3.0/` and `~/.config/gtk-4.0/`, which the sandbox cannot read; the Breeze GTK extension therefore shows stock Breeze colours | Flatpak docs: "Fontconfig config files from the host are not exposed"; host `~/.config` is not exposed without a permission [docs] |
| Icon themes | Yes, both system and user | `/usr/share/icons` at `/run/host/share/icons`, `$XDG_DATA_HOME/icons` at `/run/host/user-share/icons` | Flatpak docs "Icons" [docs] |
| Cursor theme | Yes (same icon directories) | as above | [docs] |
| Fonts | Yes, both system and user | `/usr/share/fonts` at `/run/host/fonts`, `$XDG_DATA_HOME/fonts` at `/run/host/user-fonts`; host fontconfig **configuration** is not exposed | Flatpak docs "Fonts" [docs] |
| Window decoration | Yes for server-side decorated windows (KWin draws it outside the sandbox) | n/a | architecture |

**Are Flatpak overrides needed?** Not for a coherent result; yes for exact GTK colours. The one override that closes the gap is read-only access to the two GTK config directories:

```
flatpak override --user --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro
```

This lets the Breeze GTK extension inside the sandbox import the host's `colors.css` (and `window_decorations.css`). It is a global per-user permission change, so it must be **opt-in, explained, and reversible** (`flatpak override --user --nofilesystem=…`), never applied silently by a theme installer. Without it, Flatpak GTK 3 apps are Breeze with Breeze's default blue, in the correct light/dark mode.

#### C7.4 Snap applications

Snaps do not see host theme directories. GTK and icon themes reach them only through theme snaps connected over the `gtk-3-themes` / `icon-themes` content interfaces (the common set lives in the `gtk-common-themes` snap), Qt styles only from the KDE content snaps. A private theme is therefore invisible to snaps; they fall back to Adwaita/Yaru or Breeze defaults and follow dark/light through the portal [community, unverified in this research]. Relevant mainly on Ubuntu/Kubuntu, where Firefox is a snap: Firefox still follows dark/light.

#### C7.5 What a theme must ship or do so GTK and Flatpak apps look coherent

1. Ship a KDE colour scheme whose `Colors:Window/BackgroundNormal` is clearly on the right side of gray 192, with a full `Colors:Header` set (GTK header bars use it).
2. Leave the GTK theme at `Breeze` (do not ship a GTK theme). Optionally assert it from the installer: `qdbus6 org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme Breeze` (`kde-gtk-config/kded/gtkconfig.cpp:43-45, 136-144`; interface XML at `plasma-workspace/kcms/style/org.kde.GtkConfig.xml`) [source].
3. Select icon and cursor themes that exist system-wide or under `~/.local/share/icons`, so host GTK apps and Flatpaks both find them.
4. Document (and offer as an option) the Flatpak override above and, if wanted, the libadwaita CSS extra.
5. Accept what cannot be themed: libadwaita widget shapes, Snap apps, GTK 4 apps until restart, Electron apps (C10).

### C8. Sound themes

- **Format.** freedesktop Sound Theme specification: `<datadir>/sounds/<id>/index.theme` with group `[Sound Theme]` (`Name`, `Comment`, `Inherits`, `Directories`, `Hidden`, `Example`) and one group per directory giving `OutputProfile=stereo`; sound files are named after the event id (`dialog-warning.oga`, `message-new-instant.oga`, `desktop-login.oga`, …). Ocean, the default, has one `stereo/` directory with about 50 `.oga` (Ogg Vorbis) files (`ocean-sound-theme/ocean/index.theme`, `ocean-sound-theme/ocean/stereo/`) [source]. Missing sounds fall back through `Inherits` and finally to the `freedesktop` theme (`plasma-workspace/kcms/soundtheme/kcm_soundtheme.cpp:71, 395-415`) [source].
- **Paths.** User `~/.local/share/sounds/<id>/`, system `/usr/share/sounds/<id>/`; the KCM scans every `sounds/` directory in the XDG data dirs (`kcm_soundtheme.cpp:130-138`) [source].
- **Selection.** System Settings > Colors & Themes > System Sounds (`kcm_soundtheme`): `kdeglobals [Sounds] Theme=<id>` (default `ocean`) and `Enable=true|false` (`plasma-workspace/kcms/soundtheme/soundthemesettings.kcfg`) [source]. The KCM can install a theme from a zip/tar archive into `~/.local/share/sounds/` (`kcm_soundtheme.cpp:304-337`) [source]; it has no KDE Store ("Get New") integration in 6.8 (no `.knsrc` in `kcms/soundtheme/`) [source]. CLI: `kwriteconfig6 --file kdeglobals --group Sounds --key Theme bezel`. Plasma notifications read the key when playing (`plasma-workspace/libnotificationmanager/notifications.cpp:1072-1088`) [source]; `kde-gtk-config` mirrors it to GTK (`gtk-sound-theme-name`, GSettings `org.gnome.desktop.sound theme-name`) (`gtkconfig.cpp:184-200`) [source].
- **Global Theme.** Not selectable: the applier has no sound flag (`klookandfeelmanager.h:32-56`) [source]. Needs the one `kwriteconfig6` line from an installer.
- **Worth it?** Original sound design is a project of its own. Framework's brand is visual and hardware-centred; v1 should keep Ocean. If Bezel ever ships sounds, a minimal theme can override a handful of events and `Inherits=ocean`.

### C9. Plymouth, GRUB, systemd-boot

Everything in this section is outside the user session: it needs root, lives in `/usr`, `/etc` and `/boot`, differs per distribution, and a mistake can leave a machine that does not boot cleanly. None of it can be reached by a Global Theme.

**Plymouth (boot splash between boot loader and login screen).**

| Item | Fact | Evidence |
|---|---|---|
| Theme location | `/usr/share/plymouth/themes/<name>/<name>.plymouth` plus images/script; no per-user location | `plymouth-kcm/src/CMakeLists.txt:4` (`PLYMOUTH_THEMES_DIR`) [source] |
| Theme file | INI `[Plymouth Theme]` `Name=`, `Description=`, `ModuleName=script\|two-step\|…`, then a module group, e.g. `[script] ImageDir=…, ScriptFile=…` | `breeze-plymouth/breeze/breeze.plymouth.cmake` [source] |
| Selection | `/etc/plymouth/plymouthd.conf` `[Daemon] Theme=<name>`; on Debian/Ubuntu also the `default.plymouth` alternative | `plymouth-kcm/src/CMakeLists.txt:5`, `plymouth-kcm/src/helper.cpp:75-150` [source] |
| Takes effect only after an **initramfs rebuild** | The theme is copied into the initramfs. Standard command: `plymouth-set-default-theme -R <name>` | https://wiki.archlinux.org/title/Plymouth ("Every time a theme is changed, the initramfs must be rebuilt") [community] |
| System Settings page | Colors & Themes > Boot Splash Screen (`kcm_plymouth`, separate package `plymouth-kcm`, often not installed by default); KAuth `auth_admin` for save/install/uninstall | `plymouth-kcm/src/kcmplymouth_actions.actions` [source] |
| The KCM's rebuild step knows only two tools | It runs `/usr/sbin/update-initramfs -u` if present and `/usr/bin/mkinitcpio -P` if present, with a 15-minute timeout. There is **no dracut branch** (`grep -c dracut plymouth-kcm/src/helper.cpp` = 0), so on dracut distributions (Fedora, openSUSE) the KCM changes the config but does not rebuild the initramfs | `plymouth-kcm/src/helper.cpp:154-180` [source] |
| KDE Store | Category "Plymouth Themes", installed through `kplymouththemeinstaller` (root) | `plymouth-kcm/src/plymouth.knsrc` [source] |
| Breeze's own theme | `breeze-plymouth` (script module, Plasma logo, spinner; build-time branding variables for distro name/logo/colours) | `breeze-plymouth/README.md` [source] |

The important point for a Framework-focused theme: the common default Plymouth theme is **`bgrt`**, "a variation of Spinner that keeps the OEM logo if available" (Arch wiki, which also states Arch defaults to it) [community]. On Framework hardware the firmware logo is Framework's own, so a stock system already boots with the vendor logo and a spinner on black, with no flicker between firmware and Plymouth. That is arguably the most "Framework" boot splash possible and it costs nothing. Replacing it with a custom Plymouth theme would be a downgrade in polish and adds root, initramfs and per-distribution risk. [unverified: that Fedora KDE and other target distributions default to `bgrt`; check `plymouth-set-default-theme` in the lab.]

**GRUB.** A theme is a directory with `theme.txt` (plus fonts in `.pf2`, images), enabled by `GRUB_THEME="/boot/grub/themes/<name>/theme.txt"` in `/etc/default/grub` and regenerating the config with `grub-mkconfig -o /boot/grub/grub.cfg` (Fedora: `grub2-mkconfig`, different output path) [community: https://wiki.archlinux.org/title/GRUB/Tips_and_tricks]. KDE ships an optional `breeze-grub` theme. Many distributions hide the GRUB menu entirely on single-boot systems, so most users would never see a theme. GRUB resolution handling (`GRUB_GFXMODE`) on HiDPI panels is its own source of bugs.

**systemd-boot.** There is no theme mechanism: it is a text menu whose only appearance knob is `console-mode` in `loader.conf`; a unified kernel image can embed one BMP splash (`ukify --splash=…`) [community: https://wiki.archlinux.org/title/Systemd-boot, https://wiki.archlinux.org/title/Unified_kernel_image].

**Verdict.** Not worth it for v1, and possibly never. Keep the stock `bgrt` boot (vendor logo), and make the *hand-over* coherent instead: login screen background and colours (C1), KSplash (C3) and the desktop wallpaper should share a background tone so the sequence firmware logo > login > splash > desktop reads as one design. If boot theming is ever added it must be a separate, explicitly opt-in, root-run script with a tested undo, per distribution.

### C10. Konsole, Kate, Firefox, Chromium/Electron, terminal programs

**Konsole** (versions are KDE Gear, not Plasma; checked on the `release/26.12` branch and master)

| Item | Fact | Evidence |
|---|---|---|
| Colour scheme format | INI file `<Name>.colorscheme`: groups `[Background]`, `[Foreground]`, `[Color0]`..`[Color7]`, each also as `…Intense` and `…Faint`, key `Color=R,G,B`; plus `[General]` (`Description`, `Opacity`, `Blur`, `Wallpaper`, …) | `konsole/data/color-schemes/Breeze.colorscheme` [source] |
| Paths | `~/.local/share/konsole/*.colorscheme` (user), `/usr/share/konsole/` (system) | `konsole/src/colorscheme/ColorSchemeManager.cpp:107-134` [source] |
| Profiles | `~/.local/share/konsole/<Name>.profile`; `[Appearance] ColorScheme=<scheme name>`, `Font=`; `[General] Name=`, `Parent=` | `konsole/src/profile/Profile.cpp:52-96`, `ProfileReader.cpp:37` [source] |
| Default profile | `~/.config/konsolerc [Desktop Entry] DefaultProfile=<file>.profile` | `konsole/src/profile/ProfileManager.cpp:63-74, 508-518` [source] |
| **Automatic light/dark profile switching** | `konsolerc [LightDarkTheme] SyncProfileWithSystemTheme=true`, `LightThemeProfile=<profile name>`, `DarkThemeProfile=<profile name>`; Konsole listens to `QStyleHints::colorSchemeChanged` and switches profile | `konsole/src/settings/konsole.kcfg:246-258`, `konsole/src/MainWindow.cpp:1137-1157`, `ProfileManager.cpp:290-307`; present in `release/26.08` and `release/26.12` [source] |
| Global Theme | Not selectable | applier has no Konsole flag [source] |
| KDE Store | "Konsole Color Schemes", installed to `~/.local/share/konsole` | `konsole/data/konsole.knsrc` [source] |
| Automation | Fully scriptable without root: drop two `.colorscheme` files and two `.profile` files, then three `kwriteconfig6` lines into `konsolerc`. Changing `DefaultProfile` overrides a user's existing default, so the installer should ask or only set the light/dark sync keys when they are unset | design note |

The Konsole window chrome (tabs, menus) follows the normal colour scheme and widget style; only the terminal area needs the Konsole scheme. Yakuake and the embedded terminals in Dolphin and Kate use the same profiles (konsolepart falls back to `konsolerc`: `ProfileManager.cpp:69-74`) [source].

**Kate, KWrite, KDevelop and every KTextEditor user (KSyntaxHighlighting themes)**

- Format: one JSON file `<name>.theme` with `metadata` (`name`, `revision`), `editor-colors` (`BackgroundColor`, `TextSelection`, `CurrentLine`, `IconBorder`, …) and `text-styles` (`Normal`, `Keyword`, `String`, `Comment`, …). Loaded from `org.kde.syntax-highlighting/themes/` in every XDG data dir, i.e. `~/.local/share/org.kde.syntax-highlighting/themes/` for a user install (KSyntaxHighlighting `src/lib/repository.cpp:250-262, 354`, https://invent.kde.org/frameworks/syntax-highlighting/-/raw/master/src/lib/repository.cpp) [source].
- **Automatic selection, with a hook a theme can use.** KTextEditor's "Automatic Color Theme Selection" option defaults to true (`"Auto Color Theme Selection"`, KTextEditor `src/utils/kateconfig.cpp:695`) and then calls `Repository::themeForPalette(qGuiApp->palette())` [source]. That function returns the first theme whose `BackgroundColor` **equals** the palette's Base colour and whose `TextSelection` equals the palette's Highlight colour; failing that, the first theme with only the background equal; failing that, "Breeze Dark" if Base lightness < 128 else "Breeze Light" (`repository.cpp:184-210`) [source].
- Consequence: if Bezel ships `bezel-dark.theme` and `bezel-light.theme` whose `BackgroundColor` is exactly the colour scheme's `Colors:View/BackgroundNormal` (and `TextSelection` exactly `Colors:Selection/BackgroundNormal`), every KTextEditor application switches to the Bezel syntax theme automatically whenever the Bezel colour scheme is active, with no configuration written. If the user picks a different accent colour the selection colour no longer matches but the background still does, so the Bezel theme is still chosen (second rule). This only needs the files in place: a Global Theme cannot install them, an installer can.

**Firefox**

- Follows dark/light automatically (it reads the desktop preference; on Plasma that is the portal/GSettings value driven by the 192 gray rule in C7) and uses the system accent for a few native widgets. Its toolbar, tabs and menus are not themed by anything in Plasma.
- A real Firefox theme is a WebExtension "static theme": `manifest.json` with a `theme` object (colours such as `frame`, `toolbar`, `tab_background_text`, images) and optionally a `dark_theme` object that Firefox applies when it is in dark mode, so **one add-on can carry both Bezel Light and Bezel Dark and switch with the system** [docs: https://raw.githubusercontent.com/mdn/content/main/files/en-us/mozilla/add-ons/webextensions/manifest.json/dark_theme/index.md and `…/theme/index.md`].
- Automation: not cleanly. Release builds only install signed add-ons; the supported silent route is an enterprise policy file (`/etc/firefox/policies/policies.json`, `ExtensionSettings`), which is root and system-wide and changes how Firefox labels itself ("managed by your organisation"). The unprivileged route (`userChrome.css` in each profile plus a `user.js` pref flip) is fragile, profile-specific and breaks on Firefox updates [unverified: details from memory]. Flatpak and Snap builds keep profiles in different directories.
- Recommendation: publish the static theme on addons.mozilla.org and link it from the README as a one-click extra. Do not touch Firefox from the installer.

**Chromium, Chrome, Electron**

- Chromium follows dark/light for web content and its own UI, and has an Appearance setting to use the GTK or Qt toolkit colours; with that enabled the frame picks up colours from the desktop [unverified: exact option names and how much follows the KDE scheme in current versions]. Custom themes are Web Store extensions; silent installation again needs managed-policy files as root.
- Electron apps (VS Code, Discord, Slack, Signal, Obsidian) ship their own UI. At most they follow dark/light, many need it set per app, and none read KDE colours. VS Code and similar have their own theme marketplaces. This is the visible limit of any desktop theme; documenting it honestly is better than trying to patch it.

**Terminal programs (shell prompts, vim/neovim, tmux, bat, btop, fzf, …)**

- Anything that sticks to the 16 ANSI colours is themed by the Konsole colour scheme for free. That is the only automatic layer.
- Programs with their own true-colour themes need a file each, in each program's own format; there is no shared standard. A theme project can ship optional snippets in an `extras/` folder (as many popular palettes do) but should not write into users' dotfiles.
- Light/dark switching inside terminal programs is per program; do not promise it.

### C11. Application styles, Qt Quick styles and Union

**How a Qt application decides what draws its widgets in 6.8** (`plasma-integration/qt6/src/platformtheme/`) [source]:

| Application type | Style used | Decided by | Evidence |
|---|---|---|---|
| QtWidgets app | the QStyle plugin named in `kdeglobals [KDE] widgetStyle`, then fallbacks `breeze`, `oxygen`, `fusion`, `windows` | platform theme hint `StyleNames` | `khintssettings.cpp:98-114` |
| Qt Quick Controls app that is a `QApplication` (most KDE apps: System Settings, Discover, Dolphin's QML parts) | `org.kde.desktop` (qqc2-desktop-style), which paints Qt Quick controls **through the current QStyle**, so it follows `widgetStyle` automatically; **unless** `widgetStyle` is `Union` and the `org.kde.union` QML module is installed, in which case `org.kde.union` | `setQtQuickControlsTheme()` | `kdeplatformtheme.cpp:368-397` |
| Qt Quick app that is only a `QGuiApplication` (Plasma Mobile style apps) | `org.kde.breeze` (qqc2-breeze-style), pure QML, follows the colour scheme but not the QStyle | same function | `kdeplatformtheme.cpp:380-387` |
| Explicit override | `QT_QUICK_CONTROLS_STYLE` environment variable always wins | same function | `kdeplatformtheme.cpp:372-378` |
| Plasma shell (panels, widgets, popups) | none of the above: PlasmaComponents drawn from Plasma Style SVGs | libplasma / KSvg | see B |

**The options for a theme author:**

| Option | What it is | Install | Select | Needs compiled code | Update risk | Comment |
|---|---|---|---|---|---|---|
| **Breeze** | KDE's default QStyle (C++), recolours fully from the colour scheme; options in `~/.config/breezerc` `[Common]`/`[Style]` | preinstalled | `widgetStyle=Breeze` (default) | no | none | Shapes, radii and spacing are fixed in C++; only colours and a few options (`breeze/kstyle/breeze.kcfg`) change. See 09-style-colors-decorations.md |
| **Fusion / Windows** | Qt built-in styles | preinstalled | `widgetStyle=Fusion` | no | none | Not a design choice; fallback only |
| **Kvantum** | Third-party SVG-driven QStyle engine: a theme is `<Name>.svg` + `<Name>.kvconfig` under `~/.config/Kvantum/<Name>/`; active theme in `~/.config/Kvantum/kvantum.kvconfig` `[General] theme=` | engine must be installed from distro packages (compiled); theme files are user-level | `widgetStyle=kvantum` (a Global Theme can set that key) plus the Kvantum config file (a Global Theme cannot write it) | engine yes, theme no | medium: engine must be rebuilt for each Qt minor; rendering glitches with some KDE apps; Kvantum draws its own colours and does **not** follow the KDE colour scheme or accent | Gives full control of widget shapes without writing C++, at the price of a dependency the "pick it in System Settings" flow cannot install [unverified: paths and keys from memory; confirm in 08-prior-art.md] |
| **Klassy, Darkly, Lightly forks** | Forks of the Breeze C++ style (and usually the decoration) with different shapes | compiled plugin in `/usr/lib/qt6/plugins/styles/`; not in most distro repositories (AUR, COPR, OBS, manual build) | `widgetStyle=<Name>` | **yes, and root** | **high**: they link against private Breeze/KDecoration APIs and routinely break on Plasma minor releases until rebuilt | Not viable as a dependency of an "easy install" theme [unverified: current maintenance state; see 08-prior-art.md] |
| **Union** | KDE's new cross-toolkit style engine, see below | preinstalled with Plasma 6.8 (engine); style = user-level files | `widgetStyle=Union` + `unionStyle=<id>` | engine preinstalled; a style is **CSS, no compiled code** | high today (in development), expected to become the supported path | The only route to custom widget shapes that is both user-installable and upstream |

**Union in detail (status as of Plasma 6.8.4)**

- **What it is.** "A style engine designed to provide a unified style description to a set of separate output styles" (`union/README.md`) [source]: one style definition (input plugin) rendered by several output plugins. In the 6.8 branch the inputs are `css` and `plasmasvg`, the outputs are `qtquick` (a Qt Quick Controls style, `org.kde.union`), `qtwidgets` (a QStyle named `Union`) and `kirigami` (tree of `plasma/union` at `Plasma/6.8`, commit 6285567) [source].
- **Release status.** Union has been released with Plasma since 6.7 (tags `v6.7.0` 2026-06-11, `v6.8.0` 2026-10-08, `v6.8.4` 2026-11-23 in `plasma/union`) and **plasma-workspace 6.8 requires it at build time** (`plasma-workspace/CMakeLists.txt:362` `find_package(Union … CONFIG REQUIRED)`) [source]. It is not the default. The QtWidgets style registers itself as **"Union (In Development)"**, "An in-development style engine intended to unify the various styling systems in KDE", with `Hidden=true` (`union` Plasma/6.8 `src/output/qtwidgets/union.themerc`) [source], and System Settings attaches this warning to every Union style: "This style is using the Union style engine which is still under development. Some things may look or behave incorrectly when using this style." (`plasma-workspace/kcms/style/ui/main.qml:169-170`) [source]. Where the QtWidgets output has no styling for an element it falls back to `QCommonStyle` (`union/doc/qtwidgets/index.qdoc`) [source].
- **How it is selected in 6.8.** System Settings > Colors & Themes > Application Style lists Union styles in the same grid as QStyle plugins (`plasma-workspace/kcms/style/kcmstyle.cpp:68-75`) [source]. Choosing one writes `kdeglobals [KDE] widgetStyle=Union` and `unionStyle=<style id>` (`kcms/style/ui/main.qml:209-211`, `stylesettings.kcfg`) [source]. The Plasma platform plugin reads `[KDE] unionStyle` (default `breeze`) and follows changes live (`union` Plasma/6.8 `src/platform/plasma/PlasmaPlatformPlugin.cpp:18-41`) [source]. Per-application test: `UNION_STYLE_NAME=<id>` and `QT_QUICK_CONTROLS_STYLE=org.kde.union` (`union/README.md`; env var present in the 6.8 sources) [source].
- **Theme format.** A directory named after the style id: `metadata.json` plus `contents/css/style.css` (entry point, normally only `@import` lines) and `contents/images/` for assets referenced as `url(../images/x.svg)`. Styles are found in `union/styles/` under every XDG data dir; user installs go to `~/.local/share/union/styles/<id>/` (`union` `src/PlatformPlugin.cpp:25, 35`; structure from `doc/working-with-styles.qdoc` on master) [source]. Redistribution format: a `.unionstyle` file (tar.gz). Tooling: `union-styletool create|install|uninstall|update|package|list|inspect` (`tools/styletool/styletool.cpp` in the 6.8 branch) [source]; System Settings has "install from file" for `.unionstyle` (`kcms/style/ui/main.qml:245-251`) [source]. The stock styles are `breeze`, `breeze-mobile`, `breeze-rtl` (`src/input/css/styles/`) [source]. The CSS dialect is Union's own subset parsed by `cxx-rust-cssparser`; media queries are not implemented yet (source comment, `PlasmaPlatformPlugin.cpp:56-59`) [source].
- **Can a Global Theme select a Union style?** Half. The applier writes `widgetStyle` (so `widgetStyle=Union` works) but has no code for `unionStyle` (`grep unionStyle plasma-workspace/libklookandfeel` finds nothing) [source], so the style id would have to be written separately. A `.unionstyle` file also cannot be carried inside a look-and-feel package.
- **KDE Store.** No Union category is wired into System Settings in 6.8 (the style KCM's only `.knsrc` is `gtk_themes.knsrc`) [source].
- **Should Bezel plan for it now?** Plan for it, do not depend on it. For v1 keep `widgetStyle=Breeze` and put the whole identity into the layers that are stable: colour scheme, Plasma Style, window decoration, icons, wallpapers. Keep the design tokens (radii, spacing, border weights, state colours) in one source file so that a `bezel` Union style can be generated later. Prototype a Union style in the lab as an experimental extra ("Bezel widgets (preview)") to learn the CSS dialect; promote it to default only when upstream removes the "In Development" label. Note that two checked branches already differ (6.8 requires Qt 6.9, master requires Qt 6.10; `styletool` and the element documentation appeared in 6.8), so a Union style written today will need maintenance every Plasma release.

## D. What a Global Theme cannot reach

TODO

## Recommendations for Bezel

TODO

## Open questions and things to test

TODO
