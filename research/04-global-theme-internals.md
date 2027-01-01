# Plasma Global Theme (look-and-feel package) internals

Verified against: Plasma 6.8 (source branch Plasma/6.8: plasma-workspace 445921d, plasma-desktop bc09b58, kwin d898dcc, kscreenlocker dc8d5f9, plasma-login-manager f5cd6f2; KDE Frameworks master: kpackage c1e7406, knewstuff da9e9f3, frameworkintegration 8559b61) · Researched: 2027-01-01

Source paths are relative to `SRC=/tmp/claude-0/s/451550809136/scratchpad/src` unless a URL is given. Evidence tags: [source] read in current source, [docs] official documentation, [tested] executed, [community] forum, bug tracker or third party, [unverified] memory or a single weak source. Nothing in this file was executed against a running Plasma session; items that need a live test are listed at the end and belong to 10-lab-notes.md.

## Key takeaways for Bezel

1. **A 6.8 Global Theme is a fixed list of settings plus one layout script. It is not a general "rice" container.** Natively it can set: colour scheme, application style, Plasma Style, icon theme, cursor theme, six fonts, window decoration engine/theme/border size, task switcher, splash screen (the "appearance" half) and panel/desktop layout, title-bar button order, window placement, borderless-maximized (the "layout" half) (plasma-workspace/libklookandfeel/klookandfeelmanager.h:32-57) [source]. Version note: the six fonts are applied only from Plasma 6.8.4; in 6.6.x, 6.7.x and 6.8.0 to 6.8.3 the font keys are detected in the wrong config groups and a theme's fonts are silently skipped (section 2.2 notes; `verification/B-source-crosscheck.md` item 1).
2. **The layout half is unticked by default** in the Apply dialog, is off by default in `plasma-apply-lookandfeel`, and is never applied by light/dark switching (plasma-workspace/kcms/lookandfeel/kcm.cpp:533-542; tool/lnftool.cpp:98-102; kded/lookandfeelautoswitcher.cpp:135) [source]. "Pick Bezel Dark and everything applies" therefore holds for the look, but **not** for panels, widgets or title-bar buttons unless the user ticks "Desktop and window layout" or a helper runs `plasma-apply-lookandfeel -a <id> --resetLayout`.
3. **Applying the layout is destructive and has no undo**: plasmashell deletes every group in `plasma-org.kde.plasma.desktop-appletsrc` and rebuilds from the theme's script (plasma-workspace/shell/shellcorona.cpp:678-704) [source]. Back the file up first.
4. **Not reachable from a theme at all**: animation speed, KWin effects (blur and so on), decoration/style plugin options, accent colour, lock-screen wallpaper, login screen, GTK theme name, Konsole profile, sound theme, cursor size, shortcuts. The apply code is a hard-coded list of setters, not a generic "copy these keys" mechanism (klookandfeelmanager.cpp:393-561) [source]. A full overhaul needs a Bezel helper/installer for those.
5. **Lock screen, logout screen and OSD are no longer part of look-and-feel packages in 6.8.** The lock screen moved to the shell package in kscreenlocker commit ddbe4153 (2024-04-02, between the 6.0 and 6.1 releases); the OSD is read from the shell package from 6.1 and is compiled into plasmashell from 6.4; system dialogs left in 6.7; the logout screen is still loaded from the look-and-feel package in 6.6 and 6.7 and moved to the shell package only in 6.8 (per-branch loaders in `verification/B-source-crosscheck.md` item 14c). Its message: "The screenlocker UI is very security-sensitive and can't be trusted to come from the store", and "In the long term we'll remove everything that is "code" from the lnf package, which will become a pure pool of settings" (https://invent.kde.org/plasma/kscreenlocker/-/commit/ddbe4153) [source]. Only the splash screen and a window switcher remain as QML a theme may carry.
6. **Almost nothing can be physically bundled inside the package.** Only the colour scheme (`contents/colors`), splash, window switcher and previews live in it. Plasma Style, Aurorae decoration, icons, cursors, wallpapers and fonts must be installed into their own data directories (section 6). An installer that copies several directories is unavoidable for a complete theme.
7. **`X-KPackage-Dependencies` works but is fragile; do not build Bezel on it.** It is a list of `kns://<knsrc file>/<provider>/<store id>` URLs resolved by `knshandler` during a KPackage install; any failing dependency aborts the whole theme install, and field reports of "Could not install dependency" are common through 2024-2026 (section 6.2) [source][community].
8. **There is no "Install from File" on the Global Theme page** (wish bug 436629 still open). Themes appear when their directory exists under `~/.local/share/plasma/look-and-feel/<Id>/` (a plain copy is enough), via `kpackagetool6 -t Plasma/LookAndFeel -i`, or via "Get New…" (section 7) [source].
9. **Light/dark pairing is user state, not theme metadata.** `kdeglobals [KDE] DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel` (both already used by Quick Settings in Plasma 6.0) and `AutomaticLookAndFeel` (Plasma 6.5+). Picking a theme on the Global Theme page does not update the two `Default…` keys. A theme cannot declare its counterpart (request closed WONTFIX, bug 529985). Light or dark is detected from the colour scheme's window background. Every switching path applies the appearance half only, so **switching never touches the panel layout** (section 5) [source].
10. **Each switch re-applies the whole appearance set**, so per-item tweaks a user made on top of Bezel (another icon theme, another decoration) are lost at every light/dark switch (bug 512139, by design) [source][community].
11. **The theme's wallpaper entry is only a default.** `[Wallpaper] Image=<package name>` is used by desktops that have no image chosen; applying a theme does not change an existing wallpaper (section 2.2). Use one wallpaper package with `images/` and `images_dark/` in both Bezel themes so the image follows the colour scheme live.
12. **Store/KNS updates only replace files when `KPlugin.Version` increases**, and new `defaults` only take effect when the user re-applies the theme (sections 2.1 and 7.4) [source]. Always ship and bump a version.
13. **Colour schemes are found by file-name suffix**, first match wins (bug 530228). Use unmistakable file names (`BezelLight.colors`, `BezelDark.colors`) and also embed `contents/colors` (section 2.2) [source].
14. **Theme values live in `~/.config/kdedefaults/`, not in the user's config files.** Flatpak KDE apps (bug 526737) and the login screen user do not see that directory [source][community].
15. **A user's custom accent colour overrides the theme's accent.** `applyScheme()` re-tints the new scheme with `kdeglobals [General] AccentColor` if present (plasma-workspace/kcms/colors/colorsapplicator.cpp:127-137, 198-224) [source]. Relevant for a brand-accent theme.
16. **Layout scripts can adapt to any resolution** (`screenGeometry()`, `gridUnit`, `screenCount`, `hasBattery`), can write arbitrary config files through `ConfigFile`, but cannot run commands or send D-Bus signals (section 4) [source].
17. **Title-bar button order is read from a second file, `contents/layouts/defaults`**, and belongs to the layout half (klookandfeelmanager.cpp:75-78, 423-429) [source]. Tutorials and store themes that put it in `contents/defaults` have no effect on 6.8.
18. Several official pages are out of date for 6.8 (lock screen in themes, `manifest.json`, `readGlobalConfig`); this file follows the source where they disagree (section 9.3).

## 1. Package anatomy

### 1.1 What the package type is

A Global Theme is a KPackage of type `Plasma/LookAndFeel`. The structure plugin is in plasma-workspace and defines the install root `plasma/look-and-feel/` plus every file key (plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:19-52) [source]. Any key the package does not contain is served from the fallback package `org.kde.breeze.desktop` (lookandfeel.cpp:11, 54-62; kpackage/src/kpackage/package.cpp:291-369, 864-872) [source]. Consequences:

- A package with only `metadata.json` and `contents/defaults` is complete; missing pieces silently come from Breeze.
- Every third-party theme "has" a splash screen and a desktop layout as far as the settings page is concerned, because `splash/Splash.qml` and the `layouts` directory resolve through the fallback (klookandfeelmanager.cpp:71, 73). A theme without its own layout script that is applied with the layout box ticked gives the user **Breeze's default panel** [source, inferred from the two code paths].
- Files reached through a symlink that points outside the package directory are refused (package.cpp:259-285, 356-362) [source].

### 1.2 Complete file map for Plasma 6.8

| Path inside the package | Package key (lookandfeel.cpp line) | Consumed by | Status in 6.8 |
|---|---|---|---|
| `metadata.json` | n/a | KPackage loader, settings grid, `plasma-apply-lookandfeel --list` | Required. |
| `contents/defaults` | `defaults` (26) | `KLookAndFeelManager` (appearance), plasmashell (default containment), Image wallpaper plugin (default wallpaper), KWin Task Switcher page, Splash page | Honoured. The core of the package. |
| `contents/layouts/defaults` | `layoutdefaults` (27) | `KLookAndFeelManager`: title-bar buttons, borderless-maximized | Honoured (already present in the 5.27 branch; widely overlooked). |
| `contents/layouts/org.kde.plasma.desktop-layout.js` | `layouts` (49) | plasmashell `loadDefaultLayout()` (shellcorona.cpp:1117) | Honoured. Name is `<shell id>-layout.js`. |
| `contents/layouts/org.kde.plasma.desktop-prelayout.js` | `layouts` | plasmashell, before per-screen desktops exist (shellcorona.cpp:1085-1103) | Honoured, rarely used. |
| `contents/layouts/<layout-template-id>/` | `layouts` | `loadTemplate()` prefers a copy inside the theme (shell/scripting/scriptengine_v1.cpp:529-542) | Honoured. |
| `contents/plasmoidsetupscripts/<applet plugin id>.js` | `plasmoidsetupscripts` (28) | plasmashell `executeSetupPlasmoidScript()` (shellcorona.cpp:1716-1753; called at 129 and 1687) | Honoured. Open bug 513669 reports one case not taking effect since 6.5. |
| `contents/colors` | `colors` (30) | `KLookAndFeelManager::save()` (klookandfeelmanager.cpp:451-462), `KLookAndFeel::colorSchemeFilePath()` (libklookandfeel/klookandfeel.cpp:47-61), Qt platform theme fallback (plasma-integration/qt6/src/platformtheme/khintssettings.cpp:451-456) | Honoured: an embedded colour scheme. |
| `contents/previews/preview.png` | `preview` (34) | Grid thumbnail, light/dark pickers (kcm.cpp:457) | Honoured. |
| `contents/previews/fullscreenpreview.jpg` | `fullscreenpreview` (35) | "Preview Theme" action (kcm.cpp:458; ui/StaticLookAndFeel.qml:64-71) | Honoured. |
| `contents/previews/splash.png` | `splashpreview` (37) | Splash Screen page | Honoured. |
| `contents/previews/lockscreen.png`, `windowswitcher.png` | (36), (38) | No reader found in the 6.8 trees | Vestigial. |
| `contents/splash/Splash.qml` (+ assets) | `splashmainscript` (44) | `ksplashqml` (plasma-workspace/ksplash/ksplashqml/splashwindow.cpp:89-101) | Honoured. |
| `contents/windowswitcher/WindowSwitcher.qml` | `windowswitchermainscript` (47) | KWin looks in `plasma/look-and-feel/<LayoutName>/contents/windowswitcher/WindowSwitcher.qml` before `kwin/tabbox/` (kwin/src/tabbox/tabboxhandler.cpp:164-180); Task Switcher page lists such themes (kwin/src/kcms/tabbox/main.cpp:131-181) | Honoured. |
| `contents/logout/Logout.qml` | `logoutmainscript` (41) | Nothing: the logout greeter reads this key from the `Plasma/Shell` package (plasma-workspace/logout-greeter/main.cpp:33, 86; shutdowndlg.cpp:217) | Defined but dead. |
| `contents/lockscreen/` | none | kscreenlocker loads `lockscreenmainscript` from the `Plasma/Shell` package (kscreenlocker/greeter/greeterapp.cpp:502-516) | Removed from look-and-feel. |
| `contents/osd/` | none | `osdmainscript` is a `Plasma/Shell` key (libplasma/src/plasma/packagestructure/shell/shellpackage.cpp:44-45) | Removed from look-and-feel. |
| `contents/desktopswitcher/`, `systemdialog/`, `runcommand/`, `userswitcher/`, `components/` | none | Nothing | Removed. |

Direct answers to the questions older tutorials raise:

- **Were lock screen, logout and OSD moved out? Yes.** They are keys of the `Plasma/Shell` package structure (shellpackage.cpp:44-45, 63-67) and the QML ships in plasma-desktop (`plasma-desktop/desktoppackage/contents/lockscreen/LockScreen.qml`, `.../logout/Logout.qml`) [source].
- **Can a third-party package still override the lock screen? Not as a theme.** The greeter takes the shell package named by `plasmashellrc [Shell] ShellPackage` or `PLASMA_DEFAULT_SHELL`, default `org.kde.plasma.desktop` (kscreenlocker/settings/shell_integration.cpp:35-43) [source]. Replacing it means shipping an alternative shell package (with `X-Plasma-FallbackPackage`, shellpackage.cpp:72-84) and switching the user's whole shell, which is out of scope and explicitly what upstream wanted to prevent. The lock screen still follows the colour scheme, Plasma Style and fonts; its wallpaper is a separate setting in `kscreenlockerrc` that no theme key can reach (bug 530231, open, with merge request 7571 proposed for a later release) [community].
- **Anything new?** The `BorderSize` key (since 6.0); the light/dark keys and auto-switcher (6.5); "Save Current Theme…" (6.6), which writes packages in exactly this format (libklookandfeel/klookandfeelmanifest.cpp:249-371); the apply code itself moved into a small library, `libklookandfeel`, shared by the settings page, the CLI tool, the kded switcher and `startplasma` [source].

What the three Breeze packages contain (plasma-workspace/lookandfeel/) [source]: `org.kde.breeze` has `metadata.json`, `contents/defaults`, `contents/layouts/org.kde.plasma.desktop-layout.js`, four previews and `contents/splash/`. `org.kde.breezedark` and `org.kde.breezetwilight` have only metadata, defaults, the same layout script and two previews; their splash is `Theme=org.kde.breeze.desktop`. They are installed under directory names equal to their ids, e.g. `org.kde.breeze.desktop` (lookandfeel/CMakeLists.txt:1-3).

### 1.3 metadata.json

Breeze's metadata minus translations (plasma-workspace/lookandfeel/org.kde.breeze/metadata.json) [source]:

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

| Key | Meaning in 6.8 | Evidence |
|---|---|---|
| `KPackageStructure` | Must be `Plasma/LookAndFeel`. Packages whose value differs are skipped when listing (kpackage/src/kpackage/packageloader.cpp:211-216). | [source] |
| `KPlugin.Id` | Plugin id. **Must equal the installed directory name** (packages are loaded by id, kcm.cpp:407-410). Allowed characters: letters, digits, `_`, `-`, `.` (kpackage/src/kpackage/private/packagejobthread.cpp:256-264). Stored in `kdeglobals [KDE] LookAndFeelPackage`. | [source] |
| `KPlugin.Name`, `Description` | Grid caption and tooltip; translatable as `Name[xx]`, `Description[xx]`. | kcm.cpp:454-456 [source] |
| `KPlugin.Version` | Not shown, but decides whether an update replaces the installed copy (section 7.4). Breeze leaves it out; a third-party theme must not. | packagejobthread.cpp:273-291 [source] |
| `KPlugin.Authors`, `License`, `Website`, `Category`, `Keywords` | Informational; nothing on the Global Theme page displays them (wish bug 520766 open). | [source][community] |
| `X-Plasma-APIVersion` | Breeze sets `"2"`. The only reader is the lock-screen greeter, for shell packages (kscreenlocker/greeter/greeterapp.cpp:83-99). Harmless; keep `"2"` for parity. | [source] |
| `X-Plasma-MainScript` | Written as `"default"` by the snapshot writer (klookandfeelmanifest.cpp:289); unused because the structure removes `mainscript` (lookandfeel.cpp:25). | [source] |
| `X-KPackage-Dependencies` | Array of dependency URLs (section 6.2). Not used by Breeze. | packagejobthread.cpp:303-318 [source] |

### 1.4 What changed across releases

Compared by fetching the same two files from older branches (`https://invent.kde.org/plasma/plasma-workspace/-/raw/<branch>/shell/packageplugins/lookandfeel/lookandfeel.cpp` and the manager source) [source]:

| Capability | 5.27 | 6.0 | 6.5 | 6.8 |
|---|---|---|---|---|
| `contents/layouts/defaults` (title-bar buttons) | yes | yes | yes | yes |
| `BorderSize` key | no | yes | yes | yes |
| `contents/lockscreen/`, `[kscreenlockerrc][Greeter] Theme` | yes | yes | no | no |
| `contents/osd/`, `runcommand/`, `userswitcher/`, `loginmanager/`, `windowdecoration/` | yes | yes | no | no |
| `[Autostart] Services` in defaults | yes | yes | no | no |
| `contents/desktopswitcher/` | yes | no | no | no |
| `contents/systemdialog/` | yes | yes | yes | no |
| `contents/logout/` key in the structure | yes | yes | yes | yes (unused) |
| Automatic light/dark switching | no | no | yes | yes |

A theme written to the 6.8 rules in this file (defaults, layouts, splash, colours, previews only) therefore also loads on 6.5 to 6.7; the parts older tutorials add are simply ignored on 6.8. Two of them are not ignored on the older releases: `contents/logout/Logout.qml` is loaded from the look-and-feel package up to and including 6.7 (Plasma/6.7 logout-greeter/main.cpp:80; 6.8 loads `Plasma/Shell`, logout-greeter/main.cpp:86), and `contents/systemdialog/` up to 6.6 (Plasma/6.6 components/dialogs/SystemDialog.qml:113). A theme that ships neither falls back to the stock files on every release.

A package is valid for installation when the structure's required files exist; `Plasma/LookAndFeel` marks none as required, so `metadata.json` with an id is the practical minimum (package.cpp:64-100; packagejobthread.cpp:238-254) [source].

## 2. contents/defaults: every group and key

### 2.1 How defaults are applied

`KLookAndFeelManager` does not write the theme's values into the user's config files. For each key it:

1. writes the value into a per-user defaults layer, `~/.config/kdedefaults/<file>` (klookandfeelmanager.cpp:351-352, 360-363), then
2. in Apply mode calls `revertToDefault()` on that key in the user's real file, deleting the user's own value so the layer shows through (354-357) [source].

The layer is visible because `startplasma` prepends `~/.config/kdedefaults` to `XDG_CONFIG_DIRS` for the session (plasma-workspace/startkde/startplasma.cpp:421-428). The id of the theme whose values are in the layer is recorded in `~/.config/kdedefaults/package` (klookandfeelmanager.cpp:548-550) [source].

Consequences a theme author must know:

- Applying a theme **discards the user's own value** for every key the theme provides and the user left ticked.
- **No undo, no backup.** Recovery means applying another theme or changing the individual pages.
- **Keys are never removed from the layer.** A key set by theme A and absent from theme B keeps A's value after switching to B (bug 474957, open since 5.27) [community]. Fonts, border size and task switcher are the typical leftovers, because Breeze sets none of them.
- **Updating a theme in place does nothing until it is re-applied.** At login, `startplasma` rewrites the layer only when `kdedefaults/package` differs from the active id (startplasma.cpp:439-445) [source].
- **Processes outside the session environment do not see the layer**: Flatpak KDE apps read only `~/.config/kdeglobals` (bug 526737 open; bug 522077 confirmed for icons), and the login-manager user gets a copy of `kdeglobals`, `plasmarc`, `kcminputrc` only (plasma-login-manager/src/frontend/kcm/kcm.cpp:233-246; bug 523489) [source][community]. Colours are the exception: the scheme is copied into `kdeglobals` itself.
- Repeated switches from one open System Settings window may fail to notify listeners such as the GTK sync daemon (bug 528823, assigned, 6.8.2) [community].

### 2.2 Keys read from `contents/defaults` by the apply code

All rows: `KLookAndFeelManager::save()` (klookandfeelmanager.cpp:393-561), detection in `packageContents()` (67-105). Part: A = "Appearance settings", L = "Desktop and window layout".

| Defaults group and key | Breeze value | Written to | Side effects (Apply mode) | Tick-box label | Part | Lines |
|---|---|---|---|---|---|---|
| `[kdeglobals][General] ColorScheme` | `BreezeLight` / `BreezeDark` | Scheme file copied into `kdeglobals` (`Colors:*` groups, `General/ColorSchemeHash`), then `[General] ColorScheme` | KConfig notify; D-Bus `org.kde.KGlobalSettings.notifyChange(PaletteChanged)`; KWin cross-fade `org.kde.KWin.BlendChanges.start(800)` | Colors | A | 83, 210-230, 399-408, 450-469 |
| file `contents/colors` | n/a | Same; name is `ColorScheme` if given, else the theme's display name | same | Colors | A | 451-462 |
| `[kdeglobals][KDE] widgetStyle` | `Breeze` | `kdeglobals [KDE] widgetStyle` | Skipped silently if Qt cannot create the style; `notifyChange(StyleChanged)` | Application Style | A | 84, 186-208, 440-448 |
| `[kdeglobals][Icons] Theme` | `breeze` / `breeze-dark` | `kdeglobals [Icons] Theme` | `KIconLoader::emitChange` for all groups | Icons | A | 85, 232-246, 471-475 |
| `[plasmarc][Theme] name` | `default` (Twilight: `breeze-dark`) | `plasmarc [Theme] name` | KConfig notify | Plasma Style | A | 87, 248-255, 477-481 |
| `[kcminputrc][Mouse] cursorTheme` | `breeze_cursors` | `kcminputrc [Mouse] cursorTheme` | runs `plasma-setup-xwayland`; `notifyChange(CursorChanged)` | Pointers | A | 89, 483-487, 651-666 |
| `[kwinrc][WindowSwitcher] LayoutName` | unset | `kwinrc [TabBox] LayoutName` | KWin `reloadConfig` | Task Switcher | A | 91, 123-130, 489-493 |
| `[kwinrc][org.kde.kdecoration2] library` | `org.kde.breeze` | same group/key in `kwinrc` | KWin `reloadConfig` | Window Decoration Style | A | 92, 141-155, 501-508 |
| `[kwinrc][org.kde.kdecoration2] theme` | `Breeze` | same | same | Window Decoration Style | A | same |
| `[kwinrc][org.kde.kdecoration2] NoPlugin` | unset | same (`true` = no decorations) | same | Window Decoration Style | A | 154, 507 |
| `[kwinrc][org.kde.kdecoration2] BorderSize` | unset | same | same | Window Decoration Size | A | 93, 167-174, 531-535 |
| `[kdeglobals][General] font`, `fixed`, `smallestReadableFont`, `toolBarFont`, `menuFont` | unset | same keys in `kdeglobals [General]` | D-Bus signal `org.kde.KDEPlatformTheme.refreshFonts` | Fonts | A | 95-97, 257-305, 510-529 |
| `[kdeglobals][WM] activeFont` | unset | `kdeglobals [WM] activeFont` (window titles) | same | Fonts | A | 307-315, 518-520 |
| `[ksplashrc][KSplash] Theme` | `org.kde.breeze.desktop` | `ksplashrc [KSplash] Theme` plus `Engine=KSplashQML`; if the key is absent the theme's own id is written | none | Splash Screen | A | 71, 107-121, 537-546 |
| `[kwinrc][Windows] Placement` | unset | `kwinrc [Windows] Placement` | KWin `reloadConfig` | Desktop layout | L | 99, 132-139, 495-499 |
| `[Wallpaper] Image` | `Next` | **Nothing on apply** | none | none | (flag only) | 88 |

Notes:

- **Aurorae SVG decorations** are selected in 6.6, 6.7 and 6.8 with `library=org.kde.kwin.aurorae.v2` and `theme=__aurorae__svg__<ThemeName>` (aurorae/v2/CMakeLists.txt:6; aurorae/v2/decorationthemeprovider.cpp:40). The older value `library=org.kde.kwin.aurorae` (aurorae/v1/CMakeLists.txt:9) now belongs to the QML engine; KWin rewrites it to the v2 id at start when the theme name begins with `__aurorae__svg__` (kwin/src/decorations/decorationbridge.cpp:43-56) [source]; see 09-style-colors-decorations.md.
- **Font values** are Qt font strings, e.g. `font=Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1` (upstream test package, plasma-workspace/libklookandfeel/autotests/lookandfeel/contents/defaults:6) [source]. Only the setting is applied; font files are not installed by anything here. **Before Plasma 6.8.4 the font rows do nothing**: `packageContents()` looked for `font`…`menuFont` in `[kdeglobals][WM]` and for `activeFont` in `[kdeglobals][General]` (groups swapped), so the Fonts flag was never set for a normally written theme (Plasma/6.6 klookandfeelmanager.cpp:150-152; tags v6.7.6 and v6.8.3 identical; fixed in v6.8.4).
- **Colour scheme lookup is by file name.** The requested name has non-word characters stripped and the following letter upper-cased, then the first file whose name *ends with* `<Name>.colors` in any `color-schemes` data directory wins (klookandfeelmanager.cpp:365-391). `ColorScheme=BezelDark` needs a file `BezelDark.colors`; a different scheme whose file name merely ends the same way can be picked and even deleted instead (bug 530228, assigned) [source][community]. If nothing matches and there is no `contents/colors`, the colour step is skipped without a message (463-468).
- **Accent colour is preserved, not set.** If the user has `kdeglobals [General] AccentColor` (custom accent or accent from wallpaper), `applyScheme()` overwrites the scheme's focus, hover, link and selection colours with it (plasma-workspace/kcms/colors/colorsapplicator.cpp:127-137, 198-240) [source]. No theme key can clear it.
- **Splash**: there is still no way to request "no splash" (TODO at klookandfeelmanager.cpp:119).
- **`[Wallpaper] Image`** names a wallpaper *package directory* under `wallpapers/` in any data dir (plasma-workspace/wallpapers/defaultwallpaper.cpp:21-32), falling back to the Plasma Style's default wallpaper and then to `Next` (34-46). It is consulted only when a desktop's own `Image` setting is empty (plasma-workspace/wallpapers/image/plugin/utils/mediaproxy.cpp:67-78, 165-187; kcms/wallpaper/wallpapermodule.cpp:229-235) [source]. No `setWallpaper` exists in `KLookAndFeelManager`. The default is evaluated when the wallpaper item starts with an empty source, so a desktop that is still on "default" is expected to pick up a different theme's wallpaper package only after plasmashell restarts or the layout is rebuilt [source-derived; needs a live test].

### 2.3 Keys read from `contents/layouts/defaults`

| Defaults group and key | Written to | Applied when | Label | Lines |
|---|---|---|---|---|
| `[kwinrc][org.kde.kdecoration2] ButtonsOnLeft` | `kwinrc [org.kde.kdecoration2] ButtonsOnLeft` | `TitlebarLayout` selected | Titlebar Buttons layout | 75-78, 157-165, 423-429 |
| `[kwinrc][org.kde.kdecoration2] ButtonsOnRight` | `kwinrc [org.kde.kdecoration2] ButtonsOnRight` | same | Titlebar Buttons layout | same |
| `[kwinrc][Windows] BorderlessMaximizedWindows` | `kwinrc [Windows] BorderlessMaximizedWindows` | `DesktopLayout` selected, Apply mode. If the file exists but the key is absent, `false` is written | Desktop layout | 176-184, 430-434 |

None of the Breeze packages ships this file. The title-bar flag exists only if the file provides one of the two button keys. The file and its role are not new (the 5.27 branch already reads it), but the button keys are not read from `contents/defaults`, where many guides and store themes place them.

### 2.4 Keys in `contents/defaults` read by other components

| Key | Reader | Effect | Evidence |
|---|---|---|---|
| `[Desktop][org.kde.plasma.desktop] Containment` | plasmashell | Default desktop containment plugin for new desktops (else the shell's `org.kde.plasma.folder`). Existing desktops are not converted (bug 413651). | shellcorona.cpp:152-154, 330-332, 2927-2934 [source] |
| `[Wallpaper] Image` | Image wallpaper plugin, wallpaper page | Default wallpaper package | defaultwallpaper.cpp:10-49 [source] |
| `[kwinrc][WindowSwitcher] LayoutName` | KWin Task Switcher page | Theme is listed as a switcher if it ships `WindowSwitcher.qml` | kwin/src/kcms/tabbox/main.cpp:131-181 [source] |

### 2.5 What is not reachable through defaults

The apply code calls a fixed set of setters (klookandfeelmanager.h:75-95); it never iterates over the file, so unknown groups and keys are ignored. No defaults key exists in 6.8 for:

- animation speed (`kdeglobals [KDE] AnimationDurationFactor`), any timing or latency setting;
- KWin effects and scripts (`kwinrc [Plugins] <name>Enabled`, effect options), compositor settings, window rules, screen edges, virtual desktops, Night Light;
- window decoration plugin options and application style options (`breezerc`, `kstylerc`), toolbar style;
- accent colour; cursor size; the wallpaper in use; lock-screen wallpaper (`kscreenlockerrc`); login screen;
- GTK theme name, Konsole profiles, Kvantum, sound theme (`kdeglobals [Sounds] Theme`, plasma-workspace/kcms/soundtheme), shortcuts, autostart.

A search for `LookAndFeelPackage` and `Plasma/LookAndFeel` across plasma-workspace, plasma-desktop, kwin, kscreenlocker, libplasma, plasma-integration, kde-gtk-config, plasma-login-manager and sddm-kcm finds no consumers beyond those named in this file [source]. Plasma 5-era keys such as `[kwinrc][DesktopSwitcher]` have no reader (the snapshot writer still emits that one, klookandfeelmanifest.cpp:323-325).

GTK applications are handled indirectly: the GTK sync daemon re-applies all of its settings when `LookAndFeelPackage` changes (kde-gtk-config/kded/gtkconfig.cpp:394-397), so colours, icons, cursor, fonts and button order follow the theme, but the GTK theme name itself is only changeable through its own page or `org.kde.GtkConfig.setGtkTheme` (kde-gtk-config/kded/gtkconfig.h:51) [source].

## 3. The apply pipeline

### 3.1 The settings page (exact 6.8 wording)

System Settings > Colors & Themes > Global Theme (`kcm_lookandfeel`). Header actions (plasma-workspace/kcms/lookandfeel/ui/main.qml:22, 40, 45) [source]: a switch **"Switch to Dark Mode at Night"**, **"Save Current Theme…"**, **"Get New…"**. There is no "Install from File" anywhere in kcms/lookandfeel [source].

Clicking a theme opens a dialog **"Apply <Name>?"** with Apply and Cancel (ui/StaticLookAndFeel.qml:109-125). Body (ui/SimpleOptions.qml:19, 33, 48, 64) [source]:

> The following will be applied by this Global Theme:
> [x] Appearance settings
> [ ] Desktop and window layout

After ticking the second box:

> Applying a Desktop layout will delete the current set of desktops, panels, docks, and widgets, replacing them with what the theme specifies.

Rules:

- The layout box starts **unticked** whenever the theme has appearance content (kcm.cpp:533-542) [source].
- The layout box is hidden when widgets are locked (`org.kde.PlasmaShell.immutable`; kcm.cpp:304-324; SimpleOptions.qml:47).
- **"Choose what to apply…"** (toggles to "Show fewer options…", StaticLookAndFeel.qml:148) lists individual items (ui/MoreOptions.qml:24-33, 66-79): under "Layout settings:" **Desktop layout** (`DesktopLayout | WindowPlacement`) and **Titlebar Buttons layout**; under "Appearance settings:" **Colors, Application Style, Window Decoration Style, Window Decoration Size, Icons, Plasma Style, Pointers, Fonts, Task Switcher, Splash Screen**. Only items the theme provides are shown. There is no wallpaper item.
- With "Switch to Dark Mode at Night" on, the grid is replaced by the Light/Dark pickers and **no apply dialog appears at all**, so a layout can never be applied from the page in that mode (main.qml:60-66; kcm.cpp:491-495; bug 520655) [source][community].
- The grid subtitle "Contains Desktop layout" is bound to a model role the 6.8 model does not define (StaticLookAndFeel.qml:53 vs. kcm.cpp:276-284), so it never shows [source; cosmetic].

`KCMLookandFeel::apply()` saves `kdeglobals [KDE] LookAndFeelPackage`, then calls `KLookAndFeelManager::save(package, selection | BlendChanges)` (kcm.cpp:481-496).

### 3.2 Content flags (klookandfeelmanager.h:32-57)

| Group | Flags |
|---|---|
| `AppearanceSettings` | `Colors`, `WidgetStyle`, `WindowDecoration`, `Icons`, `PlasmaTheme`, `Cursors`, `Fonts`, `WindowSwitcher`, `SplashScreen`, `Wallpaper`, `BorderSize` |
| `LayoutSettings` | `DesktopLayout`, `TitlebarLayout`, `WindowPlacement` |
| `KWinSettings` (one KWin reload) | `WindowSwitcher`, `WindowDecoration`, `WindowPlacement`, `TitlebarLayout`, `BorderSize` |
| Modifiers | `BlendChanges`, `AllSettings` |

There are no `LockScreen`, `DesktopSwitcher`, `RunCommand` or autostart flags.

### 3.3 Order of operations in `save()` (klookandfeelmanager.cpp:393-561)

1. Colours selected and blending requested: blocking call `org.kde.KWin /org/kde/KWin/BlendChanges start(800)` (399-408).
2. `DesktopLayout` selected: non-blocking call **`org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.loadLookAndFeelDefaultLayout(<id>)`** (410-421; interface in shell/dbus/org.kde.PlasmaShell.xml:31-33).
3. `contents/layouts/defaults` keys (423-435).
4. `contents/defaults` keys in the order: widget style, colours, icons, Plasma Style, cursors, task switcher, window placement, decoration, fonts, border size, splash (436-546).
5. Write `~/.config/kdedefaults/package` (548-550).
6. Any KWin-related flag applied: signal `org.kde.KWin.reloadConfig` on `/KWin` (556-560).

### 3.4 What happens to existing panels

`ShellCorona::loadLookAndFeelDefaultLayout()` (shellcorona.cpp:678-704) [source]:

1. returns silently if the shell is not mutable or the id is not a valid package;
2. **deletes every group** in `plasma-org.kde.plasma.desktop-appletsrc` and syncs;
3. unloads all containments and views;
4. queues `load()`, which runs `loadDefaultLayout()`: the prelayout script, one desktop containment per screen, then the theme's layout script (1081-1150).

All panels, desktop widgets, widget settings, system-tray configuration and per-desktop wallpaper choices are lost. Upstream confirmed this is intended (bug 520513, WONTFIX: "resetting the layout kinda has to reset it") [community]. `plasmashellrc` (per-screen panel geometry) is not cleared here; `cleanupOldPanelConfig()` runs during load (809). A 6.2-era bug where the desktop went black after this step is fixed (bug 498175) [community].

### 3.5 `plasma-apply-lookandfeel` (kcms/lookandfeel/tool/lnftool.cpp)

| Flag | Effect | Lines |
|---|---|---|
| `-l`, `--list` | Print ids of installed `Plasma/LookAndFeel` packages | 46, 69-74 |
| `-a`, `--apply <packagename>` | Apply by id, or by absolute path of an installed package directory. Unknown id: prints "Unable to find the theme named …", exit code 1 | 47-51, 76-96 |
| `--resetLayout` | Also apply the layout half. Without it only the appearance half is applied | 53, 98-102 |
| `-k`, `--keep-auto` | Do not switch automatic light/dark mode off. Without it `--apply` sets `AutomaticLookAndFeel=false` | 52, 104-107 |
| `--help`, `--version`, `--author`, `--license`, `--desktopfile` | Standard options | 60-63 |

`lookandfeeltool` is installed as a compatibility symlink (tool/CMakeLists.txt:20-22). The tool is a `QApplication` (line 28): it needs the graphical session's environment, and the layout reset needs plasmashell on the session bus; it misbehaves from cron-like contexts (bug 460643) [source][community]. Other callers of the same tool: the Quick Settings page (plasma-desktop/kcms/landingpage/landingpage.cpp:214), the Brightness and Color applet's Dark Mode switch (https://invent.kde.org/plasma/powerdevil/-/raw/Plasma/6.8/applets/brightness/plugin/darkmodecontrol.cpp lines 54-67), and the store dialog's "Use" action (`AdoptionCommand=plasma-apply-lookandfeel --apply %f`, kcms/lookandfeel/lookandfeel.knsrc). All three are appearance-only [source].

### 3.6 Reversibility

| Action | Reversible? |
|---|---|
| Appearance apply | No undo; previous values are deleted from the user's files. |
| Layout apply | Only from a manual copy of `~/.config/plasma-org.kde.plasma.desktop-appletsrc` (and `plasmashellrc`). |
| "Save Current Theme…" before applying | Built-in safety net since 6.6: stores style, colours, icons, Plasma Style, cursor, task switcher, decoration and a dump of the current panel layout as a new user theme (kcm.cpp:498-511; klookandfeelmanifest.cpp:210-247). It does not store wallpaper, fonts, border size or title-bar buttons, and had several layout fidelity bugs fixed during 6.6-6.8 (514584, 520489, 526843; 516386 open). |
| Deleting a theme from the grid | Removes the package directory and, because the dialog always passes `removeDependencies = true` (ui/ConfirmDeletionDialog.qml:32), also the colour scheme, Plasma Style (only if the theme also names an icon theme), wallpaper and window switcher named in its defaults, when they are in the user's data dir (klookandfeelmanager.cpp:563-649). A crash for themes with `contents/colors` but no `ColorScheme` was fixed after 6.8.4 (bug 530383). |

## 4. Layout scripts and the shell scripting API

### 4.1 When scripts run

| Script | When | Evidence |
|---|---|---|
| `contents/layouts/org.kde.plasma.desktop-prelayout.js` | Start of default-layout creation | shellcorona.cpp:1085-1103 |
| `contents/layouts/org.kde.plasma.desktop-layout.js` | Default-layout creation: new profile without `appletsrc`, or an apply with the layout box / `--resetLayout` | shellcorona.cpp:1114-1147 |
| `contents/plasmoidsetupscripts/<plugin id>.js` | When an applet of that plugin is set up; extra globals `applet`, `containment` | shellcorona.cpp:1716-1753 |
| Shell update scripts (`plasma/shells/org.kde.plasma.desktop/contents/updates/*.js`) | Once each at shell start; **scripts under the user's data dir are skipped** | shell/scripting/scriptengine.cpp:260-304 (skip at 293-295) |
| D-Bus `org.kde.PlasmaShell.evaluateScript(string)` | On demand from an external tool; refused when widgets are system-locked or kiosk action `plasma-desktop/scripting_console` is denied | shellcorona.cpp:1994-2020 |

The theme's layout script is not subject to the "no scripts from the home directory" rule that the documentation states for first-run scripts; no such check exists on that path [source]. It is never re-run by an appearance-only apply or by light/dark switching.

The engine is a `QJSEngine` with a fixed global object (scriptengine.cpp:91-220). `scriptingVersion` is 20 (scriptengine.h:85); `getApiVersion(1)` is the only API level (scriptengine_v1.cpp:126-132) [source]. The shell package's own fallback is `contents/layout.js` by structure (shellpackage.cpp:38), but plasma-desktop ships that script as `contents/main.js`; in practice the Breeze look-and-feel layout is the default layout [source].

### 4.2 Globals

| Global | Notes | Evidence |
|---|---|---|
| `screenCount` | Number of screens | scriptengine.cpp:108; appinterface.cpp:34-37 |
| `screenGeometry(n)` | `{x, y, width, height, left, top, right, bottom}` of screen n, in logical pixels | scriptengine.cpp:127, 141-172; appinterface.cpp:39-44 |
| `gridUnit` | Height of "M" in the default font, rounded up to an even number | scriptengine_v1.cpp:134-142 |
| `hasBattery` | True when a primary power-supply battery exists (laptop test) | appinterface.cpp:149-164 |
| `locked`, `lockCorona(bool)`, `immutability()`, `setImmutability(str)` | Widget lock | appinterface.cpp:127-135; scriptengine_v1.cpp:781-808 |
| `theme` (read/write) | Plasma Style name; assignment switches it | scriptengine.cpp:114-115; appinterface.cpp:92-100 |
| `applicationVersion` | plasmashell version string, usable for version checks | appinterface.cpp:77-80 |
| `platformVersion` | Always empty | appinterface.cpp:82-85 |
| `scriptingVersion` | 20 | appinterface.cpp:87-90 |
| `locale`, `language`, `languageId` | System locale | appinterface.cpp:102-115 |
| `knownWidgetTypes`, `knownPanelTypes`, `knownActivityTypes` | Installed plugin ids; test before adding a widget | appinterface.cpp:166-203 |
| `panelIds`, `panels()`, `panelById(id)` | Existing panels | scriptengine_v1.cpp:441-457, 479-495 |
| `desktops()`, `desktopById(id)`, `desktopForScreen(n)`, `desktopsForActivity(id)` | Desktop containments | scriptengine_v1.cpp:144-196, 459-477 |
| `activities()`, `currentActivity()`, `createActivity(name[, plugin])`, `setCurrentActivity(id)`, `activityName(id)`, `setActivityName(id, name)` | Activities | scriptengine_v1.cpp:214-309 |
| `new Panel([plugin])` | Creates a panel (`org.kde.panel`) on a free edge of screen 0 | scriptengine.cpp:174, 374-382 |
| `new ConfigFile(file[, group])` | Any KConfig file; section 4.6 | scriptengine.cpp:173; scriptengine_v1.cpp:744-779 |
| `loadTemplate(id)` | Runs a `Plasma/LayoutTemplate` package whose categories include `panel` | scriptengine_v1.cpp:507-585 |
| `loadSerializedLayout(obj)` | Rebuilds desktops/panels/applets from the JSON produced by `dumpCurrentLayoutJS` (sizes in grid units) | scriptengine_v1.cpp:333-434 |
| `applicationExists(name)` | `$PATH`, then desktop-file id, then app name | scriptengine_v1.cpp:587-612 |
| `defaultApplication(kind[, storageId])` | `kind`: `mailer`, `browser`, `terminal`, `filemanager` or a MIME type | scriptengine_v1.cpp:614-652 |
| `applicationPath(name)`, `userDataPath([type[, path]])`, `fileExists(path)` | Path helpers | scriptengine_v1.cpp:497-505, 654-726 |
| `knownWallpaperPlugins()` | Object keyed by wallpaper plugin names | scriptengine_v1.cpp:728-742 |
| `print()`, `i18n*()`, `QRectF()` | Logging (plasmashell debug log), translation, helper | scriptengine.cpp:130, 141-172, 203-219 |
| `sleep(ms)` | **No-op in 6.8** | appinterface.cpp:137-147 |

### 4.3 Panel object (shell/scripting/panel.h:19-47; panel.cpp)

| Property | Values | Lines |
|---|---|---|
| `location` | `top`, `bottom`, `left`, `right` (also `floating`, `desktop`, `fullscreen`); sets the form factor | 33-99 |
| `height` | Thickness in pixels | 283-299 |
| `lengthMode` | `fill`, `fit`, `custom` | 172-207 |
| `length`, `minimumLength`, `maximumLength` | Pixels along the edge | 229-281 |
| `alignment` | `left`, `center`, `right` | 134-168 |
| `offset` | Pixels from the alignment anchor | 210-227 |
| `hiding` | `none`, `autohide`, `dodgewindows`, `windowsgobelow` (enum at panelview.h:146-151; the getter never returns the last one) | 301-339 |
| `floating` | bool | 341-357 |
| `floatingApplets` | bool | 359-375 |
| `opacity` | `adaptive`, `opaque`, `translucent` (panelview.h:155-159) | 377-415 |
| `screen` | Screen index (settable) | containment.cpp:70-86 |
| inherited | `id`, `type`, `formFactor`, `version`, `widgetIds`, `locked`, `currentConfigGroup`, `configKeys`, `configGroups`, `readConfig()`, `writeConfig()`, `reloadConfig()`, `addWidget()`, `widgets()`, `widgetById()`, `remove()` | containment.h:29-70; applet.cpp:50-155 |

Alignment, length mode, hiding, floating and opacity are stored per panel; thickness, length and offset go into a per-screen-geometry group of `plasmashellrc` (panel.cpp:111-132, 170-171, 209) [source].

### 4.4 Desktop and widget objects

| Object | Member | Notes | Evidence |
|---|---|---|---|
| Desktop | `wallpaperPlugin` | e.g. `org.kde.image`, `org.kde.color`; applied when the script object is destroyed | containment.cpp:52-63, 88-96 |
| Desktop | `currentConfigGroup = ["Wallpaper", "org.kde.image", "General"]`, then `writeConfig("Image", …)` | Writes under `Wallpaper` are pushed into the live wallpaper item, so they apply immediately | applet.cpp:66, 101-110 |
| Desktop | `addWidget(id[, x, y, w, h])`, `widgets()`, `screen`, `id`, `type` | Desktop widgets | containment.cpp:164-238 |
| Widget | `type`, `id`, `version`, `index` (order in a panel) | | widget.cpp:43-150 |
| Widget | `currentConfigGroup`, `readConfig()`, `writeConfig()`, `reloadConfig()` | Keys known to the applet's schema are written through it so the applet reacts at once | applet.cpp:101-128 |
| Widget | `globalShortcut`, `userBackgroundHints`, `locked`, `remove()` | `geometry` is effectively read-only (setter is empty) | widget.cpp:69-83, 152-205 |

### 4.5 Reference scripts and resolution awareness

All three Breeze themes use the same layout (plasma-workspace/lookandfeel/org.kde.breeze/contents/layouts/org.kde.plasma.desktop-layout.js) [source]:

```js
loadTemplate("org.kde.plasma.desktop.defaultPanel")

var desktopsArray = desktopsForActivity(currentActivity());
for( var j = 0; j < desktopsArray.length; j++) {
    desktopsArray[j].wallpaperPlugin = 'org.kde.image';
}
```

The panel comes from a layout template, a `Plasma/LayoutTemplate` package installed under `plasma/layout-templates/<id>/` with `contents/layout.js` (plasma-workspace/shell/packageplugins/layouttemplate/layouttemplate.cpp:18-20). Upstream's default panel is already resolution-aware and is the pattern to copy (plasma-desktop/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js:1-28, 73-75) [source]:

```js
var panel = new Panel
var panelScreen = panel.screen
panel.height = 2 * Math.ceil(gridUnit * 2.5 / 2)

// Restrict horizontal panel to a maximum size of a 21:9 monitor
const maximumAspectRatio = 21/9;
if (panel.formFactor === "horizontal") {
    const geo = screenGeometry(panelScreen);
    const maximumWidth = Math.ceil(geo.height * maximumAspectRatio);
    if (geo.width > maximumWidth) {
        panel.alignment = "center";
        panel.minimumLength = maximumWidth;
        panel.maximumLength = maximumWidth;
    }
}
panel.addWidget("org.kde.plasma.kickoff")
panel.addWidget("org.kde.plasma.pager")
panel.addWidget("org.kde.plasma.icontasks")
panel.addWidget("org.kde.plasma.marginsseparator")
panel.addWidget("org.kde.plasma.systemtray")
panel.addWidget("org.kde.plasma.digitalclock")
panel.addWidget("org.kde.plasma.showdesktop")
```

Sizes derived from `gridUnit` and from `screenGeometry()` ratios make one script correct for 3:2, 16:10, 16:9 and ultrawide panels; loops over `screenCount` / `desktops()` handle multi-monitor. A theme can ship a private template as `contents/layouts/<template id>/` (with its own `metadata.json` and `contents/layout.js`) and call `loadTemplate()` on it (scriptengine_v1.cpp:529-542).

### 4.6 Arbitrary config files and external commands

**Config files: yes.** `new ConfigFile("kwinrc", "Plugins")` wraps `KSharedConfig::openConfig(name)` with `readEntry(key)`, `writeEntry(key, value)`, `deleteEntry(key)`, `keyList`, `groupList`, and nested groups through `new ConfigFile(parent, "Sub")` (scriptengine_v1.cpp:744-779; configgroup.h:18-44; configgroup.cpp:140-209) [source]. The file name is unrestricted; upstream's own update scripts use it on `appletsrc` (plasma-desktop/desktoppackage/contents/updates/containmentactions_middlebutton.js:3-15).

Why this is a poor channel for theme settings:

- Plain `writeEntry`, **no change notification** (configgroup.cpp:181). KWin, for example, only reacts to `AnimationDurationFactor` through a config-watcher notification (kwin/src/options.cpp:91) or an explicit reconfigure. The script cannot send either.
- Flushed after 1.5 s or on object destruction (configgroup.cpp:47-63), while the KWin reload signal of the same apply is sent immediately by System Settings, so the two race.
- Values land in the user's real files, outside the defaults layer: they are not reverted when the user switches to another theme.
- Runs only when the layout is rebuilt.

**External commands: no.** Nothing under shell/scripting launches a process (no `QProcess`, launcher job or D-Bus call API); `defaultApplication()` only returns strings [source].

**Sandbox:** none beyond the API surface. The script runs inside plasmashell with the user's rights, with config-file write access and no network or generic file I/O. Hence `ContentWarning=Executables` for the store category (kcms/lookandfeel/lookandfeel.knsrc) [source].

## 5. Light/dark pairing and automatic switching

### 5.1 History

| Release | Change | Evidence |
|---|---|---|
| Plasma 6.5 (Oct 2025) | Automatic light-to-dark Global Theme switching by time of day; configurable light and dark themes; Quick Settings toggles use them; wallpaper light/dark modes | https://kde.org/announcements/plasma/6/6.5.0/ [docs] |
| Plasma 6.6 (Feb 2026) | "Save Current Theme…": turn the current setup into a Global Theme usable for day/night | https://kde.org/announcements/plasma/6/6.6.0/ [docs] |
| Plasma 6.7 (Jun 2026) | Quick Dark Mode toggle in the Brightness and Color applet | https://kde.org/announcements/plasma/6/6.7.0/ [docs] |
| Plasma 6.8 | No Global Theme change announced; the session is Wayland-only | https://kde.org/announcements/plasma/6/6.8.0/ [docs] |

The two keys `DefaultLightLookAndFeel` and `DefaultDarkLookAndFeel` are older than 6.5: the Quick Settings page of Plasma 6.0 already has them (plasma-desktop, branch Plasma/6.0, kcms/landingpage/landingpage_kdeglobalssettings.kcfg:22-26). What 6.5 added is `AutomaticLookAndFeel`, the switcher module, the pair chooser on the Global Theme page and `plasma-apply-lookandfeel --keep-auto` [source].

Upstream's stated reason for switching whole Global Themes instead of only colours: icon themes must switch with the colour scheme or symbolic icons become invisible in GTK apps (https://community.kde.org/Plasma/RepeatedDiscussions/AutoThemeSwitching) [docs].

### 5.2 The state (all in `kdeglobals [KDE]`; kcms/lookandfeel/lookandfeelsettings.kcfg:8-31)

| Key | Default | Meaning |
|---|---|---|
| `LookAndFeelPackage` | `org.kde.breeze.desktop` | Active Global Theme id |
| `DefaultLightLookAndFeel` | `org.kde.breeze.desktop` | The user's light theme |
| `DefaultDarkLookAndFeel` | `org.kde.breezedark.desktop` | The user's dark theme |
| `AutomaticLookAndFeel` | `false` | Switch by time of day |
| `AutomaticLookAndFeelOnIdle` | `true` | Wait for idleness before switching |
| `AutomaticLookAndFeelIdleInterval` | `5` (seconds) | Idle time required |

The schedule comes from the day-night cycle page (`kcm_nighttime`, config `knighttimerc`: `Source=Location|Times`, custom `SunriseStart` 06:00, `SunsetStart` 18:00, `TransitionDuration` 1800 s; plasma-workspace/kcms/nighttime/nighttimesettings.kcfg) [source].

### 5.3 How the user picks the pair

- Global Theme page with the switch on: text "The chosen light Global Theme will be used during the day, and the dark one will be used at night.", a "Configure Day/Night Cycle…" button, two boxes "Light" and "Dark" that open "Choose Light Global Theme" / "Choose Dark Global Theme", and "Wait until idleness before switching:" (ui/DayNightLookAndFeel.qml:46, 55, 60-88, 97; ui/LookAndFeelSelector.qml:22-28, 72-79) [source].
- Quick Settings (System Settings home page): "Theme:" with Light, Dark and "Automatic" boxes; each box has a drop-down to change which theme it stands for (plasma-desktop/kcms/landingpage/ui/main.qml:38-126) [source].
- The pickers list themes of the matching kind plus themes of unknown kind (LookAndFeelSelector.qml:82-94; plasma-desktop/kcms/landingpage/lookandfeelmodel.cpp:97-100) [source].

### 5.4 Can a theme declare that it is light or dark, or name its counterpart? No

Kind is computed, not declared: the theme's colour scheme (`contents/colors`, else the installed file named by `ColorScheme`) is opened and `[Colors:Window] BackgroundNormal` is converted to grey; below 192 is Dark, otherwise Light; no scheme found is Unknown (plasma-workspace/libklookandfeel/klookandfeel.cpp:47-83) [source]. A request for an explicit polarity field in `metadata.json` was closed WONTFIX in December 2026 (bug 529985) [community]. There is no key for "my counterpart is X".

### 5.5 What is switched, and by whom

| Trigger | Code path | What is applied |
|---|---|---|
| Time of day (kded module `lookandfeelautoswitcher`, autoloaded) | Switches at the midpoint of the morning/evening transition, optionally after idle; `applyLookAndFeel()` | `AppearanceSettings` only (kded/lookandfeelautoswitcher.cpp:98-139, 186-195) |
| Login with automatic mode on | `startplasma` chooses the theme for the current time | `AppearanceSettings`, defaults layer only (startkde/startplasma.cpp:369-408, 432-445) |
| Quick Settings Light/Dark buttons | `plasma-apply-lookandfeel -a <id>` | Appearance only; turns automatic mode off (landingpage.cpp:196-216) |
| Dark Mode switch in Brightness and Color | `plasma-apply-lookandfeel -a <id>` | Appearance only; turns automatic mode off (darkmodecontrol.cpp:54-67) |

Differences on 6.6 (Plasma/6.6 branch): the schedule switches at the end of the transition, not at its midpoint (kded/lookandfeelautoswitcher.cpp:96-113, 138-151); the Dark Mode switch does not exist (it is new in 6.7); login does not store the chosen id in `LookAndFeelPackage`. In every version, all of these paths take the ids from the two `Default…` keys only: while those still name Breeze, a user on any other theme is moved to Breeze or Breeze Dark by the first toggle or scheduled switch.

So the whole appearance half of the other Global Theme is applied (colours, application style, decoration, border size, icons, Plasma Style, cursors, fonts, task switcher, splash), never the layout. Known side effects: user tweaks on top of the theme are reset at each switch (bug 512139, assigned; discussion in merge request 6064), a splash chosen by hand is reset (discuss.kde.org topic 43379), and one report says KWin effect state changed after a switch (bug 527331, unconfirmed) [community].

### 5.6 Wallpapers

A wallpaper package may contain `contents/images_dark/` (plasma-workspace/shell/packageplugins/wallpaperimages/wallpaperpackage.cpp:25-26, 43-44). The Image plugin picks the dark set when the Plasma Style's palette is dark and re-evaluates on every theme change (wallpapers/image/plugin/utils/mediaproxy.cpp:40, 189-200). The `Image` value may carry a fragment: `#day-night` (follow time of day), `#dark`, `#light`; no fragment means "follow the colour scheme" (wallpapers/image/imagepackage/contents/config/main.xml:17-29) [source]. See 07-wallpapers-and-assets.md.

### 5.7 What Bezel Light and Bezel Dark should declare

- Identical `contents/layouts/*` in both (irrelevant to switching, but either theme then gives the same desktop when a user does apply the layout).
- Identical values for everything that should not flicker at dusk: `widgetStyle`, decoration `library`/`theme`, `BorderSize`, `cursorTheme`, fonts, splash `Theme` (point both at one id), `[Wallpaper] Image` (one package with light and dark images).
- Different only in `ColorScheme` (+ embedded `contents/colors`), icon theme variant if needed, and Plasma Style if the style does not follow the system colours.
- Clearly light and clearly dark window backgrounds so the auto-detection classifies them (grey value well away from 192).
- Pairing itself must be done outside the themes: set `DefaultLightLookAndFeel` and `DefaultDarkLookAndFeel` to the two Bezel ids from the helper, or tell the user to pick them in the two boxes. Nothing does it implicitly: neither the Global Theme page in its normal mode nor `plasma-apply-lookandfeel` writes these keys. Write the first key plainly and the second with `kwriteconfig6 --notify`; each notified write makes the switcher module re-evaluate at once (kded/lookandfeelautoswitcher.cpp:54-60), and when automatic switching is on it then applies the right member of the pair by itself.

## 6. Bundling and dependencies

### 6.1 What can live inside the package

| Component | Inside the look-and-feel package? | Where it must be instead (user path; system path swaps `~/.local/share` for `/usr/share`) | How it is found |
|---|---|---|---|
| Colour scheme | **Yes**: `contents/colors` | or `~/.local/share/color-schemes/<Name>.colors` | File-name match on `ColorScheme` (klookandfeelmanager.cpp:365-391); embedded file wins (451-462) |
| Splash screen | **Yes**: `contents/splash/Splash.qml` | or another look-and-feel package (`Plasma 6 Splashscreens` are the same package type, plasma-desktop/kcms/ksplash/ksplash.knsrc) | `ksplashrc [KSplash] Theme` = package id |
| Task switcher | **Yes**: `contents/windowswitcher/WindowSwitcher.qml` | or `~/.local/share/kwin/tabbox/<id>/` | `kwinrc [TabBox] LayoutName` (tabboxhandler.cpp:164-180) |
| Panel templates | **Yes**: `contents/layouts/<id>/` | or `~/.local/share/plasma/layout-templates/<id>/` | `loadTemplate()` |
| Previews | **Yes**: `contents/previews/` | n/a | package keys |
| Plasma Style | No | `~/.local/share/plasma/desktoptheme/<name>/` | `plasmarc [Theme] name`; root from libplasma/src/plasma/packagestructure/plasma_theme_packagestructure.cpp:25 |
| Window decoration (Aurorae) | No | `~/.local/share/aurorae/themes/<name>/` | `theme=__aurorae__svg__<name>`; target dir from kwin/src/kcms/decoration/window-decorations.knsrc.cmake |
| Window decoration (C++ engine), application style, KWin C++ effects | No, compiled plugins | Distribution packages only | `QStyleFactory` / plugin loader |
| Icon theme | No | `~/.local/share/icons/<name>/` | `kdeglobals [Icons] Theme`; plasma-workspace/kcms/icons/icons.knsrc `TargetDir=icons` |
| Cursor theme | No | `~/.local/share/icons/<name>/cursors/` or `~/.icons/<name>/` | `kcminputrc [Mouse] cursorTheme`; kcms/cursortheme/xcursor/xcursor.knsrc `InstallPath=.icons` |
| Wallpaper | No | `~/.local/share/wallpapers/<name>/` | `[Wallpaper] Image=<name>` (defaultwallpaper.cpp:26-32) |
| Fonts | No | `~/.local/share/fonts/` | fontconfig [unverified here] |
| Login screen | No | Root-owned; see 03-plasma-theming-layers.md. In 6.8 the login manager page can copy the user's `kdeglobals`, `plasmarc`, `kcminputrc`, font config and wallpaper to its own user through a privileged helper (plasma-login-manager/src/frontend/kcm/kcm.cpp:210-246) | manual "synchronise" action |
| GTK theme | No | `~/.themes/` (kcms/style/gtk_themes.knsrc) | `org.kde.GtkConfig.setGtkTheme` |
| Konsole colour scheme/profile | No | `~/.local/share/konsole/` (konsole/data/konsole.knsrc) | `konsolerc` |

### 6.2 `X-KPackage-Dependencies` in 6.8

Mechanism [source]:

1. During a KPackage install or update, after validation and before files are copied, the job reads `X-KPackage-Dependencies` as a string list (kpackage/src/kpackage/private/packagejobthread.cpp:303-318).
2. For each URL it runs the executable `<scheme>handler` from `$KPACKAGE_DEP_RESOLVERS_PATH` or `<libexec>/kf6/kpackagehandlers/` with the URL as its only argument, waits, and treats exit code 0 as success (132-159).
3. The handlers are shipped by the `frameworkintegration` framework: `knshandler` and, only when built with AppStream and PackageKit, `appstreamhandler` (frameworkintegration `src/kpackage-install-handlers/`; Arch's `frameworkintegration 6.33.0-1` installs `/usr/lib/kf6/kpackagehandlers/{knshandler,appstreamhandler}`) [source].

URL formats:

| Scheme | Format | Meaning | Evidence |
|---|---|---|---|
| `kns://` | `kns://<knsrc file name>/<provider id>/<entry id>[?linkid=<n>]` e.g. `kns://colorschemes.knsrc/api.kde-look.org/1136471` | Install store entry `<entry id>` through the installed `.knsrc` of that name; `linkid` selects the download link (default 1) | frameworkintegration `src/kpackage-install-handlers/kns/main.cpp:74-109`, example in `kns/CMakeLists.txt` |
| `appstream://` | `appstream://<component id>` | Install distribution packages providing that AppStream component via PackageKit | `appstream/main.cpp:19-80` |

Behaviour:

- **Trigger**: anything that goes through KPackage's job, i.e. `kpackagetool6 -i/-u` with a local folder or archive, and "Get New…" (whose `Uncompress=kpackage` calls `KPackage::PackageJob::update`, knewstuff/src/core/installation.cpp:301-314). **Not** triggered by copying files into place.
- **What the user sees**: nothing while it works (the handler is a console program); yes/no questions from the store engine become desktop notifications; list or text questions are discarded (kns/main.cpp:113-154).
- Already-installed entries count as success (184-187). The dependency is recorded in the matching store registry, so it shows as installed in that page's "Get New…" dialog.
- **Failure modes**: the named `.knsrc` is not installed (handler exits 1; only `sddmtheme.knsrc` is tolerated, packagejobthread.cpp:304-312), entry not found or wrong provider, network or store outage, any store error. **One failure aborts the whole theme install** with "Could not install dependency: '<url>'", leaving earlier dependencies installed (313-317).
- **Timeout hazard**: the job calls `QProcess::waitForFinished()` with Qt's default 30 s limit and then only checks `exitCode() == 0` (151-158). A handler still downloading after 30 s is reported as success and is killed when the `QProcess` object goes out of scope [source-derived inference; consistent with bug 512731 "installation succeeds but one or more dependencies are missing"; needs a live test].
- **Field evidence**: bugs 494354, 507638, 512731, 513310 (all open) and discuss.kde.org topics 19011, 23783, 41034, 42380 report exactly this error for popular store themes on Plasma 6.3 to 6.5 [community].
- Components installed as dependencies are not removed reliably with the theme (bug 523014) [community].
- No `.knsrc` exists for QML-based Aurorae themes, so those cannot be a dependency at all (discuss.kde.org topic 46147) [community].

The three Breeze packages declare no dependencies; everything they name is installed by distribution packages [source].

## 7. Installation mechanics

### 7.1 Locations and discovery

| Scope | Path |
|---|---|
| User | `~/.local/share/plasma/look-and-feel/<Id>/` |
| System | `/usr/share/plasma/look-and-feel/<Id>/` (or any `$XDG_DATA_DIRS` entry) |

Discovery scans `plasma/look-and-feel` under every generic data directory for `metadata.json` files, following symlinks, keeps the first package per id (user directory first) and drops those whose `KPackageStructure` differs (kpackage/src/kpackage/packageloader.cpp:182-216). Results are cached for 20 s inside a running process (private/packageloader_p.h:27) [source]. There is no index file. **A plain copy of the directory into the user path is therefore enough for the theme to appear** the next time the Global Theme page is opened [source; confirm in the lab]. The directory name must equal `KPlugin.Id`.

Symlinked package directories: the documentation says they are not supported (develop-kde-org/content/docs/plasma/theme/theme-porting-to-plasma6.md:16-18) and bug 474270 reports them undetected on 5.27, while the 6.8 scan does follow symlinks. Treat as unsupported [docs][community].

### 7.2 `kpackagetool6` (kpackage/src/kpackagetool/options.h; kpackagetool.cpp:95-210, 423-441)

| Command | Effect |
|---|---|
| `kpackagetool6 -t Plasma/LookAndFeel -i <dir or archive>` | Install into the user path. `-t` is required for install: the default type is `KPackage/Generic`. Fails with "… already exists" if the id is installed. |
| `kpackagetool6 -t Plasma/LookAndFeel -u <dir or archive>` | Upgrade: uninstalls the installed copy, then does a plain install (kpackagetool.cpp:186-196, 524-533). No version check on this path. Exits with code 2 ("Plugin … is not installed") when the id is not installed yet, so a script needs `-u … || -i …`. |
| `kpackagetool6 -t Plasma/LookAndFeel -r <Id>` | Remove. |
| `kpackagetool6 -t Plasma/LookAndFeel -l` | List installed ids. `--list-types` lists known types. |
| `-g` / `--global` | Operate on the system location (needs root). `-p <path>` sets an explicit root; the two conflict. |

Accepted inputs (packagejobthread.cpp:185-236): a directory, or an archive that is zip, tar, tar.gz, tar.bz2, tar.xz or tar.lzma. Layout: either `metadata.json` at the archive root, or exactly one top-level directory containing the package. One package per archive, so Bezel Light and Bezel Dark are two archives. The target directory is named after `KPlugin.Id` (246-270).

### 7.3 "Install from File"

Not available for Global Themes in 6.8 (section 3.1; wish bug 436629, confirmed, open since 2021). The assumption that this page has such a button is wrong; the per-component pages (colours, Plasma Style, icons, cursors, decorations) are covered in 03-plasma-theming-layers.md.

### 7.4 "Get New…" and updates

- Config file `lookandfeel.knsrc` (installed to `/usr/share/knsrcfiles/`): `Categories=Global Themes (Plasma 6)`, `ContentWarning=Executables`, `StandardResource=tmp`, `Uncompress=kpackage`, `KPackageStructure=Plasma/LookAndFeel`, `AdoptionCommand=plasma-apply-lookandfeel --apply %f` (plasma-workspace/kcms/lookandfeel/lookandfeel.knsrc) [source]. The store category has id 722 on the OCS API (https://api.kde-look.org/ocs/v1/content/categories) [tested: API query, 2027-01-01].
- The downloaded archive is handed to `KPackage::PackageJob::update()` (knewstuff/src/core/installation.cpp:314), so the archive rules of 7.2 apply.
- **Version gate (store path only)**: if the id is already installed, files are replaced only when the new `KPlugin.Version` is strictly greater (`QVersionNumber` comparison, kpackage/src/kpackage/private/utils.h:33-38; packagejobthread.cpp:273-291). Otherwise KPackage reports "newer version already installed" and KNewStuff deliberately marks the entry as installed anyway (installation.cpp:335-353). A release that forgets to bump the version updates nothing, silently. Two packages with no `Version` at all compare as equal, so they never update this way [source]. `kpackagetool6 -u` and a plain re-copy are not affected.
- After a successful file update the new `defaults` still do not take effect until the theme is applied again (section 2.1).
- The dialog's "Use" action applies appearance only and turns automatic light/dark mode off (section 3.5).
- Update notifications for store-installed items are surfaced by the store dialog and by Discover [unverified here; see 06-distribution-install-versioning.md].

## 8. Previews and metadata that make the entry look good

| File | Breeze's size | Used for |
|---|---|---|
| `contents/previews/preview.png` | 600 x 337 PNG | Grid thumbnail, Light/Dark boxes on the Global Theme and Quick Settings pages (kcm.cpp:457; plasma-desktop/kcms/landingpage/lookandfeelmodel.cpp:102-106) |
| `contents/previews/fullscreenpreview.jpg` | 1920 x 1080 JPEG | Full-window preview opened by the "Preview Theme" button; the button is hidden when the file is missing (StaticLookAndFeel.qml:64-71) |
| `contents/previews/splash.png` | 300 x 169 PNG | Splash Screen page |

Sizes measured from the files in plasma-workspace/lookandfeel/ [tested: file inspection]. The thumbnail is decoded at grid-cell size times the device pixel ratio (StaticLookAndFeel.qml:57-61), so a 600 px wide image is soft on a 2x display; the built-in snapshot writer produces 512 px wide thumbnails (klookandfeelmanifest.cpp:369) [source]. Supplying a 16:9 thumbnail of about 1200 x 675 is a reasonable high-DPI choice [recommendation, not a documented size].

Displayed metadata: `Name` (caption), `Description` (tooltip). Authors, licence, website and version are not shown on the page (section 1.3) but are shown by the store and kept by packaging tools. Translations use `Name[xx]` / `Description[xx]` inside `KPlugin`.

## 9. Known limitations and bugs to design around

### 9.1 Open or by-design behaviour (bugs.kde.org, status as of 2027-01-01) [community]

| Bug | Status | What happens | Consequence for Bezel |
|---|---|---|---|
| 436629 | Confirmed wish | No "install from file" for Global Themes | Provide an installer; do not tell users to look for that button. |
| 474957 | Assigned | Old theme's keys stay in `kdedefaults` when the next theme lacks them | Set only keys Bezel really needs; document that fonts/border size persist after leaving Bezel; offer an uninstall that cleans them. |
| 512139 | Assigned | Light/dark switching resets the user's own decoration/style choices | Expected for a coordinated pair; say so in the README; suggest "Save Current Theme…" for personal variants. |
| 520655 | Confirmed | No apply dialog (so no layout) while automatic mode is on | Helper must handle the layout; instruct users accordingly. |
| 520513 | Won't fix | Layout apply resets system tray and all widget settings | Back up before `--resetLayout`; make layout opt-in. |
| 530228 | Assigned | Colour scheme chosen/deleted by file-name suffix | Unique scheme file names; embed `contents/colors`. |
| 530231 | Assigned | Themes cannot set the lock-screen wallpaper | Helper writes `kscreenlockerrc`. |
| 529985 | Won't fix | No light/dark polarity or pairing in metadata | Pair through `DefaultLight/DarkLookAndFeel`. |
| 526737, 522077 | Open | Flatpak KDE apps ignore `kdedefaults` (style, icons) | Optionally write key values explicitly into `kdeglobals` from the helper. |
| 523489 | Unconfirmed | Login screen sync misses values that only exist in `kdedefaults` of a user-installed theme | Same mitigation; system-wide install for the login screen. |
| 528823 | Assigned | Second and later switches from one open settings window do not notify listeners (GTK sync) | Prefer the CLI tool in the helper; re-login fixes stale GTK state. |
| 523014 | Confirmed | Deleting a theme leaves some downloaded parts | Ship an uninstall script. |
| 494354, 507638, 512731, 513310 | Open | Dependency installation fails | Avoid `X-KPackage-Dependencies`. |
| 513669 | Confirmed | A `plasmoidsetupscripts` file for the battery applet stopped working in 6.5 | Do not rely on setup scripts alone; configure widgets in the layout script and test. |
| 519158 | Confirmed | Custom accent colour not applied correctly on first attempt on a fresh install | Test accent behaviour on a new profile. |
| 478877, 481360 | Unconfirmed | Cursor theme changes from a Global Theme apply late or confuse the Cursors page when a non-Breeze cursor was active | Test cursor switching. |
| 448772 | Confirmed (5.23) | Window placement reset on theme change | In 6.8 placement is only touched when the theme provides the key and the layout item is ticked; do not set it unless needed. |
| 460643 | Unconfirmed | CLI tool fails outside a session environment | Run the helper from the user's session. |
| 509885, 528088 | Confirmed / needs info | Day/night switch not happening, or plasmashell busy-looping at the switch, on some systems | Nothing to do in the theme; know the reports exist. |

Fixed during 6.x and not a concern on 6.8: 498175 (black desktop after layout apply), 483807 (plasmashell freeze when switching via the CLI tool), 526722 (style change not recorded), 515502 (panel stayed light at night with vendor themes), 516334 (deleting a saved theme removed dependencies), 530383 (crash deleting a theme with embedded colours; fixed after 6.8.4).

### 9.2 Wayland specifics

Plasma 6.8 starts Wayland sessions only (announcement, section 5.1). Nothing in the Global Theme code paths is conditional on the windowing system except launching `plasma-setup-xwayland` after a cursor change so XWayland apps pick up the cursor (klookandfeelmanager.cpp:660) [source]. `screenGeometry()` values are logical pixels, so scripts should not assume device pixels on scaled Framework displays [source-derived].

### 9.3 Documentation that is wrong for 6.8

| Document | Claim | Source says |
|---|---|---|
| develop-kde-org/content/docs/plasma/_index.md:17 | A Global Theme bundles "a lock screen theme" | Lock screen is in the shell package (section 1.2) |
| .../theme/theme-porting-to-plasma6.md:14 | A `manifest.json` file is required | The file is `metadata.json` |
| .../theme/theme-porting-to-plasma6.md:30-34 | Custom lock screens live in `contents/lockscreen/LockScreen.qml` | No such key in 6.8 |
| .../scripting/api.md:226-227, 250, 261-262, 407-439 | `globalConfigKeys`, `readGlobalConfig`, `writeGlobalConfig`, `currentGlobalConfigGroup` | Not present under shell/scripting |
| .../scripting/api.md:588 | `ConfigFile.entryList` | Property is `keyList` (configgroup.h:23) |
| .../scripting/api.md:627 | `sleep(ms)` sleeps | No-op (appinterface.cpp:137-147) |
| .../scripting/api.md:229-250 | Panel property list | Omits `floating`, `floatingApplets`, `opacity` |
| .../scripting/_index.md:59-68 | First-run layout is the shell's `layout.js`; home-directory scripts never run | The active theme's layout script is used, including user-installed themes |

## 10. Capability matrix

Verdicts: **Native** = applied by choosing the theme with default options; **Layout option** = only when "Desktop and window layout" is ticked or `--resetLayout` is used; **Script side effect** = possible from the layout script via `ConfigFile` (section 4.6: no notification, not reverted, layout applies only); **External** = needs Bezel's helper or the user.

| Wanted | Verdict | Details and evidence |
|---|---|---|
| Colours | Native | `ColorScheme` or embedded `contents/colors` (klookandfeelmanager.cpp:450-469). User's custom accent survives and overrides the theme accent (colorsapplicator.cpp:127-137). |
| Plasma Style | Native (style must be installed separately) | `[plasmarc][Theme] name` (477-481). |
| Window decoration engine and theme | Native (theme installed separately) | `library`, `theme` (501-508). |
| Window border size | Native | `BorderSize` (531-535). |
| Title-bar button layout | Layout option | `contents/layouts/defaults` (423-429); separate tick box "Titlebar Buttons layout". Otherwise External (`kwriteconfig6` on `kwinrc [org.kde.kdecoration2]` + KWin reconfigure). |
| Decoration/style plugin options (shadows, outlines, corner radius) | External; Script side effect possible | No key; options live in plugin config files. |
| Icons | Native (theme installed separately) | `[kdeglobals][Icons] Theme` (471-475). |
| Cursors | Native (theme installed separately) | `cursorTheme` (483-487). Cursor size: External. |
| Fonts | Native for the six font settings; font files External | 510-529. Values linger after leaving the theme (bug 474957). |
| Wallpaper | Default only: effective on fresh desktops and whenever the layout is rebuilt; otherwise External | `[Wallpaper] Image` (defaultwallpaper.cpp:21-32). External: `plasma-apply-wallpaperimage <package or file>` (plasma-workspace/wallpapers/image/plasma-apply-wallpaperimage.cpp:28-33) or D-Bus `org.kde.PlasmaShell.setWallpaper`. The layout script can also set it explicitly per desktop. |
| Panel layout | Layout option (destructive) | Layout script (shellcorona.cpp:678-704, 1114-1147). |
| Widgets and their settings | Layout option | `addWidget`, `writeConfig` in the layout script; `plasmoidsetupscripts` for per-applet defaults. |
| Splash screen | Native, bundled in the package | `contents/splash/Splash.qml`, `[ksplashrc][KSplash] Theme` (537-546). |
| Task switcher | Native, can be bundled | `contents/windowswitcher/`, `[kwinrc][WindowSwitcher] LayoutName` (489-493). |
| Lock screen look | Partly automatic, rest External | UI is not themeable (section 1.2); it follows colours, Plasma Style and fonts. Lock-screen wallpaper: External (`kscreenlockerrc [Greeter][Wallpaper][org.kde.image][General] Image`, bug 530231); Script side effect possible. |
| Login screen | External, needs privileges | Not part of any user theme; the 6.8 login manager page offers a settings sync (plasma-login-manager/src/frontend/kcm/kcm.cpp:210-246). See 03 and 06. |
| Animation speed | External | `kdeglobals [KDE] AnimationDurationFactor`; KWin listens for a notified change (kwin/src/options.cpp:91), so use a notifying write. Script side effect would only take effect after re-login. |
| KWin effects (blur etc.) | External | `kwinrc [Plugins] <effect>Enabled` + KWin reconfigure. Blur is built in (`kwin/src/plugins/blur`); there is no built-in rounded-corners effect in 6.8 (`kwin/src/plugins` listing), so that look must come from the decoration and Plasma Style artwork, or from a third-party compiled effect a theme cannot install. |
| Window placement, borderless maximized windows | Layout option | `[kwinrc][Windows] Placement` (defaults), `BorderlessMaximizedWindows` (layouts/defaults). |
| GTK apps | Colours, icons, cursor, fonts, button order follow automatically; GTK theme name External | kde-gtk-config/kded/gtkconfig.cpp:394-397; `org.kde.GtkConfig.setGtkTheme` (gtkconfig.h:51). |
| Konsole profile/colour scheme | External; Script side effect possible | No key. Files go to `~/.local/share/konsole/`. |
| Sounds | External | `kdeglobals [Sounds] Theme`; no key. |
| Light/dark pairing | External | `kdeglobals [KDE] DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel` (section 5). |
| Automatic day/night switching on | External (one user switch) | `AutomaticLookAndFeel`. |
| Default desktop type (folder view or plain) | Native for new desktops | `[Desktop][org.kde.plasma.desktop] Containment` (shellcorona.cpp:2927-2934). |
| Running an installer, downloading assets | Not possible from a theme | No process API (section 4.6). |

## Recommendations for Bezel

1. **Two artefacts, clearly separated.**
   (a) Two look-and-feel packages, "Bezel Light" and "Bezel Dark", that carry every natively supported setting, so that choosing either in System Settings gives the full look with default options.
   (b) A small helper (`bezel-setup` or the installer itself, re-runnable) for everything in the matrix marked External. This is the only honest way to deliver "a full package" on 6.8; the alternative of hiding side effects in the layout script is not notified, not reverted and only runs on a layout reset.
   Trade-off: one extra command for users; in return every step is explicit, reversible and testable.
2. **Install by copying directories, not by store dependencies.** One installer copies the two packages plus colour schemes, Plasma Style, Aurorae theme, wallpaper package (and icons/cursors if Bezel ships them) into the user data directories. This works on image-based distributions where `/usr` is read-only. Also provide distribution packaging to `/usr/share` later for system-wide use and for the login screen. Do not use `X-KPackage-Dependencies` for anything required.
3. **Make each package degrade gracefully.** Embed `contents/colors` in both (colours then apply even if the separate scheme file is missing, and light/dark detection cannot fail) and keep `ColorScheme=BezelLight` / `BezelDark` pointing at installed files of exactly those names. Decide after lab tests whether a store-only "lite" upload (package alone) is acceptable.
4. **Ids and versions.** Reverse-DNS-style ids without `.desktop` are fine (`KPlugin.Id` only has to match the directory name and the allowed character set); set `KPlugin.Version` and bump it in every release; keep `X-Plasma-APIVersion: "2"`.
5. **Pairing.** Keep the two `defaults` files identical except for colour scheme, icon variant and (if necessary) Plasma Style; same wallpaper package with `images/` and `images_dark/`; same splash id. The helper sets `DefaultLightLookAndFeel` and `DefaultDarkLookAndFeel` with a notifying write and offers to enable `AutomaticLookAndFeel`.
6. **Layout is opt-in and safe.** Ship the same resolution-aware layout script in both themes (sizes from `gridUnit`, geometry from `screenGeometry()`, `hasBattery` for laptop-only widgets, `knownWidgetTypes` checks). Never apply it automatically. The helper's layout option must first copy `plasma-org.kde.plasma.desktop-appletsrc` and `plasmashellrc` to a timestamped backup, then run `plasma-apply-lookandfeel -a <id> --resetLayout --keep-auto`. Author the layout by arranging panels by hand and dumping them with `org.kde.PlasmaShell.dumpCurrentLayoutJS`, then rewrite fixed numbers as expressions.
7. **Title-bar buttons.** Put `ButtonsOnLeft/ButtonsOnRight` in `contents/layouts/defaults` only if Bezel really wants a non-default order; remember that file also forces `BorderlessMaximizedWindows=false` unless the key is given.
8. **Set few keys.** Every key Bezel sets is a user value destroyed on apply and a leftover after leaving. Fonts in particular: set them only if Bezel's identity depends on them and the installer ships the font.
9. **Helper implementation rules.** Use notifying writes (`kwriteconfig6 --notify`) and explicit KWin reconfigure; prefer `plasma-apply-*` tools over editing files where one exists (`plasma-apply-wallpaperimage`, `plasma-apply-lookandfeel`); clear or respect a user accent colour explicitly and say which; record what was changed so an uninstall can restore it; run inside the user's session.
10. **README, at the very top:** the install command; "open System Settings > Colors & Themes > Global Theme, choose Bezel Light or Bezel Dark, press Apply"; one line explaining that "Desktop and window layout" replaces existing panels; and the optional `bezel-setup` step for animation speed, effects, lock screen and the light/dark pair. Mention "Save Current Theme…" as a way to snapshot the old setup first.
11. **Do not invest in QML inside the package beyond the splash screen.** Upstream intends look-and-feel packages to become settings only (commit ddbe4153), so a custom window switcher or similar may lose its home.

## Open questions and things to test

| Question | How to settle |
|---|---|
| Does a plain directory copy appear in the grid immediately, and does a directory symlink work on 6.8? | Lab: copy and symlink a test package, reopen the page, run `plasma-apply-lookandfeel -l`. |
| Does a desktop still on the default wallpaper switch to another theme's wallpaper package on an appearance-only apply, or only after plasmashell restarts? Does one package with `images_dark/` switch live between Bezel Light and Dark? | Lab: two test themes with different and with shared `[Wallpaper] Image`. |
| What happens when `defaults` names a Plasma Style, Aurorae theme, icon or cursor theme that is not installed (fallback, blank, or broken)? | Lab: apply a package referencing missing components; check decorations and panel. |
| With both `contents/colors` and `ColorScheme` present, which name does the Colors page highlight, and does deleting the theme remove the separate scheme file? | Lab. |
| Is the 30 s dependency timeout real in practice (large dependency on a slow link reported as success)? | Lab: throttled network with a `kns://` dependency of an icon theme. |
| Does the KWin reload in the same apply pick up `ConfigFile` writes from the layout script, or does it always race? | Lab: script writes `kwinrc [Plugins] blurEnabled`, observe with and without a manual reconfigure. |
| Exact behaviour of `--resetLayout --keep-auto` while automatic mode is on; does the kded switcher re-apply afterwards? | Lab. |
| Do `plasmoidsetupscripts` work on 6.8.4 for system-tray applets (bug 513669)? | Lab: battery percentage and clock format scripts. |
| Does the accent colour of a Bezel scheme survive when the user previously chose "accent from wallpaper"? Which keys must the helper clear? | Lab: `kdeglobals [General] AccentColor`, `accentColorFromWallpaper`. |
| Which binary name should the helper use for D-Bus calls (`qdbus6`, `qdbus-qt6`, `qdbus`) across Fedora, Arch, Ubuntu-based and image-based distributions? | Lab / 06-distribution-install-versioning.md. |
| Will the proposed lock-screen wallpaper key (merge request 7571) and the colour-scheme lookup fix (7570) land, and in which release? | Watch https://invent.kde.org/plasma/plasma-workspace/-/merge_requests/7571 and 7570. |
| Minimum Plasma version Bezel supports. Section 1.4 shows the package format is stable from 6.5, and the CLI flags `--resetLayout` and `--keep-auto` already exist on the 6.5 branch (`kcms/lookandfeel/tool/lnftool.cpp`); the exact dialog wording was checked on 6.8 only. | If 6.5 to 6.7 must be supported, diff the `ui/` folder and `libklookandfeel/` on those branches, and test on one of them. |
