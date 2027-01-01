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

TODO

### C5. Cursors

TODO

### C6. Fonts

TODO

### C7. GTK, libadwaita and Flatpak

TODO

### C8. Sound themes

TODO

### C9. Plymouth, GRUB, systemd-boot

TODO

### C10. Konsole, Kate, Firefox, Chromium/Electron, terminal programs

TODO

### C11. Application styles, Qt Quick styles and Union

TODO

## D. What a Global Theme cannot reach

TODO

## Recommendations for Bezel

TODO

## Open questions and things to test

TODO
