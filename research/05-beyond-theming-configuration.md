# Beyond theming: configuration a full desktop overhaul touches in Plasma 6.8

Verified against: Plasma 6.8.4 · Researched: 2027-01-01

Sources read: Plasma repositories at branch `Plasma/6.8` (version 6.8.4), KDE Frameworks at `master`
(KConfig 6.33 era), Konsole/Dolphin/KTextEditor at `master`.

Evidence tags: **[source]** read in current source code (paths are relative to the local source
mirror `SRC`, format `repo/path:line`); **[docs]** official documentation; **[tested]** ran it;
**[community]** forum, blog or third party; **[unverified]** from memory or a single weak source.
`libkscreen/...` paths refer to `invent.kde.org/plasma/libkscreen`, branch `Plasma/6.8`.

## Key takeaways for Bezel

- **A Global Theme is not a rice.** In 6.8 it can set a fixed list of about twenty keys — colour
  scheme, widget style, icons, Plasma Style, cursor theme, six fonts, decoration plugin/theme,
  border size, titlebar buttons, task-switcher layout, window placement, borderless-maximised,
  splash — plus an optional panel-layout script. Nothing else: no animation speed, no effects, no
  blur, no panel properties, no scaling, no input settings
  (plasma-workspace/libklookandfeel/klookandfeelmanager.cpp, table in 1.3). [source]
- **So "full package" = Global Theme + a small tweak tool.** Every other setting is an ordinary
  config key reachable with `kwriteconfig6`, a KWin D-Bus call, or a plasmashell script — all in
  user space, no root, and all of it works on image-based distributions (sections 3, 5.4).
- **The Global Theme writes to `~/.config/kdedefaults/`, not to the user's files, and deletes the
  user's own value for each key it sets** (`writeNewDefaults` → `revertToDefault`,
  klookandfeelmanager.cpp:345-358). The user's pre-Bezel hand-picked values for those keys are
  gone. (One exception to "not the user's files": the colour values themselves are merged into
  `~/.config/kdeglobals`, exactly as the Colors page does.) [source]
- **Switching to another Global Theme only overwrites the keys that theme defines.** Setters
  return early on empty values, so anything Bezel sets that the next theme does not mention stays
  behind in kdedefaults. Breeze's `defaults` names only widget style, colour scheme, icons, Plasma
  Style, cursor, decoration library/theme and splash — so Bezel-set fonts, `BorderSize`, titlebar
  buttons, task-switcher layout and placement would survive "back to Breeze" (confirmed by test
  in `10-lab-notes.md`). Keep Bezel's `defaults` close to Breeze's key set and give the
  uninstaller the job of removing leftovers. [source + tested in 10-lab-notes.md]
- **Applying a Global Theme's layout wipes the panel configuration without backup:**
  `loadLookAndFeelDefaultLayout` deletes every group in `plasma-org.kde.plasma.desktop-appletsrc`
  (plasma-workspace/shell/shellcorona.cpp:694-703). `plasma-apply-lookandfeel -a` leaves the
  layout alone unless `--resetLayout` is given (lnftool.cpp:98-102). Keep layout replacement
  opt-in and snapshot first; prefer adjusting existing panels through the scripting API. [source]
- **Animation speed is one key and applies live:** `kdeglobals [KDE] AnimationDurationFactor`
  (duration multiplier; 1 default, 0.5 fastest slider stop, 0 = off = "reduced motion"). KWin,
  Qt Quick, Breeze and the GTK bridge all watch it, so `kwriteconfig6 --notify` is enough
  (kwin/src/options.cpp:90-93). [source]
- **Which animations are used is `kwinrc [Plugins] <effect>Enabled`** (open/close: scale | fade |
  glide; minimise: squash | magiclamp; desktop switch: slide | fadedesktop; …). From 6.6 KWin
  loads/unloads effects as soon as the key is written with notify
  (kwin/src/effect/effecthandler.cpp:1564-1600); effect *parameters* need
  `org.kde.kwin.Effects.reconfigureEffect <id>`. [source]
- **"Latency" is not a setting in 6.8.** The Plasma 5 latency policy is gone (not even in the 6.0
  schema), the Compositor page was removed in 6.4, and frame timing/triple buffering are automatic.
  What remains is per display: refresh rate, adaptive sync, "allow tearing in fullscreen"
  (default on). Bezel can promise faster animations, not lower latency. [source]
- **Panels are fully scriptable but not editable as files.** Edge, thickness, floating, length
  mode, alignment, opacity mode, visibility mode, widgets and each widget's settings are all
  available through `org.kde.PlasmaShell.evaluateScript` (property names verified in
  plasma-workspace/shell/scripting/panel.h). The backing files use machine-specific ids and
  resolution-keyed groups and are rewritten by the running shell. [source]
- **plasmashell can snapshot its own layout:** D-Bus `dumpCurrentLayoutJS` returns a runnable
  script describing all panels, widgets and desktops (shellcorona.cpp:442-677). Together with a
  copy of the two shell config files this is the undo story for any panel change. [source]
- **Border size is the one gap inside theming proper:** the Global Theme writes `BorderSize`, but
  KWin ignores it while `BorderSizeAuto=true` (default) and uses the decoration plugin's
  recommendation — `None` for Breeze, fallback `Normal` for Aurorae. An Aurorae-based Bezel that
  wants borderless windows needs one imperative write (`BorderSizeAuto=false`); the Catppuccin
  installer does exactly this for the same reason. [source + community]
- **`kwriteconfig6` facts that shape the installer:** types are only `bool`, `path` or string;
  `--notify` emits a D-Bus signal only if the value changed and only for bare file names (never
  absolute paths); exit code 2 means the key is immutable; `--delete` is the correct undo for a
  key that did not exist before (kconfig/src/kreadconfig/kwriteconfig.cpp; kconfig.cpp:523-547). [source]
- **Reversibility needs a per-key ledger.** No existing tool has one: konsave copies whole files
  and asks for a re-login; plasma-manager deletes the applet config before every panel run and
  lists live updates as unsupported. Record previous value (or "absent") per key, undo only keys
  that still hold Bezel's value (section 5.2).
- **There is no "theme applied" hook, but there is a reliable marker:** every Global Theme apply
  rewrites `~/.config/kdedefaults/package` with the theme id. An opt-in systemd user path unit on
  that file can apply the extra tweaks when Bezel is selected and revert them when it is not —
  the closest thing to "select Bezel Dark and everything loads" (needs testing).
- **Updates do not propagate by themselves:** at login the kdedefaults layer is regenerated only
  if the theme *id* changed (startplasma.cpp:439-445); only a changed colour-scheme file is
  detected by hash. An updater must re-run `plasma-apply-lookandfeel -a <id> --keep-auto`. [source]
- **Light/dark pairing is native since 6.5:** `kdeglobals [KDE] DefaultLightLookAndFeel`,
  `DefaultDarkLookAndFeel`, `AutomaticLookAndFeel`; the automatic switch applies appearance only,
  never layout (startplasma.cpp:396). [source]
- **Several things in older guides are gone in 6.8:** X11 session (removed in 6.8), background
  contrast effect (6.5), Compositor page (6.4), forced font DPI on Wayland (6.0), Breeze
  `OutlineIntensity` (6.6 → boolean `OutlineEnabled`), `kwin4_effect_*` effect ids (already absent
  in 6.0). The key
  set used in this document is uniform from **6.6**; that is the natural minimum version.
- **Root-only and therefore documentation, not automation:** login screen (SDDM or the new Plasma
  Login Manager, whose themes/fonts must be installed system-wide), Plymouth, system fonts.
  Hardware-specific and personal settings (scale, refresh rate, touchpad, power, focus policy,
  hot corners, Night Light) should never be touched by a theme.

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
   (kconfig/src/core/kconfigwatcher.cpp:64-68). Always pass bare file names to `kwriteconfig6 --file`. [source]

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
plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:345-358 [source]

That is: **the Global Theme does not write its choices into the user's own config file. It writes
them into `~/.config/kdedefaults/<file>` and then deletes the user's own override of that key**
so the new default shows through. (The single exception is the colour scheme: besides the
`ColorScheme` name, `applyScheme()` merges the scheme's colour groups into `~/.config/kdeglobals`,
klookandfeelmanager.cpp:219-221.) Consequences:

- Applying a Global Theme is *destructive for the keys it covers*: a hand-picked colour scheme,
  icon theme, cursor theme, font, decoration, button layout, splash, window switcher layout or
  window placement policy in `~/.config` is removed (not saved anywhere) when the corresponding
  part of a Global Theme is applied. Switching to another Global Theme later restores that theme's
  values, not the user's previous hand-made ones.
- **It does not clean up after the previous theme.** Every setter returns early when the new
  theme does not define the key (`if (size.isEmpty()) return;` and the like, e.g.
  klookandfeelmanager.cpp:167-174, 257-315), and whole categories are skipped when the package
  does not provide them (`packageContents`, :67-105). A key that theme A put into kdedefaults and
  theme B does not mention therefore keeps A's value. The stock Breeze theme defines only
  `widgetStyle`, `ColorScheme`, icon theme, Plasma Style, `cursorTheme`, decoration
  `library`/`theme` and splash (plasma-workspace/lookandfeel/org.kde.breeze/contents/defaults),
  so fonts, `BorderSize`, `ButtonsOnLeft/Right`, `[TabBox] LayoutName`, `Placement` and
  `BorderlessMaximizedWindows` written by another theme are left behind when the user returns to
  Breeze. `10-lab-notes.md` (experiment E2) observed exactly this on 6.8.4. [source + tested there]
- It is *non-destructive for everything else*: keys the Global Theme does not know about are
  never touched. The complete list of keys it can write is the table below — nothing about
  animation speed, effects, blur, panels' properties (other than through the layout script),
  fonts DPI, scaling, touchpad, etc.
- `~/.config/kdedefaults/package` holds the id of the Global Theme whose defaults are currently
  in that directory (klookandfeelmanager.cpp:548-550). At login, if that id differs from
  `kdeglobals [KDE] LookAndFeelPackage`, `startplasma` regenerates the directory in `Defaults`
  mode (write defaults only, do not touch user keys) (startplasma.cpp:439-445). [source]

Complete list of what `KLookAndFeelManager::save()` writes in 6.8 (all into
`~/.config/kdedefaults/<file>`, then reverted in `~/.config/<file>`):

| Global Theme `contents/defaults` entry | Target file → [group] key | Extra live action | Source line |
|---|---|---|---|
| `[kdeglobals][KDE] widgetStyle` | kdeglobals → [KDE] widgetStyle | `notifyChange(StyleChanged)`; skipped if the style plugin is not installed | :186-208 |
| `[kdeglobals][General] ColorScheme` (or a `contents/colors` file) | kdeglobals → [General] ColorScheme; plus the whole colour scheme is merged into `~/.config/kdeglobals` by `applyScheme()` | `notifyChange(PaletteChanged)` | :210-230 |
| `[kdeglobals][Icons] Theme` | kdeglobals → [Icons] Theme | `KIconLoader::emitChange` for every group | :232-246 |
| `[plasmarc][Theme] name` | plasmarc → [Theme] name | KConfig notify | :248-255 |
| `[kcminputrc][Mouse] cursorTheme` | kcminputrc → [Mouse] cursorTheme | runs `plasma-setup-xwayland`; `notifyChange(CursorChanged)` | :651-666 |
| `[kdeglobals][General] font, fixed, smallestReadableFont, toolBarFont, menuFont`; `[kdeglobals][WM] activeFont` | same keys in kdeglobals | signal `org.kde.KDEPlatformTheme.refreshFonts` on `/KDEPlatformTheme` | :257-315, :513-533 |
| `[kwinrc][org.kde.kdecoration2] library, theme, NoPlugin` | kwinrc → [org.kde.kdecoration2] library, theme, NoPlugin | KWin `reloadConfig` | :141-155 |
| `[kwinrc][org.kde.kdecoration2] BorderSize` | kwinrc → [org.kde.kdecoration2] BorderSize | KWin `reloadConfig` | :167-174 |
| `[kwinrc][WindowSwitcher] LayoutName` | kwinrc → **[TabBox]** LayoutName | KWin `reloadConfig` | :123-130 |
| `[kwinrc][Windows] Placement` | kwinrc → [Windows] Placement | KWin `reloadConfig` | :132-139 |
| `[ksplashrc][KSplash] Theme` (or the package's own splash) | ksplashrc → [KSplash] Theme, Engine=KSplashQML | none | :107-121 |
| `contents/layouts/defaults` (package key `layoutdefaults`; plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:27): `[kwinrc][org.kde.kdecoration2] ButtonsOnLeft, ButtonsOnRight` | kwinrc → [org.kde.kdecoration2] ButtonsOnLeft/Right | KWin `reloadConfig` | :157-165, :423-429 |
| `contents/layouts/defaults`: `[kwinrc][Windows] BorderlessMaximizedWindows` | kwinrc → [Windows] BorderlessMaximizedWindows (forced to `false` when absent) | KWin `reloadConfig` | :176-184, :430-434 |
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
(startplasma.cpp:396, `KLookAndFeelManager::AppearanceSettings`). [source]

## 2. Settings catalogue

Conventions used in the tables: "File" is the bare KConfig file name under `~/.config`. "Live"
says how a script makes the change take effect without logging out: **N** = the key is watched, so
`kwriteconfig6 --notify` is enough; **R** = needs `qdbus6 org.kde.KWin /KWin reconfigure`;
**E** = needs `qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.reconfigureEffect <id>`;
**G** = needs a `KGlobalSettings.notifyChange` broadcast (section 3.4); **T** = use the dedicated
tool; **S** = needs a plasmashell script or a plasmashell restart; **L** = only at next login.
"Risk" is about clobbering a deliberate user choice or about behaviour surprises, not about crashes.

Common assumptions (from Plasma 5 habits and older guides) that are **false or changed in 6.8**
(details in the sections):

| Assumption | Reality in Plasma 6.8 |
|---|---|
| "Latency policy", "render loop" options | Removed. `kwinrc [Compositing]` has only `Backend`, `Enabled`, `LastFailureTimestamp`, `AllowTearing` (kwin/src/kwin.kcfg:261-274). The old *Compositor* settings page no longer exists: there is no `kwincompositing` module in kwin/src/kcms (modules present: animations, decoration, desktop, effects, options, rules, screenedges, scripts, tabbox, virtualkeyboard, xwayland). [source] |
| "Background contrast" effect | No such effect plugin in 6.8 (kwin/src/plugins has `blur` but no `contrast`/`backgroundcontrast`). Blur gained a `Saturation` setting in 6.6. [source] |
| "Forced font DPI" | Removed for Wayland in 6.0 (plasma-workspace/kcms/fonts/kconf_update/plasma6.0-remove-dpi-settings.cpp deletes `forceFontDPIWayland`); the Fonts page has no DPI control in 6.8. The X11-only `forceFontDPI` is read only by sddm-kcm. [source] |
| "Desktop grid" effect | Not a separate effect; it is a mode of Overview (`[Effect-overview] GridBorderActivate`). [source] |
| X11 session | Not shipped: plasma-workspace/login-sessions installs only `plasmawayland.desktop` into `wayland-sessions`; there is no `startplasma-x11` in plasma-workspace/startkde; the CMake option `WITH_X11_SESSION "(deprecated)"` is declared (CMakeLists.txt:13) but referenced nowhere else. Xwayland for X11 *applications* remains. [source] |
| Effect ids such as `kwin4_effect_scale` (common in older, Plasma 5 era guides) | In Plasma 6 (checked 6.0 through 6.8) the ids are plain: `scale`, `fade`, `squash`, `maximize`, `fullscreen`, `fadedesktop`, ... (kwin/src/plugins/*/package/metadata.json). Config key is `<id>Enabled`. The string `kwin4_effect` does not occur anywhere in the 6.8 KWin tree, and no migration for the old key names is shipped (kwin/kconf_update/kwin.upd). [source] |
| Window outline intensity (off/low/.../max; `OutlineIntensity`, valid through 6.5) | A boolean since 6.6: `breezerc [Common] OutlineEnabled` (breeze/kdecoration/breezesettingsdata.kcfg); `OutlineIntensity` does not occur in the 6.8 Breeze tree. [source] |

Version map for the keys and tools this document relies on. Established by checking whether the
file or key exists in each `Plasma/6.x` branch on invent.kde.org (HTTP 200/404 on the raw file, or
a grep of its content) [source]:

| Item | Status by version |
|---|---|
| Animations page (`kwin/src/kcms/animations`) | absent in 6.3; present 6.4 → 6.8. (Before that the speed slider lived on General Behavior and the effect choice on Desktop Effects [unverified, from memory].) |
| Compositor page (`kwin/src/kcms/compositing`) | present 6.0 → 6.3; gone from 6.4. |
| `kwinrc [Compositing]` keys | 6.0–6.3: `Backend`, `Enabled`, `LastFailureTimestamp`, `GLTextureFilter`, `GLStrictBinding`, `GLLegacy`, `HiddenPreviews`, `GLPlatformInterface`, `WindowsBlockCompositing`, `AllowTearing`. 6.5 → 6.8: only `Backend`, `Enabled`, `LastFailureTimestamp`, `AllowTearing`. `LatencyPolicy` is not in the 6.0 schema either: it is a Plasma 5 option. |
| Background contrast effect (`kwin/src/plugins/backgroundcontrast`) | present through 6.4; gone from 6.5. |
| KWin live load/unload of effects on `[Plugins]` notify (`EffectsHandler::configChanged`) | absent in 6.3–6.5; present 6.6 → 6.8. On older versions a script must call `loadEffect`/`unloadEffect` itself (harmless to do on newer ones too). |
| Effect ids without prefix (`scale`, …) | already `"Id": "scale"` in 6.0; unchanged through 6.8. |
| `[Effect-blur] Saturation` | absent in 6.4–6.5; present 6.6 → 6.8. |
| Breeze `[Common] RoundedCorners` | since 6.5. |
| Breeze `[Common] OutlineEnabled` (bool) replacing `OutlineIntensity` (enum) | `OutlineIntensity` through 6.5; `OutlineEnabled` from 6.6. |
| `kdeglobals [KDE] DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel`, `AutomaticLookAndFeel…` | absent in 6.4; present 6.5 → 6.8. |
| `libklookandfeel` (manager as a library) | absent in 6.4; present 6.5 → 6.8 (earlier: `kcms/lookandfeel/lookandfeelmanager.cpp`). Writes `kdedefaults/package` in all of 6.5–6.8. |
| `plasma-apply-lookandfeel --resetLayout`, `--keep-auto`; scripting `ConfigFile`; D-Bus `dumpCurrentLayoutJS` | present in 6.5, 6.6, 6.7, 6.8. |
| Panel scripting property `floatingApplets` | absent in 6.5–6.6; present 6.7 → 6.8 (guard with `"floatingApplets" in panel`). |
| X11 session file (`login-sessions/plasmax11.desktop.cmake`) | present through 6.7; gone in 6.8. |
| `kscreenctl` | absent in 6.6–6.7; new in 6.8. |
| Plasma Login Manager repository branches | `Plasma/6.6`, `6.7`, `6.8` exist; no `Plasma/6.5`. |

A Tier 1 key table that is identical across versions therefore starts at **Plasma 6.6**.

### 2.1 Animation

System Settings page: **Animations** (module id `kcm_animations`, new code dated 2025;
kwin/src/kcms/animations). It shows "Global animation speed:" (slider, "Slow" … "Instant"), a
"Desktop animations" group with six combo boxes, check boxes for popup/login/logout animations and
a "More effects settings:" link to Desktop Effects. kwin/src/kcms/animations/ui/main.qml:37-193 [source]

| Setting | UI label (6.8) | File | Group | Key | Values / default | Live | Notes |
|---|---|---|---|---|---|---|---|
| Global animation speed | Animations → "Global animation speed:" (also on Quick Settings) | kdeglobals | KDE | `AnimationDurationFactor` | Double ≥ 0, default `1`. It is a *duration multiplier*: the slider offers 4, 2, 1.5, 1, 0.75, 0.5, 0 (main.qml:44-52). `0` = "Instant" = animations off. | **N** — KWin watches it (kwin/src/options.cpp:90-93), so do Kirigami/QtQuick units (libplasma/.../units.cpp:23, qqc2-desktop-style/.../animationspeedprovider.cpp:41), Breeze widget style (breeze/kstyle/breezestyle.cpp:2079-2083) and kde-gtk-config (kded/gtkconfig.cpp:391). The page additionally broadcasts `notifyChange(3 /*SettingsChanged*/, 0)` (kwin/src/kcms/animations/kcm.cpp:131-139). | Every KWin effect duration goes through `animationTime()` = default × factor (kwin/src/effect/effect.cpp:437-451). GTK apps cannot scale durations; they only get animations on/off. Any value is accepted by the config even if the slider cannot show it (e.g. `0.8`): the slider then snaps to the nearest lower stop. |
| Reduced motion | same slider at "Instant" | kdeglobals | KDE | `AnimationDurationFactor=0` | — | N | There is no separate reduced-motion switch. Factor 0 is reported to Qt ≥ 6.12 apps as `Qt::MotionPreference::ReducedMotion` (plasma-integration/qt6/src/platformtheme/khintssettings.cpp:489-494) and to GTK as `gtk-enable-animations=false` (kde-gtk-config/kded/gtkconfig.cpp:323-325). [source] |
| Window open/close | "Window open/close:" | kwinrc | Plugins | `scaleEnabled` (default **true**), `fadeEnabled` (false), `glideEnabled` (false) | exclusive group `toplevel-open-close-animation`: enable exactly one, disable the others | **N** on 6.6+ — KWin watches `[Plugins]` and loads/unloads the named effects immediately (kwin/src/effect/effecthandler.cpp:1564-1600); on 6.4–6.5 call `loadEffect`/`unloadEffect` | "None" in the combo = all three false. |
| …Scale parameters | Configure… | kwinrc | Effect-scale | `Duration` (ms, 0 = default), `InScale` (0.8), `OutScale` (0.8) | | **E** = D-Bus `org.kde.kwin.Effects.reconfigureEffect scale` on `/Effects` (a plain KWin `reconfigure` does not make effects re-read their parameters; the effect config dialogs call `reconfigureEffect` themselves, e.g. kwin/src/plugins/blur/blur_config.cpp:40) | kwin/src/plugins/scale/package/contents/config/main.xml |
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
| Overview | Desktop Effects → Overview; Screen Edges | kwinrc | Plugins / Effect-overview | `overviewEnabled` (true); `IgnoreMinimized` (false), `FilterWindows` (true), `OrganizedGrid` (true), `BorderActivate` (default top-left corner), `GridBorderActivate` (none) | | N for enable; E (`reconfigureEffect overview`) for parameters | kwin/src/plugins/overview/overviewconfig.kcfg. No speed key of its own: follows the global factor. |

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
| Scale | "Scale:" slider | same JSON | `kscreen-doctor output.<name>.scale.<factor>` (accepts `1.5` or `1,5`; doctor.cpp:243-256) or the newer `kscreenctl <output> set-scale <percent>` (kscreen/kscreenctl/command/output/set-scale.cpp; 50 %–1000 %) | | T | See 2.5. |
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
| Blur | Desktop Effects → Blur → Configure: "Blur strength:" (1–15), "Noise strength:" (0–14), "Saturation:" (100–500) (kwin/src/plugins/blur/blur_config.ui) | kwinrc | Plugins; Effect-blur | `blurEnabled` (true); `BlurStrength` (15), `NoiseStrength` (5), `Saturation` (150) (blur.kcfg) | Int | N for enable; E (`reconfigureEffect blur`) for values | Blur only shows where a surface asks for it (panels, popups, Konsole with blur on, translucent Plasma Style). Cosmetic, low risk. |
| Background contrast | — | — | — | — | does not exist in 6.8 | — | see the table of changed assumptions at the top of section 2 |
| Translucency | Desktop Effects → Translucency (off by default) | kwinrc | Plugins; Effect-translucency | `translucencyEnabled`; `MoveResize` (80), `Dialogs` (100), `Inactive` (100), `ComboboxPopups` (100), `Menus` (100), `ExcludeFullScreen`, `IndividualMenuConfig`, `DropdownMenus`, `PopupMenus`, `TornOffMenus` | percent opacity | N / E | Readability cost; not recommended as a default. |
| Dim inactive | Desktop Effects → Dim Inactive (off) | kwinrc | Plugins; Effect-diminactive | `diminactiveEnabled`; `Strength` (25), `DimPanels` (false), `DimDesktop` (false), `DimKeepAbove` (false), `DimByGroup` (true), `DimFullScreen` (true) | | N / E | |
| Wobbly windows, magic lamp, etc. | Desktop Effects | kwinrc | Plugins; Effect-wobblywindows … | `wobblywindowsEnabled` (false) … | | N | off by default; keep off for a "clean" theme |
| Window decoration plugin and theme | Colors & Themes → Window Decorations | kwinrc | org.kde.kdecoration2 | `library` (`org.kde.breeze`), `theme` (`Breeze`); Aurorae SVG themes use `theme=__aurorae__svg__<Name>` with `library=org.kde.kwin.aurorae` (plugin v1) or `org.kde.kwin.aurorae.v2` (aurorae/v1/CMakeLists.txt:9, v2/CMakeLists.txt:6; which one the 6.8 settings page writes: see `09-style-colors-decorations.md`). Note the kwinrc group keeps the name `org.kde.kdecoration2` although the plugin namespace is `org.kde.kdecoration3` | | R (the page sends the `reloadConfig` signal: kwin/src/kcms/decoration/kcm.cpp:132-135) | Global Theme can set this (section 1.3). |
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
| Screen edges / hot corners | Screen Edges | kwinrc | ElectricBorders; Effect-overview; Effect-windowview; TabBox; Script-* | `[ElectricBorders] Top…TopLeft` (None); `[Effect-overview] BorderActivate` (default **top-left**; value is the numeric edge id), `GridBorderActivate`; `[Effect-windowview] BorderActivate`, `BorderActivateAll`, `BorderActivateClass`; `[TabBox] BorderActivate`; `[Windows] ElectricBorderDelay` (75 ms), `ElectricBorderCooldown` (350 ms), `ElectricBorders` (0); `[EdgeBarrier] EdgeBarrier` (100), `CornerBarrier` (true) | | R (`Options::configChanged` → `ScreenEdges::reconfigure`, kwin/src/workspace.cpp:201; only `[ScreenEdges] TouchTarget` is watched directly, kwin/src/screenedge.cpp:757-765); effect-owned edges need E | Hot corners are muscle memory. Do not change from a theme. |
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

### 2.4 Plasma shell: panels, widgets, notifications, KRunner, accent colour

**Where the shell keeps its state.** Two files, both owned and continuously rewritten by the
running `plasmashell` process:

| File | Contents | Structure |
|---|---|---|
| `~/.config/plasma-org.kde.plasma.desktop-appletsrc` | Every containment (one per desktop per screen per activity, one per panel, one for the system tray) and every widget inside it, with each widget's settings and each desktop's wallpaper. | `[Containments][<id>]` keys `plugin` (`org.kde.panel` for panels; `org.kde.plasma.folder` or `org.kde.desktopcontainment` for desktops), `location` (3 top, 4 bottom, 5 left, 6 right — libplasma/src/plasma/plasma.h:89-97), `formfactor` (2 horizontal, 3 vertical), `lastScreen`, `activityId`, `wallpaperplugin`, `immutability` (libplasma/src/plasma/containment.cpp:160-170, 225-232). Widgets: `[Containments][<id>][Applets][<id>]` with `plugin`, `immutability`; their settings under `…[Configuration][<Group>]` (libplasma/src/plasma/applet.cpp:117-126). Panel widget order: `[Containments][<id>][General] AppletOrder`. Wallpaper: `[Containments][<id>][Wallpaper][org.kde.image][General] Image`, `FillMode`. [source] |
| `~/.config/plasmashellrc` | Panel geometry and behaviour, keyed by the panel's containment id. | `[PlasmaViews][Panel <id>]` keys `alignment`, `floating`, `floatingApplets`, `panelVisibility`, `panelOpacity`, `panelLengthMode`; `[PlasmaViews][Panel <id>][Defaults] thickness`; and **resolution-dependent** sub-groups `[PlasmaViews][Panel <id>][Horizontal<screen-width>]` / `[Vertical<screen-height>]` holding `maxLength`, `minLength`, `offset` (plasma-workspace/shell/panelview.cpp:144-199, 215-512, 829-861). [source] |

Ids are integers allocated at creation time; they differ on every machine. **Neither file can be
edited by key name from outside**: the ids are unknown, plasmashell caches everything in memory and
rewrites the files, and there is no KConfig notify path for them. The supported interface is the
Plasma scripting API (JavaScript), reached through D-Bus `evaluateScript` (section 3.3).

**Everything configurable on a panel in 6.8** (edit mode → "Panel Settings";
plasma-desktop/desktoppackage/contents/configuration/PanelConfiguration.qml:99-733):

| Property | UI (6.8 wording) | Scripting API (`panel.<x>`) | Stored as | Values / default |
|---|---|---|---|---|
| Screen edge | "Position": Top / Right / Left / Bottom, "Set Position…" | `location` = `"top" "bottom" "left" "right"` (also `"floating"`, `"desktop"`, `"fullscreen"`) | appletsrc `location` | bottom on a fresh layout (first free edge) |
| Thickness | "Panel Height:" / "Panel Width:" spin box | `height` (px) | plasmashellrc `[Defaults] thickness` | default layout uses `2 * ceil(gridUnit * 2.5 / 2)`, i.e. it is derived from font metrics, not a fixed pixel count (plasma-desktop/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js) |
| Length mode | "Width"/"Height": "Fill width" / "Fit content" / "Custom" | `lengthMode` = `"fill" "fit" "custom"` | `panelLengthMode` 0/1/2 | fill |
| Length limits | drag handles in Custom mode | `minimumLength`, `maximumLength`, `length`, `offset` (px) | per-resolution group | the default layout caps length at a 21:9 aspect on ultrawide screens and centres the panel |
| Alignment | "Alignment": Left / Center / Right (Top/Center/Bottom for vertical) | `alignment` = `"left" "center" "right"` | `alignment` (Qt::Alignment int) | left |
| Visibility | "Visibility": "Always visible" / "Auto hide" / "Dodge windows" / "Windows go below" | `hiding` = `"none" "autohide" "dodgewindows" "windowsgobelow"` | `panelVisibility` 0–3 | none |
| Opacity | "Opacity": "Adaptive" / "Opaque" / "Translucent" (disabled with "The current Plasma style does not support opacity options." when the Plasma Style lacks the assets) | `opacity` = `"adaptive" "opaque" "translucent"` | `panelOpacity` 0/1/2 | adaptive |
| Floating | "Floating": "Disabled" / "Applets only" / "Panel and applets" | `floating` (bool), `floatingApplets` (bool; scripting property only since 6.7) | `floating`, `floatingApplets` (0/1) | floating = **true** (`PanelView::defaultFloating()`, panelview.cpp:134-137), floatingApplets = false |
| Screen | drag in edit mode | `screen` (index) | appletsrc `lastScreen` | |
| Widgets | "Add New": "Spacer", "Margins Separator", "Widgets…" | `addWidget("<plugin id>")`, `widgets()`, `widgetById()`, `widget.index`, `widget.remove()` | appletsrc | |
| Widget settings | each widget's own dialog | `widget.currentConfigGroup = ["General"]; widget.writeConfig(key, value)` | appletsrc | |
| Lock | — | `locked`, global `locked` | `immutability` | |

Scripting property names and accepted strings are from plasma-workspace/shell/scripting/panel.h:22-47
and panel.cpp:37-57, 145-198, 312-330, 388-406 [source]; the official description is
develop-kde-org/content/docs/plasma/scripting/api.md [docs].

There is no "spacing between widgets" property on the panel itself in 6.8. Spacing is per widget:
Icons-only Task Manager `iconSpacing` (default 1) and System Tray `iconSpacing` (default 2), plus
the "Margins Separator" and "Spacer" pseudo-widgets. [source: applet `main.xml` files below]

**Widgets a full overhaul would touch** (all keys live in appletsrc under the widget's
`[Configuration]` group; defaults from each applet's `main.xml` in 6.8):

| What | Plugin id | Notable keys (group → key = default) |
|---|---|---|
| Launcher choice | `org.kde.plasma.kickoff` (Application Launcher, default) or `org.kde.plasma.kicker` (Application Menu); both declare `X-Plasma-Provides: org.kde.plasma.launchermenu`, which is what makes them interchangeable through "Show Alternatives…". In a script: remove one, `addWidget` the other. (No `kickerdash` applet exists in the 6.8 plasma-desktop tree.) | kickoff General → `icon=start-here-kde-symbolic`, `menuLabel=`, `favoritesDisplay=0`, `applicationsDisplay=1`, `compactMode=false`, `primaryActions=0`, `showActionButtonCaptions=true`, `favorites=…` |
| Task manager vs icons-only | `org.kde.plasma.icontasks` (default) vs `org.kde.plasma.taskmanager`; same config schema | General → `launchers=applications:systemsettings.desktop,applications:org.kde.discover.desktop,preferred://filemanager,preferred://browser` (pinned apps), `groupingStrategy=1`, `showOnlyCurrentDesktop=true`, `iconSpacing=1`, `fill=true`, `maxStripes=1`, `middleClickAction=2`, `wheelEnabled=0`, `indicateAudioStreams=true` |
| System tray | `org.kde.plasma.systemtray` (a widget that hosts other widgets; in 6.8 its items are stored inside its own group, the older separate tray containment referenced by `SystrayContainmentId` is migrated away at start-up — plasma-workspace/applets/systemtray/systemtray.cpp:175-227) | General → `extraItems`, `hiddenItems`, `shownItems`, `showAllItems=false`, `scaleIconsToFit=false`, `iconSpacing=2` |
| Clock | `org.kde.plasma.digitalclock` | Appearance → `showDate=true`, `dateFormat=shortDate`, `customDateFormat=ddd d`, `use24hFormat=1` (0 = 12 h, 1 = region default, 2 = 24 h), `showSeconds=1` (tooltip only), `dateDisplayFormat=0` (Adaptive / BesideTime / BelowTime), `autoFontAndSize=true`, `fontFamily=`, `showWeekNumbers=false` |
| Desktop icons | containment `org.kde.plasma.folder` (Folder View desktop) or `org.kde.desktopcontainment` | General → `iconSize=3`, `labelWidth=1`, `textLines=2`, `arrangement=0`, `alignment=0`, `sortMode=0`, `previews=true`, `toolTips=false`, `url=desktop:/` |
| Pager, show desktop, margins separator | `org.kde.plasma.pager`, `org.kde.plasma.showdesktop`, `org.kde.plasma.marginsseparator` | part of the 6.8 default panel (layout.js) |

The 6.8 default panel, for reference (layout.js, same path as above): kickoff, pager, icontasks,
marginsseparator, [kimpanel for CJK/Indic locales], systemtray, digitalclock, showdesktop. [source]

**Shell-level settings that are ordinary KConfig keys:**

| Setting | UI (6.8) | File | Group | Key | Values / default | Live | Notes |
|---|---|---|---|---|---|---|---|
| Notification popup position | Notifications → "Location:" ("Near notification icon" or "Choose…") | plasmanotifyrc | Notifications | `PopupPosition` | CloseToWidget (default), TopLeft, TopCenter, TopRight, BottomLeft, BottomCenter, BottomRight | N [unverified that the popup server watches it; the page writes through KConfigXT] | plasma-workspace/libnotificationmanager/kcfg/notificationsettings.kcfg |
| Notification timeout | "Hide after:" | plasmanotifyrc | Notifications | `PopupTimeout` | ms, default 5000; `ShowPopupTimeout` (true) = "Show timeout indicator" | N | |
| Low-priority / critical behaviour | same page | plasmanotifyrc | Notifications | `LowPriorityPopups` (true), `LowPriorityHistory` (false), `CriticalInDndMode` (true) | | N | |
| Do not disturb rules | same page | plasmanotifyrc | DoNotDisturb | `WhenScreensMirrored`, `WhenScreenSharing`, `WhenFullscreen` (all true), `NotificationSoundsMuted` (false) | | N | |
| Job progress popups, badges | same page | plasmanotifyrc | Jobs; Badges | `InNotifications` (true), `PermanentPopups` (true); `InTaskManager` (true) | | N | |
| On-screen displays | General Behavior → "Allow Plasma to show: OSD popups for status changes" | plasmarc | OSD | `Enabled` (true), `kbdLayoutChangedEnabled` (true) | | N | plasma-desktop/kcms/workspaceoptions/workspaceoptions_plasmasettings.kcfg. OSD *position and look* are not configurable; they come from the shell package / Plasma Style. |
| Tooltips | "Allow Plasma to show: Panel and widget tooltips" | plasmarc | PlasmaToolTips | `Delay` | Double, default 0.7 (s); a negative value disables tooltips [unverified: exact value the check box writes] | N | |
| KRunner position | Search → Plasma Search → "Position on screen:" Top / Center | krunnerrc | General | `FreeFloating` | Bool, default false (= top) | N [unverified] or next KRunner start | plasma-desktop/kcms/runners/krunner/krunnersettingsbase.kcfg |
| KRunner history / retain | same page | krunnerrc | General | `historyBehavior` = Disabled, ImmediateCompletion, **CompletionSuggestion**; `RetainPriorSearch` (true) | | N | |
| Accent colour | Colors & Themes → Colors → combo: "Accent color from color scheme" / "Accent color from wallpaper" / "Custom accent color" (plasma-workspace/kcms/colors/ui/AccentColorUI.qml:27-29) | kdeglobals | General | `AccentColor` (unset = from scheme), `LastUsedCustomAccentColor`, `accentColorFromWallpaper` (Bool, false) | colour | T: `plasma-apply-colorscheme --accent-color <name or #hex>` (rewrites the derived colours and broadcasts); from-wallpaper has no CLI | plasma-workspace/kcms/colors/colorssettings.kcfg. `--accent-color` also sets `accentColorFromWallpaper=false` (plasma-apply-colorscheme.cpp:146-153). |
| Tint, accent-coloured title bar, frame contrast | Colors → edit scheme → Options | the `.colors` file, copied into kdeglobals on apply | General; KDE | `TintFactor` (absent = no tint; default strength 0.15), `TitlebarIsAccentColored` (false); `[KDE] contrast` (0–10, default 7), `frameContrast` (0.0–1.0) | | T: re-apply the scheme | These are **properties of the colour scheme file**, so a Bezel `.colors` file carries them declaratively (plasma-workspace/kcms/colors/colorsapplicator.cpp:153-155, 314-318; kcolorscheme/src/kcolorscheme.cpp:526-538). See `09-style-colors-decorations.md`. |
| Desktop wallpaper | Desktop → Wallpaper | appletsrc | see above | `Image`, `FillMode` | FillMode: 0 stretch, 1 fit, 2 crop, 6 pad (plasma-apply-wallpaperimage.cpp:41-46) | T: `plasma-apply-wallpaperimage [--fill-mode …] <file or package dir>` — applies to **all** desktops | |
| Launch feedback | Cursors → "Configure Launch Feedback…" | klaunchrc | BusyCursorSettings; FeedbackStyle | `Bouncing` (true), `Blinking` (false), `Timeout` (5); `BusyCursor` (true), `TaskbarButton` (true) | | N (kwin/src/plugins/startupfeedback/startupfeedback.cpp:65-72) | |

### 2.5 Application level

| Setting | UI (6.8) | File | Group | Key | Values / default | Live | Notes |
|---|---|---|---|---|---|---|---|
| Breeze widget style options | Application Style → Breeze → edit | breezerc | Style | `TabBarDrawCenteredTabs` (false), `ToolBarDrawItemSeparator` (true), `ViewDrawFocusIndicator` (true), `SliderDrawTickMarks` (true), `ViewDrawTreeBranchLines` (true), `ViewInvertSortIndicator` (true), `DockWidgetDrawFrame` (false), `SidePanelDrawFrame` (false), `MenuItemDrawStrongFocus` (true), `MenuOpacity` (100), `MnemonicsMode` = MN_NEVER / **MN_AUTO** / MN_ALWAYS, `ScrollBarAddLineButtons` (0), `ScrollBarSubLineButtons` (0), `WindowDragMode` = WD_NONE / **WD_MINIMAL** / WD_FULL, `SplitterProxyEnabled` (true), `SplitterProxyWidth` (12), `AnimationsEnabled` (true), `AnimationsDuration` (100), `ProgressBarAnimated` (true), `ProgressBarBusyStepDuration` (800), `StackedWidgetTransitionsEnabled` (false) | | signal `/BreezeStyle org.kde.Breeze.Style.reparseConfiguration` (breeze/kstyle/breezestyle.cpp:279-288) | Full list from breeze/kstyle/breeze.kcfg [source]. `MenuOpacity` < 100 gives translucent (blurred) menus in Qt Widgets apps — the only "glass" knob Breeze has. Corner radius and spacing are compile-time constants (breeze/kstyle/breezemetrics.h), not keys. |
| Widget style, Union | Application Style | kdeglobals | KDE | `widgetStyle` (Breeze), `unionStyle` (breeze) | | G | plasma-workspace/kcms/style/stylesettings.kcfg. `unionStyle` selects the style definition for the newer Union engine; see `09-…md`. |
| Icons in buttons/menus, toolbar text | Application Style | kdeglobals | KDE; Toolbar style | `ShowIconsOnPushButtons` (true), `ShowIconsInMenuItems` (true); `ToolButtonStyle` (TextBesideIcon), `ToolButtonStyleOtherToolbars` (TextBesideIcon) | | G | |
| Single vs double click | General Behavior → "Clicking files or folders:" "Selects them" / "Opens them" | kdeglobals | KDE | `SingleClick` | Bool, default **false** (double-click opens) | G `notifyChange(3, 0 /*SETTINGS_MOUSE*/)` | **Muscle memory. Never change from a theme.** plasma-desktop/kcms/workspaceoptions/workspaceoptions_kdeglobalssettings.kcfg |
| Smooth scrolling, double-click interval, scrollbar click | General Behavior | kdeglobals | KDE | `SmoothScroll` (true), `DoubleClickInterval` (400 ms, 100–2000), `ScrollbarLeftClickNavigatesByPage` (false) | | G | |
| Fonts | Text & Fonts → Fonts: "General:", "Fixed width:", "Small:", "Toolbar:", "Menu:", "Window title:" | kdeglobals | General; WM | `font`, `fixed`, `smallestReadableFont`, `toolBarFont`, `menuFont`; `[WM] activeFont` | QFont strings, e.g. `Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1` | signal `org.kde.KDEPlatformTheme.refreshFonts` on `/KDEPlatformTheme` + `notifyChange(1 /*FontChanged*/)` | Settable by the Global Theme. A theme may only reference fonts that are installed; an unknown family silently falls back. |
| Anti-aliasing, sub-pixel, hinting | Fonts: "Anti-Aliasing: Enable", "Sub-pixel rendering:", "Hinting:" | kdeglobals **and** the user's fontconfig file (`~/.config/fontconfig/fonts.conf`) | General | `XftAntialias`, `XftSubPixel` (default rgb), `XftHintStyle` (default hintslight) | | next app start; GTK via kde-gtk-config | plasma-workspace/kcms/fonts/fontsaasettings.cpp:37-45, 146-190. Writes XML into fonts.conf through `KXftConfig`; not scriptable with kwriteconfig alone. Panel-type specific (OLED/rotated panels differ). Leave alone. |
| Forced font DPI | — | — | — | — | removed (see the table at the top of section 2) | — | On Wayland, size is governed by per-output scale. |
| Display scale | Display Configuration → "Scale:" | kwinoutputconfig.json | per output | — | 50 %–300 % in the slider (kscreen/kcm/ui/OutputPanel.qml:113-114) | T `kscreen-doctor output.<name>.scale.<f>` | Per-display and per-eyesight. Framework panels have known good factors (see `02-framework-hardware-targets.md`); KWin already picks a default scale from the EDID physical size. Do not automate; at most *suggest* a value in the README. |
| Cursor theme and size | Colors & Themes → Cursors | kcminputrc | Mouse | `cursorTheme` (default `default` in the schema; Breeze Global Theme sets `breeze_cursors`), `cursorSize` (24) | | T `plasma-apply-cursortheme [--size N] <theme>` | Theme is settable by the Global Theme; **size is not**. |
| Touchpad | Mouse & Touchpad → Touchpad | kcminputrc | `[Libinput][<vendor id>][<product id>][<device name>]` per device; `[Libinput][Defaults][Touchpad]` as the fallback for every touchpad (kwin/src/backends/libinput/connection.cpp:718-736) | `TapToClick`, `TapAndDrag`, `TapDragLock`, `NaturalScroll`, `ScrollMethod`, `ScrollFactor`, `PointerAcceleration`, `PointerAccelerationProfile`, `ClickMethod`, `DisableWhileTyping`, `MiddleButtonEmulation`, `LmrTapButtonMap`, `DisableEventsOnExternalMouse`, `LeftHanded`, `Enabled` (kwin/src/backends/libinput/device.cpp) | | N for the per-device group (kwin/src/input.cpp:2976-2977) [partly verified: watcher exists; which groups re-apply live not traced] | The `Defaults/Touchpad` group is the clean way for a *vendor image* to ship "tap to click on"; for a per-user theme it is still a behavioural change. Tier 2 at most. |
| Touchpad gestures | none | — | — | — | hard-coded in KWin: 3- and 4-finger horizontal swipes switch desktops, vertical swipes and pinches drive Overview / grid (kwin/src/virtualdesktops.cpp:811-821; kwin/src/effect/effecttogglablestate.cpp:212-219) | — | Not configurable in stock 6.8; only third-party KWin scripts/effects can add gestures. |
| Dolphin view defaults | Dolphin → Configure → View | dolphinrc; and `~/.local/share/dolphin/view_properties/global/.directory` | `[General]`; `[IconsMode]`, `[DetailsMode]`, `[CompactMode]`; `.directory` → `[Dolphin]` | `GlobalViewProps` (true), `ShowFullPath` (false), `ShowStatusBar`, `ShowZoomSlider` (false), `RememberOpenedTabs` (true); `IconSize`, `PreviewSize`, `MaximumTextLines` (3); `.directory`: `ViewMode`, `PreviewsShown` (true), `SortRole` (text), `SortFoldersFirst` (true), `HiddenFilesShown` (false) | | next Dolphin start | Dolphin `master` kcfg files (invent.kde.org/system/dolphin, src/settings/*.kcfg) [source, KDE Gear not Plasma]. Application preference; out of scope for a theme. |
| Konsole profile and colours | Konsole → Settings → Manage Profiles | konsolerc; `~/.local/share/konsole/<Name>.profile`; `~/.local/share/konsole/<Name>.colorscheme` | konsolerc `[Desktop Entry]`; profile `[Appearance]`; scheme `[General]` | `DefaultProfile=<Name>.profile`; `ColorScheme=<SchemeName>` (default Breeze), `Font=`; scheme `Opacity` (1.0), `Blur` (false) plus colour groups | | next Konsole window | konsole/src/profile/ProfileManager.cpp:62-73, Profile.cpp:95, colorscheme/ColorScheme.cpp:456-457 [source, Konsole master]. Shipping `Bezel Dark.colorscheme` / `Bezel Light.colorscheme` files is pure data and safe. **Changing `DefaultProfile` replaces the user's terminal profile choice** — opt-in only. |
| Kate / KWrite editor theme | Configure → Appearance → Color Themes | katerc (KWrite: kwriterc; other embedders: katepartrc) [file names unverified] | KTextEditor Renderer | `Auto Color Theme Selection` (true), `Color Theme`, `Text Font` | | next start | ktexteditor master src/utils/kateconfig.cpp:695, 746-748 [source]. With automatic selection on (default) the editor already follows the light/dark colour scheme. Custom themes are JSON files in `~/.local/share/org.kde.syntax-highlighting/themes/` [unverified path]. Nothing to automate. |
| GTK applications | Application Style → "Configure GNOME/GTK Application Style…" | `~/.config/gtk-3.0/settings.ini`, `gtk-4.0/`, `gtkrc-2.0`, xsettingsd, GSettings — all written by the `gtkconfig` kded module from KDE settings | — | colours, fonts, icons, cursor, animations on/off, button order | | automatic | Follows kdeglobals changes by itself (kde-gtk-config/kded/gtkconfig.cpp). Do not write GTK files directly. |

### 2.6 Session and system

| Setting | UI (6.8) | File | Group | Key | Values / default | Live | Needs root? | Notes |
|---|---|---|---|---|---|---|---|---|
| Splash screen | Colors & Themes → Splash Screen | ksplashrc | KSplash | `Theme` (`org.kde.breeze.desktop`), `Engine` (`KSplashQML`, or `none` with `Theme=None`) | | L | no | Settable by the Global Theme (it writes the package's own splash if it has one). plasma-desktop/kcms/ksplash/splashscreensettings.kcfg |
| Lock behaviour | Screen Locking | kscreenlockerrc | Daemon | `Autolock` (true), `Timeout` (5 min), `LockGrace` (5 s), `LockOnResume` (true), `LockOnStart` (false), `RequirePassword` (true) | | kscreenlocker re-reads on its D-Bus `configure` call [unverified] | no | **Security settings. Never change from a theme.** kscreenlocker/settings/kscreenlockersettings.kcfg |
| Lock screen appearance | Screen Locking → "Configure Appearance…" | kscreenlockerrc | `[Greeter]`; `[Greeter][Wallpaper][<plugin>][General]`; `[Greeter][LnF][General]` | `WallpaperPlugin` (`org.kde.image`); `Image`, `FillMode`; `alwaysShowClock` (true), `hideClockWhenIdle` (false), `showMediaControls` (true) | | next lock | no | kscreenlocker/settings/wallpaper_integration.cpp:54, shell_integration.cpp:51; plasma-desktop/desktoppackage/contents/lockscreen/config.xml. `plasma-apply-wallpaperimage` does **not** touch this; it needs a nested `kwriteconfig6` (section 3.1). |
| Session restore, logout confirmation | Session → Desktop Session | ksmserverrc | General | `loginMode` = **restorePreviousLogout**, restoreSavedSession, emptySession; `confirmLogout` (true); `shutdownType` (0) | | L | no | behavioural |
| Login screen (SDDM) | Colors & Themes → Login Screen (SDDM) | `/etc/sddm.conf.d/kde_settings.conf` | Theme; Autologin; Users | `Current`, … | | next greeter start | **yes** (KAuth helper; sddm-kcm/src/sddmkcm.cpp:135-139) | Themes must be in `/usr/share/sddm/themes`. |
| Login screen (Plasma Login Manager) | Login Screen page with "Apply Plasma Settings…" and "Configure Appearance…" | `/etc/plasmalogin.conf`, distro defaults in `/usr/lib/plasmalogin/defaults.conf` (plasma-login-manager/README.md; src/frontend/settings/CMakeLists.txt:1-4) | | | | | **yes** | Exists in the Plasma/6.8 branch as an SDDM fork with a Plasma-based greeter. "Apply Plasma Settings" copies language, keyboard layouts, screen arrangement/scale, NumLock, fonts, colour scheme, cursor theme and size, and Plasma theme to the login screen, with the warning "theme and font files must be installed globally to be reflected on the Plasma login screen" (src/frontend/kcm/ui/main.qml:64-67). Which display manager a distribution ships in 6.8 varies. [source] |
| Boot splash (Plymouth) | Boot Splash Screen | `/etc/plymouth/plymouthd.conf` + initramfs rebuild | | | | reboot | **yes** | plymouth-kcm. Not available on image-based systems without rebuilding the image/initramfs. |
| Power profile | battery widget; Power Management | power-profiles-daemon (or tuned-ppd) system service; PowerDevil remembers a per-state choice in powerdevilrc | `[AC]` / `[Battery]` / `[LowBattery]` → `[Performance]` [group nesting unverified] | `PowerProfile` (empty = leave unchanged) | `power-saver`, `balanced`, `performance` | D-Bus `org.kde.Solid.PowerManagement.Actions.PowerProfile.setProfile` (powerdevil daemon/actions/bundled/…PowerProfile.xml) or `powerprofilesctl set …` | no (polkit allows active local users) | Hardware/thermal policy, and Framework ships its own firmware behaviour. Not a theme matter. |
| Screen dim / off / suspend timers, lid and power button actions | Power Management | powerdevilrc | per power state → `[Display]`, `[SuspendAndShutdown]` | `DimDisplayWhenIdle`, `DimDisplayIdleTimeoutSec`, `TurnOffDisplayWhenIdle`, `TurnOffDisplayIdleTimeoutSec`, `AutoSuspendAction`, `AutoSuspendIdleTimeoutSec`, `LidAction`, `PowerButtonAction`, `SleepMode` | | powerdevil `reparseConfiguration`/`refreshStatus` on D-Bus [unverified] | no | powerdevil (Plasma/6.8) PowerDevilProfileSettings.kcfg [source]. Never change from a theme. |

## 3. Tooling for applying settings

All syntax below was read from the 6.8 sources, not from `--help` output of an installed system;
section "Open questions" lists what still needs a run on a real install (see `10-lab-notes.md`).

### 3.1 `kwriteconfig6` and `kreadconfig6` (KConfig, frameworks)

Source: kconfig/src/kreadconfig/kwriteconfig.cpp and kreadconfig.cpp [source].

```
kwriteconfig6 [--file <file>] [--group <g>]... --key <key> [--type <type>] [--notify] <value>
kwriteconfig6 [--file <file>] [--group <g>]... --key <key> --delete [--notify]
kreadconfig6  [--file <file>] [--group <g>]... --key <key> [--default <value>] [--type <type>]
kreadconfig6  [--file <file>] --dump | --dump-defaults [--include-globals]
```

| Aspect | Behaviour (with line reference in kwriteconfig.cpp unless noted) |
|---|---|
| `--file` | Bare name (`kwinrc`) resolves to `~/.config/kwinrc`. Default when omitted: `kdeglobals` (:59-63). An absolute path works for writing but disables `--notify` (section 1.2). |
| `--group` | Default group is `KDE` (:27-30). Repeat the option for nested groups: `--group Greeter --group Wallpaper --group org.kde.image --group General`. Use the literal `<default>` for keys outside any group. Empty group name → exit code 2 (:66-74). |
| `--type` | Only two types are special: `bool` (accepts `true`, `on`, `yes`, `1` as true; anything else is false) and `path` (stored with `$HOME` substitution via `writePathEntry`). **Everything else, including numbers and lists, is written as the literal string given** (:85-96). There is no `int`/`double` type; pass `0.75`, `1,2,3`, `255,0,0` as text. |
| `--delete` | Removes the key from the user's file, so the next layer (kdedefaults → /etc/xdg → compiled default) shows through (:83-84). This is the correct "undo" when the key did not exist before. |
| `--notify` | Sets `KConfig::Notify` on that one write (:81), which makes `sync()` emit `org.kde.kconfig.notify.ConfigChanged` on `/<file>` — only if the value actually changed and the file name is not absolute (section 1.2). It does **not** call any reload method; whether anything happens depends on the target having a `KConfigWatcher` for that file/group. |
| Immutability | If the file is not writable or the key is immutable (`[$i]` in a lower layer), nothing is written and the exit code is **2** (:77-79). An installer must check the exit code. |
| Globals | The file is opened with `KConfig::NoGlobals` (:60-63), so writes always land in the named file, never in kdeglobals by accident. |
| `kreadconfig6` | Reads through the cascade (so it returns the *effective* value, including kdedefaults and /etc/xdg when run inside a Plasma session). It cannot tell you whether the user's own file has the key; for backup purposes parse `~/.config/<file>` directly or compare with `--dump`. `--dump-defaults` prints what the value would be without the user's file (kreadconfig.cpp:96-99). |

Worked examples (each is reversible with the same command and the old value, or `--delete`):

```
# global animation speed: 25 % faster
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 0.75
# choose the Glide open/close animation (exclusive group: turn the others off)
kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled --type bool --notify false
kwriteconfig6 --file kwinrc --group Plugins --key glideEnabled --type bool --notify true
# lock screen wallpaper (nested groups)
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file:///home/u/.local/share/wallpapers/Bezel/"
```

### 3.2 The `plasma-apply-*` family

| Tool (package) | Syntax | What it writes | Live? | Source |
|---|---|---|---|---|
| `plasma-apply-lookandfeel` (plasma-workspace) | `-l`/`--list`; `-a`/`--apply <id or absolute package dir>`; `--resetLayout`; `-k`/`--keep-auto` | Sets `kdeglobals [KDE] LookAndFeelPackage`, then `KLookAndFeelManager::save()` (section 1.3). **By default only the Appearance subset** ("By default do not modify the layout, unless explicitly specified"); `--resetLayout` adds DesktopLayout + TitlebarLayout + WindowPlacement, i.e. wipes and rebuilds panels. Without `--keep-auto` it turns `AutomaticLookAndFeel` off. Exit 1 with "Unable to find the theme named …" if the package is not installed; components named inside `defaults` are not validated, except widget style and colour scheme (`10-lab-notes.md`, E2 [tested there]; klookandfeelmanager.cpp:191-199 for the style check). | yes | plasma-workspace/kcms/lookandfeel/tool/lnftool.cpp:40-113 |
| `plasma-apply-colorscheme` | `<scheme name>`; `-l`/`--list-schemes`; `-a`/`--accent-color <svg colour name or #hex>` | User layer: `kdeglobals [General] ColorScheme` + the whole scheme merged into kdeglobals; with `-a`: `AccentColor`, `LastUsedCustomAccentColor`, `accentColorFromWallpaper=false`. Starts the KWin "blend changes" cross-fade and broadcasts `PaletteChanged`. | yes | plasma-workspace/kcms/colors/plasma-apply-colorscheme.cpp:42-158 |
| `plasma-apply-desktoptheme` | `<theme id>`; `--list-themes` | User layer: `plasmarc [Theme] name` | yes | plasma-workspace/kcms/desktoptheme/plasma-apply-desktoptheme.cpp:35-38 |
| `plasma-apply-cursortheme` | `<theme id>`; `--list-themes`; `--size <n>` | User layer: `kcminputrc [Mouse] cursorTheme`, `cursorSize` | yes (new windows; some apps at next start) | plasma-workspace/kcms/cursortheme/plasma-apply-cursortheme.cpp:40-44 |
| `plasma-apply-wallpaperimage` | `<image file or wallpaper package dir>`; `-f`/`--fill-mode <stretch\|preserveAspectFit\|preserveAspectCrop\|pad>` | Runs a Plasma script over `desktops()` setting plugin `org.kde.image`, `Image`, and optionally `FillMode` — **every desktop on every screen**. Refuses file names containing a single quote. | yes | plasma-workspace/wallpapers/image/plasma-apply-wallpaperimage.cpp:29-110 |
| `kwin-applywindowdecoration` (kwin, in libexec; wrapped by `plasma-apply-aurorae` from the aurorae package) | `<theme name or path>`; `--list-themes` | `kwinrc [org.kde.kdecoration2] library`, `theme`; sends `reloadConfig` | yes | kwin/src/kcms/decoration/kwin-applywindowdecoration.cpp:35-99; aurorae/plasma-apply-aurorae.cmake |
| `plasma-changeicons` (plasma-workspace, in libexec) | `<icon theme id>` | `kdeglobals [Icons] Theme` + icon change broadcast | yes | plasma-workspace/kcms/icons/changeicons.cpp; CMakeLists.txt:46 |
| `kpackagetool6` (kpackage) | `-t`/`--type <type>` with `-i`/`--install <path>`, `-u`/`--upgrade <path>`, `-r`/`--remove <id>`, `-l`/`--list`, `-s`/`--show <id>`, `--list-types`, `-g`/`--global`, `-p`/`--packageroot <dir>` | Copies a package into `~/.local/share/<type root>/<id>/` (or the system root with `-g`, which needs write access there). Types relevant here: `Plasma/LookAndFeel`, `Plasma/Theme`, `Plasma/Wallpaper`, `Plasma/Applet`, `Plasma/LayoutTemplate`, `KWin/Script`, `KWin/Effect`, `KWin/WindowSwitcher`, `KWin/Decoration`. | n/a | kpackage/src/kpackagetool/options.h:8-91 |

An important distinction for reversibility: the individual `plasma-apply-colorscheme /
-desktoptheme / -cursortheme` tools write the **user layer** (`~/.config/<file>`), whereas
`plasma-apply-lookandfeel` writes the **kdedefaults layer** and clears the user layer for the
same keys. Use the latter to apply Bezel so that "choose another Global Theme" cleanly replaces
everything Bezel set.

### 3.3 Talking to `plasmashell`

D-Bus service `org.kde.plasmashell`, object `/PlasmaShell`, interface `org.kde.PlasmaShell`
(plasma-workspace/shell/dbus/org.kde.PlasmaShell.xml) [source]:

| Method | Use |
|---|---|
| `evaluateScript(s script) → s output` | Runs a Plasma desktop script (same API as layout scripts). Refused when called over D-Bus if widgets are system-locked ("Widgets are locked") or if the KIOSK action `plasma-desktop/scripting_console` is not authorised ("Administrative policies prevent script execution") (plasma-workspace/shell/shellcorona.cpp:1994-2005). Script errors come back as a D-Bus error (:2024-2026). |
| `dumpCurrentLayoutJS() → ay` | Returns the **whole current layout as a runnable script**: `var plasma = getApiVersion(1); var layout = {…}; plasma.loadSerializedLayout(layout);` containing every panel (location, height, lengths, alignment, floating, hiding, opacity, lengthMode, widgets with their config) and every desktop (wallpaper plugin, config, widgets) (shellcorona.cpp:442-677). A ready-made layout snapshot. |
| `loadLookAndFeelDefaultLayout(s packageId)` | What the Global Theme page calls. **Deletes every group in `plasma-org.kde.plasma.desktop-appletsrc`** ("get rid of old config"), unloads and reloads the shell with the package's layout script. No backup is taken. Does nothing if widgets are locked (shellcorona.cpp:678-704). |
| `setWallpaper(s plugin, a{sv} parameters, u screen)` / `wallpaper(u screen)` | Per-screen wallpaper set/get without JavaScript. |
| `immutable() → b`, `color() → u`, `toggleWidgetExplorer`, `activateLauncherMenu`, … | state queries and UI toggles |

```
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat file.js)"
# same thing without depending on the name of the Qt D-Bus tool:
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$(cat file.js)"
```
develop-kde-org/content/docs/plasma/scripting/_index.md:104-124 [docs]. The Qt tool is
`/usr/bin/qdbus6` on Arch (package `qt6-tools`, which also ships `/usr/lib/qt6/bin/qdbus`;
archlinux.org package file list); other distributions name it `qdbus-qt6` or `qdbus`
[unverified per distribution]. `busctl` (systemd), `dbus-send` and `gdbus` avoid the naming
problem; `busctl` and `gdbus` are the ones that print return values conveniently.

Example script (all names verified against plasma-workspace/shell/scripting/*.h):

```js
// Adjust the existing bottom/top panels instead of replacing the layout.
for (const p of panels()) {
    if (p.location !== "bottom" && p.location !== "top") continue;
    p.floating = true;            // bool
    p.lengthMode = "fill";        // "fill" | "fit" | "custom"
    p.hiding = "dodgewindows";    // "none" | "autohide" | "dodgewindows" | "windowsgobelow"
    p.opacity = "adaptive";       // "adaptive" | "opaque" | "translucent"
    p.height = 2 * Math.ceil(gridUnit * 2.5 / 2);
    for (const w of p.widgets("org.kde.plasma.digitalclock")) {
        w.currentConfigGroup = ["Appearance"];
        w.writeConfig("showDate", true);
        w.reloadConfig();
    }
}
```

Other entry points: `plasma-interactiveconsole` (GUI editor; options `--plasma` or `--kwin`,
plasma-workspace/interactiveconsole/main.cpp:19-30) — a debugging aid, not an automation tool.
Update scripts shipped in a *shell package's* `contents/updates/*.js` run once per user and are
recorded in `plasmashellrc [Updates] performed=` (docs, same file :71-89) — only available to
whoever owns the shell package (upstream or a distribution), not to a user-level theme.

**Restarting plasmashell.** The shell is a systemd user service in the default start-up path
(`plasma-plasmashell.service`, `ExecStart=plasmashell --no-respawn`, `Restart=on-failure`;
plasma-workspace/shell/plasma-plasmashell.service.in). systemd start-up is used unless
`startkderc [General] systemdBoot=false` or the units are missing (startplasma.cpp:608-629).

```
systemctl --user restart plasma-plasmashell.service      # systemd-managed session (default)
plasmashell --replace & disown                           # fallback (option defined in shell/main.cpp:149)
```
A restart is needed only for things the shell reads once: a Plasma Style that was *replaced on
disk under the same id* (SVG cache), new widget packages replacing loaded ones, or after restoring
the shell's config files from a backup. It is **not** needed for colour scheme, Plasma Style
switch, wallpaper, or panel properties set through the scripting API.

### 3.4 KWin and global notifications

```
qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure                       # re-read kwinrc
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect <id>        # returns bool
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect <id>
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.reconfigureEffect <id> # re-read [Effect-<id>]
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded <id>
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadedEffects          # property
qdbus6 org.kde.KWin /Plugins org.kde.KWin.Plugins.LoadPlugin <name>      # compiled KWin plugins
qdbus6 org.kde.KWin /KWin org.kde.KWin.supportInformation                # version, backend, effects: useful for bug reports
```
Interfaces: kwin/src/org.kde.KWin.xml, org.kde.kwin.Effects.xml, org.kde.KWin.Plugins.xml;
object paths registered in kwin/src/dbusinterface.cpp:46, 237, 300, 455 [source].

What `reconfigure` re-reads (kwin/src/workspace.cpp:1048-1078 and the `configChanged`
connections): all `Options` (focus, placement, snapping, borders, tearing …), window rules,
decoration plugin/theme/buttons/border size (workspace.cpp:166; decorations/settings.cpp:39),
KWin scripts enable state (scripting/scripting.cpp:672), task switcher (tabbox/tabbox.cpp:288),
screen edges (workspace.cpp:201). What it does **not** do: re-read effect parameters (use
`reconfigureEffect`), nor load/unload effects (that is driven by the `[Plugins]` notify watcher,
or `loadEffect`/`unloadEffect`). The Breeze decoration re-reads `breezerc` on reconfigure (it
connects to `DecorationSettings::reconfigured`, breeze/kdecoration/breezedecoration.cpp:227-229)
and also on *any* `KGlobalSettings.notifyChange` signal (breezedecoration.cpp:204-210). Breeze's
own settings dialog sends the KWin `reloadConfig` signal followed by the signal
`/BreezeDecoration org.kde.Breeze.Style.reparseConfiguration` (breeze/kdecoration/config/breezeconfigwidget.cpp:119-129);
the Breeze widget style listens for that signal and for `/BreezeStyle org.kde.Breeze.Style.reparseConfiguration`
(breeze/kstyle/breezestyle.cpp:279-288) to re-read `breezerc` in every running application. [source]

Plasma 6 equivalents of the old "global settings changed" notifications
(plasma-workspace/kcms/kcms-common_p.h:13-37; handler in
plasma-integration/qt6/src/platformtheme/khintssettings.cpp:235-301) [source]:

| Purpose | Signal (session bus, no destination) | Arguments |
|---|---|---|
| Palette / colour scheme changed | `/KGlobalSettings org.kde.KGlobalSettings.notifyChange` | `0, 0` |
| Fonts changed | same | `1, 0`; plus `/KDEPlatformTheme org.kde.KDEPlatformTheme.refreshFonts` (no args) |
| Widget style changed | same | `2, 0` |
| Settings changed | same | `3, <category>` — category 0 mouse (single click, double-click time), 4 Qt, 7 style |
| Icons changed | same | `4, <group>` |
| Cursor changed | same | `5, 0` |
| Toolbar style changed | same | `6, 0` |

```
dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:0 int32:0
```
On receipt the platform theme re-parses kdeglobals (khintssettings.cpp:235) and updates the
running application. These broadcasts are needed only when a script edits kdeglobals *by hand*;
the `plasma-apply-*` tools send them already.

### 3.5 Displays: `kscreen-doctor` and `kscreenctl`

`kscreen-doctor` (package libkscreen; libkscreen/src/doctor/main.cpp:31-108, doctor.cpp) [source]:

```
kscreen-doctor -o            # human-readable outputs; -j for JSON
kscreen-doctor output.eDP-1.scale.1.5 output.eDP-1.mode.2880x1920@120 output.eDP-1.vrrpolicy.automatic
```
Per-output settings: `enable`, `disable`, `mode.<id|WxH@Hz>`, `position.<x>,<y>`,
`scale.<factor>`, `rotation.<none|left|right|inverted|flipped…>` (alias `orientation`),
`overscan.<n>`, `vrrpolicy.<never|always|automatic>`, `rgbrange.<automatic|full|limited>`,
`priority.<n>`, `primary`, `hdr.<enable|disable>`, `wcg.<enable|disable>`, `brightness.<0-100>`,
`sdr-brightness.<100-1000>`, `iccprofile.<path>`, `mirror.<output|none>`,
`addCustomMode.<w>.<h>.<mHz>.<full|reduced>`; plus `--dpms <on|off|show>`. All settings given in
one invocation are applied atomically. `output.activeOutput.…` addresses the focused display.
Changes are persisted by KWin in `~/.config/kwinoutputconfig.json`.

`kscreenctl` is a newer command (source dated 2026) in the kscreen repository, present in the
Plasma/6.8 branch. Grammar: `kscreenctl <output> <verb> [args]`, where `<output>` is a connector
name, `active-output` or `primary-output`, and the verbs include `set-scale <percent>`, `set-mode`,
`set-vrr-policy`, `set-rotation`, `set-position`, `set-hdr`, `set-brightness`, `list-modes`; plus
top-level `list-outputs`, `identify`, `on`, `off` (kscreen/kscreenctl/command/**;
shell-completion/fish/kscreenctl.fish:6-44) [source]. Whether every
distribution's 6.8 package installs it is unverified; `kscreen-doctor` is the safe common
denominator.

### 3.6 Which reload mechanism for which class of setting

| Class of setting | Write with | Then |
|---|---|---|
| Global Theme and its parts | `plasma-apply-lookandfeel -a <id>` | nothing |
| Colour scheme, accent, Plasma Style, cursor, icons, wallpaper, decoration (individually) | the matching `plasma-apply-*` / `kwin-applywindowdecoration` / `plasma-changeicons` | nothing |
| `kdeglobals [KDE] AnimationDurationFactor` | `kwriteconfig6 --notify` | nothing (watched by KWin, Qt Quick, Breeze, GTK bridge) |
| `kwinrc [Plugins] <effect>Enabled` | `kwriteconfig6 --notify` | nothing (KWin loads/unloads) |
| `kwinrc [Plugins] <script>Enabled` | `kwriteconfig6` | `reconfigure` |
| `kwinrc [Effect-<id>] …` | `kwriteconfig6` | `reconfigureEffect <id>` |
| `kwinrc [Windows]`, `[org.kde.kdecoration2]`, `[TabBox]`, `[ElectricBorders]`, `[MouseBindings]`, `[Compositing] AllowTearing`; `breezerc` (decoration groups) | `kwriteconfig6` | `reconfigure` |
| `kwinrc [NightColor]` | `kwriteconfig6 --notify` | nothing |
| `breezerc [Style]` | `kwriteconfig6` | signal `/BreezeStyle org.kde.Breeze.Style.reparseConfiguration` (`dbus-send --session --type=signal /BreezeStyle org.kde.Breeze.Style.reparseConfiguration`) |
| `breezerc [Common]` shadows (shared by decoration and style) | `kwriteconfig6` | `reconfigure`, then signal `/BreezeDecoration org.kde.Breeze.Style.reparseConfiguration` |
| `kdeglobals [KDE] widgetStyle`, icon/toolbar options | `kwriteconfig6` | `notifyChange 2 0`; some apps only at next start |
| `kdeglobals [KDE] SingleClick`, `DoubleClickInterval` | `kwriteconfig6` | `notifyChange 3 0` |
| Fonts in kdeglobals | `kwriteconfig6` | `refreshFonts` + `notifyChange 1 0` |
| Panels, widgets, per-desktop wallpaper | Plasma script via `evaluateScript` | nothing |
| `plasmanotifyrc`, `plasmarc [OSD]`, `krunnerrc` | `kwriteconfig6 --notify` | nothing expected; verify per key |
| Display mode/scale/VRR | `kscreen-doctor` | nothing |
| `kscreenlockerrc [Greeter]…`, `ksplashrc`, `ksmserverrc` | `kwriteconfig6` | takes effect at next lock / login |
| `/etc/sddm.conf.d/*`, `/etc/plasmalogin.conf`, Plymouth | root | next boot / greeter start |

## 4. System-wide and vendor default mechanisms (and what a user-level theme can learn)

| Mechanism | How it works | Scope | Can a user-level theme use it? | Evidence |
|---|---|---|---|---|
| XDG config cascade | A key missing from `~/.config/<file>` is taken from `<dir>/<file>` for each dir in `$XDG_CONFIG_DIRS` (default `/etc/xdg`). Vendors put their defaults there; users override by simply changing a setting. | all users | No (needs root). | develop-kde-org/content/docs/administration/kiosk/introduction.md:68-155 [docs] |
| Extra `XDG_CONFIG_DIRS` entry | A distribution appends its own directory so that its settings package never collides with `/etc/xdg` files owned by other packages (Kubuntu's `/usr/share/kubuntu-default-settings/kf5-settings` appears in an example environment in develop-kde-org/content/docs/getting-started/building/ide/kdevelop.md:93). | all users | No. | [docs, incidental] |
| KConfig immutability | `key[$i]=value`, `[Group][$i]`, or a lone `[$i]` at the top of a file in a system directory locks the key/group/file: user files cannot override it and programs hide the corresponding UI. | all users | No — but a theme installer must *cope* with it: `kwriteconfig6` writes nothing and returns exit code 2 on an immutable key (kconfig/src/kreadconfig/kwriteconfig.cpp:77-79). | kiosk/introduction.md:77-126 [docs]; [source] |
| KIOSK action restrictions | `[KDE Action Restrictions][$i]` in a system kdeglobals disables features; `plasma-desktop/scripting_console=false` makes `evaluateScript` fail with "Administrative policies prevent script execution". | all users | Must be detected and reported, not worked around. | plasma-workspace/shell/shellcorona.cpp:2001-2004 [source]; kiosk/keys.md [docs] |
| `kconf_update` | `*.upd` files in `<data dir>/kconf_update/` (`Version=6`, `Id=`, `Script=file[,interpreter]`, `ScriptArguments=`) are run once per user; completed ids are recorded in `~/.config/kconf_updaterc` (`[<file>.upd] done=`). Used by upstream to migrate renamed or removed keys (6.8 ships e.g. `kwin.upd`, `plasma6.0-remove-dpi-settings.upd`, `plasmashell-6.0-keep-default-floating-setting-for-plasma-5-panels.upd`, `plasma6.8-remove-action-menu-shortcut.upd`). | per user, once | Technically the lookup uses every `GenericDataLocation` (kconfig/src/kconf_update/kconf_update.cpp:142-146), which includes `~/.local/share/kconf_update/`. **Do not use it for a theme**: it runs arbitrary code at login with no UI, no undo and no relation to which theme is selected. The idea worth copying is the *ledger* (record what was done, by id). | kconf_update.cpp:74, 142-154, 171-219, 249-263 [source]. That kded starts it at login is [unverified]. |
| Shell package `updates/*.js` | Plasma scripts in the shell package run once per user; ledger in `plasmashellrc [Updates] performed=`. | per user, once | No (belongs to the shell package in `/usr/share/plasma/shells`). | develop-kde-org/content/docs/plasma/scripting/_index.md:71-89 [docs] |
| Default layout (`layout.js`, look-and-feel `layouts/<shell>-layout.js`, optional `-prelayout.js`) | Evaluated when the user has no applets config yet (first login) or when a Global Theme's layout is explicitly applied. | first login / explicit apply | Yes, through the Global Theme package. | plasma-workspace/shell/shellcorona.cpp:1081-1121 [source] |
| `/etc/skel` | Files are copied into a new home directory at account creation. They become ordinary *user-layer* values: they cannot be updated later and do not affect existing users. Distributions prefer `/etc/xdg` for that reason. | new accounts only | No. | general Linux behaviour [unverified for any specific distribution] |
| Distribution "settings" packages | Install a Global Theme system-wide and set `/etc/xdg/kdeglobals [KDE] LookAndFeelPackage=<id>`. At each login `startplasma` compares that id with `~/.config/kdedefaults/package` and, if different, regenerates the kdedefaults layer in `Defaults` mode — so the vendor look applies to every user without touching any user file. | all users | The same code path is what makes a user-selected Global Theme work. | plasma-workspace/startkde/startplasma.cpp:430-445; kcms/lookandfeel/lookandfeelsettings.kcfg [source] |
| Vendor input defaults | `kcminputrc [Libinput][Defaults][Touchpad]` (also `[Pointer]`, `[Keyboard]`) supplies defaults for every device of that class. | any layer | Yes, but it is behaviour, not theme. | kwin/src/backends/libinput/connection.cpp:718-736 [source] |
| Environment scripts | `*.sh` in `plasma-workspace/env/` under every config location (`/etc/xdg/…`, `~/.config/…`) are sourced by `startplasma` before the session starts. | login | Possible in `~/.config/plasma-workspace/env/`, but only takes effect at next login and is the wrong tool for theming. | plasma-workspace/startkde/startplasma.cpp:327-346 [source] |

### 4.1 `~/.config/kdedefaults` in full

- **What it is:** a per-user directory of KConfig files that Plasma places *in front of* `/etc/xdg`
  in `XDG_CONFIG_DIRS` for the session, i.e. a writable "vendor defaults" layer owned by the user
  (startplasma.cpp:421-428).
- **What writes it:** only `KLookAndFeelManager` — from the Global Theme page, from
  `plasma-apply-lookandfeel`, from the automatic light/dark switcher, and from `startplasma` at
  login when the recorded package id is stale (startplasma.cpp:439-445). No other settings page
  writes there. One upstream migration also edits it: `kwin-6.0-remove-breeze-tabbox-default`
  deletes a stale `[TabBox] LayoutName=org.kde.breeze.desktop` from `kdedefaults/kwinrc`
  (kwin/kconf_update/kwin-6.0-remove-breeze-tabbox-default.cpp:12-24) — proof that stale values in
  this layer are a real upgrade hazard.
- **Files it contains:** `kdeglobals`, `kwinrc`, `plasmarc`, `kcminputrc`, `ksplashrc`, and the
  marker file `package` (the Global Theme id) — exactly the files exercised by upstream's test
  (plasma-workspace/libklookandfeel/autotests/lookandfeelmanagertest.cpp:104-244) and written by
  the table in section 1.3.
- **How it cascades:** user file > kdedefaults > `/etc/xdg` > compiled default. Because the
  Global Theme deletes the user's key when applying (section 1.3), the kdedefaults value becomes
  effective immediately; if the user then changes that setting in System Settings, the new value
  is written to the user file and shadows kdedefaults again. "Defaults" buttons in System
  Settings then reset to the *Global Theme's* value, not to Breeze.
- **Update caveat:** at login the layer is regenerated only when the package *id* changed. If a
  new version of Bezel ships different `defaults` under the same id, existing users keep the old
  kdedefaults values until the theme is applied again. The one exception is the colour scheme
  *file*: `startplasma` hashes it (`ColorSchemeHash`) and re-applies it when the hash changed
  (startplasma.cpp:446-466). An updater should therefore re-run
  `plasma-apply-lookandfeel -a <id> --keep-auto` after installing new files.
- **What is reversible, and what is not:** nothing in this layer is "the user's data", and the
  keys the *next* Global Theme defines are overwritten when it is applied. Keys the next theme does
  not define keep Bezel's value (section 1.3), so a complete exit needs a cleanup step: for each
  key Bezel's `defaults` sets that Breeze's does not, delete it from `~/.config/kdedefaults/<file>`
  if it still holds Bezel's value. What is never restored by Plasma is the user's own pre-Bezel
  overrides for the covered keys (deleted at apply time) and the previous panel layout if the
  layout was applied.
- **Lesson for Bezel:** the kdedefaults layer is the right home for anything the Global Theme
  format can express. It is tempting to write *additional* keys there from an installer (so they
  behave as soft defaults the user can override); section 7 explains why that is rejected (keys
  leak when the user switches to another Global Theme, because nothing cleans unknown keys).

## 5. Safety model for an installer that goes beyond theming

### 5.1 Two kinds of change

| | Declarative (Global Theme) | Imperative (script writes) |
|---|---|---|
| Where values land | `~/.config/kdedefaults/*` | `~/.config/*` (user layer), plasmashell's own files, display config |
| Who undoes it | Plasma, when another Global Theme is applied — but only for keys that theme also defines; the rest needs the uninstaller | Only the installer — it must remember what it changed |
| Clobbers user choices? | Yes, for the fixed key list in 1.3 (by design, the user asked for the theme) | Only if the script is careless |
| Survives "apply Breeze"? | Colours, widget style, icons, Plasma Style, cursor, decoration, splash: no. Fonts, border size, titlebar buttons, task-switcher layout, placement: **yes** | **Yes** (unless a revert is run) |
| Needs a backup? | Layout only | Always: per-key previous values |

### 5.2 Rules

1. **Per-key ledger, not whole-file copies.** Before the first write of a key, record
   `{file, groups[], key, had_user_value, previous_value, written_value}` in a state file such as
   `~/.local/state/bezel/ledger.json`. "Had a user value" must be determined against the *user
   layer only*. `kreadconfig6` reads through the cascade, so either parse `~/.config/<file>`
   directly, or neutralise the cascade for that call:
   `XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file kwinrc --group Plugins --key blurEnabled --default __unset__`
   (prints the sentinel when the user file lacks the key) [derived from kreadconfig.cpp; test it].
2. **Undo per key:** if `had_user_value` is false → `kwriteconfig6 --delete`; otherwise write
   `previous_value` back. Undo a key **only if its current value still equals `written_value`** —
   if the user changed it afterwards, it is theirs now.
3. **Idempotent apply:** re-running must not overwrite the ledger's `previous_value` with Bezel's
   own value; record only when no entry exists. Re-apply is then safe after Plasma or Bezel updates.
4. **Never write whole files, never `sed` an rc file.** Use `kwriteconfig6` per key: it preserves
   every other key, honours immutability, and uses KConfig's locking and escaping. (KConfig's
   escaping is not trivial — plasma-manager had to reimplement it, `script/write_config.py:11-45`.)
5. **Check exit codes.** Exit 2 from `kwriteconfig6` = immutable or unwritable → skip, report, do
   not retry by other means.
6. **Batch reloads:** write all keys, then one `reconfigure`, then the `reconfigureEffect` calls,
   then broadcasts. Every reload call is best-effort; failure to reach D-Bus must not fail the
   install (the values apply at next login anyway).
7. **The panel layout is special.** Snapshot before touching it:
   (a) save the output of `dumpCurrentLayoutJS`; (b) copy
   `plasma-org.kde.plasma.desktop-appletsrc` and `plasmashellrc` to the state directory. Restore
   by stopping plasmashell, copying the two files back and starting it
   (`systemctl --user stop plasma-plasmashell.service; cp …; systemctl --user start …`) — a
   running plasmashell would overwrite restored files when it next syncs. The JS dump is the
   fallback; note `loadSerializedLayout` *adds* panels and widgets, it does not remove existing
   ones (plasma-workspace/shell/scripting/scriptengine_v1.cpp:333-372), so a restore script must
   first `panels().forEach(p => p.remove())`.
   Prefer *adjusting existing panels* (properties only) over replacing the layout at all.
8. **Whole-file snapshot as a last resort only.** A timestamped copy of `kdeglobals`, `kwinrc`,
   `breezerc`, `plasmarc`, `kcminputrc`, `ksplashrc`, `kscreenlockerrc`, `plasmashellrc`, the
   appletsrc and `kdedefaults/` is cheap insurance, but restoring whole files discards every
   unrelated change made since. Document it as manual disaster recovery, do not automate it.
9. **Files Bezel must never write:** `kglobalshortcutsrc`, `kwinrulesrc`, `kwinoutputconfig.json`,
   `kwinrc [Desktops]` and `[Tiling]` (machine-specific ids), `kscreenlockerrc [Daemon]`,
   `powerdevilrc`, `kcminputrc [Libinput]…`, `baloofilerc`, anything under `/etc` without an
   explicit, separate, root-requiring step.

### 5.3 Environment detection

| Question | How | Evidence |
|---|---|---|
| Is this a Plasma 6 session? | `$KDE_SESSION_VERSION` = `6`, `$XDG_CURRENT_DESKTOP` = `KDE`, `$KDE_FULL_SESSION` = `true` | set in plasma-workspace/startkde/startplasma.cpp:412-415 [source] |
| Which Plasma version? | `plasmashell --version` → `plasmashell 6.8.4` (version string is the project version, shell/main.cpp:126); or the scripting property `applicationVersion` | [source]; output format [unverified until run] |
| Wayland or X11? | `$XDG_SESSION_TYPE`. Upstream 6.8 ships only the Wayland session (section 2, first table); a distribution could still carry an X11 session from the separate `kwin-x11` code base [unverified], so keep the check but treat X11 as untested. | [source] |
| Is a graphical session reachable? | `plasma-apply-lookandfeel`, `-desktoptheme`, `-cursortheme` and `plasma-changeicons` construct a `QApplication`, `plasma-apply-colorscheme` a `QGuiApplication` — they need `WAYLAND_DISPLAY` and the session bus. `kwriteconfig6`, `plasma-apply-wallpaperimage` and `kwin-applywindowdecoration` are `QCoreApplication` programs (no display needed, but notify/D-Bus still needs the session bus). From SSH or a TTY: install files only and tell the user to pick the theme in System Settings. | lnftool.cpp:28; plasma-apply-colorscheme.cpp:31; plasma-apply-desktoptheme.cpp:24; plasma-apply-cursortheme.cpp:29; changeicons.cpp:15; kwriteconfig.cpp:20 [source] |
| systemd-managed session? | `systemctl --user is-active plasma-plasmashell.service` | startplasma.cpp:608-629 [source] |
| Widgets locked / scripting forbidden? | `org.kde.PlasmaShell.immutable`; or simply handle the D-Bus error from `evaluateScript` | shellcorona.cpp:1997-2004 [source] |

Gate Tier 1 on a tested version range (6.6 ≤ version < the next untested feature release; 6.6 is where the key set used here became uniform, see the version map in section 2): outside it, install the
theme files, skip the tweaks and say so. Unknown keys are ignored by Plasma, so the failure mode of
a stale tweak is "silently does nothing", not breakage — but only a version gate keeps the README honest.

### 5.4 Image-based ("immutable") distributions

On Fedora Kinoite, Bazzite, Aurora and similar, `/usr` is read-only and `/etc` and `/home` are
writable [general property of rpm-ostree/bootc systems; not re-verified here]. Consequences:

- Everything user-level works unchanged: `~/.local/share/plasma/look-and-feel`,
  `…/plasma/desktoptheme`, `…/color-schemes`, `…/aurorae/themes`, `…/wallpapers`, `…/icons`,
  `…/kwin/scripts`, `…/kwin/effects`, `…/konsole`, and all of `~/.config`.
- Anything that must live under `/usr/share` does not: SDDM themes, Plymouth themes, system-wide
  fonts/themes for the login screen ("theme and font files must be installed globally to be
  reflected on the Plasma login screen", plasma-login-manager/src/frontend/kcm/ui/main.qml:67),
  compiled KWin effects or decorations. These need package layering or a system extension and a
  reboot — out of scope for a one-command install.
- `kpackagetool6 -g`/`--global` fails there; always install per user.
- Flatpak applications do not read `~/.config/kdeglobals` directly; they get colours through
  the desktop portal and, for Qt/KDE apps, only if the matching platform theme is in the runtime
  [unverified]. Do not promise uniform theming of Flatpak apps.

### 5.5 What breaks on Plasma upgrades

| Hazard | Example in the 6.x history | Mitigation |
|---|---|---|
| Keys removed or renamed | Wayland font-DPI keys deleted in 6.0; task-switcher default removed in 6.0; `showpaint` changes in 6.5; an action-menu shortcut removed in 6.8 (the `.upd` files listed in section 4); Breeze `OutlineIntensity` → `OutlineEnabled` in 6.6; background-contrast effect dropped in 6.5; Compositor page dropped in 6.4 (version map in section 2) | Version gate + re-verify the key table against each new `.kcfg` before extending the supported range. |
| Whole settings surfaces removed | Compositor page and latency policy; X11 session | Do not promise what is not a stable, user-visible setting. |
| Stale values in `kdedefaults` | `kdedefaults/kwinrc [TabBox] LayoutName` (upstream needed a migration); keys left behind after a theme switch (section 1.3) | Only reference components Bezel itself ships or that are part of Plasma proper; re-apply the Global Theme on update; clean Bezel-valued leftovers on uninstall. |
| Global Theme package format drift | 6.8 moved the manager into `libklookandfeel`; lock screen / logout QML live in the shell package (`plasma-desktop/desktoppackage/contents/lockscreen`, `logout`) rather than in the Breeze look-and-feel package | see `04-global-theme-internals.md`; ship the minimal set of package parts. |
| Widget ids and config schemas | system tray storage migrated (`migrateFromSystrayContainer`); panels became floating by default in 6.0 with a migration for old panels | Layout scripts must use plugin ids and `writeConfig`, never raw file edits; test the layout script on each feature release. |
| Plasma Style / SVG cache | replaced theme files under the same id are not re-read by a running shell | bump the theme version in metadata and restart plasmashell after an in-place update [cache behaviour unverified here; see `09-…md`]. |

## 6. Precedent: how existing tools apply and revert Plasma settings

| Tool | How it applies | How it reverts | What goes wrong |
|---|---|---|---|
| **konsave** (Python; `Prayag2/konsave`, master) | `apply_profile` copies a fixed list of whole files from `~/.config/konsave/profiles/<name>/` back into `~/.config` (`kdeglobals`, `kwinrc`, `kwinrulesrc`, `kglobalshortcutsrc`, `plasmarc`, `plasmashellrc`, `plasma-org.kde.plasma.desktop-appletsrc`, `breezerc`, `kcminputrc`, `kscreenlockerrc`, `ksmserverrc`, `ksplashrc`, `kwinoutputconfig.json`, …) and, for exported archives, whole directories under `~/.local/share` (`plasma`, `kwin`, `color-schemes`, `aurorae`, `icons`, `wallpapers`, `konsole`, `fonts`). Then prints "Please log-out and log-in to see the changes completely!" (`konsave/funcs.py:205-231`, `konsave/conf_kde.yaml`). | Apply a previously saved profile (again whole files). | No live reload. Whole-file replacement clobbers shortcuts, window rules, lock settings. Carries machine-specific state between computers: display configuration (`kwinoutputconfig.json`), virtual-desktop and tiling UUIDs in `kwinrc`, resolution-keyed panel groups in `plasmashellrc`, containment ids. Copying over files that a running plasmashell/KWin later rewrites can lose the change. Good as a personal backup tool; wrong model for a distributable theme. [source: raw.githubusercontent.com/Prayag2/konsave/master] |
| **plasma-manager** (Nix home-manager module; `nix-community/plasma-manager`, trunk) | Keys: its own Python writer edits rc files directly at activation (`script/write_config.py`), optionally marking keys immutable (`immutableByDefault`). Themes: an autostart entry (`X-KDE-autostart-condition=ksmserver`) runs `plasma-apply-lookandfeel -a …`, `plasma-apply-desktoptheme`, `plasma-apply-cursortheme`, `plasma-apply-colorscheme` at login, guarded by a sha256 "last run" stamp (`modules/workspace.nix:539-563`, `modules/startup.nix`). Panels and wallpapers: Plasma scripts through `qdbus … evaluateScript` (`modules/startup.nix:166`), and **before the panel script it deletes `plasma-org.kde.plasma.desktop-appletsrc`** "to hinder it growing indefinitely" (`modules/panels.nix:243-247`); then optionally `systemctl --user restart plasma-plasmashell`. | None per key. `overrideConfig = true` deletes a list of config files on every generation so that anything not declared returns to default (`modules/files.nix:121-131`). | Its own README lists "Real-time updates of configuration without having to log out and back in" as not well supported. Desktop scripts interfere with each other ("running the panel desktop-script will reset the wallpaper"), so all are re-run when any changes. Declarative ownership of the whole desktop is the premise — the opposite of a theme that must coexist with the user's settings. Confirms the viable primitives: `plasma-apply-*` for themes, `evaluateScript` for panels. [source: codeload.github.com/nix-community/plasma-manager trunk] |
| **Catppuccin KDE installer** (`catppuccin/kde` `install.sh`, main) | Builds a Global Theme, installs it with `kpackagetool6 -t Plasma/LookAndFeel -i … \|\| -u …`, asks "Do you want to apply theme?", then runs `kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false` followed by `plasma-apply-lookandfeel -a <id>` (`install.sh:404-410, 536-543`). | None for the `BorderSizeAuto` write. | Independent confirmation of the border-size gap: its comment reads "KWin's BorderSizeAuto=true overrides the look-and-feel BorderSize=None, so the global theme alone can't set it." Also notes "plasma-apply-lookandfeel applies every key in defaults verbatim, so a baked cursorTheme would still overwrite the user's current cursor" (`install.sh:369-371`) and that "cursors will fully apply once you log out". Interactive prompts make unattended installs awkward. [community/source] |
| Typical "rice" dotfile repositories | `cp -r .config/* ~/.config/` plus `kquitapp6 plasmashell; kstart plasmashell` | `git checkout`/manual | Same problems as konsave, plus stale ids and absolute paths to the author's home directory in appletsrc. See `08-prior-art.md` for teardowns. [community, general observation] |

Take-away from precedent: every tool that tries to own the *files* ends up destructive and
login-bound; the tools that work live use exactly three primitives — `plasma-apply-*`,
`kwriteconfig6` (+ KWin reload), and `evaluateScript`. None of them keeps a per-key undo ledger;
that is where Bezel can be better.

## 7. Proposed tiering for Bezel

The owner's question — "is it a full-on rice or just the colour and that kind of thing?" — has a
precise answer in 6.8: **a Global Theme is a fixed list of about twenty keys plus an optional
panel-layout script** (section 1.3). Everything else in this document is reachable only by
writing config keys or by scripting plasmashell. So a "full package" is a Global Theme **plus** a
small, reversible tweak tool. The tiers below sort every wish by mechanism.

### Tier 0 — pure Global Theme (select "Bezel Dark" / "Bezel Light" in System Settings)

Works with no script, applies live, is replaced cleanly when another Global Theme is chosen.

| Owner's wish | Delivered by | Caveat |
|---|---|---|
| Colours, accent, tint, frame contrast | `.colors` file + `[kdeglobals][General] ColorScheme` | |
| Panel/widget look (Plasma Style) | `[plasmarc][Theme] name` | opacity modes need the style's translucent assets |
| Window decoration and titlebar buttons | `[kwinrc][org.kde.kdecoration2] library`, `theme`; `layoutdefaults` `ButtonsOnLeft/Right` | |
| Border size | `[kwinrc][org.kde.kdecoration2] BorderSize` | **Ignored while `BorderSizeAuto=true` (default).** Breeze's plugin metadata recommends `None` (breeze/kdecoration/breeze.json:121); the Aurorae plugins declare no recommendation (aurorae/v1/aurorae.json, v2/aurorae.json have no `recommendedBorderSize`), so KWin falls back to `Normal` (kwin/src/decorations/settings.cpp:166-170; decorationbridge.cpp:195-209). An Aurorae-based Bezel that wants borderless windows needs the Tier 1 write below. |
| Icons, cursor theme | `[kdeglobals][Icons] Theme`, `[kcminputrc][Mouse] cursorTheme` | cursor *size* is not covered |
| Fonts | `[kdeglobals][General] font…`, `[WM] activeFont` | only if the font is installed; stays behind when the user switches to a theme that sets no fonts (Breeze); recommended: do not set |
| Splash screen | package `contents/splash` / `[ksplashrc][KSplash] Theme` | |
| Task switcher look | `[kwinrc][WindowSwitcher] LayoutName` | must name an installed switcher (names are written without validation, `10-lab-notes.md`); stays behind on switch to Breeze |
| Window placement, borderless-maximised | `[kwinrc][Windows] Placement`; `layoutdefaults` `BorderlessMaximizedWindows` | applied with the *layout* group |
| **Panel placement / layout** | `contents/layouts/org.kde.plasma.desktop-layout.js` | Only when the user ticks the layout option (or `--resetLayout`). **Replaces all panels, widgets and desktop widget settings; no backup** (shellcorona.cpp:694-703). |
| Light/dark pair | two packages; Plasma's own automatic switching uses `DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel` | the automatic switch applies appearance only |

Also technically possible inside Tier 0, **but not recommended**: the layout script runs with the
Plasma scripting API, which includes `ConfigFile(file, group).writeEntry(key, value)` for
arbitrary config files (develop-kde-org/content/docs/plasma/scripting/api.md, "External
Configuration Files"; plasma-workspace/shell/scripting/configgroup.h:41-43). A Global Theme could
therefore carry animation or effect settings inside its layout script. Against it: it only runs
together with the destructive layout replacement; writes are plain (no notify — `configgroup.cpp:181`
— so KWin does not react until reconfigure or next login); nothing records or reverts them.

### Tier 1 — optional tweaks applied by a small script (each reversible through the ledger)

`bezel-tweaks apply | revert | status`, run by the installer only with an explicit flag or an
explicit "yes". Values are illustrative; the design phase picks them.

| Tweak | Command(s) | Reload | Undo |
|---|---|---|---|
| Make the theme's border size effective | `kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto --type bool false` | `reconfigure` | ledger |
| Animation speed (the owner's "latency/animation speed" wish) | `kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 0.75` | none (watched) | ledger |
| Animation style | `kwriteconfig6 --file kwinrc --group Plugins --key <effect>Enabled --type bool --notify <true\|false>` for the members of one exclusive group (e.g. `scale`/`fade`/`glide`; `squash`/`magiclamp`; `slide`/`fadedesktop`) | none on 6.6+ (watched); additionally call `unloadEffect`/`loadEffect` for robustness | ledger |
| Open/close animation shape | `kwinrc [Effect-scale] InScale`, `OutScale`, `Duration` | `reconfigureEffect scale` | ledger |
| Blur character | `kwinrc [Effect-blur] BlurStrength` (1–15), `NoiseStrength` (0–14), `Saturation` (100–500) | `reconfigureEffect blur` | ledger |
| Breeze decoration details (only if Bezel uses the Breeze decoration) | `breezerc [Common] ShadowSize`, `ShadowStrength`, `ShadowColor`, `OutlineEnabled`, `RoundedCorners`; `[Windeco] TitleAlignment`, `ButtonSize` | `reconfigure` | ledger |
| Breeze widget-style details | `breezerc [Style] MenuOpacity`, `TabBarDrawCenteredTabs`, … | signal `/BreezeStyle org.kde.Breeze.Style.reparseConfiguration` | ledger |
| Lock screen wallpaper | `kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image <url>` (+ `[Greeter] WallpaperPlugin=org.kde.image`) | next lock | ledger |
| Register the light/dark pair for automatic switching | `kdeglobals [KDE] DefaultLightLookAndFeel=<bezel light id>`, `DefaultDarkLookAndFeel=<bezel dark id>` (leave `AutomaticLookAndFeel` to the user) | read by the automatic switcher and at login (startplasma.cpp:396); whether a running session notices without re-login is [unverified] | ledger |
| Panel look without replacing the layout (the owner's "placement of the panels" wish, safe variant) | `evaluateScript` setting `floating`, `opacity`, `height`, `lengthMode`, `hiding`, `location` on **existing** panels | immediate | snapshot (5.2 rule 7) + the script's own record of previous property values |
| Full Bezel panel layout (destructive variant) | `plasma-apply-lookandfeel -a <id> --resetLayout` | immediate | snapshot restore only |
| Optional ergonomics, default **off** | `plasmanotifyrc [Notifications] PopupPosition`; `krunnerrc [General] FreeFloating`; `plasma-apply-cursortheme --size`; `konsolerc [Desktop Entry] DefaultProfile` | see 3.6 | ledger |

Making Tier 1 follow the selection in System Settings (the owner's "it loads every single
setting; if not, some automated process"): Plasma has no "on Global Theme applied" hook, but every
apply rewrites `~/.config/kdedefaults/package` (klookandfeelmanager.cpp:548-550). An **opt-in**
systemd user path unit (`PathChanged=%h/.config/kdedefaults/package`) can start
`bezel-tweaks sync`, which applies the tweaks when the id is one of Bezel's and, when it is
anything else, reverts them and removes Bezel-valued leftovers from kdedefaults (section 1.3).
That turns "pick Bezel Dark" into the complete look and "pick Breeze" into a complete exit, with
no daemon running in between. It must be opt-in, visible (`systemctl --user
status bezel-sync.path`), removable by the uninstaller, and it needs testing (see open questions).

### Tier 2 — documented, not automated (root-level, hardware-specific, or personal)

| Item | Why not automated |
|---|---|
| Login screen (SDDM theme, or Plasma Login "Apply Plasma Settings…") | root; themes must be installed system-wide; impossible on image-based systems without layering |
| Boot splash (Plymouth) | root + initramfs rebuild |
| Display scale, refresh rate, adaptive sync, tearing | per-display hardware choice; provide a table of sensible values per Framework model (`02-framework-hardware-targets.md`) and the `kscreen-doctor` one-liners |
| "Latency" | no user-facing setting exists in 6.8 (section 2.2); say so |
| Touchpad behaviour, gestures | behavioural; gestures are not configurable in stock 6.8 |
| Power profiles, lid/suspend timers, lock timing | hardware/security policy |
| Focus policy, single/double click, hot corners, shortcuts, virtual desktops, Night Light | muscle memory / personal / location data |
| Tiling gaps | stored per desktop UUID and output UUID |
| Compiled KWin effects or scripts from third parties | ABI-bound, need root or are someone else's code; mention as optional extras at most |
| Fonts | licensing and personal preference; recommend, do not install silently |
| Flatpak / GTK specifics | follow automatically where supported; no promises beyond that |

### Where each of the owner's wishes lands

| Wish | Tier | Note |
|---|---|---|
| "Full package, not just colours" | 0 + 1 | Tier 0 is the look; Tier 1 is the feel |
| Animation speeds | 1 | one key, live, reversible |
| Latency | 2 (explain) | not a setting in 6.8 |
| Panel placement | 0 (destructive layout) or 1 (non-destructive panel tweak) | recommend the Tier 1 variant as the default offer |
| Select "Bezel Dark"/"Bezel Light" and everything applies | 0 natively; 1 via opt-in sync unit | |
| Super easy install | installer = copy files + `plasma-apply-lookandfeel -a`; tweaks behind one flag | see `06-distribution-install-versioning.md` |
| Works on any resolution | nothing here is resolution-bound **provided** the script never writes `plasmashellrc` resolution groups or display config | wallpapers: `07-wallpapers-and-assets.md` |
| Framework-first | only as recommended values in docs (scale, VRR) and as defaults chosen with those panels in mind | |

## Recommendations for Bezel

1. **Ship Tier 0 as the product and make it complete on its own.** A user who only ever uses
   System Settings must get a coherent Bezel without running any script. Do not put appearance
   essentials in Tier 1.
2. **Apply with `plasma-apply-lookandfeel -a <id>` (no `--resetLayout`) from the installer**, and
   only when a graphical Plasma 6 session is detected. It writes the kdedefaults layer, which keeps
   Bezel's choices out of the user's own files. Trade-offs: it clears the user's own overrides
   for the covered keys (say this in the README in one sentence), and keys that Breeze does not
   define are not reset by simply choosing Breeze again (section 1.3) — so keep Bezel's
   `defaults` to Breeze's key set plus only what Bezel truly needs.
3. **Keep the panel layout out of the default path.** Offer "Bezel panel look" as a Tier 1 script
   that adjusts existing panels; offer the full layout replacement separately, behind a clear
   warning, with an automatic snapshot. Trade-off: screenshots in the README will show the full
   layout, which not every user will get by default — label them.
4. **Build `bezel-tweaks` around a per-key ledger with `apply`, `revert`, `status`, `--dry-run`.**
   POSIX shell plus `kwriteconfig6`/`kreadconfig6` is enough; no Python dependency is needed.
   Trade-off: more engineering than a list of `kwriteconfig6` lines, but it is the difference
   between a theme and a rice script that people are afraid to run.
5. **Keep the Tier 1 list short and purely cosmetic/"feel":** animation speed and style, blur
   character, `BorderSizeAuto`, lock-screen wallpaper, light/dark pairing, panel look. Everything
   behavioural stays out. Each item gets its own on/off switch in a small config file or flags.
6. **Prefer declarative carriers where they exist:** accent/tint/contrast in the `.colors` file;
   shadows, radius and button geometry in Bezel's own decoration theme rather than in `breezerc`;
   translucency in the Plasma Style. Fewer imperative writes means less to undo.
7. **Reject the two tempting shortcuts:** (a) writing extra keys into `~/.config/kdedefaults` —
   they would behave as soft defaults, but nothing removes them when the user switches to another
   Global Theme, and upstream is free to regenerate that directory; (b) writing config from the
   Global Theme's layout script via `ConfigFile` — invisible, unreloaded, unreverted.
8. **Offer the sync unit as an explicit option** ("keep Bezel's extra settings in step with the
   selected Global Theme"), not as a default, until it has been tested across the version range.
9. **Gate on version and degrade gracefully:** outside the tested Plasma range, on a non-Plasma
   session, over SSH, with locked widgets or immutable keys → install files, skip what cannot be
   done, print exactly what was skipped and the System Settings path to do it by hand.
10. **On update, re-apply:** after installing new files run
    `plasma-apply-lookandfeel -a <current bezel id> --keep-auto` if (and only if) a Bezel theme is
    the active one, then `bezel-tweaks apply` if tweaks were enabled. Otherwise changed `defaults`
    never reach existing users (section 4.1).
11. **Uninstall = revert tweaks → switch Global Theme back (to the recorded previous id, else
    Breeze) → delete Bezel-valued leftovers from `~/.config/kdedefaults/*` (keys Bezel's `defaults`
    sets and the new theme does not) → remove files → remove the sync unit.** In that order, so no
    config ever points at a missing component.
12. **README wording:** promise "faster, calmer animations", not "lower latency"; promise "works on
    any resolution" only for what Bezel controls; list Tier 2 items as "recommended manual steps
    for Framework hardware".

## Open questions and things to test

Every item below should be settled on a real 6.8 install (see `10-lab-notes.md`).

| # | Question | How to settle it |
|---|---|---|
| 1 | Does `kwriteconfig6 --notify` on `kwinrc [Plugins] glideEnabled`/`scaleEnabled` really swap the animation live, and is the order of the two writes irrelevant? | Run the two commands, open a window; check `qdbus6 org.kde.KWin /Effects loadedEffects`. |
| 2 | Confirm live that `breezerc` changes appear after `reconfigure` (decoration) and after the `reparseConfiguration` signals (widget style), as the source says (section 3.4). | Change `ShadowSize` and `MenuOpacity`, send the calls, observe open windows and menus. |
| 3 | Do `plasmanotifyrc`, `krunnerrc` and `plasmarc [OSD]` changes apply live with `--notify`? | Write, trigger a notification / KRunner, observe. |
| 4 | `XDG_CONFIG_DIRS=/nonexistent kreadconfig6 … --default __unset__` as the "does the user layer have this key" probe — reliable for nested groups and for keys with empty values? | Test against hand-made files; otherwise ship a 30-line INI reader. |
| 5 | Round trip of `dumpCurrentLayoutJS` → remove panels → `evaluateScript`: are system tray contents, widget order, per-widget config and multi-screen assignment preserved? | Do it on a customised layout with two screens. |
| 6 | Is stop-plasmashell / copy files / start-plasmashell a faithful restore, and does `systemctl --user stop plasma-plasmashell.service` avoid the crash-restart (`Restart=on-failure`)? | Test; compare panels before/after. |
| 7 | Does a systemd user path unit on `~/.config/kdedefaults/package` fire exactly once per Global Theme apply (System Settings, `plasma-apply-lookandfeel`, automatic light/dark switch), and not at login? | `systemd-run --user --unit test --path-property=PathChanged=…`, then apply themes and log. |
| 8 | What exactly does the Global Theme apply dialog offer in 6.8 (appearance vs layout check boxes, defaults), and does applying from System Settings with layout unticked leave panels completely untouched? | UI check; cross-check with `04-global-theme-internals.md`. |
| 9 | With an Aurorae decoration and `BorderSizeAuto=true`, is the effective border really `Normal`? Can an Aurorae *theme* (not the plugin) influence the recommendation? | Install a test Aurorae theme; read `supportInformation` ("Plugin recommends border size"). |
| 10 | Behaviour when the user's file holds a covered key and the automatic light/dark switch runs at login in `Defaults` mode (user key not reverted): does the stale user value shadow the new theme? | Set a manual colour scheme, enable automatic switching, relogin across the boundary. |
| 11 | Output of `plasmashell --version` and whether it is safe to run while the shell is running (it must not start a second instance). | Run it; otherwise read the version from `plasmashell`'s package or `kinfo`. |
| 12 | Name of the Qt D-Bus tool on Fedora, openSUSE, Debian/Ubuntu, NixOS (`qdbus6`, `qdbus-qt6`, `qdbus`)? | Check packages; or standardise on `busctl --user` / `dbus-send`. |
| 13 | Which display manager do the main distributions ship with Plasma 6.8 (SDDM vs Plasma Login Manager), and does "Apply Plasma Settings…" pick up a user-installed colour scheme? | Distribution survey; test in a VM. |
| 14 | Do Flatpak KDE/Qt and GTK apps pick up a user-installed Bezel colour scheme and the animation factor? | Test with one Flatpak of each toolkit. |
| 15 | Does changing `AnimationDurationFactor` to a value between slider stops (for example 0.8) cause System Settings to rewrite it when the Animations page is merely opened and closed? | Set 0.8, open the page, press nothing, re-read the key. |
| 16 | Which minimum Plasma version should Bezel support? The key set used here is stable from 6.6 (version map, section 2); supporting 6.4–6.5 means per-version branches for effect loading, Breeze outline and blur saturation. | Decide with `06-distribution-install-versioning.md` from what distributions actually ship. |
