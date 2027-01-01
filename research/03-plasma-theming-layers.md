# Plasma theming layers: the complete map of what is themable

Verified against: Plasma 6.8 (branch Plasma/6.8 source, KDE Frameworks master) · Researched: 2027-01-01

Scope: the overview of every themable layer in Plasma 6.8, how each is applied, and how the layers interact. Depth on Global Theme internals is in 04, non-theme configuration in 05, distribution in 06, wallpapers in 07, colour scheme / Plasma Style / decoration specifications in 09.

Evidence tags: [source] read in current source code (paths are relative to the local KDE checkouts, branch Plasma/6.8 for Plasma repositories and master for Frameworks, Konsole and the developer docs); [docs] official documentation; [tested] executed; [community] forum, wiki or press; [unverified] from memory or a single weak source. Nothing in this file was executed on a live Plasma session; items that need a live test are listed at the end.

## Key takeaways for Bezel

- **A Plasma 6.8 Global Theme is mostly a selector, not a container.** Applying one sets: colour scheme, widget-style name, window decoration, icons, Plasma Style, cursor theme, six fonts, task switcher, splash, border size, and the *default* wallpaper (shown wherever the user has not chosen a wallpaper explicitly); and, only if the user ticks "Desktop and window layout" (off by default), the panel layout, title-bar buttons and window placement (`plasma-workspace/libklookandfeel/klookandfeelmanager.h:32-56`, `kcms/lookandfeel/kcm.cpp:259`) [source]. It contains only defaults, a layout script, previews, a splash and a task switcher; every other asset must already be installed (D1).
- **Old advice is wrong for 6.8: a Global Theme can no longer restyle the lock screen, logout screen, OSD or system dialogs.** Those directories were removed from the look-and-feel package one release at a time (lock screen 6.1, OSD 6.4, system dialogs 6.7, logout 6.8); the lock and logout QML now live in the shell package and the OSD is compiled into plasmashell (table in C2) [source].
- **Therefore an installer is required.** "Install, open System Settings, pick Bezel Dark" works natively for the appearance half, but only after a user-level installer has placed the assets; and an explicitly set desktop or lock screen wallpaper, sounds, Konsole, Kate, cursor size, accent reset and day/night pairing are outside the Global Theme and need a script (D4). None of that needs root.
- **The login screen is the only part of the core experience that needs root, and there are now two login managers.** SDDM (still shipped in 6.8) accepts QML themes in `/usr/share/sddm/themes`; Plasma Login Manager (new in 6.6, default on fresh Fedora KDE installs since Fedora 44) has **no theme support at all**, only a wallpaper setting and a copy of the user's colours/Plasma Style/fonts (C1). A "background + settings sync" step gives the same result on both.
- **Dark versus light is computed from one number:** window background gray < 192 means dark, in kde-gtk-config, the portal and Qt alike (C7.1). Both Bezel schemes must sit clearly on the correct side or GTK, libadwaita, Firefox and wallpaper variants flip.
- **GTK apps follow the KDE colour scheme only while the GTK theme is `Breeze`.** kde-gtk-config writes `_breeze`-suffixed colour definitions to `~/.config/gtk-{3,4}.0/colors.css`; any other GTK theme ignores them. Do not ship a GTK theme. libadwaita apps get dark/light and accent only; Flatpak GTK apps need an optional read-only override to see the colours; Flatpak Qt apps get the full colour scheme through the portal (C7).
- **A Plasma Style without a `colors` file follows the colour scheme and accent; with one it is pinned.** One Bezel Plasma Style can serve both Dark and Light (B3).
- **A user's existing accent colour overrides the scheme's focus, hover, link and selection colours** when the scheme is applied; `TitlebarIsAccentColored` and `TintFactor` in the `.colors` file control how far an accent spreads (B3) [source].
- **`Colors:Header` is the single source of title-bar colour** for the Breeze decoration, Breeze-styled tool areas and GTK header bars; without it the legacy `[WM]` colours are used (B3) [source].
- **Breeze icons recolour themselves** from eight stylesheet classes, and the full-colour folder icons use `ColorScheme-Accent`, so folders follow the Bezel accent with no icon work. A small override icon theme is feasible but must ship whole icon families at every size, because name fallback happens inside a theme before Breeze is consulted (C4) [source].
- **Cursor themes need two formats in 6.8:** `cursors_scalable/` (SVG + metadata.json, preferred by KWin, sharp at fractional scale) and `cursors/` (XCursor, for everything else) (C5) [source].
- **Custom widget shapes are the expensive part.** Compiled styles and decorations (Klassy, Darkly, Breeze forks) need root and break on updates; Kvantum needs its engine installed and ignores the colour scheme; Union (CSS styles in `~/.local/share/union/styles/`, selected by `widgetStyle=Union` + `unionStyle=<id>`) ships with 6.8 but is officially "In Development" and a Global Theme can set only half of its selection (C11) [source]. v1 should stay on Breeze.
- **Two free automatic hooks:** KTextEditor picks the syntax theme whose background equals the palette's base colour, so a correctly coloured `bezel-*.theme` file selects itself; Konsole can switch between a light and a dark profile with the system (`konsolerc [LightDarkTheme]`) (C10) [source].
- **Sound themes, Plymouth and GRUB are not selectable by a Global Theme.** Sounds are one user-level key; boot theming needs root plus an initramfs rebuild, and the widely used default `bgrt` splash keeps the firmware (vendor) logo on screen, so on Framework hardware the best boot theme is probably the one already there (C8, C9; confirm per distribution).
- **Plasma 6.8 is Wayland-only** (no X11 session file in plasma-workspace 6.8, no 6.8 branch of kwin-x11); X11 matters just for XWayland apps and login greeters (A, reading notes) [source].
- **Command-line tools exist for the main layers** (`plasma-apply-lookandfeel`, `-colorscheme`, `-desktoptheme`, `-cursortheme`, `-wallpaperimage`; `plasma-changeicons` and `kwin-applywindowdecoration` in libexec); everything else is `kwriteconfig6` on documented keys (A1).

## A. Master table of every layer

Reading notes:

- The table is split into two halves with the same row numbers, because eleven columns do not fit a readable Markdown table. A1 answers "what is it and how is it applied"; A2 answers "can a Global Theme pick it, and what does it cost".
- User paths assume default XDG locations (`~/.local/share` = XDG data home, `~/.config` = XDG config home). System paths are `/usr/share/...` (or `/usr/local/share`, or any other entry of `$XDG_DATA_DIRS`).
- System Settings module names are the 6.8 names read from each module's JSON metadata: the "Colors & Themes" group (category id `themes`) contains Global Theme, Colors, Application Style, Plasma Style, Window Decorations, Icons, Pointers, System Sounds, Splash Screen, Login Screen (SDDM), Boot Splash Screen; "Login Screen" (Plasma Login Manager) and "Screen Locking" sit under Security & Privacy; Wallpaper and Animations under Appearance; Task Switcher under Window Management; Fonts under the fonts category (`kcm_*.json` `X-KDE-System-Settings-Parent-Category` in plasma-workspace, plasma-desktop, kwin, kscreenlocker, sddm-kcm, plasma-login-manager, plymouth-kcm) [source].
- Session type: Plasma 6.8 is Wayland-only. plasma-workspace 6.8 installs only `wayland-sessions/plasma.desktop` (`plasma-workspace/login-sessions/CMakeLists.txt`); the 6.7 branch still had `plasmax11.desktop.cmake` in that directory, and the separate `plasma/kwin-x11` repository has branches up to `Plasma/6.7` and none for 6.8 (invent.kde.org repository listings) [source]. "X11" in the notes therefore means X11 applications running through XWayland, plus login greeters.
- Command-line tools that exist in 6.8: on PATH `plasma-apply-lookandfeel`, `plasma-apply-colorscheme`, `plasma-apply-desktoptheme`, `plasma-apply-cursortheme`, `plasma-apply-wallpaperimage`; in LIBEXECDIR `plasma-changeicons`, `kwin-applywindowdecoration` (`add_executable`/`install` lines in `plasma-workspace/kcms/{lookandfeel/tool,colors,desktoptheme,cursortheme,icons}/CMakeLists.txt`, `plasma-workspace/wallpapers/image/CMakeLists.txt`, `kwin/src/kcms/decoration/CMakeLists.txt:41,54`) [source]. Everything else is `kwriteconfig6` plus a reload signal.

### A1. What each layer is and how it is applied

| # | Layer | What it controls | File format | Install path (user / system) | How applied: Settings page; CLI; config written |
|---|---|---|---|---|---|
| 1 | **Global Theme** (look-and-feel package) | A bundle that *names* other layers (colours, widget style, decoration, icons, Plasma Style, cursor, fonts, task switcher, splash, default wallpaper, border size) and optionally carries a desktop layout, title-bar button layout, window placement, a splash and a task switcher | KPackage `Plasma/LookAndFeel`: `metadata.json`, `contents/defaults` (INI), `contents/layouts/…layout.js`, `contents/layouts/defaults`, `contents/previews/`, `contents/splash/`, `contents/windowswitcher/`, `contents/colors`, `contents/plasmoidsetupscripts/` (`plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:19-52`) | `~/.local/share/plasma/look-and-feel/<id>/` / `/usr/share/plasma/look-and-feel/<id>/` | Global Theme; `plasma-apply-lookandfeel -a <id> [--resetLayout]`; `kdeglobals [KDE] LookAndFeelPackage` plus every key of the layers it sets |
| 2 | **Colour scheme** | Every colour of Qt/KDE apps, Plasma (unless the Plasma Style overrides), title bars, recoloured icons; feeds GTK and the portal | INI `<Name>.colors`: `[Colors:View/Window/Button/Selection/Tooltip/Complementary/Header]` (+`[…][Inactive]`), `[ColorEffects:*]`, `[General]` (`Name`, `TitlebarIsAccentColored`, `TintFactor`), `[KDE] contrast/frameContrast`, `[WM]` | `~/.local/share/color-schemes/` / `/usr/share/color-schemes/` | Colors; `plasma-apply-colorscheme <Name> [--accent-color <c>]`; `kdeglobals [General] ColorScheme`, `ColorSchemeHash`, and the scheme's groups **copied into** `kdeglobals` (`plasma-workspace/kcms/colors/colorsapplicator.cpp:125-330`) |
| 3 | **Plasma Style** (desktop theme) | Panels, widget popups, tooltips, OSD and notification backgrounds, system tray, task manager, Plasma buttons, sliders, analogue clock: everything Plasma shell draws from SVG | Directory: `metadata.json`, SVG/SVGZ in `widgets/`, `dialogs/`, `icons/`, `opaque/`, `translucent/`, `solid/`; optional `colors` (own palette), optional `plasmarc` (`[Wallpaper] defaultWallpaperTheme`, `[ContrastEffect]`, `[BlurBehindEffect]`, `[AdaptiveTransparency]`) (`libplasma/src/plasma/private/theme_p.cpp:34-62, 298-350, 378-390`) | `~/.local/share/plasma/desktoptheme/<id>/` / `/usr/share/plasma/desktoptheme/<id>/` | Plasma Style; `plasma-apply-desktoptheme <id>`; `plasmarc [Theme] name` |
| 4 | **Application style, QtWidgets** (Breeze, Fusion, Kvantum, Klassy, Darkly …) | Shape, metrics and animation of every QtWidgets control; through qqc2-desktop-style also Qt Quick desktop apps | Compiled QStyle plugin (`.so`). Kvantum themes are data (`.svg` + `.kvconfig`) for a compiled engine | plugin: `/usr/lib*/qt6/plugins/styles/` only; Breeze options `~/.config/breezerc`; Kvantum themes `~/.config/Kvantum/<Name>/` | Application Style; no CLI; `kdeglobals [KDE] widgetStyle` |
| 5 | **Qt Quick Controls styles** (`org.kde.desktop` = qqc2-desktop-style, `org.kde.breeze` = qqc2-breeze-style) | Controls in Qt Quick apps | QML modules shipped with KDE; not themable data | system only | Automatic (C11): desktop apps get `org.kde.desktop`, which mirrors the QStyle; no user setting except `QT_QUICK_CONTROLS_STYLE` |
| 6 | **Union style** | Same scope as 4 + 5 + Kirigami from one CSS definition; in development | Directory `metadata.json` + `contents/css/style.css` + `contents/images/`; packed as `.unionstyle` (tar.gz) | `~/.local/share/union/styles/<id>/` / `/usr/share/union/styles/<id>/` | Application Style (same grid, with an "in development" warning); `union-styletool install <file>`; `kdeglobals [KDE] widgetStyle=Union` + `unionStyle=<id>` |
| 7 | **Window decoration, C++** (KDecoration3 plugin: Breeze, Klassy …) | Title bar, buttons, borders, shadows drawn by KWin | Compiled plugin | `/usr/lib*/qt6/plugins/org.kde.kdecoration3/` only; Breeze options in `~/.config/breezerc [Windeco]`, `[Common]` | Window Decorations; `<libexec>/kwin-applywindowdecoration <name>`; `kwinrc [org.kde.kdecoration2] library`, `theme` (group name is still "kdecoration2") (`kwin/src/kcms/decoration/kwindecorationsettings.kcfg`) |
| 8 | **Window decoration, Aurorae** (SVG themes; QML decorations) | Same as 7, from data files | `aurorae/themes/<Name>/`: `metadata.desktop`, `<Name>rc`, `decoration.svg`, one SVG per button. Two engines exist in 6.8. `org.kde.kwin.aurorae.v2` (C++ renderer) is the one that **lists** SVG themes for the settings page (`aurorae/v2/decorationthemeprovider.cpp:22-40`, `aurorae/v2/decorationtheme.cpp:57,142`). `org.kde.kwin.aurorae` (v1, QML renderer) now lists only QML decorations from `kwin/decorations/<id>/` (`aurorae/v1/aurorae.cpp:609-614`) but still renders an SVG theme when one is named explicitly (`aurorae/v1/aurorae.cpp:104-123`), which keeps older configurations working | `~/.local/share/aurorae/themes/<Name>/` / `/usr/share/aurorae/themes/<Name>/` | Window Decorations; `kwin-applywindowdecoration` / `plasma-apply-aurorae`; `kwinrc [org.kde.kdecoration2] library=org.kde.kwin.aurorae.v2` (what the 6.8 page writes; `org.kde.kwin.aurorae` on releases before v2 existed), `theme=__aurorae__svg__<Name>` |
| 9 | **Icons** | Application, action, status, place, mimetype icons everywhere (Qt, Plasma, GTK) | freedesktop icon theme: `index.theme` + SVG/PNG dirs (C4) | `~/.local/share/icons/<id>/` / `/usr/share/icons/<id>/` | Icons; `<libexec>/plasma-changeicons <id>`; `kdeglobals [Icons] Theme` |
| 10 | **Cursors** | Pointer shapes | `index.theme` + `cursors/` (XCursor) + `cursors_scalable/` (SVG + `metadata.json`) (C5) | `~/.local/share/icons/<id>/` or `~/.icons/<id>/` / `/usr/share/icons/<id>/` | Pointers; `plasma-apply-cursortheme <id>`; `kcminputrc [Mouse] cursorTheme`, `cursorSize` |
| 11 | **Fonts** | UI, fixed, small, toolbar, menu, window-title fonts; rendering | font files; settings are `QFont` strings (C6) | `~/.local/share/fonts/` / `/usr/share/fonts/` | Fonts; no CLI; `kdeglobals [General] font, fixed, smallestReadableFont, toolBarFont, menuFont`, `[WM] activeFont`; `~/.config/fontconfig/fonts.conf` |
| 12 | **Splash screen** (KSplash) | The screen between login and desktop | A `Plasma/LookAndFeel` package containing `contents/splash/Splash.qml` (C3) | as row 1 | Splash Screen; no CLI; `ksplashrc [KSplash] Theme`, `Engine` |
| 13 | **Login screen, SDDM** | Greeter UI before any user session | Directory: `metadata.desktop`, `Main.qml`, `theme.conf`, `theme.conf.user`, assets (C1.1) | none / `/usr/share/sddm/themes/<id>/` | Login Screen (SDDM); `sddmthemeinstaller -i <archive>`; `/etc/sddm.conf.d/kde_settings.conf [Theme] Current` (+ `theme.conf.user`) |
| 14 | **Login screen, Plasma Login Manager** | Same, on systems that switched from SDDM | No theme format. Only wallpaper plugin/config, clock, and a copy of the user's colours, Plasma Style, fonts, cursor (C1.2) | none / `/etc/plasmalogin.conf`, `~plasmalogin/` | Login Screen (Security & Privacy); no CLI; `/etc/plasmalogin.conf [Greeter] WallpaperPluginId`, `[Greeter][Wallpaper][<plugin>][General] Image` |
| 15 | **Lock screen** | Screen shown when the session is locked | QML inside the shell package `org.kde.plasma.desktop` (`contents/lockscreen/`); not a theme (C2) | (shell package) `/usr/share/plasma/shells/org.kde.plasma.desktop/` | Screen Locking > Appearance; no CLI; `kscreenlockerrc [Greeter] WallpaperPlugin`, `[Greeter][Wallpaper][<plugin>][General] Image`, `[Greeter][LnF][General] …` |
| 16 | **Logout screen** | Shut down / restart / log out prompt | QML inside the shell package (`contents/logout/Logout.qml`), loaded as `Plasma/Shell` (`plasma-workspace/logout-greeter/main.cpp:85-86`) | (shell package) | none (styled by colours and Plasma Style) |
| 17 | **Task switcher layout** (Alt+Tab) | Layout and visuals of the window switcher | KPackage `KWin/WindowSwitcher`: `metadata.json`, `contents/ui/main.qml`; or `contents/windowswitcher/WindowSwitcher.qml` inside a look-and-feel package (`kwin/src/tabbox/tabboxhandler.cpp:163-180`, `kwin/src/plugins/kpackage/windowswitcher/windowswitcher.cpp:17-26`) | `~/.local/share/kwin/tabbox/<id>/` / `/usr/share/kwin/tabbox/<id>/` | Task Switcher; no CLI; `kwinrc [TabBox] LayoutName` (`kwin/src/tabbox/tabbox.cpp:598`) |
| 18 | **On-screen displays** (volume, brightness) | OSD popup | QML compiled into plasmashell (module `org.kde.plasma.workspace.osd`: `plasma-workspace/shell/CMakeLists.txt:74-83`); not replaceable | n/a | none; look comes from the Plasma Style (dialog background SVG) and colours |
| 19 | **Notification popups, system dialogs, widget explorer, panel edit UI** | Plasma shell furniture | QML in plasmoids and the shell package; not a theme | n/a | none; look comes from Plasma Style and colours; popup position and behaviour are settings (05) |
| 20 | **Sound theme** | Notification and system event sounds | freedesktop sound theme: `index.theme` + `stereo/*.oga` (C8) | `~/.local/share/sounds/<id>/` / `/usr/share/sounds/<id>/` | System Sounds; no CLI; `kdeglobals [Sounds] Theme`, `Enable` |
| 21 | **Wallpaper** (image packages) | Desktop background; separately lock screen and login backgrounds | Single image, or package `<Name>/metadata.json` + `contents/images/<W>x<H>.<ext>` and optional `contents/images_dark/` for the dark variant (`plasma-workspace/wallpapers/image/plugin/finder/packagefinder.cpp:98, 220-227`). Detail: 07 | `~/.local/share/wallpapers/<Name>/` / `/usr/share/wallpapers/<Name>/` | Wallpaper (or right-click desktop); `plasma-apply-wallpaperimage <file-or-package>`; per-containment config in `plasma-org.kde.plasma.desktop-appletsrc` |
| 22 | **Wallpaper plugins** | Wallpaper *types* (image, colour, slideshow, shader, video …) | KPackage `Plasma/Wallpaper` (QML + `config/main.xml`) | `~/.local/share/plasma/wallpapers/<id>/` / `/usr/share/plasma/wallpapers/<id>/` | chosen in the wallpaper dialog; stored per containment; lock screen: `kscreenlockerrc [Greeter] WallpaperPlugin` |
| 23 | **Boot splash** (Plymouth) | Graphics between boot loader and login | `<name>.plymouth` + script/images (C9) | none / `/usr/share/plymouth/themes/<name>/` | Boot Splash Screen (if `plymouth-kcm` is installed); `plymouth-set-default-theme -R <name>`; `/etc/plymouth/plymouthd.conf [Daemon] Theme` + initramfs rebuild |
| 24 | **Boot loader** (GRUB; systemd-boot) | Boot menu | GRUB: `theme.txt` + assets; systemd-boot: nothing (C9) | none / `/boot/grub/themes/<name>/` | none in System Settings; edit `/etc/default/grub` `GRUB_THEME=`, run `grub-mkconfig` |
| 25 | **GTK 2/3/4 applications** | Widgets and colours of GTK apps (GIMP, Inkscape, Thunar, many Flatpaks) | GTK theme directory (`gtk-2.0/`, `gtk-3.0/`, `gtk-4.0/` CSS); KDE normally uses `Breeze` from breeze-gtk and injects colours (C7) | `~/.themes/<Name>/` or `~/.local/share/themes/<Name>/` / `/usr/share/themes/<Name>/` (`kde-gtk-config/kded/gtkconfig.cpp:70-81`) | Application Style > Configure GNOME/GTK Application Style; `qdbus6 org.kde.GtkConfig /GtkConfig setGtkTheme <Name>`; `~/.config/gtk-{3,4}.0/settings.ini`, `colors.css`, `gtk.css`, `~/.gtkrc-2.0`, GSettings, xsettingsd |
| 26 | **libadwaita applications** | GNOME-style apps | not themable by design; follows dark/light and accent only (C7.2) | n/a | automatic through GSettings and the portal |
| 27 | **Flatpak and Snap applications** | Whatever toolkit is inside | host themes are invisible except icons, cursors, fonts; colours arrive through the Settings portal (C7.3, C7.4) | n/a | automatic; optional `flatpak override` for GTK colours |
| 28 | **Konsole** | Terminal palette, fonts, transparency | `<Name>.colorscheme` (INI) and `<Name>.profile` (INI) (C10) | `~/.local/share/konsole/` / `/usr/share/konsole/` | Konsole > Settings > Manage Profiles; `kwriteconfig6`; `konsolerc [Desktop Entry] DefaultProfile`, `[LightDarkTheme] …` |
| 29 | **Kate / KSyntaxHighlighting** | Editor colours and syntax colours in all KTextEditor apps | `<name>.theme` (JSON) (C10) | `~/.local/share/org.kde.syntax-highlighting/themes/` / `/usr/share/org.kde.syntax-highlighting/themes/` | automatic by palette match (C10), or chosen in each application's colour theme settings |
| 30 | **Firefox** | Browser chrome | WebExtension static theme (`manifest.json` `theme` + `dark_theme`) (C10) | per Firefox profile | in Firefox (add-on); policy file as root for silent install |
| 31 | **Chromium, Chrome, Electron apps** | Browser chrome; app UIs | Chrome theme extension; per-app themes | per app profile | per app; dark/light follows the portal |
| 32 | **Terminal programs** | vim, tmux, bat, prompts … | one format per program | dotfiles | per program; ANSI-16 programs follow the Konsole scheme |
| 33 | **Desktop layout** (panels, widgets, their settings) | Which panels exist, where, which widgets | Plasma scripting JavaScript (`layout.js`) inside a Global Theme or a layout template; live state in `plasma-org.kde.plasma.desktop-appletsrc`, `plasmashellrc` | inside row 1 | Global Theme with "Desktop and window layout" ticked, or `--resetLayout`; or plasmashell's `evaluateScript` D-Bus call. Detail: 04, 05 |
| 34 | **Behaviour settings** (animation speed, KWin effects and scripts, title-bar buttons, window placement, shortcuts, touchpad, night light …) | Everything that is not artwork | KConfig keys in `kdeglobals`, `kwinrc`, `kcminputrc`, `plasmarc`, … | `~/.config/` (user) / `/etc/xdg/` (system defaults) | individual Settings pages; `kwriteconfig6` + reload signals. A Global Theme reaches only the few listed in row 1. Detail: 05 |

### A2. Reach of a Global Theme, store category, cost and risk

Columns: **GT** = can a Global Theme select it just by being applied (source: the content flags and key list in `plasma-workspace/libklookandfeel/klookandfeelmanager.h:32-56` and `klookandfeelmanager.cpp:66-103`) [source]. **Root** / **Compiled** refer to what a third-party theme needs, not to the stock components. Store categories are the literal `Categories=` strings of each module's `.knsrc` file [source].

| # | Layer | GT? (how) | KDE Store category | Root? | Compiled? | Wayland / X11 notes | Risk across Plasma updates |
|---|---|---|---|---|---|---|---|
| 1 | Global Theme | n/a | "Global Themes (Plasma 6)" | no | no | none | Medium. The package format has lost a capability in almost every release (lock screen 6.1, OSD 6.4, system dialogs 6.7, logout 6.8; table in C2). What remains (defaults, layouts, splash, switcher, previews) is the stable core |
| 2 | Colour scheme | **Yes**: `[kdeglobals][General] ColorScheme=<Name>` in `defaults`, or a `contents/colors` file | "KDE Color Scheme KDE4" | no | no | none | Low. Format stable since KDE 4; `Header` set and `TintFactor`/`TitlebarIsAccentColored` are later additions |
| 3 | Plasma Style | **Yes**: `[plasmarc][Theme] name=` | "Plasma Theme" | no | no | Blur and contrast behind panels need the compositor; fine on Wayland | Low to medium. SVG element ids occasionally gain members; missing ones fall back to the default (Breeze) style |
| 4 | Application style (QtWidgets) | **Key only**: `[kdeglobals][KDE] widgetStyle=`; cannot install a plugin or write Kvantum's config | none for C++ styles (the Application Style page's "Get New" is GTK only) | **yes** for a new plugin | **yes** | none | Breeze: none. Kvantum: medium. Breeze forks: high |
| 5 | Qt Quick Controls styles | no (automatic) | none | n/a | n/a | none | n/a |
| 6 | Union style | **Half**: `widgetStyle=Union` yes; `unionStyle=<id>` no | none yet | no | no (CSS) | none | High until the "In Development" label is dropped; expected to become the standard path |
| 7 | Window decoration, C++ | **Key only**: `[kwinrc][org.kde.kdecoration2] library=`, `theme=`; cannot install a plugin | none | **yes** | **yes** | Server-side decoration applies to Qt apps and to XWayland apps; GTK apps draw their own header bars | Breeze: none. Forks: high (KDecoration2 to 3 transition broke every third-party plugin) |
| 8 | Window decoration, Aurorae | **Yes**: `library=org.kde.kwin.aurorae.v2` (or `org.kde.kwin.aurorae`), `theme=__aurorae__svg__<Name>`; also `BorderSize`, and button order via `layouts/defaults` | "Plasma 6 Window Decorations", "Window Decoration Aurorae" | no | no | same as 7 | Medium. The engine that handles SVG themes changed to v2 (2025); the `library=` value a Global Theme should write therefore depends on the oldest Plasma release it supports, and rendering differences between v1 and v2 need testing (09) |
| 9 | Icons | **Yes**: `[kdeglobals][Icons] Theme=` | "KDE Icon Theme" | no | no | none | Low |
| 10 | Cursors | **Yes** (theme, not size): `[kcminputrc][Mouse] cursorTheme=` | "X11 Mouse Theme" | no (yes for the login screen) | no | Wayland: KWin renders SVG cursors at any scale; X11/XWayland and most toolkits use the XCursor bitmaps, so both formats are needed | Low |
| 11 | Fonts | **Yes** (the six font keys); cannot install font files or change rendering | "KDE-Look.org Fonts" (font installer) | no | no | `forceFontDPI` is X11-only | Low; failure mode is silent substitution if the font is missing |
| 12 | Splash screen | **Yes**, automatically when the package contains `splash/` | "Plasma 6 Splashscreens" | no | no | none | Low to medium (QML imports change between major versions) |
| 13 | Login screen, SDDM | **No** | "SDDM Theme" | **yes** | no (QML) | Greeter runs on X11 or Wayland depending on distro config; QML must not assume either | Medium. QML imports (`org.kde.breeze.components`, Plasma components) change; SDDM itself is being replaced |
| 14 | Login screen, Plasma Login Manager | **No** | none (not themable) | **yes** | n/a | Wayland only, systemd only | Low for the config keys; the project is young (first release 6.6) |
| 15 | Lock screen | **No** (QML not replaceable; wallpaper not set by Global Theme) | none | no | n/a | none | Config keys: low. Replacing QML through a custom shell package: very high |
| 16 | Logout screen | **No** | none | n/a | n/a | none | n/a |
| 17 | Task switcher layout | **Yes**: `[kwinrc][WindowSwitcher] LayoutName=` (written to `[TabBox] LayoutName`), and the package may carry its own `windowswitcher/` | "Kwin Switching Layouts Plasma 6" | no | no (QML) | none | Medium (KWin QML API) |
| 18 | OSD | **No** (compiled in) | none | n/a | n/a | none | n/a |
| 19 | Notification popups, system dialogs | **No** | none | n/a | n/a | none | n/a |
| 20 | Sound theme | **No** | none (no Get New in 6.8; install from file only) | no | no | none | Low |
| 21 | Wallpaper | **Default only**: `[Wallpaper] Image=<package name>` in `defaults` defines the *default* wallpaper, which every image-wallpaper instance with an empty `Image` setting shows (desktop and lock screen alike). The applier never writes a wallpaper, so a wallpaper the user chose explicitly stays (C2). **No** for the login screen | "KDE Wallpaper …" size categories | no (yes for login) | no | none | Low |
| 22 | Wallpaper plugins | **No** (a layout script can set one per desktop) | "Plasma Wallpaper Plugin6" | no | no (QML; some ship compiled helpers) | none | Medium (QML API) |
| 23 | Boot splash (Plymouth) | **No** | "Plymouth Themes" | **yes** + initramfs rebuild | no | n/a | Low for the theme, high operational risk |
| 24 | Boot loader | **No** | "GRUB Themes" exists on the store site; not integrated in System Settings [unverified] | **yes** | no | n/a | Low for the theme, high operational risk |
| 25 | GTK 2/3/4 apps | **Indirect**: colours, icons, cursor, fonts, dark/light follow automatically through `kde-gtk-config` when the Global Theme changes; the GTK theme *name* is not a Global Theme key | "GTK 3.x Theme/Style" | no | no | Wayland: GSettings; X11/XWayland: xsettingsd | Low while GTK theme = Breeze; a custom GTK theme is high maintenance (GTK 3 and 4 CSS, libadwaita ignores it) |
| 26 | libadwaita apps | **Indirect**: dark/light and accent only | none | no | n/a | none | n/a |
| 27 | Flatpak / Snap apps | **Indirect**: portal values; KDE colours for Qt Flatpaks; nothing for Snaps beyond dark/light | none | no (`flatpak override --user`) | n/a | none | Low |
| 28 | Konsole | **No** | "Konsole Color Schemes" | no | no | none | Low |
| 29 | Kate / KSyntaxHighlighting | **No**, but self-selecting by palette match once installed | none in-app [unverified] | no | no | none | Low |
| 30 | Firefox | **No** | addons.mozilla.org | root only for silent install | no | none | Low for an AMO theme |
| 31 | Chromium / Electron | **No** | Chrome Web Store | root only for silent install | no | none | n/a |
| 32 | Terminal programs | **No** | none | no | no | none | n/a |
| 33 | Desktop layout | **Yes, opt-in**: only when the user ticks the layout option (or `--resetLayout`); it replaces the user's panels | (part of Global Theme) | no | no (JS) | none | Medium: widget ids and config keys change between releases |
| 34 | Behaviour settings | **Mostly no**: only title-bar buttons, border size, window placement, borderless-maximised | none | no | no | some keys are compositor-specific | Medium: keys get renamed (05) |

## B. Interaction map: who draws which pixels, and who wins

### B1. One desktop, many painters

A Plasma desktop is not drawn by one program. Each region of the screen belongs to a different process with its own theming inputs, which is why a "full package" has to cover several layers to look like one design.

```mermaid
flowchart TB
  subgraph inputs["Theme inputs (files the theme ships or names)"]
    CS["Colour scheme<br/>(.colors, copied into kdeglobals)"]
    ACC["Accent colour<br/>(kdeglobals General/AccentColor)"]
    PS["Plasma Style<br/>(SVG + optional colors file)"]
    WS["Widget style<br/>(Breeze / Kvantum / Union)"]
    DECO["Window decoration<br/>(Breeze C++ or Aurorae SVG)"]
    ICON["Icon theme"]
    CUR["Cursor theme"]
    FONT["Fonts"]
    WALL["Wallpaper"]
    LNF["Global Theme package<br/>(defaults, layout, splash, switcher)"]
  end

  subgraph painters["Who paints"]
    SHELL["plasmashell<br/>panels, widget popups, tray, tooltips,<br/>OSD, notifications, desktop wallpaper"]
    KWIN["KWin<br/>title bars, borders, shadows,<br/>task switcher, effects, cursor"]
    QT["Qt / KDE apps<br/>QtWidgets + Qt Quick"]
    GTK["GTK 3/4 apps<br/>(host)"]
    ADW["libadwaita apps"]
    FP["Flatpak apps"]
    LOCK["kscreenlocker_greet<br/>lock screen"]
    LOGOUT["logout greeter"]
    SPLASH["ksplashqml<br/>splash"]
    LOGIN["SDDM or Plasma Login greeter<br/>(separate system user)"]
  end

  ACC -->|"overrides focus, hover, link,<br/>selection colours when applied"| CS
  CS --> SHELL
  PS --> SHELL
  ICON --> SHELL
  WALL --> SHELL
  CS --> KWIN
  DECO --> KWIN
  CUR --> KWIN
  LNF -->|"windowswitcher QML"| KWIN
  CS --> QT
  WS --> QT
  ICON --> QT
  FONT --> QT
  CS -->|"kde-gtk-config:<br/>colors.css, settings.ini, GSettings"| GTK
  ICON --> GTK
  CS -->|"portal: dark/light + accent only"| ADW
  CS -->|"portal: kdeglobals for Qt,<br/>dark/light + accent for GTK"| FP
  CS --> LOCK
  PS --> LOCK
  WALL -.->|"separate setting<br/>kscreenlockerrc"| LOCK
  CS --> LOGOUT
  PS --> LOGOUT
  LNF -->|"splash QML"| SPLASH
  CS -.->|"copied by root helper<br/>(settings sync)"| LOGIN
  PS -.->|"copied by root helper"| LOGIN
  WALL -.->|"copied by root helper"| LOGIN
```

### B2. Region by region

| Screen region | Process | Drawn from | Colours come from | Evidence |
|---|---|---|---|---|
| Panel background, widget popups, tooltips, system tray popups | plasmashell | Plasma Style SVGs (`widgets/panel-background`, `dialogs/background`, `widgets/tooltip`, …) | the Plasma Style's `colors` file if it has one, else the system colour scheme | `libplasma/src/plasma/private/theme_p.cpp:378-390` [source] |
| Controls inside widgets (buttons, sliders, list highlights) | plasmashell | PlasmaComponents drawn from Plasma Style SVGs | same | libplasma [source] |
| Blur / background contrast behind panels and popups | KWin effects, parameters supplied by the Plasma Style | Plasma Style `plasmarc` `[BlurBehindEffect]`, `[ContrastEffect]`, `[AdaptiveTransparency]` | n/a | `theme_p.cpp:318-350` [source] |
| Panel size, position, floating, widget list | plasmashell | layout state (`plasma-org.kde.plasma.desktop-appletsrc`, `plasmashellrc`), **not** the Plasma Style | n/a | see 04, 05 |
| Volume/brightness OSD, notification popups | plasmashell | built-in QML on a Plasma Style dialog background | as Plasma Style | `plasma-workspace/shell/CMakeLists.txt:74-83` [source] |
| Desktop wallpaper | plasmashell | wallpaper plugin + image package; if the user never chose one, the Global Theme's default wallpaper; dark variant chosen automatically if `images_dark/` exists | dark/light decided from the Plasma Style palette | `plasma-workspace/wallpapers/image/plugin/finder/packagefinder.cpp:98`, `.../utils/mediaproxy.cpp:66-76, 196`, `wallpapers/defaultwallpaper.cpp:10-48` [source] |
| Window title bar, buttons, border, shadow (Qt apps, XWayland apps, anything without client-side decoration) | KWin | decoration plugin | Breeze: the window's colour scheme. `Header` colour set if the scheme has one, else the `[WM]` group (`activeBackground`, `inactiveBackground`, …). Aurorae SVG themes carry their own colours in the SVG/rc (see 09) | `kwin/src/decorations/decorationpalette.cpp:131-149` [source] |
| Title-bar button order, border size | KWin | `kwinrc [org.kde.kdecoration2] ButtonsOnLeft/Right`, `BorderSize` | n/a | `kwin/src/kcms/decoration/kwindecorationsettings.kcfg` [source] |
| Alt+Tab switcher | KWin | task switcher QML package | colour scheme + Plasma Style | `kwin/src/tabbox/tabboxhandler.cpp:163-180` [source] |
| Pointer | KWin (Wayland) or the client | cursor theme (`cursors_scalable` first) | n/a | `kwin/src/utils/cursortheme.cpp:246-249` [source] |
| Contents of QtWidgets apps (Dolphin, Kate, Konsole chrome) | the app | QStyle named by `widgetStyle` | `kdeglobals` `Colors:*` | `plasma-integration/.../khintssettings.cpp:98-114, 427-460` [source] |
| Contents of Qt Quick desktop apps (System Settings, Discover) | the app | `org.kde.desktop`, which delegates to the same QStyle | same | `kdeplatformtheme.cpp:368-397` [source] |
| Icons in Qt apps and Plasma | each process | icon theme; monochrome and accent parts recoloured at load | palette of the process | `kiconthemes/src/kiconloader.cpp:670-725` [source] |
| Contents and header bar of GTK 3/4 apps | the app | GTK theme `Breeze` (breeze-gtk); header-bar buttons are images that `kde-gtk-config` renders **from the active KWin decoration** into `~/.config/gtk-{3,4}.0/assets/` | `colors.css` generated from the colour scheme | `kde-gtk-config/kded/gtkconfig.cpp:302-310`, `configvalueprovider.cpp:203-240, 279-500` [source] |
| libadwaita apps | the app | libadwaita's own stylesheet | own palette; only dark/light and accent follow | C7.2 |
| Flatpak apps | the app (sandboxed) | toolkit inside the runtime | C7.3 | C7.3 |
| Lock screen | `kscreenlocker_greet` (runs as the user) | shell package QML + wallpaper plugin | user's colour scheme and Plasma Style; wallpaper from `kscreenlockerrc` | C2 |
| Logout prompt | logout greeter (user) | shell package QML | user's colour scheme and Plasma Style | `plasma-workspace/logout-greeter/main.cpp:85-86` [source] |
| Splash | `ksplashqml` (user) | `Splash.qml` of the selected look-and-feel package | whatever the QML hard-codes (Breeze: black) | C3 |
| Login screen | greeter running as `sddm` or `plasmalogin` | SDDM theme QML, or PLM's built-in QML | that system user's **copies** of `kdeglobals` and `plasmarc`, refreshed only by the root "Apply Plasma Settings" sync | C1 |
| Boot splash | plymouthd (initramfs) | Plymouth theme | theme's own | C9 |

### B3. Who wins when layers disagree

1. **Plasma Style `colors` file versus the colour scheme.** The file wins for everything plasmashell draws. If the Plasma Style has no `colors` file, Plasma follows the system colour scheme, including the user's accent and dark/light switching (`theme_p.cpp:378-390`: `colors = nullptr` when the file is absent) [source]. The stock themes show both patterns: `breeze` (id `default`) has SVGs and no `colors`; `breeze-dark` and `breeze-light` are nothing but `colors` + `metadata.json` + `plasmarc` and inherit every SVG from the default (`libplasma/src/desktoptheme/`) [source]. "Breeze Twilight" is simply light apps (`ColorScheme=BreezeLight`) plus `plasmarc Theme name=breeze-dark` (`plasma-workspace/lookandfeel/org.kde.breezetwilight/contents/defaults`) [source]. For Bezel this means one SVG-bearing Plasma Style without a `colors` file serves both Bezel Dark and Bezel Light; a "dark panel on light desktop" variant would be a second, tiny Plasma Style that contains only a `colors` file and names Bezel as its fallback (fallback mechanics: 09).
2. **User accent colour versus the scheme's own accent.** When a scheme is applied and `kdeglobals [General] AccentColor` is set to a real colour, the applicator overwrites `ForegroundActive`, `ForegroundLink`, `DecorationFocus`, `DecorationHover` in every colour set and recomputes the `Selection` background from the accent (`plasma-workspace/kcms/colors/colorsapplicator.cpp:125-137, 175-232`) [source]. With the key absent or transparent, the scheme's own values are used untouched. So a user who already had a custom accent (or "accent from wallpaper") will see Bezel tinted with *their* accent. An installer that wants the designed accent must remove `AccentColor` and set `accentColorFromWallpaper=false` (`plasma-workspace/kcms/colors/colorssettings.kcfg`), or call `plasma-apply-colorscheme` with an explicit `--accent-color` [source for the keys; behaviour of the Global Theme applier with respect to an existing accent is a test item].
3. **Scheme-controlled accent behaviour.** Two keys in the `.colors` file's `[General]` group decide how an accent spreads: `TitlebarIsAccentColored=true` makes the active title bar (Header set and `[WM] activeBackground`) take the accent; the presence of `TintFactor=<0..1>` tints *all* colours towards the accent (`colorsapplicator.cpp:152-155, 268-283, 301-318`) [source]. Leaving both out gives a neutral theme with accent only on focus, hover, links and selections, which suits a restrained hardware-brand look.
4. **Header colour set versus `[WM]`.** If the scheme defines `Colors:Header`, KWin's Breeze decoration, the tool-bar/menu-bar area of Breeze-styled apps, and GTK header bars all use it; if not, title bars fall back to the legacy `[WM]` colours (`decorationpalette.cpp:131-149`; `kde-gtk-config/kded/configvalueprovider.cpp:463-499`) [source]. Define `Colors:Header` and its `[Colors:Header][Inactive]` subgroup deliberately: it is the single place that colours title bars across Qt and GTK.
5. **The Breeze decoration has no colours of its own.** It asks KWin for the window's palette, which KWin builds from the colour scheme (point 4). Changing the colour scheme recolours title bars with no decoration-side setting. An Aurorae SVG decoration does not do this (its colours are in the artwork), so Dark and Light need separate Aurorae themes, or the Bezel decoration stays on Breeze with a Bezel colour scheme.
6. **Dark or light is derived, not declared.** One rule, three implementations: gray value of the window background < 192 means dark (GTK: `configvalueprovider.cpp:193-201`; portal: xdg-desktop-portal-kde `settings.cpp:266-280`; Qt: `khintssettings.cpp:471-485`) [source]. Wallpaper dark variants, Konsole profile sync, Firefox and libadwaita all key off this. A mid-gray "graphite" light theme below 192 would flip all of them to dark.
7. **Application style versus Plasma Style.** They never overlap: windows use the widget style, plasmashell uses the Plasma Style. Corner radius, focus ring and control heights therefore have to be designed twice (or the Plasma Style designed to match Breeze's metrics if the widget style stays Breeze).
8. **KWin decoration versus client-side decorations.** GTK header-bar apps, Firefox/Chromium with their own title bars, and Electron apps ignore the KWin decoration. Breeze GTK narrows the gap by using button images rendered from the current decoration (point above), which works for C++ and Aurorae decorations alike (`kde-gtk-config/kded/kwin_bridge/`) [source].
9. **Global Theme versus individual settings.** Applying a Global Theme overwrites each individual setting it names and records them as the new defaults; any later change on an individual Settings page overrides the Global Theme's value for that layer only. By default System Settings applies the *appearance* half and leaves the *layout* half (panels, title-bar buttons, window placement) unticked, with the warning "Applying a Desktop layout will delete the current set of desktops, panels, docks, and widgets" (`plasma-workspace/kcms/lookandfeel/kcm.cpp:259, 533-541`, `ui/SimpleOptions.qml:30-64`) [source]. Detail in 04.
10. **Per-application overrides.** KDE apps can pick their own colour scheme from their Settings menu, Konsole and Kate have their own palettes, and `QT_QUICK_CONTROLS_STYLE` / `QT_STYLE_OVERRIDE` environment variables beat `kdeglobals`. A theme should not set any of these.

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

Writing `kde_settings.conf` directly keeps System Settings in agreement with the installer (the KCM reads and rewrites that file). SDDM "loads all files in the configuration directories followed by the configuration file … with the latter having highest precedence" (SDDM `data/man/sddm.conf.rst.in`) [docs], so a drop-in named `10-bezel.conf` would be overridden by `kde_settings.conf` as soon as that file also sets `[Theme] Current`, and both lose to `/etc/sddm.conf`. Test a theme without logging out: `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/bezel` (options `--test-mode`, `--theme <path>` in SDDM `src/greeter/GreeterApp.cpp:381-387`; the Qt 6 build of the greeter is named `sddm-greeter-qt6`, `src/greeter/CMakeLists.txt`) [source, SDDM develop branch]. In test mode login and power actions have no effect (SDDM `docs/THEMING.md`) [docs].

**Can a Global Theme set the SDDM theme?** No, not in 6.8. The Global Theme applier (`plasma-workspace/libklookandfeel/klookandfeelmanager.h:32-56`) has content flags for colours, widget style, window decoration, icons, Plasma Style, cursors, fonts, window switcher, splash, wallpaper, border size, desktop layout, titlebar layout and window placement, and nothing for the login screen [source]; a search of `klookandfeelmanager.cpp` and `kcms/lookandfeel/kcm.cpp` for `sddm` returns nothing [source]. It could not work without root anyway.

#### C1.2 Plasma Login Manager (PLM): new, not themable by third parties

- **What it is.** "Plasma Login provides a display manager for KDE Plasma, forked from SDDM and with a new frontend providing a greeter, wallpaper plugin integration and System Settings module (KCM)" (`plasma-login-manager/README.md`) [source]. It is released with Plasma (`plasma-login-manager/CMakeLists.txt:3` `PROJECT_VERSION "6.8.4"`) [source]. First shipped with Plasma 6.6 (the auth helper has a migration function `adjustPermissionsFromPlasma6_6()` with the comment "Plasma 6.6 ran some things as root. For 6.7 onwards we run them as the plasmalogin user", `plasma-login-manager/src/frontend/kcm/auth/plasmaloginauthhelper.cpp`) [source]. systemd is a hard requirement (`README.md`) [source].
- **Does it replace SDDM?** It is KDE's intended successor, but in 6.8 both exist and the distribution chooses. Fedora's accepted change for Fedora 44 reads: "All Fedora KDE variants will use Plasma Login Manager (PLM) instead of SDDM for the default login manager", covering the KDE Plasma Desktop Edition, the Plasma Mobile spin and Kinoite; systems **upgraded** from older releases "will retain the previous … SDDM … by default" (https://fedoraproject.org/wiki/Changes/PlasmaLoginManager, category ChangeAcceptedF44) [docs]. So Fedora, the distribution Framework supports most visibly, has both in the field: fresh installs since F44 on PLM, upgraded machines on SDDM. CachyOS is reported to default to PLM [community: https://itsfoss.com/news/fedora-44-plasma-login-manager/]; Arch packages it as `plasma-login-manager` alongside `sddm` (https://wiki.archlinux.org/title/Plasma_Login_Manager) [community]. Other distributions: open item for 06-distribution-install-versioning.md and the lab.
- **How it is themed: it is not.** The greeter UI is compiled into the binary: `ecm_add_qml_module(plasma-login-greeter URI "org.kde.plasma.login" ...)` and `window->setSource(QUrl("qrc:/qt/qml/org/kde/plasma/login/Main.qml"))` (`plasma-login-manager/src/frontend/greeter/CMakeLists.txt`, `main.cpp:82`) [source]. There is no theme directory, no `metadata.desktop`, no `Current=` key. Fedora's change page states the consequence plainly: "Plasma Login Manager does not support arbitrary QML themes like SDDM does. It's fixed to the Breeze theme. If you wish to use custom login themes, then you will want to use SDDM instead." [docs: Fedora change page above].
- **What can be changed:**

| What | Where | How | Evidence |
|---|---|---|---|
| Wallpaper plugin | `/etc/plasmalogin.conf` `[Greeter] WallpaperPluginId` (default `org.kde.image`) | System Settings > Login Screen, or write the file as root | `plasma-login-manager/src/frontend/settings/plasmaloginsettingsbase.kcfg`, `plasmaloginsettingsdefaults.cpp:29` [source] |
| Wallpaper image and plugin options | `/etc/plasmalogin.conf` `[Greeter][Wallpaper][<pluginId>][General]` e.g. `Image=file:///var/lib/plasmalogin/wallpapers/<name>` | The KCM's root helper copies the chosen image into `~plasmalogin/wallpapers/` and rewrites the `Image` URL to point there (keeping any `#dark`/`#light` fragment). The `plasmalogin` user's home is `/var/lib/plasmalogin`, mode 0750 | `plasma-login-manager/src/frontend/kcm/kcm.cpp:92-123`, `auth/plasmaloginauthhelper.cpp` save, `CMakeLists.txt:81`, `services/plasmalogin-sysuser.conf.in` [source] |
| Show clock | `[Greeter] ShowClock` (default true) | same | kcfg above [source] |
| Distribution defaults | `/usr/lib/plasmalogin/defaults.conf`, `/usr/lib/plasmalogin/plasmalogin.conf.d/`, `/etc/plasmalogin.conf.d/` | lower-priority layers under `/etc/plasmalogin.conf` | `plasma-login-manager/src/frontend/settings/CMakeLists.txt:1-4`, `plasmaloginsettings.cpp` [source] |
| Colours, Plasma Style, fonts, cursor, keyboard layout, locale, display scale | copied from the current user into `~plasmalogin/.config/`: `kdeglobals`, `plasmarc`, `kcminputrc`, `kxkbrc`, `plasma-localerc`, `kwinoutputconfig.json`, `fontconfig/fonts.conf` | "Apply Plasma Settings" in the KCM, KAuth action `org.kde.kcontrol.kcmplasmalogin.sync` (`auth_admin`) | `plasma-login-manager/src/frontend/kcm/kcm.cpp:210-256`, `auth/plasmaloginauthhelper.cpp` sync, `auth/kcm_plasmalogin.actions` [source] |

- **Allowed wallpaper plugins are a hard-coded list** in the settings code: `org.kde.color`, `org.kde.image`, `org.kde.tiled`, `org.kde.haenau`, `org.kde.potd`, `org.kde.hunyango`, `online.knowmad.shaderwallpaper`; slideshow is excluded (`plasma-login-manager/src/frontend/settings/plasmaloginsettings.cpp`, `getWallpaperPlugins`) [source]. A custom Bezel wallpaper plugin would not be offered by the KCM (the Arch wiki documents setting `WallpaperPluginId` by hand as a workaround) [community].
- **Consequence for Bezel.** On PLM systems the achievable login look is: Bezel wallpaper + Bezel colour scheme + Bezel Plasma Style + cursor + fonts, on the stock Breeze greeter layout. That is a coherent result and needs only (a) a root write of the wallpaper config and image copy and (b) the settings sync. There is no D-Bus or CLI front end for the sync; an installer must either replicate the helper's file copies as root (copy the listed files into the `plasmalogin` user's home with correct ownership and clear its `.cache`) or tell the user to press the button. As with SDDM, only the colours travel inside the copied `kdeglobals`; the Plasma Style, icon theme, cursor theme and fonts named by the copied files are loaded from disk by the `plasmalogin` user, so they must be installed system-wide or the greeter falls back to Breeze artwork in Bezel colours.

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

So the lock screen, logout screen, OSD and system dialogs that Plasma 5 and early Plasma 6 Global Themes could replace are no longer replaceable by a Global Theme. The only remaining route to different lock or logout QML is a custom **shell package**: a directory under `~/.local/share/plasma/shells/<id>/` that contains just `contents/lockscreen/` and/or `contents/logout/`, declares `X-Plasma-APIVersion` 2 (the greeter rejects older packages: `kscreenlocker/greeter/greeterapp.cpp:83-99`) and falls back to `org.kde.plasma.desktop` for every other file (`X-Plasma-FallbackPackage`, `libplasma/src/plasma/packagestructure/shell/shellpackage.cpp:72-87`), selected by `plasmashellrc [Shell] ShellPackage=<id>` [source]. That key switches the package id for plasmashell itself as well, the lock screen QML imports private modules that change every release, and no System Settings page selects a shell package. Technically possible at user level, but very high maintenance and a bad failure mode (the built-in fallback locker). Not recommended; listed for completeness.

**What is themable on the lock screen without touching QML:**

| What | File, group, key | Values | Evidence |
|---|---|---|---|
| Wallpaper plugin | `~/.config/kscreenlockerrc` `[Greeter] WallpaperPlugin` | default `org.kde.image`; any installed Plasma/Wallpaper plugin id | `kscreenlocker/settings/kscreenlockersettings.kcfg` [source] |
| Wallpaper image and plugin options | `kscreenlockerrc` `[Greeter][Wallpaper][<pluginId>][General]`, e.g. `Image=`, `FillMode=`, `Color=` (keys are those of the wallpaper plugin's own `config/main.xml`) | image path, file URL, or wallpaper package path | `kscreenlocker/settings/wallpaper_integration.cpp:54` [source] |
| Clock and media controls | `kscreenlockerrc` `[Greeter][LnF][General]` `alwaysShowClock` (true), `hideClockWhenIdle` (false), `showMediaControls` (true) | bool | `kscreenlocker/settings/shell_integration.cpp:51`, `plasma-desktop/desktoppackage/contents/lockscreen/config.xml` [source] |
| Colours, fonts, icons, Plasma Style | follow the user's session settings (the greeter runs as the user and reads `kdeglobals` / `plasmarc`) | n/a | greeter is a normal user process using `PlasmaQuick` and Kirigami [source: `kscreenlocker/greeter/greeterapp.cpp`] |
| Lock behaviour (timeout, grace, lock on resume) | `kscreenlockerrc` `[Daemon]` `Autolock`, `Timeout`, `LockGrace`, `LockOnResume` ... | not theming; see 05-beyond-theming-configuration.md | kcfg above [source] |

**Setting the lock screen wallpaper from a script** (no root; the greeter is a separate process started by `KSldApp::startLockProcess` for each lock, `kscreenlocker/ksldapp.cpp:393-440`, so it reads the file anew every time) [source]:

```
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General \
              --key Image "file:///home/USER/.local/share/wallpapers/Bezel/"
```

The keys are those of the image wallpaper plugin's schema (`plasma-workspace/wallpapers/image/imagepackage/contents/config/main.xml`) [source]: `Image` (file, URL or wallpaper-package path), `FillMode` (QML `Image.fillMode` integer, default 2 = scale and crop), `Color` (letterbox colour), `Blur`. For a package that has `contents/images_dark/`, the `Image` value may end in a URL fragment: none = follow the colour scheme (dark image under a dark scheme), `#light` or `#dark` = pin one, `#day-night` = switch by time of day (tooltip text in the same file) [source]. The lock screen uses the same plugin and schema, so one Bezel wallpaper package with both variants should serve Dark and Light on the lock screen without rewriting the key (confirm in the lab).

`plasma-apply-wallpaperimage` only changes the desktop wallpaper through the plasmashell scripting interface; there is no `plasma-apply-*` tool for the lock screen [source: no such tool exists in `plasma-workspace/kcms/*` or `plasma-workspace/wallpapers`; check list in section A]. Preview without locking: `/usr/lib/kscreenlocker_greet --testing` (path is `/usr/libexec/` or `/usr/lib/<triplet>/libexec/` on some distributions) (`kscreenlocker/greeter/main.cpp:106`) [source].

**Does a Global Theme set the lock screen (or desktop) wallpaper?** Not actively, but it defines the default. The 6.8 applier contains no code that writes a wallpaper anywhere: its `Wallpaper` flag only reports that the package has `[Wallpaper] Image=` and is otherwise used when a Global Theme is *removed* (`plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:88, 621-632`; no other occurrence of "wallpaper" in `libklookandfeel/` or `kcms/lookandfeel/`) [source]. Instead, the image wallpaper plugin falls back to a default whenever its own `Image` setting is empty (`MediaProxy::setSource` with an empty URL calls `useSingleImageDefaults()`: `plasma-workspace/wallpapers/image/plugin/utils/mediaproxy.cpp:66-76, 164-186`), and that default is resolved as: the active Global Theme's `[Wallpaper] Image` name looked up in `wallpapers/<name>`, else the Plasma Style's `defaultWallpaperTheme`, else `Next` (`plasma-workspace/wallpapers/defaultwallpaper.cpp:10-48`) [source]. Consequences: (1) on a desktop or lock screen where the user never picked a wallpaper, switching to Bezel Dark/Light changes the wallpaper automatically (the plugin instance may need a reload; test); (2) where the user picked one explicitly, including the lock screen's own setting, nothing changes, and only a script can change it (or clear the key so it follows the default again); (3) the dark/light image of a package is chosen from the **Plasma Style's** palette (`isDarkColorScheme(s_theme->palette())`, `mediaproxy.cpp:30-40, 196`), so a Plasma Style with a pinned dark `colors` file gets the dark wallpaper even under a light application scheme [source].

### C3. Splash screen (ksplash)

- **Format.** A splash screen is a **Plasma/LookAndFeel package** that contains `contents/splash/Splash.qml` (package key `splashmainscript`) and optionally `contents/previews/splash.png` (`plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:37,43-44`) [source]. It can therefore live inside the Global Theme package itself (as Breeze does: `plasma-workspace/lookandfeel/org.kde.breeze/contents/splash/`) or be a standalone look-and-feel package that contains nothing but a splash. Install roots: `~/.local/share/plasma/look-and-feel/<id>/` or `/usr/share/plasma/look-and-feel/<id>/`.
- **The QML contract.** The root item gets an integer property `stage` that is advanced 1..6 as the session starts (`plasma-workspace/ksplash/ksplashqml/splashapp.cpp:29-128`); the Breeze splash fades in at stage 2 and fades the spinner at stage 5 (`.../org.kde.breeze/contents/splash/Splash.qml`) [source]. The window is created per screen and sized to the screen, so the QML must lay itself out relative to `parent`/`Kirigami.Units.gridUnit`, never with pixel constants.
- **Selection.** `~/.config/ksplashrc` `[KSplash]` `Theme=<look-and-feel package id>` (default `org.kde.breeze.desktop`) and `Engine=KSplashQML` (or `none` to disable) (`plasma-desktop/kcms/ksplash/splashscreensettings.kcfg`; `plasma-workspace/ksplash/ksplashqml/splashapp.cpp:58-60`) [source]. `startplasma` launches `ksplashqml <Theme>` (`plasma-workspace/startkde/startplasma.cpp:563`) [source]. If `Theme` is unset, ksplashqml falls back to the active Global Theme id from `kdeglobals [KDE] LookAndFeelPackage`, and if the chosen QML fails to load it falls back to the default package (`splashwindow.cpp:89-125`) [source].
- **System Settings page.** Colors & Themes > Splash Screen (`kcm_splashscreen`); lists every look-and-feel package that has a `splashmainscript`, plus "None" (`plasma-desktop/kcms/ksplash/kcm.cpp:158-167`) [source]. KDE Store category "Plasma 6 Splashscreens", installed by KNewStuff as a `Plasma/LookAndFeel` kpackage (`plasma-desktop/kcms/ksplash/ksplash.knsrc`) [source].
- **Global Theme.** Yes, selected automatically: when the applied package contains a splash, the applier writes `ksplashrc [KSplash] Theme=` with the value of `[ksplashrc][KSplash] Theme` from the package `defaults`, or the package's own id if that key is absent, and sets `Engine=KSplashQML` (`plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:108-120, 536-545`) [source]. There is "no way to set none as splash in the l&f" (source comment, line 119).
- **Command line.** `kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.example.bezel.dark`. Preview without logging out: `ksplashqml --test --window <theme id or path>` (options `--test`, `--window`, `--nofork`, `--pid` and a positional theme argument: `plasma-workspace/ksplash/ksplashqml/splashapp.cpp:46-57`) [source].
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

**Applying.** System Settings > Colors & Themes > Pointers (module `kcm_cursortheme`); config `kcminputrc [Mouse] cursorTheme=<id>`, `cursorSize=<n>` (`plasma-workspace/kcms/cursortheme/cursorthemesettings.kcfg`) [source]. CLI: `plasma-apply-cursortheme <id>` (on PATH) [source: `kcms/cursortheme/CMakeLists.txt:71`]. Global Theme: yes, `[kcminputrc][Mouse] cursorTheme=` in `defaults` (`klookandfeelmanager.cpp:89, 484-486, 658`) [source]; cursor **size** is not part of the Global Theme. KDE Store category "X11 Mouse Theme" (the name is historical). `kde-gtk-config` mirrors theme and size to GTK (`gtk-cursor-theme-name`, GSettings `cursor-theme`, XSettings `Gtk/CursorThemeName`) [source: `gtkconfig.cpp:202-223`]. The login screen gets it through the SDDM/PLM settings sync (C1), but only if the cursor theme is installed system-wide.

**Build pipeline used by Breeze** (worth copying): author one SVG per cursor at nominal size 24 with an invisible rectangle `id="hotspot"`, render PNGs with Inkscape, run `xcursorgen` for `cursors/`, and deploy the original SVGs plus generated `metadata.json` to `cursors_scalable/` (`breeze/cursors/README.md`, `breeze/cursors/src/`) [source].

**Is a custom cursor worth it?** It is the most labour-intensive asset (about 70 cursor names plus aliases, animated `wait`/`progress`) and the least noticed. Recommendation: v1 selects `breeze_cursors` (dark arrow) for Bezel Light and `Breeze_Light` (light arrow) for Bezel Dark or the reverse by taste; a custom cursor is a later, optional item.

### C6. Fonts

**Can a theme change fonts? Yes, a Global Theme can.** The applier has a `Fonts` content flag, set when the package `defaults` contains any of `[kdeglobals][General] font`, `fixed`, `smallestReadableFont`, `toolBarFont`, `menuFont` or `[kdeglobals][WM] activeFont`, and it writes those six keys (`plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:95-97, 258-313, 511-520`) [source]. Fonts belong to the "Appearance settings" half of a Global Theme (`AppearanceSettings = (1 << 12) - 1` covers the `Fonts` bit, `klookandfeelmanager.h:35-46`), and that half is what System Settings applies by default (`plasma-workspace/kcms/lookandfeel/kcm.cpp:259`) [source]. So a Global Theme that lists fonts changes the user's fonts as soon as it is picked.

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

- libadwaita ignores the GTK theme name by design, so "Breeze" is not applied and the `_breeze` colour definitions are unused. Neither `breeze-gtk` nor `kde-gtk-config` contains any libadwaita handling (a case-insensitive search for "adwaita" in `breeze-gtk/src` and `kde-gtk-config` finds one line, a GTK 2 comment about the legacy `Adwaita-dark` gtkrc at `kde-gtk-config/kded/config_editor/gtk2.cpp:63`) [source].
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
| KDE colours in Flatpak **GTK** apps | **No, by default** | `colors.css` lives in `~/.config/gtk-3.0/` and `~/.config/gtk-4.0/`, which the sandbox cannot read; the Breeze GTK extension therefore shows stock Breeze colours | Flatpak docs, "Applying themes": without an extension or portal support "the application needs to have permission to read the theme and Gtk or Qt settings from the host, usually by giving it filesystem access" [docs] |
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

Snaps do not see host theme directories. GTK and icon themes reach them only through theme snaps connected over the `gtk-3-themes` / `icon-themes` content interfaces (the common set lives in the `gtk-common-themes` snap), Qt styles only from the KDE content snaps. A private theme is therefore invisible to snaps; they fall back to Adwaita/Yaru or Breeze defaults and follow dark/light through the portal [unverified: from general knowledge of snapd's theme interfaces, not checked against primary sources]. Relevant mainly on Ubuntu/Kubuntu, where Firefox is a snap: Firefox still follows dark/light.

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

Baseline, from the 6.8 applier (`plasma-workspace/libklookandfeel/klookandfeelmanager.h:32-56`, `klookandfeelmanager.cpp:66-103, 425-545`) [source]: picking a Global Theme in System Settings can set the colour scheme, widget style name, window decoration plugin and theme, icon theme, Plasma Style, cursor theme, six fonts, task switcher layout, splash screen and border size, and it defines the default wallpaper (the "Appearance settings" half, applied by default), and, only if the user ticks "Desktop and window layout", the panel/desktop layout, title-bar button order, window placement and borderless-maximised setting. Everything below needs something more.

### D1. The Global Theme names assets it does not contain

A look-and-feel package carries only its `defaults`, layout script, previews, splash QML, task-switcher QML and an optional `colors` file. The colour scheme file, Plasma Style, Aurorae decoration, icon theme, cursor theme, wallpaper package and fonts it refers to are separate installs in separate directories (A1 rows 2, 3, 8, 9, 10, 11, 21). If they are missing, each consumer silently falls back to Breeze. So "download only the Global Theme" never yields the full look; something has to install the other pieces first. The reverse also matters: removing a Global Theme in System Settings can delete the colour scheme file, Plasma Style directory, task switcher and wallpaper it names from the user's data directories (`klookandfeelmanager.cpp:562-640`, `KLookAndFeelManager::remove`) [source], so Bezel Dark and Bezel Light sharing assets must survive one of them being removed (detail: 04). (KPackage has a dependency hook, `X-KPackage-Dependencies` in `metadata.json`, resolved by helper executables `<libexec>/kf6/kpackagehandlers/<scheme>handler` during package installation: `kpackage/src/kpackage/private/packagejobthread.cpp:132-159, 303-318` [source]. The handlers are not part of kpackage, knewstuff, plasma-workspace or plasma-desktop; 04-global-theme-internals.md traces them to the `frameworkintegration` framework and explains why the mechanism is too fragile to build on.)

### D2. Needs root

| Item | Why | Section |
|---|---|---|
| SDDM theme install, selection and background | files in `/usr/share/sddm/themes`, config in `/etc/sddm.conf.d`; SDDM runs as another user | C1.1 |
| Plasma Login Manager wallpaper and greeter options | `/etc/plasmalogin.conf`, image copied into the `plasmalogin` user's home | C1.2 |
| Making the login screen use the user's colours, Plasma Style, cursor, fonts (SDDM and PLM "Apply Plasma Settings") | copies files into another user's home | C1 |
| System-wide icon, cursor or font install so the login screen can see them | `/usr/share/icons`, `/usr/share/fonts` | C4-C6 |
| Plymouth theme (+ initramfs rebuild), GRUB theme | `/usr/share/plymouth`, `/etc`, `/boot` | C9 |
| Any compiled plugin: a QStyle, a KDecoration, the Kvantum engine, C++ KWin effects | plugin directories under `/usr/lib*` | C11 |
| Silent install of a Firefox or Chromium theme | policy files under `/etc` | C10 |

### D3. Needs compiled code (and therefore distro packaging)

- Widget shapes other than Breeze's: a custom QStyle or a Breeze fork. Data-only alternatives: a Kvantum theme (engine must already be installed) or a Union style (CSS, engine ships with 6.8 but is labelled in development).
- A decoration with behaviour Breeze and Aurorae cannot express: a custom KDecoration3 plugin. Data-only alternative: an Aurorae SVG theme.
- C++ KWin effects (for example third-party window-corner rounding). QML/JavaScript effects and KWin scripts are user-installable; see 05.

### D4. User-level, no root, but outside the Global Theme: needs a script or manual steps

| Item | What to write | Section |
|---|---|---|
| Lock screen wallpaper when the user had set one explicitly (otherwise it follows the Global Theme's default wallpaper), and clock/media options | `kscreenlockerrc [Greeter]…` | C2 |
| Sound theme | `kdeglobals [Sounds] Theme` | C8 |
| Cursor size | `kcminputrc [Mouse] cursorSize` | C5 |
| Union style id; Kvantum's active theme | `kdeglobals [KDE] unionStyle`; `~/.config/Kvantum/kvantum.kvconfig` | C11 |
| Breeze style and decoration options (outlines, shadows, transparency) | `~/.config/breezerc` | 09 |
| Resetting a pre-existing custom accent so the designed accent shows | remove `kdeglobals [General] AccentColor`, `accentColorFromWallpaper=false` | B3 |
| Registering the pair for Plasma's automatic day/night switching | `kdeglobals [KDE] DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel`, `AutomaticLookAndFeel` (`plasma-workspace/kcms/lookandfeel/lookandfeelsettings.kcfg`) [source] | 04 |
| Konsole colour schemes, profiles and light/dark profile sync | files in `~/.local/share/konsole/`, `konsolerc` | C10 |
| Kate/KTextEditor syntax themes | files in `~/.local/share/org.kde.syntax-highlighting/themes/` (then self-selecting) | C10 |
| Installing font files before a theme names them | `~/.local/share/fonts/` + `fc-cache` | C6 |
| Flatpak GTK colour access; libadwaita colour overrides | `flatpak override --user …`; extra CSS imported from `~/.config/gtk-4.0/gtk.css` | C7 |
| Desktop layout without the user ticking the box | `plasma-apply-lookandfeel --apply <id> --resetLayout` (destroys the existing layout; must be consented) | 04, 05 |
| Animation speed, KWin effects and scripts, panel fine-tuning, shortcuts | `kwriteconfig6` + reload signals | 05 |

### D5. Not replaceable by any theme format in 6.8 (only tinted through colours, Plasma Style, fonts and wallpaper)

- Lock screen layout and logout prompt (moved into the shell package; the only override is a custom shell package, which is not a theme mechanism and is not recommended; C2). OSD, notification popup layout and Plasma system dialogs (compiled in or part of plasmoids).
- Plasma Login Manager's greeter layout (compiled in; C1.2).
- libadwaita widget shapes, Electron application UIs, Snap applications (C7, C10).
- systemd-boot's menu (C9).

### D6. Per-application items distributed elsewhere

Firefox theme (addons.mozilla.org), Chromium theme (Chrome Web Store), editor/IDE themes, terminal-program themes (C10). Optional extras linked from the README; not part of the install.

### D7. Conclusion for the packaging decision

A Global Theme alone cannot deliver the "full package". The honest architecture is three tiers:

1. **Two Global Themes** ("Bezel Dark", "Bezel Light") as the visible entry point in System Settings. Once the assets are installed, picking either one applies the whole appearance half natively, which is the experience the owner described.
2. **A user-level installer** (no root) that puts every asset in place under `~/.local/share` and performs the D4 items. This is mandatory, because of D1.
3. **One optional privileged step** for the login screen (D2), clearly separated, skippable, and identical in effect on SDDM and Plasma Login Manager if it limits itself to "background image + settings sync".

Boot splash, compiled styles and browser themes stay out of scope for the installer.

## Recommendations for Bezel

1. **Ship data, never binaries.** Every layer Bezel owns in v1 should be a user-installable data format: colour schemes, Plasma Style, Aurorae decoration (or Breeze decoration tinted by the scheme), icon overrides, wallpapers, splash QML, Konsole and syntax themes. Trade-off: widget shapes stay Breeze's. Gain: no root, no packaging per distribution, no breakage when Qt or Plasma is rebuilt.
2. **Make the colour scheme carry the identity.** It is the one layer that reaches Qt apps, Plasma, title bars, icons, GTK 3/4, Flatpak Qt apps, the lock screen, and (after sync) the login screen. Requirements derived in this file: full `Colors:Header` set including `[Inactive]`; window background gray >= 192 for Light and < 192 for Dark; decide deliberately on `TitlebarIsAccentColored` and `TintFactor` (recommended: both absent); view background and selection background chosen once and reused verbatim in the Kate theme and Konsole scheme.
3. **One Plasma Style, no `colors` file**, so it follows both schemes and the user's accent. Add a colours-only variant later if a fixed dark panel is wanted.
4. **Keep `widgetStyle=Breeze` and GTK theme `Breeze`.** Do not ship a GTK theme, a Kvantum theme or any Breeze fork. Prototype a Union style separately and ship it only as a clearly labelled preview until upstream drops the "In Development" label.
5. **Icons: start with Breeze.** `breeze` for Light, `breeze-dark` for Dark already recolour and give accent-coloured folders. A small `Bezel` override theme (launcher icon, a few places icons) can follow; obey the "whole family, every size" rule from C4.
6. **Cursors: Breeze in v1.** If a custom cursor is made later, ship both `cursors/` and `cursors_scalable/`.
7. **Fonts: do not change by default.** Offer an opt-in "install and apply Bezel font" only with an OFL-licensed face, installed to `~/.local/share/fonts` before the six keys are written.
8. **Splash: one `Splash.qml` per Global Theme package**, laid out in grid units relative to the screen, background colour equal to the login background and wallpaper base tone. No Framework logo unless 01 clears it.
9. **Lock screen: let it follow the Global Theme's default wallpaper.** Name the Bezel wallpaper package in `[Wallpaper] Image=` of both Global Themes; an untouched lock screen then shows it with the right dark/light variant. The installer should only detect an explicitly configured lock screen wallpaper and offer to clear or replace it (C2). Do not attempt to replace the lock screen QML.
10. **Login screen: "background + settings sync" on both login managers** as the single optional root step. On SDDM that means `theme.conf.user` for the stock Breeze theme (or a minimal Breeze-derived `bezel` theme directory if a distinct theme entry is wanted) plus the same file copies the KCM's sync performs; on Plasma Login Manager, `/etc/plasmalogin.conf` plus the same copies. Trade-off: the login layout stays Breeze's. Gain: one code path, no QML to maintain against two moving targets, and it survives distributions migrating from SDDM to PLM. A fully custom SDDM theme is an optional later extra for SDDM users only.
11. **Boot: leave it.** The stock `bgrt` splash already shows the Framework firmware logo. Document this as a feature.
12. **Konsole and Kate: install the files, and use the automatic hooks** (palette-matched syntax theme; Konsole light/dark profile sync) instead of forcing defaults. Ask before changing Konsole's default profile.
13. **Installer behaviour:** idempotent; records every key it changes with the previous value so `uninstall` restores it; never edits files it does not own except through `kwriteconfig6`; applies the Global Theme with `plasma-apply-lookandfeel --apply`; offers the layout reset as an explicit choice; registers the pair for automatic day/night switching; prints what it skipped (root step, Flatpak override).
14. **README honesty table:** a short matrix of "follows Bezel fully / follows dark-light only / not themed" for Qt apps, GTK apps, libadwaita, Flatpak, Snap, Firefox, Electron. Users forgive limits that are stated up front.

## Open questions and things to test

| # | Question | How to settle it |
|---|---|---|
| 1 | Which login manager does each target distribution ship by default with Plasma 6.8 (Fedora KDE, Kubuntu, Arch, openSUSE, KDE Linux, Bazzite/Aurora)? | `systemctl status display-manager` on each image; 06 and the lab |
| 2 | Can the SDDM/PLM "Apply Plasma Settings" sync be reproduced safely by a script (ownership, SELinux contexts on Fedora, cache clearing), or should the installer open the Settings page and tell the user to press the button? And what does the greeter show when the synced `plasmarc` names a Plasma Style that exists only in the user's home? | Replicate the helper's steps (`sddm-kcm/sddmauthhelper.cpp` sync; `plasma-login-manager/.../plasmaloginauthhelper.cpp` sync) in a VM with SELinux enforcing |
| 3 | Does applying a Global Theme clear or keep an existing `AccentColor` / "accent from wallpaper"? | Set a custom accent, apply a Global Theme, read `kdeglobals [General]`; read `klookandfeelmanager.cpp` colour branch (lines 449-470) |
| 4 | Aurorae: the 6.8 settings page lists SVG themes through `org.kde.kwin.aurorae.v2`. Do v1 and v2 render a given theme identically at 125-200 % scale, and which `library=` value should a Global Theme carry if it must also work on a Plasma release that predates v2? | Lab test; 09 |
| 5 | Is a working `X-KPackage-Dependencies` handler present on each target distribution (04 attributes `knshandler` to `frameworkintegration`)? | `ls /usr/lib*/libexec/kf6/kpackagehandlers/`; install a store Global Theme that declares dependencies |
| 6 | The image wallpaper plugin documents automatic dark/light image selection by colour scheme (C2). Does it behave the same inside the lock greeter and the Plasma Login greeter? | Set a package with both variants in `kscreenlockerrc` / the login KCM, toggle schemes, lock and log out |
| 7 | Exact `QFont::toString()` field layout written by System Settings in 6.8 (Qt 6.9/6.10) | Set a font in Settings, read `kdeglobals` |
| 8 | Do libadwaita apps on the target distributions follow the portal accent colour, and do `@define-color` overrides in `~/.config/gtk-4.0/gtk.css` still take effect with current libadwaita? | Run GNOME Text Editor / Nautilus under Plasma with an orange accent; add overrides |
| 9 | Do Flatpak GTK 3 apps get the `Breeze` GTK extension automatically, and does the `xdg-config/gtk-3.0:ro` override make them use Bezel colours? What about GTK 4 non-libadwaita Flatpaks? | Install a GTK 3 Flatpak on a fresh user, inspect, add override |
| 10 | Default Plymouth theme on each target distribution, and whether the Framework firmware logo is shown (BGRT) | `plymouth-set-default-theme`; boot a Framework machine |
| 11 | Does Kate's palette match still select the Bezel syntax theme when the scheme is applied with a user accent or `TintFactor` (which alter `kdeglobals` colours)? | Apply scheme with a custom accent, open Kate, check Settings > Color Themes "automatic" result |
| 12 | Which Konsole release first has `[LightDarkTheme]` profile sync (present in 26.08 and 26.12), and which Konsole version each target distribution ships | Check `release/26.04` and distro package versions |
| 13 | SDDM greeter test invocation on current packages (`sddm-greeter-qt6 --test-mode --theme <dir>`) | Run it in the lab |
| 14 | Kvantum paths/keys and the maintenance state of Klassy/Darkly on 6.8 (only relevant if someone proposes them) | 08-prior-art.md |
| 15 | Will Plasma 6.9 let a Global Theme set `unionStyle`, and does Union lose its "In Development" label? | Watch `plasma/union` and `plasma-workspace/libklookandfeel` on master |
| 16 | Snap theming facts (C7.4) were not verified against primary sources | Test on Kubuntu with the Firefox snap and one GTK snap |
