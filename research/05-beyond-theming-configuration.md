# Beyond theming: configuration a full desktop overhaul touches in Plasma 6.8

Verified against: Plasma 6.8.4 (source branch Plasma/6.8; KDE Frameworks master) · Researched: 2027-01-01

> Status: DRAFT IN PROGRESS. Sections are appended as they are verified; the takeaways,
> tiering and recommendations are written last. If this notice is still here, the file is incomplete.

Evidence tags: **[source]** read in current source code (paths are relative to the local source
mirror `SRC`, format `repo/path:line`); **[docs]** official documentation; **[tested]** ran it;
**[community]** forum, blog or third party; **[unverified]** from memory or a single weak source.
`libkscreen/...` paths refer to `invent.kde.org/plasma/libkscreen`, branch `Plasma/6.8`.

## Key takeaways for Bezel

<!-- TAKEAWAYS-PLACEHOLDER -->

## 1. How Plasma stores settings (the model everything else rests on)

### 1.1 Files, cascade and the "kdedefaults" layer

Every setting in this document is a key in an INI-style KConfig file. A KConfig file name such as
`kwinrc` is resolved against a *cascade* of directories: the user's `~/.config` first, then every
directory in `XDG_CONFIG_DIRS` in order (normally `/etc/xdg`), and finally the compiled-in default
in the program's `.kcfg` schema. A key that is absent from `~/.config/kwinrc` silently takes the
value from the next layer. Deleting a key therefore means "go back to the default", not "empty".

Plasma inserts one extra layer of its own. At session start `startplasma` prepends
`~/.config/kdedefaults` to `XDG_CONFIG_DIRS`:

```
// Add kdedefaults dir to allow config defaults overriding from a writable location
const QString extraConfigDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QLatin1String("/kdedefaults");
QDir().mkpath(extraConfigDir);
qputenv("XDG_CONFIG_DIRS", QByteArray(QFile::encodeName(extraConfigDir) + ':' + currentConfigDirs));
```
plasma-workspace/startkde/startplasma.cpp:421-428 [source]

So inside a Plasma session the effective lookup order for any KConfig key is:

| Order | Layer | Written by | Notes |
|---|---|---|---|
| 1 | `~/.config/<file>` | System Settings pages, applications, `kwriteconfig6`, any script | The user's explicit choices. |
| 2 | `~/.config/kdedefaults/<file>` | **Only** the Global Theme machinery (`KLookAndFeelManager`) | "Defaults supplied by the active Global Theme". Plain files, user-owned. |
| 3 | `/etc/xdg/<file>` and other `XDG_CONFIG_DIRS` entries | Distribution / vendor / administrator | May mark keys immutable with `[$i]`. |
| 4 | Compiled-in `.kcfg` default | Upstream | What "Defaults" in System Settings resets to when layers 2-3 are silent. |

The `kdedefaults` layer only exists for processes that inherit the environment of a Plasma session
(because it is an environment variable set by `startplasma`). A script started from a Plasma
terminal, from `~/.config/autostart`, or from System Settings sees it; a script run over SSH, from
a TTY or from a systemd unit that does not import the session environment does **not**, and
`kreadconfig6` there will report different effective values. [source: same lines; the variable is
set in-process and inherited]

### 1.2 How running programs learn about a change

There is no single "reload everything" switch. Four mechanisms coexist in 6.8:

| Mechanism | What it is | Who listens | How a script triggers it |
|---|---|---|---|
| KConfig notify | D-Bus signal `org.kde.kconfig.notify.ConfigChanged` on object path `/<filename>` carrying `{group: [keys]}`. Emitted by `KConfig::sync()` for entries written with the `KConfig::Notify` flag. kconfig/src/core/kconfig.cpp:523-547, 643-652 [source] | Anything that created a `KConfigWatcher` for that file: KWin (options, effects, screen edges, night light, input), plasmashell, Qt/Kirigami style units, kde-gtk-config, etc. | `kwriteconfig6 --notify ...` |
| KWin reload | D-Bus method `org.kde.KWin.reconfigure` on `/KWin`, or broadcast signal `org.kde.KWin.reloadConfig` on `/KWin`. kwin/src/org.kde.KWin.xml:5,20; kwin/src/dbusinterface.cpp:46-48 [source] | KWin: re-reads `kwinrc`, re-evaluates window rules, decoration settings, scripts. kwin/src/workspace.cpp:1048-1078 [source] | `qdbus6 org.kde.KWin /KWin reconfigure` |
| KGlobalSettings broadcast | Legacy D-Bus signal `org.kde.KGlobalSettings.notifyChange(int type, int arg)` on `/KGlobalSettings`. Still emitted by 6.8 settings pages (see 3.4). | Every Qt/KDE application through the Plasma platform theme (palette, fonts, style, icons, cursor, "settings changed"). | `dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:<type> int32:<arg>` |
| Purpose-built tools | `plasma-apply-*`, `kscreen-doctor`, plasmashell `evaluateScript` | The component itself | See section 3. |

Two traps in the notify mechanism, both visible in the code:

1. **Only changed keys notify.** The signal is built from entries that are both *dirty* and flagged
   notify (`if (e.bDirty && e.bNotify)`, kconfig/src/core/kconfig.cpp:528). Writing the value a key
   already has produces no signal, so "write it again to poke the app" does not work. [source]
2. **Absolute paths never notify.** `// Notifying absolute paths is not supported` — if the file is
   given as `/home/u/.config/kwinrc` instead of `kwinrc`, the write happens but no signal is sent
   (kconfig/src/core/kconfig.cpp:541-545), and `KConfigWatcher` refuses to watch absolute paths
   (kconfig/src/core/kconfigwatcher.cpp:63-68). Always pass bare file names to `kwriteconfig6 --file`. [source]

### 1.3 What the Global Theme page writes, exactly

In 6.8 the code lives in a library, `plasma-workspace/libklookandfeel/klookandfeelmanager.cpp`
(in earlier 6.x it was `kcms/lookandfeel/lookandfeelmanager.cpp`). Its one write primitive is:

```
void KLookAndFeelManager::writeNewDefaults(KConfigGroup &group, KConfigGroup &defaultGroup, const QString &key, const QString &value, KConfig::WriteConfigFlags writeFlags)
{
    defaultGroup.writeEntry(key, value, writeFlags);   // -> ~/.config/kdedefaults/<file>
    defaultGroup.sync();

    if (m_mode == Mode::Apply) {
        group.revertToDefault(key, writeFlags);        // -> deletes the key from ~/.config/<file>
        group.sync();
    }
}
```
plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:346-359 [source]

That is: **the Global Theme never writes its values into the user's own config file. It writes
them into `~/.config/kdedefaults/<file>` and then deletes the user's own override of that key**
so the new default shows through. Consequences:

- Applying a Global Theme is *destructive for the keys it covers*: a hand-picked colour scheme,
  icon theme, cursor theme, font, decoration, button layout, splash, window switcher layout or
  window placement policy in `~/.config` is removed (not saved anywhere) when the corresponding
  part of a Global Theme is applied. Switching to another Global Theme later restores that theme's
  values, not the user's previous hand-made ones.
- It is *non-destructive for everything else*: keys the Global Theme does not know about are
  never touched. The complete list of keys it can write is the table below — nothing about
  animation speed, effects, blur, panels' properties (other than through the layout script),
  fonts DPI, scaling, touchpad, etc.
- `~/.config/kdedefaults/package` holds the id of the Global Theme whose defaults are currently
  in that directory (klookandfeelmanager.cpp:548-550). At login, if that id differs from
  `kdeglobals [KDE] LookAndFeelPackage`, `startplasma` regenerates the directory in `Defaults`
  mode (write defaults only, do not touch user keys) (startplasma.cpp:441-447). [source]

Complete list of what `KLookAndFeelManager::save()` writes in 6.8 (all into
`~/.config/kdedefaults/<file>`, then reverted in `~/.config/<file>`):

| Global Theme `contents/defaults` entry | Target file → [group] key | Extra live action | Source line |
|---|---|---|---|
| `[kdeglobals][KDE] widgetStyle` | kdeglobals → [KDE] widgetStyle | `notifyChange(StyleChanged)`; skipped if the style plugin is not installed | :183-206 |
| `[kdeglobals][General] ColorScheme` (or a `contents/colors` file) | kdeglobals → [General] ColorScheme; plus the whole colour scheme is merged into `~/.config/kdeglobals` by `applyScheme()` | `notifyChange(PaletteChanged)` | :208-229 |
| `[kdeglobals][Icons] Theme` | kdeglobals → [Icons] Theme | `KIconLoader::emitChange` for every group | :231-245 |
| `[plasmarc][Theme] name` | plasmarc → [Theme] name | KConfig notify | :247-254 |
| `[kcminputrc][Mouse] cursorTheme` | kcminputrc → [Mouse] cursorTheme | runs `plasma-setup-xwayland`; `notifyChange(CursorChanged)` | :635-650 |
| `[kdeglobals][General] font, fixed, smallestReadableFont, toolBarFont, menuFont`; `[kdeglobals][WM] activeFont` | same keys in kdeglobals | signal `org.kde.KDEPlatformTheme.refreshFonts` on `/KDEPlatformTheme` | :256-314, :513-533 |
| `[kwinrc][org.kde.kdecoration2] library, theme, NoPlugin` | kwinrc → [org.kde.kdecoration2] library, theme, NoPlugin | KWin `reloadConfig` | :140-154 |
| `[kwinrc][org.kde.kdecoration2] BorderSize` | kwinrc → [org.kde.kdecoration2] BorderSize | KWin `reloadConfig` | :167-174 |
| `[kwinrc][WindowSwitcher] LayoutName` | kwinrc → **[TabBox]** LayoutName | KWin `reloadConfig` | :122-129 |
| `[kwinrc][Windows] Placement` | kwinrc → [Windows] Placement | KWin `reloadConfig` | :131-138 |
| `[ksplashrc][KSplash] Theme` (or the package's own splash) | ksplashrc → [KSplash] Theme, Engine=KSplashQML | none | :104-120 |
| `contents/layouts/layoutdefaults`: `[kwinrc][org.kde.kdecoration2] ButtonsOnLeft, ButtonsOnRight` | kwinrc → [org.kde.kdecoration2] ButtonsOnLeft/Right | KWin `reloadConfig` | :156-165, :423-429 |
| `contents/layouts/layoutdefaults`: `[kwinrc][Windows] BorderlessMaximizedWindows` | kwinrc → [Windows] BorderlessMaximizedWindows (forced to `false` when absent) | KWin `reloadConfig` | :176-184, :430-434 |
| `contents/layouts/*.js` (the desktop layout) | not a key write: D-Bus `org.kde.PlasmaShell.loadLookAndFeelDefaultLayout(packageId)` on `/PlasmaShell` — plasmashell **replaces all panels and desktops** with the script's layout | — | :411-421 |

All line numbers are in plasma-workspace/libklookandfeel/klookandfeelmanager.cpp [source]. The
content flags that decide what is applied are in klookandfeelmanager.h:32-58: "Appearance" =
Colors, WidgetStyle, WindowDecoration, Icons, PlasmaTheme, Cursors, Fonts, WindowSwitcher,
SplashScreen, Wallpaper, BorderSize; "Layout" = DesktopLayout, TitlebarLayout, WindowPlacement.
Details of the package format belong to `04-global-theme-internals.md`.

Light/dark pairing (relevant to "Bezel Dark"/"Bezel Light"): `kdeglobals [KDE]` has
`LookAndFeelPackage`, `DefaultLightLookAndFeel` (default `org.kde.breeze.desktop`),
`DefaultDarkLookAndFeel` (default `org.kde.breezedark.desktop`), `AutomaticLookAndFeel` (bool,
default false), `AutomaticLookAndFeelOnIdle` (true), `AutomaticLookAndFeelIdleInterval` (5 s)
(plasma-workspace/kcms/lookandfeel/lookandfeelsettings.kcfg) [source]. When the automatic
day/night switch is on, only the *Appearance* subset is applied on each switch, never the layout
(startplasma.cpp:397, `KLookAndFeelManager::AppearanceSettings`). [source]

## 2. Settings catalogue

Conventions used in the tables: "File" is the bare KConfig file name under `~/.config`. "Live"
says how a script makes the change take effect without logging out: **N** = the key is watched, so
`kwriteconfig6 --notify` is enough; **R** = needs `qdbus6 org.kde.KWin /KWin reconfigure`;
**G** = needs a `KGlobalSettings.notifyChange` broadcast (section 3.4); **T** = use the dedicated
tool; **S** = needs a plasmashell script or a plasmashell restart; **L** = only at next login.
"Risk" is about clobbering a deliberate user choice or about behaviour surprises, not about crashes.

Premises in the brief that are **false or changed in 6.8** (details in the sections):

| Brief item | Reality in Plasma 6.8 |
|---|---|
| "Latency policy", "render loop" options | Removed. `kwinrc [Compositing]` has only `Backend`, `Enabled`, `LastFailureTimestamp`, `AllowTearing` (kwin/src/kwin.kcfg:260-274). The old *Compositor* settings page no longer exists: there is no `kwincompositing` module in kwin/src/kcms (modules present: animations, decoration, desktop, effects, options, rules, screenedges, scripts, tabbox, virtualkeyboard, xwayland). [source] |
| "Background contrast" effect | No such effect plugin in 6.8 (kwin/src/plugins has `blur` but no `contrast`/`backgroundcontrast`). Blur gained a `Saturation` setting instead. [source] |
| "Forced font DPI" | Removed for Wayland in 6.0 (plasma-workspace/kcms/fonts/kconf_update/plasma6.0-remove-dpi-settings.cpp deletes `forceFontDPIWayland`); the Fonts page has no DPI control in 6.8. The X11-only `forceFontDPI` is read only by sddm-kcm. [source] |
| "Desktop grid" effect | Not a separate effect; it is a mode of Overview (`[Effect-overview] GridBorderActivate`). [source] |
| X11 session | Not shipped: plasma-workspace/login-sessions installs only `plasmawayland.desktop` into `wayland-sessions`; there is no `startplasma-x11` in plasma-workspace/startkde; the CMake option `WITH_X11_SESSION "(deprecated)"` is declared (CMakeLists.txt:13) but referenced nowhere else. Xwayland for X11 *applications* remains. [source] |
| Effect ids such as `kwin4_effect_scale` | In 6.8 the ids are plain: `scale`, `fade`, `squash`, `maximize`, `fullscreen`, `fadedesktop`, ... (kwin/src/plugins/*/package/metadata.json). Config key is `<id>Enabled`. [source] |
| Window outline intensity (off/low/.../max) | Now a boolean: `breezerc [Common] OutlineEnabled` (breeze/kdecoration/breezesettingsdata.kcfg). [source] |

### 2.1 Animation

System Settings page: **Animations** (module id `kcm_animations`, new code dated 2025;
kwin/src/kcms/animations). It shows "Global animation speed:" (slider, "Slow" … "Instant"), a
"Desktop animations" group with six combo boxes, check boxes for popup/login/logout animations and
a "More effects settings:" link to Desktop Effects. kwin/src/kcms/animations/ui/main.qml:37-193 [source]

| Setting | UI label (6.8) | File | Group | Key | Values / default | Live | Notes |
|---|---|---|---|---|---|---|---|
| Global animation speed | Animations → "Global animation speed:" (also on Quick Settings) | kdeglobals | KDE | `AnimationDurationFactor` | Double ≥ 0, default `1`. It is a *duration multiplier*: the slider offers 4, 2, 1.5, 1, 0.75, 0.5, 0 (main.qml:45-53). `0` = "Instant" = animations off. | **N** — KWin watches it (kwin/src/options.cpp:90-93), so do Kirigami/QtQuick units (libplasma/.../units.cpp:23, qqc2-desktop-style/.../animationspeedprovider.cpp:41), Breeze widget style (breeze/kstyle/breezestyle.cpp:2079-2083) and kde-gtk-config (kded/gtkconfig.cpp:391). The page additionally broadcasts `notifyChange(3 /*SettingsChanged*/, 0)` (kwin/src/kcms/animations/kcm.cpp:131-139). | Every KWin effect duration goes through `animationTime()` = default × factor (kwin/src/effect/effect.cpp:437-451). GTK apps cannot scale durations; they only get animations on/off. Any value is accepted by the config even if the slider cannot show it (e.g. `0.8`): the slider then snaps to the nearest lower stop. |
| Reduced motion | same slider at "Instant" | kdeglobals | KDE | `AnimationDurationFactor=0` | — | N | There is no separate reduced-motion switch. Factor 0 is reported to Qt ≥ 6.12 apps as `Qt::MotionPreference::ReducedMotion` (plasma-integration/qt6/src/platformtheme/khintssettings.cpp:489-494) and to GTK as `gtk-enable-animations=false` (kde-gtk-config/kded/gtkconfig.cpp:323-325). [source] |
| Window open/close | "Window open/close:" | kwinrc | Plugins | `scaleEnabled` (default **true**), `fadeEnabled` (false), `glideEnabled` (false) | exclusive group `toplevel-open-close-animation`: enable exactly one, disable the others | **N** — KWin watches `[Plugins]` and loads/unloads the named effects immediately (kwin/src/effect/effecthandler.cpp:1564-1600) | "None" in the combo = all three false. |
| …Scale parameters | Configure… | kwinrc | Effect-scale | `Duration` (ms, 0 = default), `InScale` (0.8), `OutScale` (0.8) | | R, or D-Bus `org.kde.kwin.Effects.reconfigureEffect scale` on `/Effects` | kwin/src/plugins/scale/package/contents/config/main.xml |
| …Fade parameters | | kwinrc | Effect-fade | `FadeInTime` (150), `FadeOutTime` (150), `FadeWindows` (true) | ms | as above | fade-out is ×4 internally (fade/.../main.js:35) |
| …Glide parameters | | kwinrc | Effect-glide | `Duration` (0), `InRotationEdge` (0), `InRotationAngle` (3.0), `InDistance` (30.0), `InOpacity` (0.4), `OutRotationEdge` (2), `OutRotationAngle` (3.0), `OutDistance` (30.0), `OutOpacity` (0.0) | | as above | kwin/src/plugins/glide/glide.kcfg |
| Window maximize | "Window maximize:" | kwinrc | Plugins | `maximizeEnabled` (true) | only one effect in this group; display name "Stretch"; fixed 250 ms base | N | no per-effect settings |
| Window minimize | "Window minimize:" | kwinrc | Plugins | `squashEnabled` (true), `magiclampEnabled` (false) | exclusive group `minimize` | N | `[Effect-magiclamp] AnimationDuration` (0 = default) |
| Window full screen | "Window full screen:" | kwinrc | Plugins | `fullscreenEnabled` (true) | display name "Stretch"; 250 ms base | N | |
| Peek at desktop | "Peek at desktop:" | kwinrc | Plugins | `windowapertureEnabled` (true), `eyeonscreenEnabled` (false) | exclusive group `show-desktop` | N | |
| Virtual desktop switching | "Virtual desktop switching:" | kwinrc | Plugins | `slideEnabled` (true), `fadedesktopEnabled` (false) | exclusive group `desktop-animations` | N | `[Effect-slide] HorizontalGap` (45), `VerticalGap` (20), `SlideBackground` (true); `[Effect-fadedesktop] AnimationDuration` (250) |
| Popups, notifications | check boxes "Fading popups", "Sliding popups", "Sliding notifications" | kwinrc | Plugins | `fadingpopupsEnabled`, `slidingpopupsEnabled`, `slidingnotificationsEnabled` (all true) | | N | `[Effect-slidingpopups] SlideInTime`, `SlideOutTime` (0 = default) |
| Login / logout | check boxes "Login", "Logout" | kwinrc | Plugins | `loginEnabled`, `logoutEnabled` (true) | | N | `[Effect-login] FadeToBlack` (false) |
| Dialog dim, session quit, frozen app | Desktop Effects page | kwinrc | Plugins | `dialogparentEnabled`, `dimscreenEnabled`, `sessionquitEnabled`, `frozenappEnabled` (true) | | N | |
| Widget-style animations | Application Style → Breeze "Configure…" | breezerc | Style | `AnimationsEnabled` (true), `AnimationsDuration` (100) — but if `kdeglobals [KDE] AnimationDurationFactor` exists it overrides the duration (breeze/kstyle/breezestyle.cpp:2076-2083) | | G (style change) | leave alone; the global factor governs |
| Overview | Desktop Effects → Overview; Screen Edges | kwinrc | Plugins / Effect-overview | `overviewEnabled` (true); `IgnoreMinimized` (false), `FilterWindows` (true), `OrganizedGrid` (true), `BorderActivate` (default top-left corner), `GridBorderActivate` (none) | | N for enable; R for parameters | kwin/src/plugins/overview/overviewconfig.kcfg. No speed key of its own: follows the global factor. |

Effect enablement defaults come from each plugin's metadata (`EnabledByDefault`), read by
`readConfig(effectName + "Enabled", default)` (kwin/src/effect/effectloader.cpp:56-63) [source].
Full built-in effect inventory of 6.8 with defaults (from kwin/src/plugins/*/metadata.json):
enabled — blendchanges, blur, colorpicker, dialogparent, dimscreen, fadingpopups, frozenapp,
fullscreen, highlightwindow, kscreen, login, logout, maximize, outputlocator, overview, scale,
screenedge, screentransform, sessionquit, shakecursor, slide, slidingnotifications,
slidingpopups, squash, startupfeedback, systembell, tileseditor, windowaperture, windowview, zoom;
disabled — colorblindnesscorrection, diminactive, dwellclicker, eyeonscreen, fade, fadedesktop,
fallapart, glide, hidecursor, invert, magiclamp, magnifier, mouseclick, mousemark, sheet,
showcompositing, showfps, showpaint, slideback, thumbnailaside, touchpoints, trackmouse,
translucency, wobblywindows. [source]

What a theme may honestly claim: *"Bezel sets the global animation speed and picks which
open/close, minimise and desktop-switch animations are used."* It cannot add new animation curves
or per-application timings without shipping its own KWin effect.

### 2.2 Latency and smoothness

What the 6.8 compositor exposes to users is small, and all of it lives on **Display &
Monitor → Display Configuration** (kscreen/kcm/ui/Panel.qml, OutputPanel.qml) [source]:

| Setting | UI label (6.8) | Where stored | Key / command | Values / default | Live | Notes |
|---|---|---|---|---|---|---|
| Tearing in fullscreen | "Screen tearing: Allow in fullscreen windows" (tooltip: "Screen tearing reduces latency with most displays. Note that not all graphics drivers support this setting.") | kwinrc [Compositing] | `AllowTearing` | Bool, default **true** (kwin/src/kwin.kcfg:271-273) | R | Only applies when the focused fullscreen window requests tearing (kwin/src/compositor.cpp:905). Already on by default; nothing for a theme to improve. |
| Variable refresh rate | "Adaptive sync:" Never / Automatic / Always | per output, in `~/.config/kwinoutputconfig.json` (kwin/src/outputconfigurationstore.cpp:1182, 1810) | `kscreen-doctor output.<name>.vrrpolicy.<never\|automatic\|always>` (libkscreen/src/doctor/doctor.cpp:289-303) | hardware dependent | T (immediate) | Per-display, hardware-specific. Do not automate. |
| Refresh rate / mode | "Refresh rate:" | same JSON | `kscreen-doctor output.<name>.mode.<WxH@Hz>` | | T | e.g. Framework 13 2.8K panel 60/120 Hz; user/hardware choice. |
| Scale | "Scale:" slider | same JSON | `kscreen-doctor output.<name>.scale.<factor>` (accepts `1.5` or `1,5`; doctor.cpp:243-256) or the newer `kscreenctl output <name> set-scale <percent>` (kscreen/kscreenctl/command/output/set-scale.cpp; 50 %–1000 %) | | T | See 2.5. |
| Legacy X11 app scaling | "Legacy applications (X11): Apply scaling themselves / Scaled by the system" | kdeglobals [KScreen] | `XwaylandClientsScale` | Bool, default true (kscreen/kcm/globalscalesettings.kcfg) | N (kwin/src/workspace.cpp:359-364) | |
| Rendering backend | none | kwinrc [Compositing] | `Backend` | `OpenGL` (default) or `QPainter` (kwin/src/options.cpp:703-726) | L | Not a tuning knob. |

Everything else about frame timing is automatic and has **no config key**: the render loop
predicts render time and adds a safety margin (kwin/src/core/renderloop.cpp:61-62), the DRM commit
thread adapts that margin (kwin/src/backends/drm/drm_commit_thread.cpp:169-183), and triple
buffering is switched on and off dynamically (kwin/src/core/renderloop.cpp:84-93;
kwin/src/backends/drm/drm_output.cpp:50). The only overrides are *environment variables read at
KWin start-up*, intended for debugging: `KWIN_DRM_DISABLE_TRIPLE_BUFFERING`
(drm_output.cpp:41), `KWIN_DRM_OVERRIDE_SAFETY_MARGIN` (microseconds; drm_commit_thread.cpp:367),
`KWIN_USE_OVERLAYS` (compositor.cpp:69), `KWIN_FORCE_SW_CURSOR`, `KWIN_DRM_NO_AMS`. A theme must
not set these (they belong in `~/.config/plasma-workspace/env/*.sh`, affect stability, and are
not reversible without a re-login). [source]

The Plasma 5 options `LatencyPolicy` ("Force lowest latency … Force smoothest animations"),
`RenderTimeEstimator`, `GLTextureFilter`, `HiddenPreviews`, `WindowsBlockCompositing`,
`GLCore`, "Scale method" and "Tearing prevention (vsync)" have no reader anywhere in the 6.8
tree (`grep -ri latencypolicy kwin/src` → no hits). Writing them is harmless and useless. [source]

**Honest promise:** Bezel can make the desktop *feel* faster by shortening animations
(`AnimationDurationFactor` 0.75 or 0.5) and by not enabling heavy effects. It cannot lower
input-to-photon latency; the compositor already tunes that per frame, and the remaining levers
(refresh rate, adaptive sync, tearing) are per-display hardware choices.

### 2.3 KWin visuals and window behaviour

| Setting | UI location (6.8) | File | Group | Key | Values / default | Live | Risk / notes |
|---|---|---|---|---|---|---|---|
| Blur | Desktop Effects → Blur → Configure: "Blur strength:" (1–15), "Noise strength:" (0–14), "Saturation:" (100–500) (kwin/src/plugins/blur/blur_config.ui) | kwinrc | Plugins; Effect-blur | `blurEnabled` (true); `BlurStrength` (15), `NoiseStrength` (5), `Saturation` (150) (blur.kcfg) | Int | N for enable; R or `reconfigureEffect blur` for values | Blur only shows where a surface asks for it (panels, popups, Konsole with blur on, translucent Plasma Style). Cosmetic, low risk. |
| Background contrast | — | — | — | — | does not exist in 6.8 | — | see table of false premises |
| Translucency | Desktop Effects → Translucency (off by default) | kwinrc | Plugins; Effect-translucency | `translucencyEnabled`; `MoveResize` (80), `Dialogs` (100), `Inactive` (100), `ComboboxPopups` (100), `Menus` (100), `ExcludeFullScreen`, `IndividualMenuConfig`, `DropdownMenus`, `PopupMenus`, `TornOffMenus` | percent opacity | N / R | Readability cost; not recommended as a default. |
| Dim inactive | Desktop Effects → Dim Inactive (off) | kwinrc | Plugins; Effect-diminactive | `diminactiveEnabled`; `Strength` (25), `DimPanels` (false), `DimDesktop` (false), `DimKeepAbove` (false), `DimByGroup` (true), `DimFullScreen` (true) | | N / R | |
| Wobbly windows, magic lamp, etc. | Desktop Effects | kwinrc | Plugins; Effect-wobblywindows … | `wobblywindowsEnabled` (false) … | | N | off by default; keep off for a "clean" theme |
| Window decoration plugin and theme | Colors & Themes → Window Decorations | kwinrc | org.kde.kdecoration2 | `library` (`org.kde.breeze`), `theme` (`Breeze`); Aurorae themes use `library=org.kde.kwin.aurorae`, `theme=__aurorae__svg__<Name>` | | R (the page sends the `reloadConfig` signal: kwin/src/kcms/decoration/kcm.cpp:132-135) | Global Theme can set this (section 1.3). |
| Border size | Window Decorations → border size button | kwinrc | org.kde.kdecoration2 | `BorderSize` = None, NoSides, Tiny, Normal, Large, VeryLarge, Huge, VeryHuge, Oversized (kwin/src/kcms/decoration/utils.cpp:16-24); `BorderSizeAuto` (Bool, default **true**) | | R | **When `BorderSizeAuto` is true the `BorderSize` value is ignored** and the decoration's recommended size is used (kwin/src/decorations/settings.cpp:164-170). The Global Theme writes only `BorderSize` (klookandfeelmanager.cpp:167-174), so a theme-supplied border size has no effect unless `BorderSizeAuto=false` is also written. [source] |
| Titlebar buttons | Window Decorations → "Configure Titlebar Buttons…" | kwinrc | org.kde.kdecoration2 | `ButtonsOnLeft` (default `MSE`), `ButtonsOnRight` (default `HIAX`); letters: M menu, N app menu, S on all desktops, H help, I minimise, A maximise, X close, F keep above, B keep below, E exclude from capture, `_` spacer (kwin/src/decorations/settings.cpp:71-81; kwindecorationsettings.kcfg) | | R | Global Theme can set this via `layoutdefaults`. |
| Close on double-click menu, tooltips | same dialog | kwinrc | org.kde.kdecoration2 | `CloseOnDoubleClickOnMenu` (false), `ShowToolTips` (true), `AlwaysShowExcludeFromCapture` (false) | | R | |
| Breeze decoration: title alignment | Window Decorations → Breeze → edit → "Title alignment:" | breezerc | Windeco | `TitleAlignment` = AlignLeft, AlignCenter, **AlignCenterFullWidth** (default), AlignRight | | R | breeze/kdecoration/breezesettingsdata.kcfg |
| …button size | "Button size:" | breezerc | Windeco | `ButtonSize` = ButtonTiny, ButtonSmall, **ButtonDefault**, ButtonLarge, ButtonVeryLarge | | R | |
| …rounded corners | "Round bottom corners of windows with no borders" | breezerc | Common | `RoundedCorners` (Bool, default **true**) | | R | Radius is fixed: `Frame_FrameRadius = 5` × small spacing, snapped to the pixel grid (breeze/kdecoration/breezedecoration.cpp:870-876; breeze/kstyle/breezemetrics.h:42). No radius key. Uses the KDecoration3 `BorderRadius` API, so KWin clips the window content itself (breezedecoration.cpp:453-473). |
| …outline | "Draw window outline" | breezerc | Common | `OutlineEnabled` (Bool, default **true**) | | R | |
| …close button circle | "Draw a circle around close button" | breezerc | Common | `OutlineCloseButton` (false) | | R | |
| …shadows | "Shadow size:", strength %, "Shadow color:" | breezerc | Common | `ShadowSize` = ShadowNone, ShadowSmall, ShadowMedium, **ShadowLarge**, ShadowVeryLarge; `ShadowStrength` 25–255 (**255**); `ShadowColor` (0,0,0) | | R | Shared with the Breeze *widget style* (menus, tooltips): same group in breeze/kstyle/breeze.kcfg. |
| …misc | "Draw border on maximized and tiled windows", "Draw titlebar background gradient" | breezerc | Windeco | `DrawBorderOnMaximizedWindows` (false), `DrawBackgroundGradient` (false), `HideTitleBar` (false) | | R | Per-window exceptions are stored as extra groups (`ExceptionType`, `ExceptionPattern`, `Mask`, `Enabled`). |
| Borderless maximised windows | no UI (hidden option) | kwinrc | Windows | `BorderlessMaximizedWindows` (false) | | R (handled explicitly: workspace.cpp:1053-1077) | Global Theme layout can set it; it is **forced back to false** when a layout without the key is applied (klookandfeelmanager.cpp:176-184). |
| Window placement | Window Management → Window Behavior → Advanced → "Window placement:" | kwinrc | Windows | `Placement` = Smart, Maximizing, Random, **Centered**, ZeroCornered, UnderMouse (kwin/src/kcms/options/kwinoptions_settings.kcfg) | | R | Global Theme can set it. |
| Focus policy | Window Behavior → Focus | kwinrc | Windows | `FocusPolicy` = **ClickToFocus**, FocusFollowsMouse, FocusUnderMouse, FocusStrictlyUnderMouse; `AutoRaise` (false), `AutoRaiseInterval` (750), `DelayFocusInterval` (300), `ClickRaise` (true), `FocusStealingPreventionLevel` 0–4 (1), `NextFocusPrefersMouse`, `SeparateScreenFocus` (true) | | R | **High behavioural risk. Never change from a theme.** |
| Titlebar / window mouse actions | Window Behavior → Titlebar Actions / Window Actions | kwinrc | Windows; MouseBindings | `TitlebarDoubleClickCommand` (Maximize), `MaximizeButton{Left,Middle,Right}ClickCommand`, `CommandActiveTitlebar1..3`, `CommandAllKey` (Meta), `CommandAll1..3`, `CommandAllWheel`, … | | R | behavioural; leave alone |
| Snapping | Window Behavior → Movement | kwinrc | Windows | `BorderSnapZone` (10), `WindowSnapZone` (10), `CenterSnapZone` (0), `SnapOnlyWhenOverlapping` (false) | 0–100 px | R | |
| Quick tile / maximise by dragging to edges | Screen Edges | kwinrc | Windows | `ElectricBorderMaximize` (true), `ElectricBorderTiling` (true), `ElectricBorderCornerRatio` (0.25) | | R | |
| Tiling gaps | Meta+T tile editor → "Padding" | kwinrc | Tiling, and `[Tiling][<desktop-id>][<output-uuid>]` | `padding` (default 4) and `tiles` (JSON layout) (kwin/src/tiles/tilemanager.cpp:293-299, 395-405) | px | R (read when the tile manager loads; simplest is next login) | The per-output group overrides the top-level fallback; output UUIDs are machine-specific, so only the top-level `[Tiling] padding` fallback is portable — and only for outputs that have no saved layout yet. |
| Screen edges / hot corners | Screen Edges | kwinrc | ElectricBorders; Effect-overview; Effect-windowview; TabBox; Script-* | `[ElectricBorders] Top…TopLeft` (None); `[Effect-overview] BorderActivate` (default **top-left**; value is the numeric edge id), `GridBorderActivate`; `[Effect-windowview] BorderActivate`, `BorderActivateAll`, `BorderActivateClass`; `[TabBox] BorderActivate`; `[Windows] ElectricBorderDelay` (75 ms), `ElectricBorderCooldown` (350 ms), `ElectricBorders` (0); `[EdgeBarrier] EdgeBarrier` (100), `CornerBarrier` (true) | | N for the watched groups (kwin/src/screenedge.cpp:744-757), else R | Hot corners are muscle memory. Do not change from a theme. |
| Touch screen edges | Touchscreen → Touchscreen Gestures | kwinrc | TouchEdges; Effect-*/TouchBorderActivate | `Top/Right/Bottom/Left` (None) | | R | relevant to Framework Laptop 12 (touch) |
| Virtual desktops | Window Management → Virtual Desktops | kwinrc | Desktops; Windows | `Number` (1), `Rows` (2 in code, clamped to the number of desktops), `Id_N`, `Name_N` (kwin/src/virtualdesktops.cpp:692-754); `[Windows] RollOverDesktops` (false), `PerOutputVirtualDesktops` (false); `[Plugins] desktopchangeosdEnabled` (false) | | Use D-Bus `org.kde.KWin.VirtualDesktopManager` on `/VirtualDesktopManager` (createDesktop/removeDesktop) for live changes; raw key edits need a KWin restart | Desktop ids are UUIDs referenced by tiling and activities; never rewrite this group from a script. |
| Task switcher | Window Management → Task Switcher | kwinrc | TabBox (and TabBoxAlternative) | `LayoutName` (default `thumbnail_grid`), `ShowTabBox` (true), `HighlightWindows` (true), `DelayTime` (90), `DesktopMode`, `ActivitiesMode`, `ApplicationsMode`, `MinimizedMode`, `OrderMinimizedMode`, `ShowDesktopMode`, `MultiScreenMode`, `SwitchingMode`, `ShowScreenMode` (kwin/src/kcms/tabbox/kwintabboxsettings.kcfg; kwin/src/tabbox/tabboxconfig.h:259-306) | | R | `LayoutName` is settable by the Global Theme (`[kwinrc][WindowSwitcher] LayoutName`). |
| Night Light | Display & Monitor → Night Light | kwinrc | NightColor | `Active` (false), `Mode` = Constant or **DarkLight**, `DayTemperature` (6500), `NightTemperature` (4500) (kwin/src/plugins/nightlight/nightlightsettings.kcfg). Schedule/location moved out to `knighttimerc`: `[General] Source` = Location/Times, `[Times] SunsetStart` (18:00), `SunriseStart` (06:00), `TransitionDuration` (1800 s), `[Location] Automatic`, `Latitude`, `Longitude` (plasma-workspace/kcms/nighttime/nighttimesettings.kcfg) | | N (kwin/src/plugins/nightlight/nightlightmanager.cpp:68-69) | Personal/health preference and location data. Do not automate. |
| KWin scripts | Window Management → KWin Scripts | kwinrc | Plugins; Script-`<id>` | `<id>Enabled` | package type `KWin/Script`, installed in `~/.local/share/kwin/scripts/<id>/` | R (scripts are re-queried on reconfigure and disabled ones are unloaded: kwin/src/scripting/scripting.cpp:699-733) | see below |
| Third-party effects | Desktop Effects → "Get New…" | kwinrc | Plugins; Effect-`<id>` | `<id>Enabled` | package type `KWin/Effect`, in `~/.local/share/kwin/effects/<id>/` | N | see below |

**KWin scripts and third-party effects — can a script install and enable them?** Yes, entirely
in user space, for the *scripted* kinds:

```
kpackagetool6 --type=KWin/Script -i /path/to/script-dir      # installs to ~/.local/share/kwin/scripts/<id>
kwriteconfig6 --file kwinrc --group Plugins --key <id>Enabled true
qdbus6 org.kde.KWin /KWin reconfigure
```
develop-kde-org/content/docs/plasma/kwin/_index.md:96-106 [docs] (the docs still write `qdbus`;
the Qt 6 binary is `qdbus6` on most distributions, plain `qdbus` on some).

Scripted effects (JavaScript or QML, `"KPackageStructure": "KWin/Effect"`) install the same way
with `kpackagetool6 --type KWin/Effect --install package/`
(develop-kde-org/content/docs/plasma/kwineffect/_index.md:30-58 [docs]) and are loaded the moment
`[Plugins] <id>Enabled` is written with notify, or explicitly with
`qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect <id>` /
`unloadEffect <id>` / `reconfigureEffect <id>` (kwin/src/org.kde.kwin.Effects.xml) [source].

*Compiled* (C++) effects and decorations are different: they are shared objects in the system
plugin directory (`.../plugins/kwin/effects/plugins/`), need root, and are refused when built
against a different KWin version ("was built for a different version of KWin and needs to be
rebuilt", kwin/src/effect/effectloader.cpp:300). They break on every Plasma feature release and
cannot be installed on image-based distributions without layering. A theme should not depend on one.

