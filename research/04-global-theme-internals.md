# Plasma Global Theme (look-and-feel package) internals

Verified against: Plasma 6.8 (source branch Plasma/6.8; plasma-workspace 445921d, plasma-desktop bc09b58, kwin d898dcc, kscreenlocker dc8d5f9; KDE Frameworks master) · Researched: 2027-01-01

> Status: IN PROGRESS. Sections 1 to 4 are complete drafts; sections 5 to 10 are being filled in.

All source paths are relative to `SRC=/tmp/claude-0/s/451550809136/scratchpad/src`. Evidence tags: [source] read in current source, [docs] official documentation, [tested] executed, [community] forum/blog/third party, [unverified] memory or one weak source.

## Key takeaways for Bezel

(being written; see the section drafts below)

## 1. Package anatomy

### 1.1 What the package type is

A Global Theme is a KPackage of type `Plasma/LookAndFeel`. The structure plugin lives in plasma-workspace and defines the install root `plasma/look-and-feel/` and every file key the package may answer to (plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:19-52) [source]. Whatever a package does not contain is transparently served from the fallback package `org.kde.breeze.desktop` (lookandfeel.cpp:11, 54-62) [source]. That is why a package that only ships `defaults` still "has" a splash screen, and why `KPackage::Package::isValid()` is useless as an existence test (comment at plasma-workspace/kcms/lookandfeel/tool/lnftool.cpp:87) [source].

### 1.2 Complete file map for Plasma 6.8

| Path inside the package | Package key (lookandfeel.cpp line) | Consumed by (6.8) | Status in 6.8 |
|---|---|---|---|
| `metadata.json` | n/a | KPackage loader, System Settings grid, `plasma-apply-lookandfeel --list` | Required. `metadata.desktop` is not written by anything any more; use JSON. |
| `contents/defaults` | `defaults` (26) | `KLookAndFeelManager` (appearance), plasmashell (`[Desktop][org.kde.plasma.desktop] Containment`), image wallpaper plugin (`[Wallpaper] Image`), KWin Task Switcher KCM, splash KCM | Honoured. The heart of the package. |
| `contents/layouts/defaults` | `layoutdefaults` (27) | `KLookAndFeelManager` (title-bar button layout, borderless-maximized) | Honoured. **New compared with Plasma 5/early 6: layout-type KWin keys live in a second defaults file.** |
| `contents/layouts/org.kde.plasma.desktop-layout.js` | `layouts` dir (49) | plasmashell `ShellCorona::loadDefaultLayout()` (plasma-workspace/shell/shellcorona.cpp:1117) | Honoured. File name is `<shell id>-layout.js`. |
| `contents/layouts/org.kde.plasma.desktop-prelayout.js` | `layouts` dir | plasmashell, evaluated before per-screen desktops are created (shellcorona.cpp:1085-1103) | Honoured (rarely used). |
| `contents/layouts/<layout-template-id>/` | `layouts` dir | `loadTemplate()` looks here first, so a theme can override a panel template such as `org.kde.plasma.desktop.defaultPanel` (plasma-workspace/shell/scripting/scriptengine_v1.cpp:531-541) | Honoured. |
| `contents/plasmoidsetupscripts/<applet plugin id>.js` | `plasmoidsetupscripts` (28) | plasmashell `executeSetupPlasmoidScript()` (shellcorona.cpp:1716-1753), run for applets as they are added | Honoured. |
| `contents/colors` | `colors` (30) | `KLookAndFeelManager::save()` (libklookandfeel/klookandfeelmanager.cpp:451-462), `KLookAndFeel::colorSchemeFilePath()` (libklookandfeel/klookandfeel.cpp:47-49), Qt platform theme fallback (plasma-integration/qt6/src/platformtheme/khintssettings.cpp:451-456) | Honoured. A colour scheme embedded in the package. |
| `contents/previews/preview.png` | `preview` (34) | Grid thumbnail in System Settings (kcms/lookandfeel/kcm.cpp:457) | Honoured. |
| `contents/previews/fullscreenpreview.jpg` | `fullscreenpreview` (35) | "Preview Theme" hover action (kcm.cpp:458; ui/StaticLookAndFeel.qml:64-71) | Honoured. |
| `contents/previews/splash.png` | `splashpreview` (37) | Splash Screen KCM | Honoured. |
| `contents/previews/lockscreen.png` | `lockscreenpreview` (36) | Nothing found in 6.8 trees | Vestigial key. |
| `contents/previews/windowswitcher.png` | `windowswitcherpreview` (38) | Nothing found in 6.8 trees (KWin KCM renders live previews) | Vestigial key. |
| `contents/splash/Splash.qml` (+ assets) | `splashmainscript` (44) | `ksplashqml` (plasma-workspace/ksplash/ksplashqml/splashwindow.cpp:89-101) | Honoured. |
| `contents/windowswitcher/WindowSwitcher.qml` | `windowswitchermainscript` (47) | KWin tabbox looks in `plasma/look-and-feel/<LayoutName>/contents/windowswitcher/WindowSwitcher.qml` first (kwin/src/tabbox/tabboxhandler.cpp:166-169); Task Switcher KCM lists such packages (kwin/src/kcms/tabbox/main.cpp:133-181) | Honoured. |
| `contents/logout/Logout.qml` | `logoutmainscript` (41) | **Nothing.** The logout greeter now loads `logoutmainscript` from the `Plasma/Shell` package (plasma-workspace/logout-greeter/main.cpp:33, 86; shutdowndlg.cpp:217) | Key still defined, no longer consumed. Dead for themes. |
| `contents/lockscreen/` | not defined | kscreenlocker loads `lockscreenmainscript` from the `Plasma/Shell` package (kscreenlocker/greeter/greeterapp.cpp:502-516) | **Removed from look-and-feel.** |
| `contents/osd/` | not defined | OSD is part of the shell (`osdmainscript` is a `Plasma/Shell` key, libplasma/src/plasma/packagestructure/shell/shellpackage.cpp:44-45) | **Removed from look-and-feel.** |
| `contents/desktopswitcher/`, `contents/systemdialog/`, `contents/runcommand/`, `contents/userswitcher/`, `contents/components/` | not defined | Nothing | **Removed.** (The manifest writer still emits a `[kwinrc][DesktopSwitcher] LayoutName` entry, libklookandfeel/klookandfeelmanifest.cpp:323-325, but no reader exists.) |

Consequences that contradict older tutorials:

- **The lock screen, logout screen and OSD are no longer themeable from a Global Theme in 6.8.** They belong to the shell package `org.kde.plasma.desktop` shipped by plasma-desktop (plasma-desktop/desktoppackage/contents/lockscreen/LockScreen.qml, .../logout/Logout.qml) [source]. The shell package is selected by `plasmashellrc [Shell] ShellPackage` or the `PLASMA_DEFAULT_SHELL` environment variable (kscreenlocker/settings/shell_integration.cpp:35-43; plasma-workspace/logout-greeter/main.cpp:33) [source]. A third party could only replace them by shipping a complete alternative `Plasma/Shell` package (with `X-Plasma-FallbackPackage`, shellpackage.cpp:79-84) and switching the user's shell package, which is far outside "pick a theme in System Settings" and is not recommended for Bezel. The lock screen still follows the colour scheme, Plasma Style, fonts, and its own wallpaper setting (`kscreenlockerrc`).
- What a Global Theme package can still carry as executable QML in 6.8 is exactly two things: the splash screen and a window switcher.

The Breeze packages confirm this: `org.kde.breeze` contains only `metadata.json`, `contents/defaults`, `contents/layouts/org.kde.plasma.desktop-layout.js`, `contents/previews/{preview.png,fullscreenpreview.jpg,lockscreen.png,splash.png}` and `contents/splash/`; Breeze Dark and Breeze Twilight contain only metadata, defaults, the layout script and two previews (plasma-workspace/lookandfeel/) [source].

### 1.3 metadata.json

Breeze's own metadata (plasma-workspace/lookandfeel/org.kde.breeze/metadata.json) [source], minus translations:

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
    "Keywords": "Desktop;Workspace;Appearance;Look and Feel;Logout;Lock;Suspend;Shutdown;Hibernate;",
    "X-Plasma-APIVersion": "2"
}
```

| Key | Meaning | Evidence |
|---|---|---|
| `KPackageStructure` | Must be `Plasma/LookAndFeel`; lets `kpackagetool6` and KNewStuff infer the type. | lookandfeel JSON plugin file `plasma-packagestructure-lookandfeel.json`; manifest writer klookandfeelmanifest.cpp:273 [source] |
| `KPlugin.Id` | The plugin id. Must equal the installed directory name. It is the value stored in `kdeglobals [KDE] LookAndFeelPackage`. | lnftool.cpp:84-96; kcm.cpp:455 [source] |
| `KPlugin.Name`, `KPlugin.Description` | Grid caption and tooltip. Translatable as `Name[xx]`. | kcm.cpp:454-456; StaticLookAndFeel.qml:52-54 [source] |
| `KPlugin.Authors`, `License`, `Website`, `Version`, `Category` | Informational only; the Global Theme page shows none of them. | no reader in kcms/lookandfeel [source] |
| `Keywords` | Informational. | [source] |
| `X-Plasma-APIVersion` | Breeze sets `"2"`. The only reader found is the lock screen greeter, and it checks the *shell* package (kscreenlocker/greeter/greeterapp.cpp:83-99). For a look-and-feel package it is harmless; keep `"2"` for parity with Breeze and with packages written by "Save Current Theme". | [source] |
| `X-Plasma-MainScript` | Written as `"default"` by the built-in snapshot writer (klookandfeelmanifest.cpp:289); not read (the structure removes `mainscript`, lookandfeel.cpp:25). | [source] |
| `X-KPackage-Dependencies` | List of `kns://` URLs; see section 6. Breeze does not use it. | kpackage (section 6) |

Breeze Dark and Twilight carry only `KPackageStructure` and `KPlugin` (no Keywords, no API version), so those extra keys are optional (plasma-workspace/lookandfeel/org.kde.breezedark/metadata.json) [source].

## 2. contents/defaults: every group and key

### 2.1 How "defaults" are applied (the mechanism)

`KLookAndFeelManager` never writes the theme's values into the user's config files. For each key it:

1. writes the value into a per-user *defaults layer*, `~/.config/kdedefaults/<file>` (klookandfeelmanager.cpp:351-352, 360-363), and
2. in Apply mode calls `revertToDefault()` on the same key in the user's real file, deleting the user's own value so that the defaults layer shows through (klookandfeelmanager.cpp:354-357) [source].

The defaults layer works because `startplasma` prepends `~/.config/kdedefaults` to `XDG_CONFIG_DIRS` for the whole session (plasma-workspace/startkde/startplasma.cpp:423-430) [source]. The id of the theme whose defaults are currently in that layer is stored in `~/.config/kdedefaults/package` (klookandfeelmanager.cpp:548-550) [source].

Consequences:

- Applying a Global Theme **overwrites the user's individual choices** for every key the theme provides and the user left ticked. It is not additive.
- There is **no undo and no backup**. "Reverting" means applying another Global Theme or changing the individual settings again.
- At every login `startplasma` compares `kdedefaults/package` with the active theme id and only rewrites the defaults layer when they differ (startplasma.cpp:438-445). **Updating a theme in place (same id, new `defaults` content) therefore changes nothing until the user re-applies the theme** [source].
- Processes that do not inherit the session's `XDG_CONFIG_DIRS` (for example something started from a bare SSH login) do not see the defaults layer [source: mechanism above; practical effect unverified].

### 2.2 Keys read from `contents/defaults` by the apply code

All rows are read in `KLookAndFeelManager::save()` (plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:393-561) and detected in `packageContents()` (lines 67-105). "Part" is the flag group: A = Appearance settings, L = Desktop and window layout.

| Defaults group and key | Example (Breeze) | Written to (file / group / key) | Side effects in Apply mode | Checkbox label in "Choose what to apply" | Part | Lines |
|---|---|---|---|---|---|---|
| `[kdeglobals][General] ColorScheme` | `BreezeLight` | Whole scheme copied into `kdeglobals` (`Colors:*`, `WM`, `General/ColorSchemeHash`) by `applyScheme()`, then `kdeglobals [General] ColorScheme` | KConfig notify; D-Bus `org.kde.KGlobalSettings.notifyChange(PaletteChanged)`; optional KWin cross-fade (`org.kde.KWin.BlendChanges.start(800)`) | Colors | A | 83, 210-230, 399-408, 450-469 |
| `contents/colors` file (no key) | n/a | Same as above; scheme name is `ColorScheme` if given, else the package's display name | same | Colors | A | 451-462 |
| `[kdeglobals][KDE] widgetStyle` | `Breeze` | `kdeglobals [KDE] widgetStyle` | Skipped silently if `QStyleFactory` cannot create the style; `notifyChange(StyleChanged)`; lowercase `breeze` is normalised to `Breeze` | Application Style | A | 84, 186-208, 440-448 |
| `[kdeglobals][Icons] Theme` | `breeze` | `kdeglobals [Icons] Theme` | `KIconLoader::emitChange` for every group | Icons | A | 85, 232-246, 471-475 |
| `[plasmarc][Theme] name` | `default` | `plasmarc [Theme] name` | KConfig notify (plasmashell reloads the Plasma Style) | Plasma Style | A | 87, 248-255, 477-481 |
| `[kcminputrc][Mouse] cursorTheme` | `breeze_cursors` | `kcminputrc [Mouse] cursorTheme` | launches `plasma-setup-xwayland` from libexec; `notifyChange(CursorChanged)` | Pointers | A | 89, 483-487, 651-666 |
| `[kwinrc][WindowSwitcher] LayoutName` | (unset in Breeze) | `kwinrc [TabBox] LayoutName` | KWin `reloadConfig` | Task Switcher | A | 91, 123-130, 489-493 |
| `[kwinrc][org.kde.kdecoration2] library` | `org.kde.breeze` | `kwinrc [org.kde.kdecoration2] library` | KWin `reloadConfig` | Window Decoration Style | A | 92, 141-155, 501-508 |
| `[kwinrc][org.kde.kdecoration2] theme` | `Breeze` | `kwinrc [org.kde.kdecoration2] theme` | same | Window Decoration Style | A | same |
| `[kwinrc][org.kde.kdecoration2] NoPlugin` | (unset) | `kwinrc [org.kde.kdecoration2] NoPlugin` (`true` removes decorations) | same | Window Decoration Style | A | 92, 154, 507 |
| `[kwinrc][org.kde.kdecoration2] BorderSize` | (unset) | `kwinrc [org.kde.kdecoration2] BorderSize` | same | Window Decoration Size | A | 93, 167-174, 531-535 |
| `[kdeglobals][General] font` | (unset) | `kdeglobals [General] font` | D-Bus signal `org.kde.KDEPlatformTheme.refreshFonts` | Fonts | A | 95-97, 257-265, 510-529 |
| `[kdeglobals][General] fixed` | (unset) | `kdeglobals [General] fixed` | same | Fonts | A | 267-275 |
| `[kdeglobals][General] smallestReadableFont` | (unset) | `kdeglobals [General] smallestReadableFont` | same | Fonts | A | 277-285 |
| `[kdeglobals][General] toolBarFont` | (unset) | `kdeglobals [General] toolBarFont` | same | Fonts | A | 287-295 |
| `[kdeglobals][General] menuFont` | (unset) | `kdeglobals [General] menuFont` | same | Fonts | A | 297-305 |
| `[kdeglobals][WM] activeFont` | (unset) | `kdeglobals [WM] activeFont` (window title font) | same | Fonts | A | 307-315, 518-520 |
| `[ksplashrc][KSplash] Theme` | `org.kde.breeze.desktop` | `ksplashrc [KSplash] Theme` and `Engine=KSplashQML` | none. If the key is absent the theme's own id is written | Splash Screen | A | 71, 107-121, 537-546 |
| `[kwinrc][Windows] Placement` | (unset) | `kwinrc [Windows] Placement` | KWin `reloadConfig`. Read with fallback `Centered` | Desktop layout (same tick box) | L | 99, 132-139, 495-499 |
| `[Wallpaper] Image` | `Next` | **Nothing is written on apply.** | none | none (no tick box) | (flag is in A) | 88; no `setWallpaper` exists |

Notes on individual rows:

- **Colour scheme lookup is by file name, not by the `Name=` inside the file.** The scheme name is normalised (non-word characters removed, next letter upper-cased, first letter upper-cased) and matched against `*.colors` files in every `color-schemes` data directory using "file name ends with" (klookandfeelmanager.cpp:365-391). `ColorScheme=BezelDark` therefore requires a file named `BezelDark.colors` (a store-added numeric prefix is tolerated). If no file matches and there is no `contents/colors`, the colour step is skipped silently (lines 463-468) [source].
- **Splash "Theme"** is present as a flag whenever `splashmainscript` resolves, which it always does through the Breeze fallback (line 71), so every theme shows the "Splash Screen" tick box. A theme that wants its own splash ships `contents/splash/Splash.qml` and sets `Theme=<own id>` (or omits the key). There is still no way to request "no splash" from a theme (TODO at line 119) [source].
- **Fonts**: the values are Qt font description strings as stored in `kdeglobals` (for example `Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1`). The font files themselves must already be installed; nothing here installs fonts [source for keys; string format unverified here, see 03-plasma-theming-layers.md].
- **`[Wallpaper] Image`** names a wallpaper *package directory* under `wallpapers/` in any XDG data dir (plasma-workspace/wallpapers/defaultwallpaper.cpp:21-32). It is only the *default* that the Image wallpaper plugin uses when a desktop's own `Image` setting is empty (plasma-workspace/wallpapers/image/plugin/utils/mediaproxy.cpp:66-76, 164-185; kcms/wallpaper/wallpapermodule.cpp:229-235). Applying a Global Theme does not touch desktops whose wallpaper the user already chose. See 2.5 [source].

### 2.3 Keys read from `contents/layouts/defaults` (new file)

| Defaults group and key | Written to | Applied when | Label | Lines |
|---|---|---|---|---|
| `[kwinrc][org.kde.kdecoration2] ButtonsOnLeft` | `kwinrc [org.kde.kdecoration2] ButtonsOnLeft` | `TitlebarLayout` flag selected | Titlebar Buttons layout | 75-78, 157-165, 423-429 |
| `[kwinrc][org.kde.kdecoration2] ButtonsOnRight` | `kwinrc [org.kde.kdecoration2] ButtonsOnRight` | same | Titlebar Buttons layout | same |
| `[kwinrc][Windows] BorderlessMaximizedWindows` | `kwinrc [Windows] BorderlessMaximizedWindows` | `DesktopLayout` flag selected and Apply mode. **If the file exists but the key is absent, `false` is written** ("turn borderless off for unsupported LNFs") | Desktop layout | 176-184, 430-434 |

This is a behaviour change from the widely copied Plasma 5 layout, where `ButtonsOnLeft/Right` sat in `contents/defaults`. In 6.8 the title-bar button order is **only** read from `contents/layouts/defaults`, and it is part of the layout half, which is unticked by default (section 3) [source]. None of the three Breeze packages ships this file.

### 2.4 Keys read from `contents/defaults` by other components

| Key | Reader | Effect | Evidence |
|---|---|---|---|
| `[Desktop][org.kde.plasma.desktop] Containment` | plasmashell | Default desktop containment plugin for new desktops/activities (falls back to the shell package's `org.kde.plasma.folder`) | shellcorona.cpp:152-154, 330-332, 2927-2934 [source] |
| `[Wallpaper] Image` | image wallpaper plugin, wallpaper KCM | Default wallpaper package name | defaultwallpaper.cpp:10-49 [source] |
| `[kwinrc][WindowSwitcher] LayoutName` | KWin Task Switcher KCM | Lists the theme as a selectable switcher if it also ships `WindowSwitcher.qml` | kwin/src/kcms/tabbox/main.cpp:133-181 [source] |

### 2.5 What is NOT reachable through defaults

The apply code is a fixed list of setters (klookandfeelmanager.h:75-95). It does not iterate over the file, so any other group or key in `contents/defaults` is ignored. In particular, in 6.8 there is no defaults mechanism for:

- animation speed (`kdeglobals [KDE] AnimationDurationFactor`), scroll/hover latency, double-click interval;
- KWin effects or scripts (`kwinrc [Plugins] *Enabled`, effect settings such as blur strength), compositor settings, window rules, screen edges, virtual desktop count, Night Light;
- window decoration plugin options (for example `breezerc` shadow size or outline), Aurorae theme options;
- application style options (`breezerc`/`kstylerc`), toolbar style, single/double click;
- the wallpaper actually shown (only the default, see above), the lock screen wallpaper (`kscreenlockerrc`), the login screen theme;
- GTK theme name, Konsole profile/colour scheme, Kvantum, sound theme (`kdeglobals [Sounds] Theme`), cursor size;
- autostart entries, shortcuts.

The older mechanisms that some Plasma 5 themes relied on (`[kwinrc][DesktopSwitcher]`, `[kscreenlockerrc]`, `[KSplash] Engine`, `[Autostart]`...) have no reader in the 6.8 trees: a recursive search for `LookAndFeelPackage` and `Plasma/LookAndFeel` across plasma-workspace, plasma-desktop, kwin, kscreenlocker, libplasma, plasma-integration, kde-gtk-config, plasma-login-manager and sddm-kcm finds only the consumers listed in this file [source].

Everything in that list needs either the layout script's `ConfigFile` side channel (section 4.7, fragile) or an external setup step (06-distribution-install-versioning.md, 05-beyond-theming-configuration.md).

## 3. The apply pipeline

### 3.1 What the System Settings page offers (exact 6.8 wording)

Page: System Settings > Colors & Themes > Global Theme (`kcm_lookandfeel`). Header actions (kcms/lookandfeel/ui/main.qml:19-54) [source]:

- a switch **"Switch to Dark Mode at Night"**,
- a button **"Save Current Theme…"**,
- a button **"Get New…"**.

There is **no "Install from File" button on the Global Theme page in 6.8** (no such string or action exists anywhere under kcms/lookandfeel) [source]. Themes arrive through Get New…, through `kpackagetool6`, or by being copied into a data directory (section 7).

Clicking a theme in the grid opens a dialog titled **"Apply <Name>?"** with **Apply** and **Cancel** (ui/StaticLookAndFeel.qml:109-125) [source]. Its body (ui/SimpleOptions.qml) [source]:

> The following will be applied by this Global Theme:
> [x] Appearance settings
> [ ] Desktop and window layout

and, once the second box is ticked, the warning

> Applying a Desktop layout will delete the current set of desktops, panels, docks, and widgets, replacing them with what the theme specifies.

Rules behind the dialog:

- Both tick boxes appear only when the theme provides both kinds of content; with only one kind a bullet label is shown instead (SimpleOptions.qml:31-58).
- **"Desktop and window layout" is unticked by default whenever the theme also has appearance content** (kcm.cpp:533-542) [source]. A user who simply presses Apply gets colours, styles and so on, but **not** the panel layout, title-bar button order or window placement.
- The layout tick box is hidden when widgets are locked (`org.kde.PlasmaShell.immutable` returns true; kcm.cpp:304-324, SimpleOptions.qml:47).
- The footer button **"Choose what to apply…"** (toggles to "Show fewer options…") expands to per-item tick boxes (ui/MoreOptions.qml) [source]:
  - "Layout settings:" **Desktop layout** (flags `DesktopLayout | WindowPlacement`), **Titlebar Buttons layout** (`TitlebarLayout`)
  - "Appearance settings:" **Colors**, **Application Style**, **Window Decoration Style**, **Window Decoration Size**, **Icons**, **Plasma Style**, **Pointers**, **Fonts**, **Task Switcher**, **Splash Screen**
  Only items the theme provides are listed. There is no "Wallpaper" item.
- The grid subtitle "Contains Desktop layout" is bound to a model role (`hasDesktopLayout`) that the 6.8 model no longer defines (StaticLookAndFeel.qml:53 vs. role list at kcm.cpp:276-284), so it does not appear [source; cosmetic].
- Pressing the page's Defaults button selects Breeze and opens the same confirmation (kcm.cpp:475-479).

`KCMLookandFeel::apply()` saves `kdeglobals [KDE] LookAndFeelPackage` and then calls `KLookAndFeelManager::save(package, selectedContents | BlendChanges)` (kcm.cpp:481-496) [source].

### 3.2 The content flags

From libklookandfeel/klookandfeelmanager.h:32-57 [source]:

| Group | Flags |
|---|---|
| `AppearanceSettings` (bits 0-11) | `Colors`, `WidgetStyle`, `WindowDecoration`, `Icons`, `PlasmaTheme`, `Cursors`, `Fonts`, `WindowSwitcher`, `SplashScreen`, `Wallpaper`, `BorderSize` |
| `LayoutSettings` (bits 16-19) | `DesktopLayout`, `TitlebarLayout`, `WindowPlacement` |
| `KWinSettings` (triggers one KWin `reloadConfig`) | `WindowSwitcher`, `WindowDecoration`, `WindowPlacement`, `TitlebarLayout`, `BorderSize` |
| Modifiers | `BlendChanges` (animated colour cross-fade via KWin), `AllSettings` |

There are no `LockScreen`, `DesktopSwitcher`, `RunCommand` or `LogOutScript` flags any more.

### 3.3 Order of operations in `save()` (klookandfeelmanager.cpp:393-561)

1. If colours are selected and blending is requested: blocking D-Bus call `org.kde.KWin /org/kde/KWin/BlendChanges start(800)` (399-408).
2. If `DesktopLayout` is selected (Apply mode): non-blocking D-Bus call **`org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.loadLookAndFeelDefaultLayout(<package id>)`** (410-421).
3. `contents/layouts/defaults`: title-bar buttons, borderless-maximized (423-435).
4. `contents/defaults`: widget style, colours, icons, Plasma Style, cursors, window switcher, window placement, window decoration, fonts, border size, splash (436-546).
5. Write `~/.config/kdedefaults/package` (548-550).
6. If any KWin-related flag was applied: D-Bus signal `org.kde.KWin.reloadConfig` on `/KWin` (556-560).

### 3.4 What happens to the user's panels when the layout is applied

`ShellCorona::loadLookAndFeelDefaultLayout()` (plasma-workspace/shell/shellcorona.cpp:678-704) [source]:

1. returns without doing anything if the shell is not mutable (widgets locked/kiosk);
2. returns if the package id is not a valid look-and-feel package;
3. opens `plasma-org.kde.plasma.desktop-appletsrc`, **deletes every group in it** and syncs;
4. unloads all containments and panel views;
5. queues `load()`, which finds no containments and runs `loadDefaultLayout()`: the theme's `-prelayout.js`, creation of a desktop containment per screen, then the theme's `org.kde.plasma.desktop-layout.js`, or the shell's own `layout.js` if the theme has none (shellcorona.cpp:1081-1150).

So ticking the layout box **destroys all existing panels, desktop widgets, widget configuration and per-desktop wallpaper choices**. No backup of `plasma-org.kde.plasma.desktop-appletsrc` is made and there is no undo. Bezel's own documentation and any helper should back that file up first. (`plasmashellrc`, which holds per-screen panel thickness/length, is not cleared here; stale panel entries are cleaned by `cleanupOldPanelConfig()` during load, shellcorona.cpp:808) [source].

### 3.5 `plasma-apply-lookandfeel`

Defined in plasma-workspace/kcms/lookandfeel/tool/lnftool.cpp [source]. A compatibility symlink named `lookandfeeltool` is installed next to it (tool/CMakeLists.txt:20-22).

| Flag | Effect | Lines |
|---|---|---|
| `-l`, `--list` | Print the ids of all installed `Plasma/LookAndFeel` packages | 46, 69-74 |
| `-a`, `--apply <packagename>` | Apply by id, or by absolute path to an installed package directory. Prints "Unable to find the theme named ..." and exits 1 if not found | 47-51, 76-96 |
| `--resetLayout` | Also apply `LayoutSettings` (desktop layout, title-bar buttons, window placement). **Without it only `AppearanceSettings` are applied** | 53, 98-102 |
| `-k`, `--keep-auto` | Do not turn off automatic day/night mode. **Without it, `--apply` sets `AutomaticLookAndFeel=false`** | 52, 104-107 |
| `--help`, `--version`, `--author`, `--license`, `--desktopfile` | Standard KAboutData options | 60-63 |

The tool is a `QApplication` (line 28): it needs a running graphical session, and the layout reset needs a running plasmashell on the session bus. It always writes `kdeglobals [KDE] LookAndFeelPackage` (108-109) and then calls the same `KLookAndFeelManager::save()` as the settings page.

Two other callers apply themes the same way: the System Settings landing page ("Quick Settings") runs `plasma-apply-lookandfeel -a <id>` for its Light/Dark buttons, i.e. appearance only (plasma-desktop/kcms/landingpage/landingpage.cpp:214) and Get New…'s "Use" button runs the knsrc `AdoptionCommand=plasma-apply-lookandfeel --apply %f` (kcms/lookandfeel/lookandfeel.knsrc) [source].

### 3.6 Reversibility summary

| Action | Reversible? |
|---|---|
| Appearance apply | No undo. Apply another theme or change the individual pages. The previous values of the affected keys are deleted from the user's files. |
| Layout apply | Irreversible without a manual backup of `~/.config/plasma-org.kde.plasma.desktop-appletsrc` (and ideally `plasmashellrc`). |
| "Save Current Theme…" | Can be used **before** applying Bezel to snapshot the current look and panel layout into a new user theme (kcm.cpp:498-511; snapshot contents in klookandfeelmanifest.cpp:210-247, which include the result of `dumpCurrentLayoutJS`). This is the closest thing to a built-in backup, and worth mentioning in Bezel's README. |
| Removing a theme from the grid | Deletes the package directory and, because the confirmation always passes `removeDependencies = true` (ui/ConfirmDeletionDialog.qml:32), also tries to delete the colour scheme file, Plasma Style directory (only if the theme also sets icons), wallpaper and window switcher named in its defaults from the **user** data dir (klookandfeelmanager.cpp:563-649) [source]. |

## 4. Layout scripts and the shell scripting API

### 4.1 Where scripts come from and when they run

| Script | When | Evidence |
|---|---|---|
| `contents/layouts/org.kde.plasma.desktop-prelayout.js` | Start of default-layout creation, before desktops exist | shellcorona.cpp:1085-1103 |
| `contents/layouts/org.kde.plasma.desktop-layout.js` | Default-layout creation: first login with no `appletsrc`, or when the user applies the theme with the layout box ticked / `--resetLayout` | shellcorona.cpp:1114-1147 |
| `contents/plasmoidsetupscripts/<plugin id>.js` | When an applet of that plugin is set up in a containment; globals `applet` and `containment` are provided | shellcorona.cpp:1716-1753 |
| Shell update scripts `plasma/shells/org.kde.plasma.desktop/contents/updates/*.js` | Once each, on shell start; **scripts under the user's own data dir are skipped**, so a user-installed theme cannot use this hook | scriptengine.cpp:260-304 (skip at 293-295) |
| Any script via D-Bus `org.kde.PlasmaShell.evaluateScript(string)` | On demand from an external tool; refused when widgets are system-locked or the kiosk action `plasma-desktop/scripting_console` is denied | shellcorona.cpp:1994-2020 |

The layout script is **never re-run by the day/night switcher or by an appearance-only apply** (section 5).

The engine is a `QJSEngine` (ECMAScript, no Node/browser APIs) with a fixed set of globals (plasma-workspace/shell/scripting/scriptengine.cpp:91-220). `scriptingVersion` is 20 (scriptengine.h:85); `getApiVersion(1)` is the only supported API level (scriptengine_v1.cpp:126-132) [source].

### 4.2 Global properties and functions

| Global | Type | Notes | Evidence |
|---|---|---|---|
| `screenCount` | int | Number of screens | scriptengine.cpp:108; appinterface.cpp:34-37 |
| `screenGeometry(screen)` | function → `{x, y, width, height, left, top, right, bottom, ...}` | Geometry of a screen in logical pixels; the basis for resolution-aware layouts | scriptengine.cpp:127, 141-172; appinterface.cpp:39-44 |
| `gridUnit` | int | Height of "M" in the default font, rounded up to even; the unit Plasma's own templates use for panel height | scriptengine_v1.cpp:134-142 |
| `hasBattery` | bool | True on laptops (primary battery that is a power supply) | appinterface.cpp:149-164 |
| `locked` / `lockCorona(bool)`, `immutability()` / `setImmutability(str)` | | Widget lock state | appinterface.cpp:127-135; scriptengine_v1.cpp:781-808 |
| `theme` | string, **read/write** | Plasma Style name; assigning switches the Plasma Style | scriptengine.cpp:114-115; appinterface.cpp:92-100 |
| `applicationVersion` | string | plasmashell version, e.g. "6.8.4": usable for version checks | appinterface.cpp:77-80 |
| `platformVersion` | string | Always empty in 6.8 | appinterface.cpp:82-85 |
| `scriptingVersion` | int | 20 | appinterface.cpp:87-90 |
| `locale`, `language`, `languageId` | string | System locale | appinterface.cpp:102-115 |
| `knownWidgetTypes`, `knownPanelTypes`, `knownActivityTypes` | string lists | Installed applet/containment plugin ids: use to test whether a widget exists before adding it | appinterface.cpp:166-203 |
| `panelIds`, `activityIds` | int lists | Containment ids | appinterface.cpp:46-75 |
| `panels()`, `panelById(id)` | | Existing panels | scriptengine_v1.cpp:441-457, 479-495 |
| `desktops()`, `desktopById(id)`, `desktopForScreen(n)`, `desktopsForActivity(id)` | | Desktop containments | scriptengine_v1.cpp:144-196, 459-477 |
| `activities()`, `currentActivity()`, `createActivity(name[, plugin])`, `setCurrentActivity(id)`, `activityName(id)`, `setActivityName(id, name)` | | Activities | scriptengine_v1.cpp:214-309 |
| `new Panel([plugin])` | constructor | Creates a panel containment (`org.kde.panel` by default) | scriptengine.cpp:174; scriptengine_v1.cpp:436-439 |
| `new ConfigFile(file[, group])` | constructor | Opens any KConfig file; see 4.7 | scriptengine.cpp:173; scriptengine_v1.cpp:744-779 |
| `loadTemplate(id)` | function → bool | Runs a `Plasma/LayoutTemplate` package (panel templates); the theme's own `contents/layouts/<id>/` copy wins | scriptengine_v1.cpp:507-585 |
| `loadSerializedLayout(obj)` | function | Recreates desktops, panels and applets from the JSON that `dumpCurrentLayoutJS` produces (`serializationFormatVersion` must be 1) | scriptengine_v1.cpp:333-434 |
| `applicationExists(name)` | function → bool | Checks `$PATH`, then desktop-file storage id, then app name/generic name | scriptengine_v1.cpp:587-612 |
| `defaultApplication(kind[, storageId])` | function | `kind` is `mailer`, `browser`, `terminal`, `filemanager` or a MIME type; returns the executable or (with `true`) the desktop-file id | scriptengine_v1.cpp:614-652 |
| `applicationPath(name)` | function | Path of the executable or desktop file | scriptengine_v1.cpp:654-686 |
| `userDataPath([type[, path]])` | function | Home dir, or the `desktop`, `documents`, `music`, `video`, `downloads`, `pictures`, `config` location (anything else: generic data) | scriptengine_v1.cpp:688-726 |
| `fileExists(path)` | function → bool | `~` is expanded | scriptengine_v1.cpp:497-505 |
| `knownWallpaperPlugins()` | function | Object keyed by wallpaper plugin *names* | scriptengine_v1.cpp:728-742 |
| `print(...)` | function | Output goes to plasmashell's log (debug category) or back over D-Bus | scriptengine.cpp:130 |
| `i18n*`, `xi18n*` | functions | Translations | scriptengine.cpp:203-219 |
| `sleep(ms)` | function | **No-op in 6.8** (logs a deprecation warning) | appinterface.cpp:137-147 |
| `QRectF(x, y, w, h)` | constructor | Plain JS helper | scriptengine.cpp:141-172 |

### 4.3 Panel object (plasma-workspace/shell/scripting/panel.h:19-47, panel.cpp)

| Property | Values | Notes | Lines (panel.cpp) |
|---|---|---|---|
| `location` | `top`, `bottom`, `left`, `right`, (`floating`, `desktop`, `fullscreen`) | Also sets the form factor (horizontal/vertical) | 33-99 |
| `height` | int, pixels | Panel thickness | 283-299 |
| `lengthMode` | `fill`, `fit`, `custom` | Fill the edge, fit content, or use explicit lengths | 172-207 |
| `length`, `minimumLength`, `maximumLength` | int, pixels | Effective with `lengthMode = "custom"` | 229-281 |
| `alignment` | `left`, `center`, `right` | For vertical panels left = top | 134-168 |
| `offset` | int, pixels | Shift from the alignment anchor | 210-227 |
| `hiding` | `none`, `autohide`, `dodgewindows`, `windowsgobelow` | Enum `PanelView::VisibilityMode` (panelview.h:146-151). The getter never returns `windowsgobelow` (panel.cpp:310-318) | 301-339 |
| `floating` | bool | Floating panel; default true when unset | 341-357 |
| `floatingApplets` | bool | Newer property: applets float even when the panel is not | 359-375 |
| `opacity` | `adaptive`, `opaque`, `translucent` | Enum `PanelView::OpacityMode` (panelview.h:155-159) | 377-415 |
| `screen` | int | Screen index the panel sits on | containment.cpp:70-86 |
| `id`, `type`, `formFactor`, `version`, `widgetIds`, `locked` | | Inherited | containment.h:29-40 |
| `currentConfigGroup`, `configKeys`, `configGroups`, `readConfig(key[, default])`, `writeConfig(key, value)`, `reloadConfig()` | | Containment config access | applet.cpp:50-155 |
| `addWidget(pluginId)`, `widgets([pluginId])`, `widgetById(id)`, `remove()`, `showConfigurationInterface()` | | | containment.cpp:145-273 |

Resolution-independent values (alignment, length mode, hiding, floating, opacity) are stored per panel; thickness, length and offset are stored in a per-screen-geometry defaults group of `plasmashellrc` (panel.cpp:111-132, 170-171, 209) [source].

### 4.4 Desktop (containment) object (containment.h:25-70)

| Member | Notes | Lines (containment.cpp) |
|---|---|---|
| `wallpaperPlugin` | string, e.g. `org.kde.image`, `org.kde.color`, `org.kde.slideshow`. Applied when the script object is destroyed | 88-96, 52-63 |
| `wallpaperMode` | string (legacy) | 98-106 |
| `currentConfigGroup = ["Wallpaper", "<plugin>", "General"]` then `writeConfig("Image", "...")` | Sets wallpaper configuration; writes under a `Wallpaper` group are also pushed into the live wallpaper item so they take effect immediately | applet.cpp:66, 101-110 |
| `addWidget(pluginId[, x, y, w, h[, args]])` | Adds a desktop widget at a position | 164-218 |
| `widgets()`, `widgetById()`, `widgetIds`, `screen`, `id`, `type`, `formFactor`, `locked`, `remove()` | | |

### 4.5 Widget object (widget.h:21-60)

| Member | Notes | Lines (widget.cpp) |
|---|---|---|
| `type`, `id`, `version` | | 43-59 |
| `index` | Position inside a panel (reads/reorders `AppletOrder`) | 90-150 |
| `currentConfigGroup`, `configKeys`, `configGroups`, `readConfig`, `writeConfig`, `reloadConfig` | Applet config; when the key exists in the applet's config schema it is written through the schema so the applet reacts immediately | applet.cpp:101-128 |
| `globalShortcut` | e.g. `"Alt+F1"` | 69-83 |
| `userBackgroundHints` | Name from `Plasma::Types::BackgroundHints` | 191-205 |
| `geometry` | Read-only in practice (setter is a no-op) | 152-179 |
| `locked`, `remove()`, `showConfigurationInterface()` | | |

There is no `globalConfig` accessor in the 6.8 scripting objects (no such symbol under shell/scripting) [source]. Applet-global settings are reached through `currentConfigGroup` paths or `ConfigFile`.

### 4.6 What the reference scripts do

All three Breeze packages ship the same six-line layout (plasma-workspace/lookandfeel/org.kde.breeze/contents/layouts/org.kde.plasma.desktop-layout.js) [source]:

```js
loadTemplate("org.kde.plasma.desktop.defaultPanel")

var desktopsArray = desktopsForActivity(currentActivity());
for( var j = 0; j < desktopsArray.length; j++) {
    desktopsArray[j].wallpaperPlugin = 'org.kde.image';
}
```

The panel itself is defined by the template in plasma-desktop (see section 4.8, being written).

### 4.7 Can a layout script write arbitrary config files or run commands?

**Config files: yes.** `new ConfigFile("kwinrc", "Plugins")` wraps `KSharedConfig::openConfig(<name>)` with `readEntry(key)`, `writeEntry(key, value)`, `deleteEntry(key)`, `keyList`, `groupList`, and nested groups via `new ConfigFile(parentConfigFile, "Sub")` (scriptengine_v1.cpp:744-779; configgroup.h:18-44; configgroup.cpp:140-209) [source]. Nothing restricts the file name, so `kwinrc`, `kdeglobals`, `breezerc`, `konsolerc` or an absolute path are all writable from a layout script.

Limits that make this fragile:

- Values are written with plain `writeEntry` (configgroup.cpp:181): **no `KConfig::Notify`**, so running components are not told. KWin needs a `reloadConfig`/reconfigure, apps need a restart or their own reload signal. The script cannot send D-Bus messages.
- Writes are flushed by a 1.5 s timer or when the script object is destroyed (configgroup.cpp:47-63).
- The values land in the user's real config file, not in the defaults layer, so they are **not reverted** when the user later switches to another Global Theme.
- It only runs when the layout is (re)created, i.e. only for users who tick "Desktop and window layout" or on a fresh profile.

**External commands: no.** The scripting directory contains no process launching at all (no `QProcess`, `KIO` launcher or similar under shell/scripting); `defaultApplication()` only returns a string [source]. A layout script cannot run `kwriteconfig6`, `qdbus` or an installer.

**Sandboxing:** none beyond the API surface. The script runs inside the plasmashell process with the user's rights; the API gives it config-file write access, file-existence checks and full control of panels/widgets, but no network, no process spawning and no generic file I/O. This is why the store category is flagged `ContentWarning=Executables` (kcms/lookandfeel/lookandfeel.knsrc) [source].

(Sections 4.8 onward, and sections 5 to 10, follow.)

## 5. Light/dark pairing and automatic day/night switching

## 6. Bundling and dependencies

## 7. Installation mechanics

## 8. Previews and metadata

## 9. Known limitations and bugs

## 10. Capability matrix

## Recommendations for Bezel

## Open questions and things to test
