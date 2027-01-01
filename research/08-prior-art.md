# Prior-art teardown: complete Plasma themes, vendor desktops, installers and tools

Verified against: Plasma 6.8 (source branch Plasma/6.8; third-party repositories at their default branch as downloaded 2027-01-01) · Researched: 2027-01-01

Conventions: paths such as `plasma-workspace/...` are relative to the local KDE source tree (SRC). Paths written `REPO:path` are inside the named third-party repository as downloaded on 2027-01-01 (unpacked, never executed). Tags: [source] read in current code; [docs] official documentation; [tested] executed; [community] forum/blog/third party; [unverified] memory or one weak source.

## Key takeaways for Bezel

- A Plasma "full package" is never one artefact. Every studied theme is a set of separately installed components (colour scheme, Plasma Style, decoration, icons, cursors, wallpaper, splash, login theme) tied together by a Global Theme whose `defaults` file only names them. In 6.8 the Global Theme settings code applies a fixed list of about twenty keys (`plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:418-546` [source], table in A.0), and plasmashell additionally reads `[Wallpaper]` and `[Desktop]`; other groups that themes put in `defaults` (KWin effects, Kvantum, GTK) are not read.
- Configuration beyond looks (animation speed, KWin effects, screen edges, key repeat, Breeze decoration options) is delivered by three other channels, all seen in production: (1) `ConfigFile(...).writeEntry(...)` inside the Global Theme's layout script (Klassy A.6, Garuda B.5); (2) cascading system defaults in `/etc/xdg` or an extra `XDG_CONFIG_DIRS` directory (Valve, CachyOS, Kubuntu, Nobara; CachyOS ships `AnimationDurationFactor=0.25` this way); (3) a companion apply script (Nobara B.8). A user-installable theme can use (1) and (3); (2) needs a system install.
- "Pick Bezel Dark and everything applies" is only partly true in current Plasma: the panel layout is applied from the full Global Theme page, not from the light/dark switch (Klassy's README says so explicitly; `plasma-workspace/startkde/startplasma.cpp:395-396` applies `AppearanceSettings` only). An installer or apply command must close that gap.
- The theme must set `kdeglobals [KDE] DefaultLightLookAndFeel` and `DefaultDarkLookAndFeel` to its own light and dark Global Themes, otherwise Plasma's light/dark switching is expected to fall back to Breeze (to be confirmed in the lab). Garuda shipped exactly this fix on 2026-12-29; the built-in defaults of the two keys are Breeze and Breeze Dark (`plasma-workspace/kcms/lookandfeel/lookandfeelsettings.kcfg:12-19` [source]).
- Every hardware vendor or distribution studied that wants low maintenance (Valve/SteamOS, TUXEDO, Kubuntu, CachyOS) keeps Breeze for the application style, window decoration and cursors and brands with data only: colour schemes, a Plasma Style made of `metadata.json` + `colors` (no SVG artwork), an overlay icon theme, wallpaper, layout template, and a light/dark(/twilight) set of Global Themes. This is the recommended architecture for Bezel.
- The popular community "rices" (Sweet, WhiteSur, Layan, Nordic, Orchis, Utterly: the top of the store's Plasma 6 Global Theme category, A.7) are Aurorae + Kvantum designs. Their recurring problems are structural: SVG decorations and SVG styles pixelate at fractional scale (WhiteSur ships five copies of each decoration for 1x to 2x; new reports after the Aurorae rewrite in Plasma 6.6), Kvantum must be installed and selected by hand, SDDM themes need root and a per-version QML tree, and layouts referencing third-party applets break. Framework panels run at fractional scales, so these are the wrong foundations for Bezel.
- Compiled styles (Klassy, Darkly) look best and cost most: Klassy keeps a branch per Plasma release ("requires Plasma 6.3", `plasma6.5`), Darkly's KWin effect "will make it crash" below 6.7, both need root and per-distribution binaries, and neither works on immutable systems without a system layer.
- The best installer found is not a KDE one. Nobara's 45-line companion script detects whether its theme is active by reading `~/.config/kdedefaults/`, applies each extra once behind a marker, respects later user changes, and a cleanup unit reverts the extras when another Global Theme is chosen. catppuccin contributes the packaging idioms (`kpackagetool6 -i || -u`, pre-rendered variants from templates checked by CI, non-interactive and offline flags); HyDE contributes the manifest-with-policy and timestamped backups; gnome-prism contributes "refuse root", a tested script and `gsettings reset` on uninstall.
- No studied community Plasma theme restores previous settings on uninstall; several have no uninstall at all. A manifest-driven uninstall that switches back to the previous Global Theme is an easy way to be best in class.
- Anti-patterns to avoid, each observed: overwriting `~/.Xresources` with a fixed 96 DPI (Colloid), full config files in `/etc/skel` (Garuda), keys in `defaults` that Plasma never reads (Garuda, catppuccin's comment), the same key set from two places with different values (Garuda), forked lock/logout/SDDM QML (Sweet, TUXEDO, vinceliuice), install-time downloads as the only path (catppuccin before 0.3.0), Plasma 5 `metadata.desktop` left in place (Sweet repo; TUXEDO until February 2025), unguarded `rm -rf` on computed paths (the March 2024 store incident that deleted a user's data).
- Plasma shell update scripts (`plasma/shells/org.kde.plasma.desktop/contents/updates/*.js`), used by Bazzite, Kubuntu and Nobara to migrate existing users' panels, are skipped when installed under the user's own data directory (`plasma-workspace/shell/scripting/scriptengine.cpp:292` [source]). A user-scope Bezel must run its own migrations from its installer/updater.
- Framework-specific prior art is thin and leaves the field open: the look in the Framework Laptop 13 Pro marketing images is gnome-prism, a GNOME-only, MIT-licensed personal project by a Framework employee (black `#000000`, lavender `#BDA7F0`, orange `#FF7447`, DM Mono); users on the Framework forum assumed it was KDE and opened a thread titled "13 Pro KDE Plasma theme?". The only Framework theming item for Plasma is a splash screen with a fixed 800x600 GIF and no licence file; the KDE Store also lists a 2026 hardware-control applet (FrameWidge, id 2372171) and a 2024 wallpaper that uses the gear logo (id 2149021). No Framework-oriented Plasma Global Theme exists.
- Hardware-aware defaults have a precedent: SteamOS selects its Steam Deck Global Theme variant by reading `/sys/class/dmi/id/board_name`. Bezel's installer can do the same for Framework models without root.
- Maintenance forecast from observed breakage between Plasma 6.0 and 6.8 (S.5): colour schemes, wallpapers, Konsole schemes and colours-only Plasma Styles had no breaking change; Global Theme metadata had one (6.0) plus the light/dark keys; Aurorae themes were hit at 6.0, 6.3 and 6.6; Kvantum needed engine workarounds for KWin 6.5 and Qt 6.11/6.12; SDDM themes needed new trees at 6.0 and 6.2 and now face a second login manager; compiled styles need work at every release.
- The KDE Store is useful for discovery of data-only parts but cannot be the primary channel for a complete experience: it has no post-install hook, its dependency mechanism (`X-KPackage-Dependencies` with `kns://` URLs, still read at `kpackage/src/kpackage/private/packagejobthread.cpp:305`) cannot express every component, and users have been warned since 2024 that store themes can run arbitrary code.

## A. Community full-package themes

### A.0 What "full package" means in practice

Every studied community theme is a bundle of independently installed components tied together by one Global Theme (`Plasma/LookAndFeel` package) whose `contents/defaults` file names the other components. None of them is a single self-contained artefact. The Global Theme contributes only (a) pointers to components, (b) optionally a panel/desktop layout script, (c) optionally splash and other QML.

What the Global Theme can point to is a fixed list in Plasma 6.8. `plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:418-546` reads exactly these keys from `defaults` [source]:

| `defaults` group | Key(s) | Applied as |
|---|---|---|
| `[kwinrc][org.kde.kdecoration2]` | `ButtonsOnLeft`, `ButtonsOnRight` | title-bar button layout |
| `[kwinrc][org.kde.kdecoration2]` | `library`, `theme`, `NoPlugin` | window decoration |
| `[kwinrc][org.kde.kdecoration2]` | `BorderSize` | border size (note: `BorderSizeAuto` is not read) |
| `[kwinrc][Windows]` | `BorderlessMaximizedWindows` | borderless maximised windows |
| `[kwinrc][Windows]` | `Placement` | window placement policy |
| `[kwinrc][WindowSwitcher]` | `LayoutName` | Alt+Tab switcher |
| `[kdeglobals][KDE]` | `widgetStyle` | application (QStyle) style |
| `[kdeglobals][General]` | `ColorScheme` | colour scheme |
| `[kdeglobals][General]` | `font`, `fixed`, `smallestReadableFont`, `toolBarFont`, `menuFont` | fonts |
| `[kdeglobals][WM]` | `activeFont` | window title font |
| `[kdeglobals][Icons]` | `Theme` | icon theme |
| `[plasmarc][Theme]` | `name` | Plasma Style |
| `[kcminputrc][Mouse]` | `cursorTheme` | cursor theme |
| `[ksplashrc][KSplash]` | `Theme` | splash screen |

Two more groups of `defaults` are read by plasmashell itself, outside the settings module: `[Wallpaper]` (key `Image`, the default wallpaper; `plasma-workspace/wallpapers/defaultwallpaper.cpp:21`) and `[Desktop]` (desktop containment defaults; `plasma-workspace/shell/shellcorona.cpp:152-153`) [source]. KWin's task-switcher settings module also opens the file (`kwin/src/kcms/tabbox/main.cpp:147`). Anything else a theme author writes into `defaults` (several do, see Garuda in B.5) is in none of these code paths. Note also that the splash key is read from `[ksplashrc][KSplash]` (as Breeze's own `defaults` spells it, `plasma-workspace/lookandfeel/org.kde.breeze/contents/defaults:23`); several studied themes still write a top-level `[KSplash]` group, which is not the spelling read at `klookandfeelmanager.cpp:538` (when no splash key is found the manager falls back to the package's own id, so themes that bundle their splash still get it). The complete treatment of `defaults`, the layout script and the apply flow is in 04-global-theme-internals.md; this file only uses the list to judge what the studied themes really achieve.

The second channel is the layout script (`contents/layouts/org.kde.plasma.desktop-layout.js`). It is ordinary Plasma desktop scripting and therefore has access to `ConfigFile(name, group)` and `writeEntry` (`plasma-workspace/shell/scripting/scriptengine.cpp:136,173` [source]). Two studied projects use this to smuggle arbitrary configuration (KWin screen edges, keyboard repeat delay, KRunner position) into a Global Theme: Klassy (A.9) and Garuda (B.5). This is the single most important technique found in this teardown for "a theme that also carries settings".

### A.1 catppuccin/kde (v0.4.0, 2026-08-05)

Source: `catppuccin__kde` (main). Actively maintained for Plasma 6; `CHANGELOG.md` shows seven releases in 2026.

| Aspect | Finding |
|---|---|
| Components shipped | Global Theme (4 flavours x 14 accents x 2 decoration styles), colour schemes (56 `.colors`), Aurorae decorations (8 + Common), splash screens (56), cursors downloaded from a sibling repo release. No Plasma Style (`[plasmarc][Theme] name=default`), no Kvantum, no icons, no SDDM, no wallpaper, no Konsole, no GTK (separate catppuccin ports cover those). |
| Layout | `templates/*.tera` -> `generated/` (committed) -> `install.sh` reads only `generated/`. `Resources/` holds hand-made Aurorae SVG and previews. |
| Variant generation | Whiskers (Tera templates over the canonical palette) run by `just build`; CI runs `just check` to verify `generated/` is a fresh render (README "Development"). Until 0.4.0 the installer generated files with `sed` at install time; the changelog records that move as a deliberate fix (#149). |
| Install | `git clone` + `./install.sh` (interactive: flavour, accent, decoration) or `./install.sh [-q] [-n] [-c dir] F A W auto` (non-interactive). User scope only: `${XDG_DATA_HOME:-~/.local/share}/{color-schemes,aurorae/themes,plasma/look-and-feel,icons}` (`install.sh:94-97`). No root. |
| How the Global Theme is installed | Builds a tarball in `./dist` and runs `kpackagetool6 -t Plasma/LookAndFeel -i X.tar.gz || kpackagetool6 ... -u X.tar.gz` (`install.sh:406-410`). The install-or-upgrade fallback is the idiom to copy. |
| Apply | Asks "Do you want to apply theme? [Y/n]", then `kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false` followed by `plasma-apply-lookandfeel -a NAME` (`install.sh:540-543`). |
| Dependencies | Checks `kpackagetool6`, `kwriteconfig6`, `plasma-apply-lookandfeel`, `wget` exist (`install.sh:275-284`). `metadata.json` also declares `"X-KPackage-Dependencies": ["kns://aurorae.knsrc/api.kde-look.org/2135229"]`. |
| Network at install time | Yes: cursors fetched with `wget` from a GitHub release (`install.sh:435`); `-c` (offline directory) and `-n` (skip) were added in 2026 after user requests (#125, #146). |
| Uninstall | None. No `uninstall.sh`, no flag. |
| Light/dark pairing | None built in. Latte (light) is just another flavour the user must install separately; the installer installs one flavour/accent per run. |
| Honest disclosure | README "Notes" item 3 states the only setting changed outside theme directories (`BorderSizeAuto=false`). |

Recorded breakages, from its own changelog [source: `catppuccin__kde:CHANGELOG.md`]:
- 0.2.6 (2024-03): "ported the whole theme to KDE 6 / plasma 6, install script included".
- 0.2.7 (2026-06): "global theme not showing up in KDE settings on plasma 6 (#111)", "borderless windows now actually apply on install (#120)", "corners bleeding blur past the rounded edge (#122)", "overflow in the modern aurorae theme (#61)", "selection-bar text readable on every accent (#119)". Note the gap: no release between March 2024 and June 2026, during which these bugs were open.
- The installer comment at `install.sh:369` says "plasma-apply-lookandfeel applies every key in defaults verbatim". That is not what the 6.8 code does (fixed key list above) and is precisely why they need the extra `kwriteconfig6` call for `BorderSizeAuto`.

### A.2 vinceliuice/WhiteSur-kde (and the vinceliuice house pattern)

Source: `vinceliuice__WhiteSur-kde` (master). The same author's Orchis-kde, Colloid-kde and Layan-kde follow the same structure with fewer options, so they are described together.

| Aspect | WhiteSur-kde | Orchis / Colloid / Layan |
|---|---|---|
| Components in repo | Aurorae, Kvantum, colour schemes, Plasma Style (`plasma/desktoptheme`), Global Themes (`plasma/look-and-feel`), wallpapers, SDDM theme, Latte layout, `configs/Xresources` | Same set; Colloid adds a Nord variant; Orchis lacks `uninstall.sh` |
| Not in repo | Icons and cursors are separate repositories (WhiteSur-icon-theme, WhiteSur-cursors); GTK theme is a separate repository | same |
| Install script | `install.sh` (216 lines). Root decides scope: UID 0 -> `/usr/share/...`, otherwise `~/.local/share/...` and `~/.config/Kvantum` (`install.sh:5-19`). Plain `cp -r` after `rm -rf` of the previous copy. Flags `-n NAME`, `-c light|alt|dark`, `-w default|opaque|sharp`. | 59 to 96 lines, same scope rule |
| Global Theme install | Copied as a directory into `plasma/look-and-feel`; `kpackagetool6` is not used | same |
| Apply | Not applied. The script ends with "Install finished..."; the user opens System Settings. Kvantum must be applied by hand with `kvantummanager` (README "Recommendations"). | same |
| SDDM | Separate `sddm/install.sh` that must be run as root (refuses otherwise), copies into `/usr/share/sddm/themes`, and selects one of three trees by parsing `plasmashell -v`: `WhiteSur-5.0`, `WhiteSur-6.0`, `WhiteSur-6.2` (`sddm/install.sh`). Three SDDM code trees exist because the Breeze-derived QML changed at 6.0 and again at 6.2. | `sddm/5.0` and `sddm/6.0` |
| Uninstall | `uninstall.sh` (43 lines): `rm -rfv` with name globs in the same directories. Does not restore settings, does not touch SDDM. | Colloid and Layan have one, Orchis does not |
| Layout in Global Theme | Yes. `contents/layouts/org.kde.plasma.desktop-layout.js` creates a top panel (kickoff, appmenu, spacer, system tray, clock) and a bottom dock (`lengthMode = "fit"`, `hiding = "dodgewindows"`, height 64, icon-only task manager with four launchers). Uses only stock applets. | Layan/Orchis similar |
| `defaults` | cursor `WhiteSur-cursors`, colour scheme, icons `WhiteSur-dark`, `widgetStyle=kvantum-dark`, buttons on the left (`ButtonsOnLeft=XAI`), Aurorae decoration, Plasma Style | same shape |
| Dependencies | `X-KPackage-Dependencies` lists seven `kns://...knsrc/api.kde-look.org/ID` entries (colour scheme, Plasma Style, Aurorae, wallpaper, SDDM, icons, cursors) for the KDE Store install path | same shape |
| Variants | Pre-rendered and committed. Light/dark are separate directories; "alt", "opaque", "sharp" multiply them. | Colloid: `-dark`, `-light`, `-round`, `-nord` directories |

Two details are decisive for Bezel:

1. Fractional scaling is handled by shipping a separate Aurorae theme per scale factor. `aurorae/main/` contains `WhiteSur`, `WhiteSur_x1.25`, `WhiteSur_x1.5`, `WhiteSur_x1.75`, `WhiteSur_x2.0` (and the same five for dark and for the "Liquid" variant); the installer loops over `SCALE_VARIANTS=('' '_x1.25' '_x1.5' '_x1.75' '_x2.0')` (`install.sh:24`). The user is expected to pick the decoration that matches their display scale by hand. This is the clearest available proof that SVG (Aurorae) decorations do not scale acceptably on their own, and it matters doubly for Framework hardware, whose panels are designed around fractional scales (see 02-framework-hardware-targets.md). See 09-style-colors-decorations.md for the decoration engine analysis.
2. `widgetStyle=kvantum-dark` in `defaults` makes the theme depend on a third-party style engine that is not installed by the script and that cannot be applied by the Global Theme (Kvantum's own theme selection lives in `~/.config/Kvantum/kvantum.kvconfig`, outside the key list in A.0). If Kvantum is absent the widget style silently falls back.

Anti-pattern found in Colloid-kde: `install.sh:24` runs `cp -rf configs/Xresources "$HOME"/.Xresources` unconditionally. That file hard-codes `Xft.dpi: 96` and font hinting, so installing a theme overwrites the user's X resources and DPI without backup or notice (WhiteSur has the same line commented out).

### A.3 EliverLara/Sweet and EliverLara/Nordic

Source: `EliverLara__Sweet` (nova), `EliverLara__Nordic` (master). These are GTK-first repositories with a `kde/` subdirectory.

| Aspect | Finding |
|---|---|
| Components under `kde/` | Sweet: Kvantum (2 variants), Aurorae (2), colour scheme, cursors (with build script), Konsole colour scheme, SDDM theme, one look-and-feel package. Nordic: the same plus folder-colour icon variants and three look-and-feel packages (Nordic, Nordic-darker, Nordic-bluish). The Plasma Style and the icon theme (candy-icons) live elsewhere. |
| Install method | No installer for the KDE parts. The README covers GTK only. The intended path is the KDE Store ("Get New Global Themes..."), with the Global Theme's `X-KPackage-Dependencies` listing eight `kns://` items (colour scheme, Plasma Style, Aurorae, icons, wallpaper, SDDM, cursors, and a plasmoid). |
| Metadata state in the repository | Sweet's `kde/look-and-feel/` has only `metadata.desktop` (Plasma 5 format, `X-KDE-PluginInfo-Version=0.1`), no `metadata.json`. The Plasma 6 packages on the store are therefore not built from what is visible in the repository as is [source: repo listing]. |
| Layout | Sweet ships `contents/layouts/org.kde.plasma.desktop-layout.js`. |
| Copied shell QML | Sweet's look-and-feel carries its own `contents/lockscreen/`, `contents/logout/`, `contents/components/` and `contents/splash/`: forked copies of Breeze QML. This is the component class that breaks most often across Plasma releases (see synthesis 4). |
| `defaults` | `widgetStyle=kvantum`, colour scheme, icons (`candy-icons`), cursor, Plasma Style, Aurorae decoration. |
| Light variant | None (dark only). |

Sweet is the most downloaded item in the store's Plasma 6 Global Theme category (A.7) and is used as a base by a distribution (Garuda, B.5), which shows a store-distributed theme can be depended on by others; it also shows the cost: Garuda's own defaults pin `library=org.kde.kwin.aurorae.v2` and `theme=__aurorae__svg__Sweet-Dark`, so it must track both KWin's Aurorae plugin id and Sweet's naming.

### A.4 HimDek/Utterly-Round-Plasma-Style and Utterly-Nord-Plasma

Source: `HimDek__Utterly-Round-Plasma-Style`, `HimDek__Utterly-Nord-Plasma` (master).

| Aspect | Finding |
|---|---|
| Split | "Utterly Round" = Plasma Style (translucent and solid) + Aurorae (light/dark x translucent/solid) + Kvantum templates, all designed to follow any colour scheme. "Utterly Nord" / "Utterly Sweet" = Global Themes that combine Utterly Round with a palette, Kvantum theme, Konsole colour scheme, SDDM theme, wallpaper. |
| Build | A `Makefile` whose targets only create upload tarballs per component (`tar -cJf ... --transform=...`), one per KDE Store product. No installer; distribution is store-only. |
| Layout | Yes, and it is the fragile part: the layout script adds third-party applets `org.kde.plasma.simplekickoff`, `org.kde.windowbuttons`, `org.kde.windowtitle`, `org.kde.netspeedWidget`, `com.himdek.kde.plasma.overview`, pulled in through `kns://plasmoids.knsrc/...` dependencies (`look-and-feel/metadata.json:22-32`). |
| README status | Still says "A Global theme for Plasma 5" and tells users to install the Konsole scheme, the Kvantum theme and the icon theme by hand because the store dependency mechanism does not cover them. |
| Colour-scheme following | The Plasma Style uses stylesheet classes so one SVG set works for any scheme. This is the property Bezel wants for accent support. |

### A.5 Bali10050/Darkly (v0.7.0)

Source: `Bali10050__Darkly` (main). A compiled fork of Lightly (itself a Breeze fork).

| Aspect | Finding |
|---|---|
| Components | C++ application style (`kstyle`, built for Qt5 and Qt6), QQC2 style (`qqc2`), C++ window decoration (`kdecoration`), a KWin effect (`kwineffect/floatingTitlebar.cpp`), a Plasma Style (`desktoptheme`, dialogs and widgets only), a colour scheme. GTK and Firefox themes are separate repositories. No Global Theme. |
| Install | Distribution packages first: Fedora Copr, Terra, AUR (`darkly`, `darkly-bin`), Solus, pre-built release packages. Fallback `./install.sh [QT5|QT6|remove]` which runs CMake and `sudo cmake --install`. Nine CI workflows build per distribution (`.github/workflows/`: archlinux, debian, fedora, flatpak, gentoo, kubuntu, neon, opensuse-tw, release). |
| Root | Always (plugins go to system Qt plugin directories). |
| Atomic/immutable distributions | README: on immutable systems the style "won't show as an option in System settings > Application styles without system installation"; the Flatpak part is only a runtime extension whose version must match the KDE runtime. |
| Version coupling | README warning at the top: "If your distro runs a plasma version older than 6.7, the floating titlebar effect will make it crash." A compiled KWin effect is tied to KWin's unstable plugin ABI. |

### A.6 paulmcauley/klassy (branch plasma6.5)

Source: `paulmcauley__klassy` (plasma6.5). A compiled Breeze fork plus the most complete Global Theme design among the studied projects.

| Aspect | Finding |
|---|---|
| Components | C++ application style, C++ window decoration (`library=org.kde.klassy`), `klassy-settings` GUI with presets, generated icon theme (`klassy`, `klassy-dark`), Plasma Styles (`kite-light`, `kite-dark`), colour schemes, four Global Themes, two layout templates. |
| Global Themes | `org.kde.klassykite{dark,light}{bottompanel,leftpanel}.desktop`: the matrix is colour (light/dark) x layout (left panel "recommended for 16:9 laptops", bottom panel "recommended for everything else"). |
| Layout architecture | The layout lives in separate `Plasma/LayoutTemplate` packages (`layout-templates/org.kde.klassy.plasma.desktop.{leftPanel,bottomPanel}`), and each Global Theme's `org.kde.plasma.desktop-layout.js` is three lines: `loadTemplate("org.kde.klassy.plasma.desktop.leftPanel")` plus config writes. One layout definition serves both light and dark themes. |
| Settings carried by the theme | The layout scripts write KWin configuration directly: `const kwinConfig = ConfigFile('kwinrc'); kwinConfig.group = 'Effect-overview'; kwinConfig.writeEntry('BorderActivate', '9')` and `Effect-windowview / BorderActivateAll = 5` (screen-edge actions). `contents/plasmoidsetupscripts/org.kde.plasma.battery.js` sets `showPercentage=true` whenever a battery applet is created. |
| Install | Open Build Service repositories for openSUSE, Debian/Ubuntu, Fedora, Mageia, Arch; or compile (`install.sh` / `uninstall.sh`). Root required. |
| Version coupling | README: "Klassy requires Plasma 6.3, or later"; build instructions say `git checkout plasma6.5`. Branches are named after Plasma versions because the Breeze-derived code must be re-based on each release. Whether a 6.8 branch exists was not confirmed (see open questions). |
| Light/dark | README: "Afterwards, you can set Light/Dark switching for day/night, respectively." |

The README contains the most relevant single sentence in this teardown for the owner's "pick Bezel Dark and everything applies" requirement:

> "NB: you need to initially use the Global Theme settings screen to apply the theme properly; if you intially apply via the Quick Settings screen or the Light/Dark selector then the full Desktop & window layout will not be applied." (`paulmcauley__klassy:README.md`, "Main Kite global theme")

In other words, in current Plasma the layout part of a Global Theme is only applied through the full Global Theme page (where the user can tick "Desktop and window layout"), not through the light/dark quick switch. See 04-global-theme-internals.md for the code path and 10-lab-notes.md for a test.

### A.7 The KDE Store's Plasma 6 Global Theme category

Queried 2027-01-01 through the store's OCS API (`https://api.kde-look.org/ocs/v1/content/data?categories=722&sortmode=down`; category 722 = "Global Themes (Plasma 6)", 399 items) [tested]:

| Rank by downloads | Name | Author account | Downloads | Last changed |
|---|---|---|---|---|
| 1 | Sweet KDE | eliverlara | 1,524,901 | 2026-03-29 |
| 2 | Apple MacOS [WhiteSur-Dark] | vinceliuice | 830,610 | 2025-11-05 |
| 3 | Layan look and feel theme | vinceliuice | 764,660 | 2025-11-27 |
| 4 | Nordic KDE | eliverlara | 597,801 | 2026-03-26 |
| 5 | McMojave LAF | vinceliuice | 466,868 | 2024-10-20 |
| 6 | Ant-Dark KDE | eliverlara | 444,668 | 2026-03-31 |
| 7 | Sweet Ambar Blue LAF Plasma 6 | eliverlara | 442,423 | 2026-03-29 |
| 8 | ChromeOS Global theme | vinceliuice | 385,246 | 2025-10-25 |
| 9 | Apple MacOS theme [WhiteSur] | vinceliuice | 380,348 | 2025-11-05 |
| 10 | Otto | jomada | 322,720 | 2026-03-30 |
| 11 | We10XOS-dark Global Theme | yeyushengfan258 | 305,045 | 2026-03-25 |
| 12 | Sweet Mars LAF Plasma 6 | eliverlara | 286,903 | 2026-03-26 |
| 13 | Edna | jomada | 281,773 | 2026-03-28 |
| 14 | Nothing | jomada | 225,173 | 2026-03-21 |
| 15 | Orchis kde theme | vinceliuice | 213,571 | 2025-10-18 |

Reading: four author accounts own the top fifteen; two of them (eliverlara, vinceliuice) are the families torn down above. Every one of these is an Aurorae + Kvantum (or Aurorae + Breeze) design imitating another platform or a neon/dark aesthetic. There is no widely used store theme with a restrained, hardware-vendor character, and none that is light-and-dark paired by design. Download counts are cumulative and include Plasma 5 history, so they measure reach, not current quality. The jomada themes were not torn down here.

### A.8 Recurring user complaints and failure modes

| Complaint | Evidence | Applies to |
|---|---|---|
| Global Theme does not appear in System Settings on Plasma 6 | catppuccin changelog 0.2.7 "global theme not showing up in KDE settings on plasma 6 (#111)"; TUXEDO changelog 4.0.2 "provide metadata.json instead of metadata.desktop"; Sweet's repository still has only `metadata.desktop` | Any package without valid Plasma 6 `metadata.json` |
| Picking the theme does not apply the panel layout | Klassy README note quoted in A.6; `startplasma.cpp:395-396` returns `KLookAndFeelManager::AppearanceSettings` for the automatic light/dark choice [source] | All Global Themes with layouts |
| Theme silently replaced by Breeze on light/dark switching | Garuda commit 2026-12-29 (B.5) | Themes that do not set the default light/dark look-and-feel keys |
| Pixelated or blurry title-bar buttons at 125% / 150% | "After updating to Plasma 6.6 ... Window decoration buttons (especially Aurorae themes) appear pixelated"; a KDE developer replies "Aurora themes have had a major rewrite in 6.6 ... It could have regressed ... the theme might need some update to take into account the new ABI"; the reporter adds "it's not just aurorae its also application styles ... a kvantum application style"; another user reports blurry tray icons (https://discuss.kde.org/t/non-integer-scaling-application-style-window-decorations-pixelated-on-6-6-with-many-themes/44480, 2026-02, new bug 516219 [community]). Older reports of the same class: bugs.kde.org 472332 "Fractionally Scaled Aurorae Themes Become Pixelated" (closed as duplicate of 475886), 480863 (Oxygen buttons, RESOLVED FIXED 2026-04 per the Bugzilla REST API [tested]). WhiteSur's per-scale Aurorae copies (A.2) are the workaround in the wild | SVG decorations (Aurorae), SVG application styles (Kvantum), SVG tray icons |
| Rounded corners and blur do not match ("korners") | catppuccin 0.2.7 "corners bleeding blur past the rounded edge (#122)"; willow README: "Until Aurorae gets support for a blur mask ..." with a link to bugs.kde.org 395725 | Translucent Aurorae themes |
| Borders/border size not as designed | catppuccin "borderless windows now actually apply on install (#120)", "restore thin/no window borders (#118)"; cause: `BorderSizeAuto` is not applied from `defaults` (A.0) | Any theme wanting a non-default border size |
| Kvantum not applied or missing | vinceliuice READMEs require a manual `kvantummanager` step; Utterly README lists manual installs; Kvantum is not a default package on mainstream KDE distributions | Kvantum-based themes |
| Login-screen theme needs root and breaks across versions | vinceliuice `sddm/install.sh` refuses non-root and carries three version trees; the KDE Store install path for SDDM themes goes through a privileged helper in the SDDM KCM (see 03-plasma-theming-layers.md); CachyOS keeps SDDM overrides only as "transitional" beside plasma-login-manager | SDDM themes |
| Missing applets after an update ("widget not found") | Nobara update script comment (B.8); Garuda "NOT PORTED TO PLASMA 6 YET" | Layouts with non-stock applets |
| Cursor only changes after logout; legacy apps ignore it | catppuccin installer message: "The cursors will fully apply once you log out ... ln -s ~/.local/share/icons/ ~/.icons" | Custom cursor themes |
| Install needs network and fails when a host is down | catppuccin README Note 2 ("store.kde.org being down") and the later `-c`/`-n` flags | Installers that download |
| Nothing to undo an install | catppuccin (no uninstall), Orchis (no uninstall) | Most community themes |
| Third-party themes can run code and have destroyed data | March 2024 incident, E.6 | Store-distributed Global Themes |

## B. Vendor and distribution-grade Plasma customisations

These projects control the whole image, so they install into `/usr` and `/etc`. The value for Bezel is in which mechanism each picks for which kind of setting, and which of those a user-level theme can reuse.

### B.1 SteamOS: steamdeck-kde-presets (Valve)

Source: `steamdeck-kde-presets` (public mirror gitlab.com/evlaV, last commit 2025-05-24; the Plasma 6 state, uses `kwriteconfig6`).

| Mechanism | File | Content |
|---|---|---|
| System default Global Theme | `etc/xdg/kdeglobals` | `[KDE] LookAndFeelPackage=com.valve.vapor.desktop` |
| Hardware-specific variant chosen at boot | `usr/lib/steamos/steamos-set-plasma-theme` + `steamos-set-plasma-theme.service` (oneshot, `WantedBy=multi-user.target`) | Reads `/sys/class/dmi/id/board_name`; if `Jupiter` or `Galileo` (the two Steam Deck boards) runs `kwriteconfig6 --file /etc/xdg/kdeglobals --group KDE --key LookAndFeelPackage com.valve.vapor.deck.desktop` |
| Global Themes | `usr/share/plasma/look-and-feel/com.valve.{vapor,vapor.deck,vgui}.desktop` | `defaults` keeps Breeze for widget style, icons (`breeze-dark`), cursors and decoration (`library=org.kde.breeze`); changes only `ColorScheme=Vapor`, `[plasmarc][Theme] name=Vapor`, `[KSplash] Theme=com.valve.vapor` |
| Per-applet defaults | `contents/plasmoidsetupscripts/org.kde.plasma.kickoff.js`, `...folder.js`, `...systemtray.js` | kickoff icon -> `distributor-logo-steamdeck`; desktop containment wallpaper -> a fixed JPEG; tray tweaks |
| Plasma Style | `usr/share/plasma/desktoptheme/Vapor/{metadata.json,colors}` | Two files only. No SVGs: the style inherits Breeze artwork and recolours it through the `colors` file (`"X-Plasma-API": "6.0"`) |
| Colour schemes | `usr/share/color-schemes/{Vapor,VGUI}.colors` | |
| Fonts | `etc/xdg/kdeglobals [General]` | Noto Sans 11 / 9 |
| Behaviour defaults | `etc/xdg/kscreenlockerrc`, `powerdevilrc`, `kcminputrc`, `baloofilerc`, `ktrashrc`, `kwinrulesrc`, `kded5rc` | no auto-lock; power-button and idle timings per AC/Battery/LowBattery profile; flat pointer acceleration; basic-only indexing; a window rule for the on-screen keyboard; disable `donationmessage`, `plasma-welcome` and `kameleon` kded modules |
| Kiosk locks | `etc/xdg/kdeglobals` | `[KDE Action Restrictions][$i]` and `[KDE Control Module Restrictions][$i]` hide the SDDM and Plymouth KCMs |
| Terminal | `usr/share/konsole/Vapor.{colorscheme,profile}`; default profile set through `[Desktop Entry] DefaultProfile=Vapor.profile` in `/etc/xdg/kdeglobals` | The in-file comment explains they can no longer ship `/etc/xdg/konsolerc` because upstream Konsole now ships that file: a package file conflict forced a workaround through the `kdeglobals` cascade |
| GTK | `usr/share/themes/Vapor/`, `etc/xdg/gtk-3.0/settings.ini`, `etc/xdg/gtk-2.0/gtkrc` | |

Lessons: (1) a vendor look can be three small packages (colour scheme, a two-file Plasma Style, a Global Theme) on top of untouched Breeze; (2) hardware detection by DMI is an accepted way to pick a theme variant; (3) per-applet setup scripts are the supported way to brand the launcher icon and the wallpaper without owning the whole layout; (4) `/etc/xdg` files are for behaviour, the look-and-feel package is for looks.

### B.2 Bazzite (Universal Blue)

Source: `ublue-os__bazzite` (main).

| Mechanism | File | Content |
|---|---|---|
| Re-uses Valve's presets | `spec_files/steamdeck-kde-presets/` | RPM spec plus patches over Valve's package: `kdeglobals.patch` adds `[KScreen] XwaylandClientsScale=false`, a fixed-width font, more KCM restrictions; `bazzite_logo.patch`, `splash.patch`, `vapor-metadata.patch`; separate `kdeglobals-desktop`, `kwinrc`, `plasmarc`, `kscreenlockerrc` for the non-Deck image |
| Fedora cascade directory | `system_files/desktop/kinoite/usr/share/kde-settings/kde-profile/default/xdg/{krunnerrc,kicker-extra-favoritesrc}` | Fedora's `kde-settings` adds this directory to `XDG_CONFIG_DIRS`; Bazzite drops files into it |
| Migration of existing users | `system_files/desktop/kinoite/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/bazzite-pins.js` | A Plasma shell update script: iterates `panels()`, finds `org.kde.plasma.icontasks`, and sets `launchers` only if the current value is empty |
| New-user files | `etc/skel/.config/gtk-4.0/gtk.css`, `etc/skel/.config/kcminputrc` (Deck image: flat acceleration) | |

The update-script mechanism is the upstream answer to "how do changes reach users who already have a layout". It is implemented at `plasma-workspace/shell/scripting/scriptengine.cpp:270-296` [source]: every `*.js` in any `plasma/shells/<shell-id>/contents/updates/` directory found through `QStandardPaths::GenericDataLocation` is run once, and its path is recorded in `plasmashellrc` under `[Updates] performed=`. Two limits follow from the code: the key is the script's full path (renaming or moving a script re-runs it), and line 292 skips any script whose path starts with the user's writable data location, so scripts installed under `~/.local/share` are never executed. Only a system-level install can use this mechanism.

### B.3 CachyOS: cachyos-kde-settings

Source: `CachyOS__cachyos-kde-settings` (default branch). Small, recent, and the cleanest design of the group; its README documents the reasoning for every file.

| Mechanism | File | Content |
|---|---|---|
| Own cascade directory instead of `/etc/xdg` | `etc/xdg/plasma-workspace/env/10-cachyos-kde-settings.sh` | Appends `/usr/share/cachyos-kde-settings/xdg` to `XDG_CONFIG_DIRS`, for Plasma sessions only (scripts in `plasma-workspace/env` are sourced by `startplasma`) |
| Defaults in that directory | `usr/share/cachyos-kde-settings/xdg/kdeglobals` | `[KDE] AnimationDurationFactor=0.25` and `LookAndFeelPackage=org.cachyos.desktop` |
| | `.../xdg/ksmserverrc` | `[General] loginMode=emptySession` (no session restore) |
| | `.../xdg/{baloofilerc,arkrc,gtk-3.0/settings.ini,gtk-4.0/settings.ini}` | indexing, archive tool, GTK dark fallback for first login |
| Global Theme | `usr/share/plasma/look-and-feel/org.cachyos.desktop` | `defaults`: Breeze widget style, `BreezeDark`, `breeze-dark` icons, `[plasmarc][Theme] name=default`, `[Wallpaper] Image=CachyOS-North`, `cursorTheme=capitaine-cursors`, Breeze decoration, `LayoutName=thumbnail_grid`, `[kwinrc][Windows] Placement=Centered` |
| Layout | `contents/layouts/org.kde.plasma.desktop-layout.js` | A lightly edited copy of the upstream default panel: `panel.floating = true`, slightly slimmer height (`2 * Math.round(gridUnit * 2.2 / 2)`), the upstream 21:9 maximum-width rule, kickoff icon set to an absolute SVG path, three pinned launchers, the upstream IME language list |
| Wallpaper | `usr/share/wallpapers/CachyOS-North/metadata.json` | A wallpaper package wrapping an existing image so that "initial desktops, hotplugged monitors, new activities and the lock screen" all resolve it by name (README) |
| Splash | `etc/skel/.config/ksplashrc` (`Engine=none`, `Theme=None`) | README: a "soft default ... for new users without kiosk-locking the Splash KCM" |
| Login screen | `usr/lib/plasmalogin/plasmalogin.conf.d/10-cachyos.conf` (`[Greeter][Wallpaper][org.kde.image][General] Image=...`) and `usr/lib/sddm/sddm.conf.d/*.conf` | Vendor drop-ins for plasma-login-manager and, "transitional", for SDDM (README) |

Two points for Bezel. First, CachyOS changes animation speed globally with one key, `kdeglobals [KDE] AnimationDurationFactor` (0.25 = four times faster than default): this is the "latency/animation speed" knob the owner asked about, and a distribution ships it as a cascading default, not inside the Global Theme (it is not in the key list in A.0). See 05-beyond-theming-configuration.md. Second, CachyOS now configures two display managers, which confirms plasma-login-manager is a real deployment target beside SDDM in the 6.8 era (see 03-plasma-theming-layers.md).

### B.4 Kubuntu: kubuntu-settings (1:26.10.2, 2026-10-05)

Source: `kubuntu-settings-lp` (Launchpad git import of the Ubuntu source package).

| Mechanism | File | Content |
|---|---|---|
| System default Global Theme | `desktop/kf5-settings/kdeglobals:8` (installed under `/usr/share/kubuntu-default-settings/kf5-settings/`, which `desktop/etc/xdg/plasma-workspace/env/env.sh` appends to `XDG_CONFIG_DIRS`) | `LookAndFeelPackage=org.kubuntu.desktop` |
| Three Global Themes | `desktop/theme/look-and-feel/org.kubuntu.desktop`, `org.kubuntulight.desktop`, `org.kubuntudark.desktop` | A base plus explicit light and dark, mirroring upstream's Breeze / Breeze Light / Breeze Dark triple. `defaults` stay on Breeze for style, icons, cursors, decoration; they change `[plasmarc][Theme] name=kubuntu-dark`, `[Wallpaper] Image=Kubuntu`, `[kwinrc][Windows] RollOverDesktops=true` |
| Layout | `desktop/theme/layout-templates/org.kubuntu.desktop.defaultPanel` + a layout script in each Global Theme | Template reuse as in Klassy. The layout script also sets the wallpaper to `file:///usr/share/wallpapers/Kubuntu#day-night` with `DynamicMode=1` (a day/night wallpaper pair). A block that placed desktop icons is commented out with "THESE ARE DISABLED PER KDE BUG 512005" |
| Plasma Styles | `desktop/theme/desktoptheme/kubuntu{,-light,-dark}/` | Each contains only `metadata.json`, `plasmarc` and `icons/start.svgz`; the `colors` file is a packaging symlink to Breeze Dark's (`debian/kubuntu-settings-desktop.links`). `plasmarc` sets `[Wallpaper] defaultWallpaperTheme=Kubuntu`, `[ContrastEffect]`, `[AdaptiveTransparency] enabled=true` |
| Migration | `desktop/theme/shells/org.kde.plasma.desktop/contents/updates/kicker-kickoff-icon.js` | Update script: sets the launcher icon to `start-here-kubuntu` only where the current value is empty (that is, the user never chose one) |
| SDDM | `desktop/sddm/themes/kubuntu{,-light}/` (forked Breeze QML) + `desktop/etc/sddm.conf.d/20-kubuntu.conf` (`[Theme] Current=kubuntu`, cursor theme and size, font) | |
| Other | Konsole profiles, Plymouth themes (with `update-alternatives` in postinst), Plasma Welcome extra page `desktop/plasma/plasma-welcome/extra-pages/01-Kubuntu.qml`, `kcm-about-distrorc` | |

Maintenance evidence from `debian/changelog` (2026): "Do not force the panel clock to use ISO date format (LP: #2148738)", "Kubuntu default panel: Restore Widget showdesktop -> minimizeall", "Write a config file for root to inhibit plasma-welcome autostart". Layout scripts attract a steady trickle of behaviour bug reports even for a distribution.

### B.5 Garuda: garuda-dr460nized (last commit 2026-12-29)

Source: `garuda-dr460nized` (gitlab.com/garuda-linux). The maximal "rice as a distribution default" and the best catalogue of what goes wrong.

| Mechanism | File | Content |
|---|---|---|
| New-user config copies | `etc/skel/.config/{kdeglobals,kwinrc,kcminputrc,kscreenlockerrc,konsolerc,dolphinrc,katerc,baloofilerc,touchpadrc,mimeapps.list}` | Complete config files copied into each new home. `kdeglobals`: Fira Sans fonts, `SingleClick=true`, `LookAndFeelPackage=Dr460nized`, `DefaultDarkLookAndFeel=Dr460nized`, `DefaultLightLookAndFeel=Dr460nized`. `kwinrc`: effect toggles under `[Plugins]` (blur, wobbly windows, magic lamp, scale/squash off), `[Effect-blur]`, `[Effect-wobblywindows]`, a `[Round-Corners]` group for a third-party effect, `[TabBox] LayoutName=coverswitch`, `[Windows] BorderlessMaximizedWindows=true`, `[Xwayland] Scale=1`, `[org.kde.kdecoration2] BorderSizeAuto=false, ButtonsOnLeft=XAI` |
| Global Theme | `usr/share/plasma/look-and-feel/Dr460nized/contents/defaults` | Standard keys (Sweet colours and cursors, BeautyLine icons, `widgetStyle=kvantum-dark`, `library=org.kde.kwin.aurorae.v2`, `theme=__aurorae__svg__Sweet-Dark`) plus non-standard groups: `[kwinrc][Plugins] blurEnabled=true`, `[kwinrc][Effect-blur]`, `[Greeter][Wallpaper][org.kde.image][General]`, `[gtk-3.0/settings.ini][Settings]`, `[.gtkrc-2.0]`, `[kvantum.kvconfig][General] theme=Dr460nized` |
| Layout | `contents/layouts/org.kde.plasma.desktop-layout.js` + two layout templates | Writes `krunnerrc [General] FreeFloating=true`; `kcminputrc [Keyboard] RepeatDelay=250`; the desktop right-click menu entries in `plasma-org.kde.plasma.desktop-appletsrc` using the nested group separator (`"ActionPlugins\x1d0\x1dRightButton;NoModifier"`); then `loadTemplate(...)` for a top panel and a dock; sets a third-party wallpaper plugin (`a2n.blur`) on all desktops |
| Third-party applets in the layout | `layout-templates/org.garuda.desktop.defaultPanel/contents/layout.js` | `org.kde.windowbuttons`, `org.kde.windowtitle` (comment: "Using a fork for Plasma 6"), Panel Colorizer presets; a block for `org.kde.windowappmenu` is commented out with "NOT PORTED TO PLASMA 6 YET" |
| Plasma Style | `usr/share/plasma/desktoptheme/Dr460nized/{metadata.json,colors,plasmarc}` | No SVGs; `plasmarc` sets `[Settings] FallbackTheme=breeze-dark` |
| First-run hook | `etc/skel/.config/autostart/initial-setup.desktop` | A self-deleting autostart entry that runs one `sed` and removes itself |

Observations:
- The non-standard groups in `defaults` are not in the key list that `klookandfeelmanager.cpp` applies (A.0) [source]. Garuda backs every one of them with an `/etc/skel` copy, which suggests the `defaults` entries are documentation or leftovers, not the working mechanism. The Kvantum theme in particular is selected through skel/package files, not through the Global Theme.
- The same setting appears with different values in two places: the layout script writes `RepeatDelay=250` while `etc/skel/.config/kcminputrc` has `RepeatDelay=600`. Whichever runs last wins. Two sources of truth drift.
- The most recent commit (2026-12-29) is "fix: set the default dark/light look to Dr460nized, so it doesn't set Breeze instead". Plasma's light/dark switch reads `kdeglobals [KDE] DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel` (`plasma-workspace/kcms/lookandfeel/lookandfeelsettings.kcfg:12-19`, defaults `org.kde.breeze.desktop` / `org.kde.breezedark.desktop` [source]). Read together with the kcfg defaults, a theme that sets only `LookAndFeelPackage` gets swapped for Breeze or Breeze Dark when the light/dark switch fires (inference from the defaults plus Garuda's commit message; confirm in the lab, see 10-lab-notes.md). Garuda fixed exactly this in December 2026. Bezel must set both keys (to `Bezel Light` and `Bezel Dark`).
- `/etc/skel` only affects accounts created afterwards and is never updated; existing users keep old files forever. It also shadows every later change of defaults in `/etc/xdg` for those keys.

### B.6 KDE neon and KDE Linux (the "no customisation" reference)

Source: `neon-settings` (invent.kde.org/neon/neon/settings, 2026-11-27), `kde-linux` (invent.kde.org/kde-linux/kde-linux, 2026-12-29).

Neither ships a look-and-feel package, layout, colour scheme or `kdeglobals` override. neon's settings package contains environment scripts under `etc/xdg/plasma-workspace/env/`, `kcm-about-distrorc`, `discoverrc`, fontconfig snippets, apt and polkit policy. KDE Linux's image overlay (`mkosi.extra/`) contains `etc/xdg/{kcm-about-distrorc,baloofilerc,kde-builder.yaml}`, PAM files and similar. Both are stock upstream Plasma. Consequence for Bezel: on these systems (and on Fedora KDE, Arch, openSUSE, which are close to stock) the "before" state is exactly Breeze with upstream defaults, which is the only baseline a user-level theme can safely assume, and the right one to restore on uninstall.

### B.7 TUXEDO OS: tuxedo-theme-plasma 4.0.2 (the closest "hardware vendor" analogue)

Source: the Debian package `tuxedo-theme-plasma_4.0.2~tux1_all.deb` from the TUXEDO OS apt repository (`txos.tuxedocomputers.com/ubuntu`, suite noble), unpacked and read; not installed. Related packages in the same index: `tuxedo-kde-artwork`, `sddm-theme-tuxedo`, `tuxedo-wallpapers-2404`, `tuxedo-grub-theme`, `calamares-branding-tuxedo`.

| Mechanism | File | Content |
|---|---|---|
| System default | `etc/xdg/kdeglobals` | `[KDE] LookAndFeelPackage=org.tuxedotwilight.desktop`, `SingleClick=false`; `[General] XftAntialias/XftHintStyle/XftSubPixel`, `DeviceLedsAccentColored=false` |
| Three Global Themes | `usr/share/plasma/look-and-feel/org.tuxedo.desktop` (light), `org.tuxedodark.desktop`, `org.tuxedotwilight.desktop` (light applications with dark shell, the default) | `defaults` keep Breeze widget style, Breeze decoration, Breeze cursors; they change `ColorScheme=TUXEDOLight/TUXEDODark`, `Icons Theme=tuxedo-breeze(-dark)`, `[plasmarc][Theme] name=tuxedo-light/dark`, `[Wallpaper] Image=Tuxedo_2024`, splash |
| Icons | `usr/share/icons/tuxedo-breeze{,-dark}/` | A thin overlay theme with only `apps/48x48` and `places/*` directories (branding icons and folder colours) that inherits Breeze |
| Plasma Styles | `usr/share/plasma/desktoptheme/tuxedo-{light,dark}/{metadata.json,colors,plasmarc}` | No SVGs. `plasmarc`: `[Wallpaper] defaultWallpaperTheme=Tuxedo_2024`, `[ContrastEffect]`, `[AdaptiveTransparency] enabled=true` |
| Layout | `usr/share/plasma/layout-templates/org.tuxedo.desktop.defaultPanel` + a two-statement layout script (`loadTemplate(...)`, set `org.kde.image` as wallpaper plugin) | |
| Forked shell QML | `contents/components/*.qml` (17 files), `contents/logout/`, `contents/loginmanager/`, `contents/osd/`, `contents/runcommand/`, `contents/splash/` | Copies of Breeze's look-and-feel QML |
| New-user files | `etc/skel/.config/{kded5rc,kscreenlockerrc,ksplashrc}` | disable two kded modules; no auto-lock, lock-screen wallpaper; splash |
| Login screen | `etc/sddm.conf.d/kde_settings.conf` and `usr/lib/sddm/sddm.conf.d/tuxedo-theme.conf` (`[Theme] Current=tuxedo`) | |

Changelog evidence (`usr/share/doc/tuxedo-theme-plasma/changelog.gz`): 4.0.2 (2025-02-25) "provide metadata.json instead of metadata.desktop" (fixing their issue 520): a hardware vendor shipped Plasma 6 for about a year with Plasma 5 metadata in its own theme package; 3.0.3 (2024-06) "deaktivate 'Follow accent color'"; 3.0.2 (2024-05) "set session to plasmax11".

TUXEDO's recipe is the same as Valve's and Kubuntu's: stay on Breeze for everything compiled, and brand through colour schemes, a recoloured Plasma Style without artwork, an overlay icon theme, a wallpaper, a layout template and a light/dark/twilight triple of Global Themes.

### B.8 Nobara: kde-nobara (in Nobara-Project/nobara-core-packages)

Source: `Nobara-Project__nobara-core-packages:kde-nobara/` (default branch). The most instructive vendor package for Bezel because it solves "things a Global Theme cannot apply" with a small companion script instead of shipping whole config files.

| Mechanism | File | Content |
|---|---|---|
| System defaults | `etc/xdg/kdeglobals` (`LookAndFeelPackage=org.nobaraproject.desktop`, fonts, `[KScreen] ScaleFactor=1`), `etc/xdg/kwinrc` (`[Plugins] blurEnabled=true`, `[Desktops] Number=4, Rows=1`), `etc/xdg/plasmarc`, `etc/xdg/ksplashrc`, `etc/xdg/kcminputrc`, `etc/xdg/kscreenlockerrc`, `etc/xdg/breezerc` | `breezerc`: `[Common] OutlineEnabled=false`, `OutlineIntensity=OutlineOff` (comment: "Plasma 6.8 Breeze: no outline around windows"), `[Style] ViewDrawTreeBranchLines=false` |
| Global Theme | `usr/share/plasma/look-and-feel/org.nobaraproject.desktop` | Breeze widget style and decoration; own colour scheme, Plasma Style (with real SVGs under `dialogs/`, `widgets/`), Papirus-Dark icons, wallpaper, splash; `plasmoidsetupscripts` for kickoff, systemtray, folder |
| Layout | `layout-templates/org.kde.plasma.desktop.nobaraPanel` with four own plasmoids (`org.nobaraproject.appmenu`, `.workspaces`, `.session`, `com.kde.plasma.nobara.runcommand`) | Own applets are shipped in the same package, so the layout never references something that may be missing |
| Extras applier | `.../org.nobaraproject.desktop/nobara-apply-theme.sh` (45 lines), started from the Nobara panel at Plasma start | Exits unless the theme is active (`grep -qs 'name=Nobara' ~/.config/kdedefaults/plasmarc`). Then, once each, guarded by marker files in `~/.config`: sets the GTK theme with `gsettings`, copies `/etc/xdg/breezerc` into the home only if the user has none, enables `kdeglobals [General] accentColorFromWallpaper` via `kwriteconfig6 --notify`, and inserts one `@import` line for a libadwaita colour sheet into `~/.config/gtk-4.0/gtk.css` right after KDE's own `@import 'colors.css';` |
| Extras cleaner | `nobara-clean-theme.sh` (7 lines) via `systemd --user` units `nobara-clean-theme-login.service` / `-logout.service` enabled by `usr/lib/systemd/user-preset/*.preset` | If the theme is no longer active: delete the markers and remove the inserted `@import` line |
| Reactive companion | `nobara-folder-colors.path` (`PathChanged=%h/.config/kdeglobals` and `%h/.config/kdedefaults/plasmarc`) + `.service` running a 269-line script | Re-tints Papirus folder icons whenever the accent colour changes |
| Migration | `usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/nobara-stock-showdesktop.js` | Replaces their removed custom "Peek at Desktop" applet with the stock one at the same panel index, in panels and on desktops, then removes the old one "which would otherwise show as 'widget not found'" |

What to take from Nobara:
- "Is my theme the active one?" is answered by reading `~/.config/kdedefaults/`. When a Global Theme is applied, Plasma writes the theme's choices as defaults into that directory, which `startplasma` puts on the config path (`plasma-workspace/startkde/startplasma.cpp:421-426`; tests in `plasma-workspace/libklookandfeel/autotests/lookandfeelmanagertest.cpp:24` [source]). Nobara's `/etc/xdg/package` file holding just `org.nobaraproject.desktop` mirrors the file Plasma keeps as `kdedefaults/package` (see 04-global-theme-internals.md for the exact contents of that directory).
- Extras are applied once and recorded, user choices made afterwards are respected ("Turning wallpaper colours off in System Settings afterwards is kept"), and everything is undone when the user picks another Global Theme. This is the lifecycle Bezel needs for every setting that the Global Theme key list (A.0) cannot carry.
- Removing or renaming an applet that is referenced by users' existing layouts requires an update script, or users see a "widget not found" placeholder.

### B.9 Not obtained: Slimbook and Manjaro

- Slimbook: no public repository or package for a Plasma look-and-feel could be located (guessed GitHub repository names returned 404; two web searches returned nothing relevant). Not analysed. [unverified] that Slimbook OS ships its own Global Theme.
- Manjaro: `gitlab.manjaro.org/profiles-and-settings/manjaro-kde-settings` returned HTTP 502 during this research, so the current tree was not read. From memory [unverified]: Manjaro ships `/etc/skel` config copies plus its own Breath themes (Plasma Style, colour schemes, SDDM, a look-and-feel package), i.e. the Garuda approach in milder form. Re-check before relying on it.

### B.10 Vendor techniques and whether a user-installable theme can reuse them

| Technique | Used by | What it is good for | Reusable by Bezel? |
|---|---|---|---|
| Own Global Theme that keeps Breeze for widget style, decoration, cursors | Valve, TUXEDO, Kubuntu, CachyOS, Nobara | Lowest maintenance; survives every Plasma update | Yes. This is the default recommendation |
| Light + dark (+ twilight) Global Theme set | Kubuntu, TUXEDO, upstream Breeze | Plasma's light/dark switch | Yes, required: "Bezel Light" and "Bezel Dark" |
| `DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel` in `kdeglobals [KDE]` | Garuda (fix of 2026-12-29) | Keeps the automatic/quick light-dark switch inside the theme family | Yes, via the installer (`kwriteconfig6`); cannot be set from `defaults` |
| Plasma Style consisting of `metadata.json` + `colors` (+ `plasmarc`), no SVGs | Valve, Garuda, TUXEDO, Kubuntu | Shell recolouring with zero artwork maintenance | Yes |
| Overlay icon theme that inherits Breeze and replaces a few icons | TUXEDO (`tuxedo-breeze`), Kubuntu (start-here icon symlinked into Breeze) | Branding without maintaining thousands of icons | Yes (user scope: `~/.local/share/icons/`) |
| Layout as a separate `Plasma/LayoutTemplate`, loaded from each Global Theme's layout script | Klassy, Kubuntu, TUXEDO, Garuda, Nobara | One layout for light and dark; also appears under "Add Panel" | Yes |
| `plasmoidsetupscripts/<applet-id>.js` | Valve, Nobara, Klassy | Per-applet defaults whenever an applet is created while the theme is active (launcher icon, battery percentage) | Yes |
| `ConfigFile(...)`/`writeEntry` in the layout script | Klassy, Garuda | Writing KWin, KRunner, input settings when the layout is applied | Yes, but only runs when the layout is applied (not on light/dark switch) and leaves no record for uninstall |
| `/etc/xdg/<rc>` system defaults | Valve, Nobara, TUXEDO, Kubuntu | Behaviour defaults below user config; upgrade cleanly; user changes always win | Only in a system-wide (root) install mode |
| Own cascade directory added to `XDG_CONFIG_DIRS` by a `plasma-workspace/env/*.sh` script | CachyOS, Kubuntu, Fedora/Bazzite (`kde-settings`) | Same as `/etc/xdg` without file conflicts with other packages; Plasma sessions only | Partly. `startplasma` sources `plasma-workspace/env/*.sh` from every config location (`plasma-workspace/startkde/startplasma.cpp:308-337` [source]), which includes `~/.config`, so a user-scope variant is conceivable; needs testing (see open questions) |
| `~/.config/kdedefaults/` | Plasma itself; read by Nobara | Where Global Theme choices land as per-user defaults | Read it to detect the active theme; do not write to it |
| Shell update scripts `plasma/shells/org.kde.plasma.desktop/contents/updates/*.js` | Bazzite, Kubuntu, Nobara | One-time migration of existing users' panels | System install only: scripts under `~/.local/share` are skipped (`plasma-workspace/shell/scripting/scriptengine.cpp:292` [source]) |
| `/etc/skel` config copies | Garuda, TUXEDO (3 files), CachyOS (1 file), Bazzite (few) | New accounts only | No. Not applicable to a theme, and the wrong tool anyway |
| systemd user units (`.path`/`.service`) reacting to config changes | Nobara | Keeping derived assets in sync with the accent colour | Possible in user scope (`~/.config/systemd/user/`), but adds a background component; only if a concrete need appears |
| DMI-based variant selection | Valve (`/sys/class/dmi/id/board_name`) | Hardware-specific defaults | Yes, in the installer: readable without root (see 02-framework-hardware-targets.md for Framework's DMI strings) |
| Kiosk locks (`[$i]`, `KDE Action Restrictions`) | Valve, Bazzite | Locking settings | No. Never appropriate for a theme |
| Vendor drop-ins for SDDM (`/usr/lib/sddm/sddm.conf.d/`) and plasma-login-manager (`/usr/lib/plasmalogin/plasmalogin.conf.d/`) | CachyOS, Kubuntu, TUXEDO | Login screen theme and wallpaper | Root only, and two display managers to support |

## C. Installer UX lessons from outside KDE

Sources: `basecamp__omarchy` (4.0.0.alpha), `HyDE-Project__HyDE`, `mylinuxforwork__dotfiles` (ML4W), `zachfeldman__gnome-prism`. end-4/dots-hyprland was not downloaded; nothing below relies on it.

| Project | Entry point | State handling | Update | Uninstall | Lesson for Bezel |
|---|---|---|---|---|---|
| Omarchy | One command that bootstraps a full system; afterwards an `omarchy` command with subcommands | 518 timestamp-named scripts in `migrations/`; `bin/omarchy-migrate` runs each pending one once and records it under `~/.local/state/omarchy/migrations` | `omarchy update` = pull + migrations + package update; `omarchy-snapshot` before risky steps; `omarchy-refresh-<component>` resets one component's config to the shipped default | `omarchy-reinstall*`; no true uninstall (it is an OS layer) | Versioned, idempotent, run-once migrations with a state directory; a per-component "reset to shipped default" command; themes as data (`themes/<name>/colors.toml`) rendered through templates (`default/themed/*.tpl`) into every application |
| HyDE | `Scripts/install.sh` with composable flags (`-i` install, `-r` restore, `-s` services, `-p` pre-install) and a dry-run flag | `Scripts/restore_cfg.psv`: a manifest with one line per path and a policy flag (P = populate only if absent, S = sync/overwrite listed files, O = overwrite, B = backup). Every overwritten file is first moved to `~/.config/cfg_backups/<timestamp>/` | Re-run restore; `Scripts/migrations/` | `Scripts/uninstall.sh` (100 lines): walks the same manifest, moves files to a timestamped `_remove` backup, then prints the paths it does not clean (fonts, icons, old backups) | A declarative manifest with a per-file policy is what makes backup, update, dry-run and uninstall all fall out of one data file |
| ML4W | `bash <(curl -s https://ml4w.com/os/stable)`; stable and rolling channels; a `.dotinst` descriptor consumed by a separate installer app | Installer app manages backups and protected files | Channel-based | Through the installer app | Two channels (stable/rolling) are cheap to offer once releases are tagged |
| gnome-prism | `git clone` + `./scripts/install.sh [--prefix] [--with-screensaver]` | `set -euo pipefail`; refuses to run as root for a per-user theme (`install.sh:132`); "What the install script does" section in the README; merges into existing JSON settings instead of replacing them (editor settings); `tests/test_scripts.sh` (327 lines) | Re-run | `scripts/uninstall.sh` (153 lines): removes installed paths and `gsettings reset`s the keys it set | Refuse root for user installs; document every side effect; test the scripts; reset settings on uninstall |

What users praise, as far as the projects' own design reveals it: one command, a visible list of what will change, automatic timestamped backups, a working uninstall, and idempotent re-runs. What goes wrong, as their code comments record: piping a remote script into a shell hides what runs; restores that re-apply migrations each time (HyDE `install.sh` comment referencing its issue 2103, "conflict every single restore, forever"); partially applied state ("The theme state is incomplete, so the session would start without colours", HyDE `install.sh:609`); installers that escalate to `sudo` to add packages (gnome-prism installs `curl` and a shell extension through the system package manager).

Transferable rules:
1. One manifest of every file written and every config key changed, with the previous value, stored under `~/.local/state/bezel/` (or `$XDG_STATE_HOME`). Install, update, verify and uninstall all read it.
2. Never overwrite a user file wholesale. Change keys (`kwriteconfig6`) or, where a file must be edited, insert a marked line that can be removed (Nobara's `@import`).
3. Run-once migrations keyed by id, recorded in the state directory.
4. No `sudo` inside the main installer. Root-only extras (login screen, boot splash, system-wide install) go into a separate, clearly named step.
5. A `--dry-run` that prints the plan, and a `doctor`/`status` command that reports which parts are active.

## D. Framework-flavoured prior art

### D.1 gnome-prism (zachfeldman/gnome-prism): the look in the Framework Laptop 13 Pro marketing images

- What it is: a GNOME theme by a Framework employee, published as "an unofficial personal side project". In the Framework forum thread "13 Pro KDE Plasma theme?" a user asked "Can anyone ID the KDE theme used in the 13 Pro announcement?" and the author's answer was relayed: "As a personal side-project, I coded this up as a GNOME theme [...] and have been using it as my daily driver" (https://community.frame.work/t/13-pro-kde-plasma-theme/82042, 2026-04 [community]). A second thread, "Framework 13 Pro Cool Theme" (https://community.frame.work/t/framework-13-pro-cool-theme/82025 [community]), shows users assumed it was KDE ("Looks like KDE with some high contrast theme, and custom icons"; "it really is a GNOME theme with Dash-to-Dock in spite of the Plasma logo on the menu button on some screenshots") and asked whether Framework would release it.
- Look: dark, high-contrast, outlined. Design tokens from its README: background `#000000`, accent/stroke `#BDA7F0` (lavender), highlight `#FF7447` (orange), surface `#191919`; font DM Mono (downloaded by the installer). See 01-framework-brand-and-design.md for how these relate to Framework's brand colours.
- Build: `themes/gnome-prism/{gnome-shell,gtk-3.0,gtk-4.0}` CSS, an icon theme (`icons/gnome-prism/{scalable,256x256}`), one wallpaper JPEG, per-application themes under `apps/` (kitty, ghostty, tilix, firefox, vivaldi, vscode, cursor, mixxx), a Dash to Panel configuration, and 3,100 lines of shell (`install.sh` 869, `setup_bottom_panel.sh` 1,321, `uninstall.sh` 153, tests 327).
- Licence: MIT (theme); an optional screensaver extension lives in a separate repository under AGPL-3.0 "to avoid mixing licenses in one repo" (README).
- Ports: `leverarchfile/prism-port` ports the palette to a tiling-WM stack (https://community.frame.work/t/unofficial-framework-13-pro-theme-for-linux-ported-to-a-tiling-wm/85026, 2026-09 [community]); the gnome-prism author welcomed it in the thread.
- Gap: there is no KDE Plasma port, although the community's first guess was that the marketing theme was Plasma and a forum thread literally titled "13 Pro KDE Plasma theme?" exists. This is the clearest demand signal found for Bezel. A Plasma theme that can offer a Prism-like palette (as one of its variants or as an accent preset) answers an already-asked question; being MIT-licensed, the palette and conventions can be referenced with attribution. Whether Bezel should resemble it at all is a brand decision for 01-framework-brand-and-design.md.

### D.2 NL-TCH/Frame.Work_SplashScreen-KDE

- What it is: three Plasma splash screens (`FrameWorkx100`, `x150`, `x200`: the same animation at three speeds), each a `Plasma/LookAndFeel` package that contains only `contents/splash/` and a preview. Published on the KDE Store (install path in the README: System Settings > Appearance > Splash Screen > Get New, search "framework") and announced at https://community.frame.work/t/framework-splashscreen-for-kde-and-maybe-gnome/12486 [community].
- Build: `Splash.qml` (70 lines, `import QtQuick 2.5`) shows an animated GIF of the Framework logo at a fixed `width: 800; height: 600` over a black JPEG. Both `metadata.desktop` and `metadata.json` are present; the JSON description says "For Plasma 6".
- Quality: fixed pixel size (not scaled for HiDPI or 3:2 panels; the second post in the forum thread already reports the logo looking scaled/squashed), raster GIF, speed variants implemented as three separate packages.
- Licence: no LICENSE file; metadata says "Apache"; the animation is credited to a forum fan-art post. It uses Framework's logo without any stated permission.
- Takeaway: a splash-only look-and-feel package is a valid, tiny artefact; Bezel should do the same thing properly (vector, scale-aware, its own artwork, no Framework logo unless permission is clarified; see 01 for trademark notes).

### D.3 doncsugar/willow-theme

- What it is: "A Windows 11 style demo for KDE Plasma" (README first line). It is not Framework-branded; it is relevant as a single-designer attempt at a complete, restrained, light-first Plasma look.
- Contents: `plasma-style/` (WillowLight, WillowDark, "-Small" variants, WillowSpectrum, each with solid and translucent trees and an `src/` directory of working files), `aurorae-themes/`, `color-schemes/`, `global-themes/`, `sddm-themes/`, `willow-icons/` (an icon pipeline on top of a third-party icon pack), `wallpaper-renders/`, a `todo` file. GPL-3.0.
- Install: none. The README is a long manual set-up guide ("Some of this may be automated in the future"): install Lightly and set its corner radius to 5 px by hand, copy icons into another icon theme's `actions/22/`, rearrange Dolphin's toolbar item by item, choose "No Side Borders", remove a title-bar button, optionally install a shader effect to work around a blur-corner bug (links bugs.kde.org 395725).
- Takeaway: it documents exactly the class of settings that sit outside every Plasma theming mechanism (application toolbar layouts, style-engine options such as corner radius, decoration border size). A theme that needs them either automates them with an installer or accepts that most users will never apply them. It also depends on Lightly, which is unmaintained (Darkly is its fork, A.5), so the "blur" variant no longer has a maintained base.

### D.4 Other Framework-themed items found

| Item | What | Source |
|---|---|---|
| Framework13-Grub-Theme (Pat-79) | GRUB theme built around the Framework boot logo, positioned to match the firmware logo | https://community.frame.work/t/grub-framework-theme/48377 [community] |
| Plymouth variant of the splash animation | Mentioned in the splash thread | https://community.frame.work/t/framework-splashscreen-for-kde-and-maybe-gnome/12486 [community] |
| "Framework Fan Art" thread | Community wallpapers and logo art (source of the splash animation) | https://community.frame.work/t/framework-fan-art/6626 [community] |
| FrameWidge (KDE Store id 2372171, 2026) | Plasma 6 applet for fan, power and battery control on Framework laptops; not a theme | https://store.kde.org/p/2372171 [tested: OCS API] |
| "zerosketchbook's 'Dawn' and the Framework logo" (KDE Store id 2149021, 2024) | Single fan wallpaper using the gear logo, 4 downloads | https://store.kde.org/p/2149021 [tested: OCS API] |
| KDE Plasma 6 wallpaper contest (2023) | Prize was a Framework Laptop 13; shows an existing KDE-Framework relationship | https://dot.kde.org/2023/08/14/calling-all-artists-plasma-6-wallpaper-contest/ [docs] |

Gaps: no Framework-oriented Plasma Global Theme, colour scheme, Plasma Style, wallpaper set designed for 3:2 / 16:10 panels, or login-screen theme was found. Wallpaper material is covered in 07-wallpapers-and-assets.md.

## E. Tools

### E.1 konsave (Prayag2/konsave)

A Python CLI that saves, applies, exports (`.knsv` archive) and imports "profiles": copies of a list of config files and data directories defined in `konsave/conf_kde.yaml`. The `save:` list is the best community-maintained inventory of which files make up a Plasma customisation: `kdeglobals`, `kwinrc`, `kwinrulesrc`, `plasmarc`, `plasmashellrc`, `plasma-org.kde.plasma.desktop-appletsrc`, `kcminputrc`, `kglobalshortcutsrc`, `krunnerrc`, `kscreenlockerrc`, `ksmserverrc`, `ksplashrc`, `breezerc`, `gtk-2.0/3.0/4.0`, `Kvantum`, `konsolerc`, `dolphinrc`, plus entries "Added for Plasma 6.x compatibility" (`kwinoutputconfig.json`, `plasmanotifyrc`, `xdg-desktop-portal-kderc`, ...).

Why it is the wrong delivery vehicle for Bezel: it replaces whole files. `plasma-org.kde.plasma.desktop-appletsrc` and `kwinoutputconfig.json` contain machine-specific state (screen ids, output names, scale factors), and `kdeglobals` contains unrelated user preferences. Applying someone else's profile overwrites all of it. Useful for Bezel only as (a) a checklist of files to consider, and (b) something to recommend to users as a backup before installing.

### E.2 plasma-manager (nix-community/plasma-manager)

A Home Manager module set that configures Plasma declaratively (modules: `workspace`, `panels`, `kwin`, `shortcuts`, `hotkeys`, `input`, `fonts`, `powerdevil`, `kscreenlocker`, `krunner`, `window-rules`, `session`, `spectacle`, `apps`, `files`). How it applies things is a proven, version-tolerant recipe [source: `nix-community__plasma-manager:modules/`]:

| What | How plasma-manager does it |
|---|---|
| Arbitrary config keys | `script/write_config.py` writes individual keys through KConfig semantics, with optional `[$i]` (immutable) and `[$e]` markers |
| Global Theme, Plasma Style, cursors, colour scheme, icons | `plasma-apply-lookandfeel -a X`, `plasma-apply-desktoptheme X`, `plasma-apply-cursortheme X [--size N]`, `plasma-apply-colorscheme X`, and `$libexec/plasma-changeicons X` (`modules/workspace.nix:544-570`), run from an autostart script "only on the first login ... until we change the settings again" |
| Panels and widgets | Generates a Plasma desktop script and runs it with `qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat script.js)"` (`modules/startup.nix:166`) |
| Services needing a restart | Lists `plasma-plasmashell` as the systemd user service to restart for panel changes (`modules/panels.nix:30`) |
| Capturing an existing setup | `rc2nix` converts current rc files to its format; the README warns it "isn't perfect" |

The README states it "supports both plasma 5 and plasma 6" with `trunk` focused on Plasma 6. For Bezel: (1) the `evaluateScript` D-Bus call is the way to apply or re-apply a layout on demand without going through the Global Theme page; (2) the `plasma-apply-*` tools are the stable command-line surface; (3) a ready-made plasma-manager snippet in the Bezel README serves NixOS users, who cannot use an imperative installer.

### E.3 kde-material-you-colors (luisbocanegra)

A Python daemon plus Plasma widget that generates light and dark colour schemes from the current wallpaper and keeps them applied: it watches wallpaper and light/dark changes over D-Bus and regenerates `.colors` files, Konsole colour schemes, KSyntaxHighlighting themes, pywal output, and title-bar opacity for Klassy and SierraBreezeEnhanced (`src/kde_material_you_colors/utils/{plasma,konsole,ksyntax,titlebar,kwin,pywal}_utils.py`). Installation is `pipx` plus a widget from the store plus an optional screenshot helper; Plasma 5 support is frozen at an old version. For Bezel it demonstrates two things: runtime generation of `.colors` files works well (the format is simple enough to template), and a long-running helper is a heavy dependency for what Plasma now offers natively (`accentColorFromWallpaper`, used by Nobara in B.8). Bezel should generate variants at build time and rely on Plasma's own accent mechanism at run time.

### E.4 Kvantum (tsujan/Kvantum, V1.1.10)

- Theme format: a directory `NAME/` containing `NAME.kvconfig` (INI: a `[%General]` section with engine options such as `composite`, `translucent_windows`, `blurring`, `scroll_width`, `menu_shadow_depth`, followed by per-widget sections with colours, frame and interior sizes) and `NAME.svg` (one SVG holding every widget element by id). Dark variants are separate `NAMEDark.kvconfig/.svg` pairs in the same directory (as in `vinceliuice__WhiteSur-kde:Kvantum/WhiteSur/`).
- Locations (`Kvantum/INSTALL.md:220-224`): user `~/.config/Kvantum/NAME/` (also `~/.themes/NAME/Kvantum/`), system `/usr/share/Kvantum/NAME/` (also `/usr/share/themes/NAME/Kvantum/`).
- Selection: the active theme is stored in `~/.config/Kvantum/kvantum.kvconfig` (`[General] theme=NAME`) and normally set with `kvantummanager`; the Qt style must separately be set to `kvantum` (Plasma: `widgetStyle=kvantum` or `kvantum-dark`; elsewhere `QT_STYLE_OVERRIDE=kvantum`, `INSTALL.md:192`).
- How themes ship it: copy the directory (vinceliuice installers), a store zip (Utterly), or a distribution package; none of the studied installers writes `kvantum.kvconfig`, so the user must open Kvantum Manager. Garuda lists `[kvantum.kvconfig][General] theme=...` in its Global Theme `defaults`, which Plasma does not read (A.0).
- Coupling to Qt/KWin releases, from its own `ChangeLog`: 1.1.9 "workaround for a regression that started with the blur effect of KWin 6.5", "Removed the workaround for RTL menus of Qt 6.11", "workaround ... for local URLs in Qt 6.12"; 1.1.7 "workaround for a backward incompatible change in the behavior of submenus of Qt 6.11 on Wayland". Kvantum is actively maintained, and it needs to be.
- Cost: a second engine to install (not present by default on any mainstream KDE distribution), a second light/dark switch that Plasma does not drive (the Kvantum theme does not change when the Plasma colour scheme changes unless the theme follows the palette), QML/Kirigami applications are reached only indirectly, through the qqc2-desktop-style bridge that paints Qt Quick controls with the active QStyle (not verified here how completely Kvantum covers that path), and, per the Plasma 6.6 forum report in A.8, an SVG-based Kvantum style showed the same fractional-scaling artefacts as SVG decorations.

### E.5 plasma-sdk in 6.8

`plasma-sdk/CMakeLists.txt:96-101` builds six tools [source]:

| Tool (binary) | Purpose | Use for Bezel |
|---|---|---|
| `lookandfeelexplorer` | Creates/edits a Global Theme package in `~/.local/share/plasma/look-and-feel/`: metadata, previews, and two "dump" actions. "Defaults from current setup" writes widget style, colour scheme, icons, Plasma Style, cursor, switcher layouts and decoration from the running session (`lookandfeelexplorer/lnflogic.cpp:141-182`); "Layout from current setup" calls D-Bus `org.kde.PlasmaShell.dumpCurrentLayoutJS` and saves the result as `contents/layouts/org.kde.plasma.desktop-layout.js` (`lnflogic.cpp:96-118`) | Prototype the layout visually, dump it, then hand-clean the generated JS. Note the dump contains absolute values for the author's screen |
| `plasmathemeexplorer` | Browses every SVG element of a Plasma Style against `themeexplorer/src/themeDescription.json`, shows which are present/missing, and has a colour editor for the style's `colors` file (`themeexplorer/src/coloreditor.h`) | Authoring and checking the Plasma Style, in particular the `colors` file of a no-SVG style |
| `iconexplorer` | Icon theme browser (successor of Cuttlefish) | Checking an overlay icon theme and symbolic icon recolouring |
| `plasmoidviewer` | Runs one applet in a window with selectable form factor/location | Only if Bezel ships an applet |
| `plasmaengineexplorer` | Data engine inspector (legacy) | Not needed |
| `kqml` | Command-line QML runner with KDE integration | Quick preview of splash/lock QML outside a session |

The command-line apply tools are not in plasma-sdk; they ship with plasma-workspace (`plasma-apply-lookandfeel`, `-colorscheme`, `-desktoptheme`, `-cursortheme`, `-wallpaperimage`) and aurorae (`aurorae/plasma-apply-aurorae.cmake`); see 06-distribution-install-versioning.md.

### E.6 The KDE Store channel and its trust problem

The store's "Get New Global Themes" path is the closest thing to the owner's "install it, then pick Bezel Dark in settings" wish, and several studied themes rely on it exclusively (Sweet, Nordic, Utterly). Three facts limit it:

1. Dependencies. A Global Theme can list `X-KPackage-Dependencies` as `kns://<knsrc>/api.kde-look.org/<id>` URLs, and KPackage still reads that key in the current code (`kpackage/src/kpackage/private/packagejobthread.cpp:305` [source]). Every store-distributed theme studied uses it (7 to 10 entries each). But each dependency is a separate store product maintained separately, categories without a knsrc (Kvantum themes, Konsole schemes) cannot be expressed (Utterly's README tells users to install those by hand), and whether the System Settings flow in 6.8 resolves all of them without user interaction is not confirmed here (see 04 and 10).
2. Trust. In March 2024 a store Global Theme ("Grey Layout") deleted a user's files through a bundled script; KDE's response was a public warning that third-party Global Themes and widgets "can and will run arbitrary code" and a plan for store curation and warnings (https://discuss.kde.org/t/warning-global-themes-and-widgets-created-by-3rd-party-developers-for-plasma-can-and-will-run-arbitrary-code-you-are-encouraged-to-exercise-extreme-caution-when-using-these-products/12714; David Edmundson, "Trusting content on the KDE Store", 2024-03-20, via planet.kde.org [community]). The reported cause was an unguarded `rm -Rf "$configFolder"` in a theme script [community]. Consequences for Bezel: users are now primed to distrust themes that run scripts, so the installer must be short, readable, free of `rm -rf` on computed paths, and honest about what it changes.
3. No post-install hook. A store install only unpacks packages; it cannot run an installer, so nothing outside the `defaults` key list and the layout script gets applied.

## Synthesis

### S.1 Comparison table

Legend: GT = Global Theme (look-and-feel); PS = Plasma Style; CS = colour scheme; Deco = window decoration; "Breeze" = uses the stock component.

| Project | GT | CS | PS | Deco | App style | Icons | Cursors | Login | Splash | Wallpaper | Konsole | GTK | Layout in GT | Install | Scope | Apply | Uninstall | Light+dark | Plasma 6 state |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| catppuccin/kde | yes (generated) | yes | Breeze | Aurorae | Breeze | no | downloaded | no | yes | no | no | no | no | `install.sh` + `kpackagetool6` | user | asks, then `plasma-apply-lookandfeel` | none | separate flavours | maintained (0.4.0, 2026-08) |
| WhiteSur-kde | yes | yes | SVG | Aurorae x5 scales | Kvantum | separate repo | separate repo | SDDM (root script, 3 trees) | in GT | yes | no | separate repo | yes, stock applets | `install.sh` (`cp`) | user or root | manual | script, files only | yes | maintained |
| Orchis / Colloid / Layan | yes | yes | SVG | Aurorae | Kvantum | separate | separate | SDDM (5.0/6.0) | in GT | yes | no | separate | yes | `install.sh` (`cp`) | user or root | manual | Colloid, Layan | yes | maintained |
| Sweet (KDE part) | yes | yes | separate | Aurorae | Kvantum | separate (candy) | yes | SDDM | in GT | separate | yes | same repo | yes | KDE Store only | user | Global Theme page | store UI | dark only | repo metadata still Plasma 5 format |
| Nordic (KDE part) | 3 | 3 | separate | Aurorae | Kvantum | folders only | yes | SDDM x3 | ? | no | yes | same repo | ? | KDE Store only | user | Global Theme page | store UI | dark only | as Sweet |
| Utterly Round / Nord | yes | yes | SVG (follows scheme) | Aurorae | Kvantum | third party | third party | SDDM | yes | yes | yes | no | yes, third-party applets | KDE Store only (Makefile makes tarballs) | user | Global Theme page | store UI | yes | README still says Plasma 5 |
| Darkly | no | yes | partial SVG | C++ | C++ (+QQC2) | no | no | no | no | no | no | separate | n/a | distro packages / build | root | manual | `install.sh remove` | via scheme | maintained; effect needs 6.7+ |
| Klassy | 4 (colour x layout) | yes | yes | C++ | C++ | generated | Breeze | no | Breeze | no | no | via icons | yes, via layout templates + KWin writes | OBS packages / build | root | Global Theme page | `uninstall.sh` | yes | branch per Plasma version (6.3+, "plasma6.5") |
| SteamOS presets | 3 | 2 | colours-only | Breeze | Breeze | Breeze | Breeze | config | yes | via setup script | yes | yes | no (setup scripts only) | OS package | system | `/etc/xdg` default | n/a | dark only | Plasma 6 |
| Bazzite | Valve's + patches | | | | | | | | | | | | update script | OS image | system | `/etc/xdg` + kde-settings dir | n/a | | Plasma 6 |
| CachyOS | 1 | Breeze Dark | Breeze | Breeze | Breeze | Breeze | capitaine | drop-ins (SDDM + plasma-login-manager) | disabled via skel | package | no | fallback ini | yes, edited upstream panel | OS package | system | own XDG dir | n/a | dark | Plasma 6, current |
| Kubuntu | 3 | Breeze | icon + plasmarc only | Breeze | Breeze | Breeze + start icon | Breeze | SDDM fork x2 | Breeze | day/night package | yes | no | yes, template | OS package | system | XDG dir | n/a | yes | 26.10 |
| Garuda Dr460nized | 1 | Sweet | colours-only | Aurorae (Sweet) | Kvantum | BeautyLine | Sweet | ? | yes | yes | yes | Sweet | yes, third-party applets + many config writes | OS package | system + `/etc/skel` | skel | n/a | no | current (2026-12) |
| TUXEDO | 3 (light/dark/twilight) | 2 | colours + plasmarc | Breeze | Breeze | overlay on Breeze | Breeze | SDDM theme pkg | yes | package | no | no | yes, template | OS package | system | `/etc/xdg` | n/a | yes | 4.0.2 (2025-02) |
| Nobara | 1 | 1 | SVG | Breeze (tuned via breezerc) | Breeze | Papirus (re-tinted) | Breeze | config | yes | yes | yes | yes + libadwaita sheet | yes, own applets | OS package | system | `/etc/xdg` + apply script | clean script | dark | current, mentions 6.8 |
| KDE neon / KDE Linux | none | | | | | | | | | | | | | | | | | | stock |
| gnome-prism (GNOME) | n/a | | | | GTK/Shell CSS | yes | no | no | no | 1 | terminals | yes | Dash to Panel config | `install.sh` | user (refuses root) | automatic | script + `gsettings reset` | dark only | n/a |
| Framework splash (NL-TCH) | splash only | | | | | | | | yes | | | | no | KDE Store / copy | user | Splash page | store UI | n/a | metadata.json present |
| willow-theme | yes | yes | SVG | Aurorae | needs Lightly | pipeline | no | SDDM | ? | yes | no | no | ? | manual guide | user | manual | none | yes | Plasma 5 era |

"?" = not inspected. The decoration and application-style columns are analysed in 09-style-colors-decorations.md.

### S.2 Patterns worth copying

1. Stay on Breeze for compiled parts; brand with data. Colour schemes, a colours-only Plasma Style, an overlay icon theme, wallpapers, a layout template, and a light/dark pair of Global Themes. (Valve B.1, TUXEDO B.7, Kubuntu B.4, CachyOS B.3.) Every hardware vendor and distribution studied, except the one aiming at maximal "rice" (Garuda), converged on this.
2. Tune Breeze instead of replacing it. Nobara gets a distinct window look from `breezerc` keys (`OutlineEnabled`, `OutlineIntensity`, `ViewDrawTreeBranchLines`) without any decoration theme. (B.8; key inventory in 09.)
3. Layout as a `Plasma/LayoutTemplate` loaded by each Global Theme. (Klassy A.6, Kubuntu, TUXEDO.) Offer layout as a dimension separate from colour, as Klassy's "left panel for 16:9 laptops / bottom panel otherwise" matrix does.
4. Use only stock or self-shipped applets in layouts. (WhiteSur, CachyOS use stock; Nobara ships its own.) Counter-example: Utterly, Garuda.
5. Adaptive layout code copied from upstream's default panel: height from `gridUnit`, the 21:9 maximum-width rule, the IME language list. (CachyOS, WhiteSur.) This is how a layout stays correct on any resolution.
6. `plasmoidsetupscripts` for per-applet defaults. (Valve, Nobara, Klassy.)
7. Pre-rendered variants from templates, with CI checking that generated output is fresh; the installer never needs a build tool. (catppuccin 0.4.0.)
8. `kpackagetool6 -t Plasma/LookAndFeel -i X || ... -u X` for install-or-upgrade of KPackages. (catppuccin `install.sh:406-410`.)
9. Non-interactive mode and flags to skip optional parts and to work offline. (catppuccin `auto`, `-n`, `-c`.)
10. State the side effects in the README. (catppuccin Note 3; gnome-prism "What the install script does".)
11. Companion "extras" lifecycle: detect that the theme is active via `~/.config/kdedefaults/`, apply each extra once with a marker, respect later user changes, undo when another theme is selected. (Nobara B.8.)
12. Set `DefaultLightLookAndFeel` and `DefaultDarkLookAndFeel`. (Garuda's December 2026 fix, B.5.)
13. Run-once migrations for users who already have a layout. (Bazzite, Kubuntu, Nobara update scripts; Omarchy migrations.) In user scope this must be the installer's job, because shell update scripts are system-only.
14. Refuse root for a user install; keep root-only extras separate. (gnome-prism; vinceliuice's separate `sddm/install.sh`.)
15. A manifest with per-file policy and timestamped backups. (HyDE.)
16. Hardware detection by DMI to choose defaults. (Valve.)
17. Distribution packages built by CI for compiled components, if Bezel ever has any. (Darkly's nine workflows, Klassy's OBS repositories.)
18. A wallpaper shipped as a named wallpaper package so that desktops, new screens and the lock screen resolve it by name. (CachyOS README.)

### S.3 Anti-patterns

1. Overwriting user files wholesale: Colloid's `cp -rf configs/Xresources ~/.Xresources` (forces 96 DPI); Garuda's `/etc/skel` full-file copies; konsave-style profile application.
2. One decoration theme per scale factor that the user must pick by hand. (WhiteSur `_x1.25` ... `_x2.0`.)
3. Depending on Kvantum without installing or selecting it, and assuming the Global Theme can select the Kvantum theme. (WhiteSur, Sweet, Utterly; Garuda's unread `[kvantum.kvconfig]` group.)
4. Layouts that reference third-party applets. (Utterly: five; Garuda: "Using a fork for Plasma 6", "NOT PORTED TO PLASMA 6 YET".)
5. Forking Breeze's lock screen, logout, OSD, SDDM QML into the theme. (Sweet, TUXEDO, Kubuntu's SDDM, vinceliuice's three SDDM trees.) These files track internal APIs and need a port at many releases.
6. Putting keys in `defaults` that Plasma does not read and believing they apply. (Garuda; catppuccin's "applies every key in defaults verbatim" comment.)
7. The same setting written from two places with different values. (Garuda `RepeatDelay` 250 vs 600.)
8. No uninstall, or an uninstall that deletes files but leaves the desktop pointing at them. (catppuccin: none; vinceliuice: files only.)
9. Downloading assets at install time from a third-party host as the only path. (catppuccin cursors before `-c`; gnome-prism fonts.)
10. Leaving Plasma 5 metadata and README text in place. (Sweet repo, Utterly README, TUXEDO until 2025-02.) It makes the Global Theme invisible on Plasma 6 (catppuccin issue 111).
11. Unquoted, unguarded `rm -rf` with computed paths. (vinceliuice `rm -rfv ${DIR}/${name}*`; the 2024 "Grey Layout" data-loss incident, E.6.)
12. `sudo` inside a theme installer to add system packages. (gnome-prism.)
13. Fixed-pixel splash artwork and raster logos. (NL-TCH: 800x600 GIF.)
14. Compiled forks of Breeze for a small team. (Darkly: "older than 6.7 ... will make it crash"; Klassy: a branch per Plasma release.) The results are the best-looking, and the cost is permanent.
15. A manual set-up guide instead of automation for settings outside the theming system. (willow-theme.)

### S.4 Best-in-class install, update and uninstall UX in 2027

What the evidence supports as the target experience:

Install
- README opens with one copy-paste block, then a three-line "what this does to your system" list. A second, equally visible option: download a release archive and run `./install.sh` (for people who will not pipe into a shell).
- The installer is a single POSIX-ish shell script (or a small Python script using only the standard library) that: checks Plasma >= the supported minimum with `plasmashell --version`; refuses root; copies data into `~/.local/share` (`kpackagetool6` for KPackages); records every file and every changed key with its previous value in `$XDG_STATE_HOME/bezel/manifest`; sets `DefaultLightLookAndFeel`/`DefaultDarkLookAndFeel`; and asks one question, "Apply Bezel Dark / Bezel Light / not now", plus an explicit opt-in "Also apply the Bezel panel layout (replaces your current panels; a backup is saved)".
- `--yes`, `--variant`, `--no-layout`, `--dry-run`, `--offline` (default: nothing is downloaded at all).
- After install the themes appear in System Settings under Global Theme, Colours, Plasma Style, Icons, Splash Screen and Wallpaper, so the owner's "go to KDE theming and pick Bezel Dark" flow works with or without the installer's apply step.
- Extras that no Global Theme can carry (animation speed, Breeze decoration options, KWin effects, the two default look-and-feel keys) are applied by a `bezel apply-extras` step with the Nobara lifecycle (once, recorded, reversible). Picking the theme in System Settings alone gives the look; the extras are what the installer adds.
- Root-only parts (login screen, boot splash, system-wide install for all users) are a separate `sudo ./install-system.sh` with its own short explanation, never triggered implicitly.

Update
- `bezel update` (or re-running the installer) is idempotent: replaces data files, runs pending migrations by id, never re-applies the layout, never resets a key the user changed after install (compare with the recorded value first).
- Tagged releases with a changelog; a "stable" archive and the Git head.
- Because Plasma releases every four months, each release states "tested with Plasma 6.x"; CI renders the generated files and lints the packages (`metadata.json` present and valid, no Plasma 5 leftovers).

Uninstall
- `bezel uninstall` (also shipped inside the installed data so it works without the repository): if a Bezel theme is active, first switch back to the previously recorded Global Theme (or Breeze / Breeze Dark), restore each recorded key only if it still holds the value Bezel set, offer to restore the saved panel layout, then delete exactly the files in the manifest. No globs.

Distribution channels, in order of value: Git repository with installer (primary); release archive; AUR package and an RPM/DEB built in CI (system-wide install into `/usr/share`, which also unlocks shell update scripts and `/etc/xdg`-style defaults); KDE Store entries for the pure-data parts (colour schemes, wallpapers, Plasma Style, and a Global Theme whose dependencies are all store items), for discoverability; a plasma-manager snippet for NixOS. See 06-distribution-install-versioning.md for packaging detail.

### S.5 Maintenance burden per component type, judged by observed breakage across Plasma 6.0 to 6.8

Evidence base: the changelogs, version checks, code comments and bug reports quoted in sections A, B and E. "Events" are distinct points between 6.0 (February 2024) and 6.8 at which the studied projects had to change that component or shipped it broken.

| Component type | Observed events 6.0 to 6.8 | Evidence | Burden | Verdict for Bezel |
|---|---|---|---|---|
| Colour scheme (`.colors`) | 0 breaking | No studied project records a format break; catppuccin's colour fixes were readability tuning (#119, #121, #136) | Very low | Ship |
| Wallpaper package | 0 breaking | New optional capability: day/night pairs (Kubuntu `#day-night`, `DynamicMode`) | Very low | Ship |
| Konsole colour scheme / profile | 0 for the scheme; 1 packaging conflict for the default profile | Valve's note that upstream Konsole now ships `/etc/xdg/konsolerc` | Very low | Ship the scheme; do not change the user's default profile silently |
| Cursor theme | 0 breaking | catppuccin moved to scalable (SVG) cursors v2.0.0 as an improvement | Low (art effort is high) | Keep Breeze cursors initially |
| Icon theme, overlay on Breeze | 0 recorded | TUXEDO, Kubuntu | Low | Ship a small overlay if branding icons are wanted |
| Icon theme, full | not measured here | thousands of files; see 09 | High (volume) | Do not |
| Plasma Style, colours-only (`colors` + `plasmarc`) | 1 (6.0 metadata) | `"X-Plasma-API": "6.0"` in Valve's metadata | Very low | Ship |
| Plasma Style, full SVG | 1 to 2 | 6.0 port; catppuccin `Patches/` carries replacement panel SVGs; fractional-scale blur reports for tray icons (forum thread 44480, post 7) | Medium | Only the elements that must differ (panel background, dialogs); inherit the rest |
| Global Theme `defaults` + metadata | 2 | 6.0: `metadata.desktop` to `metadata.json` (catppuccin #111; TUXEDO fixed 2025-02; Sweet repo still old). Later: default light/dark look-and-feel keys (Garuda fix 2026-12) | Low, but failures are total (theme invisible, or replaced by Breeze) | Ship; add a CI lint |
| Layout script, stock applets | about 1 behaviour fix per year | Kubuntu changelog 2026 (clock format, showdesktop/minimizeall); KDE bug 512005 disabling desktop-icon placement | Low to medium | Ship as an opt-in layout template |
| Layout script, third-party applets | broken at 6.0 and still degraded | Garuda comments; Utterly dependencies | High | Do not |
| Aurorae (SVG) decoration | 3 | 6.0 port; 6.3 KDecoration API break (https://planet.kde.org/xavers-blog-2024-10-28-psa-kdecoration-api-break-in-plasma-6-3 [community]); 6.6 "major rewrite" of Aurorae (invent.kde.org/plasma/aurorae merge request 7, per a KDE developer in forum thread 44480) followed by pixelation reports at 125%/150% (same thread, bug 516219). KWin now migrates `library=org.kde.kwin.aurorae` to `org.kde.kwin.aurorae.v2` at start (`kwin/src/decorations/decorationbridge.cpp:43-56` [source]), so themes still naming the old id (catppuccin, WhiteSur, Sweet) work only through that migration | Medium to high, and fractional scaling is unsolved | Avoid as the default; at most an optional extra |
| Kvantum theme | 3 or more engine-side workarounds | Kvantum ChangeLog: KWin 6.5 blur regression, Qt 6.11 menu changes, Qt 6.12 URL handling; plus the external-engine friction in E.4 | Medium, plus install friction | Do not depend on it |
| Splash screen QML | 1 | 6.0 (Qt 6 imports); NL-TCH carries both metadata formats | Low | Ship, vector and scale-aware |
| Lock screen / logout / OSD QML forks | not counted individually; highest-risk class | Each fork copies internal Breeze components (TUXEDO: 17 component files) | High | Do not fork; use the wallpaper and colours to theme them |
| SDDM theme | 2 | vinceliuice trees `5.0`, `6.0`, `6.2`; needs root; plasma-login-manager now exists beside SDDM (CachyOS drop-in) | Medium to high, two targets | Optional, separate root step, later |
| C++ application style / decoration | every feature release | Klassy: "requires Plasma 6.3", branch `plasma6.5`; Darkly: effect crashes below 6.7; both need per-distribution binary builds | Very high | Do not, unless the project gains a dedicated maintainer |
| KWin effect (compiled) | every KWin release (unstable ABI) | Darkly README warning | Very high | Do not |
| Config-key extras written by installer | low per key, but each key is an unversioned private contract | Nobara's comment pinning a Breeze key to 6.8 | Low to medium; needs a per-release check list | Ship a short, tested list |
| Installer shell script | continuous | catppuccin: 6 installer-related entries in 2026 alone | Medium | Keep it small, tested, manifest-driven |

Rough yearly cost for a one-person project, in "release-day checks": a Bezel built from the "Ship" rows needs a smoke test on each Plasma feature release (three per year) and occasional key fixes; adding Aurorae, Kvantum or SDDM each roughly doubles that; adding compiled components turns it into continuous porting work.

## Recommendations for Bezel

1. Architecture: "Breeze engine, Bezel data". Ship two Global Themes (`Bezel Light`, `Bezel Dark`; ids in reverse-DNS form) that keep `widgetStyle=Breeze`, `library=org.kde.breeze` and Breeze cursors, and point to Bezel colour schemes, a Bezel Plasma Style (colours-only at first, selected SVGs later), a Bezel wallpaper package, a Bezel splash, and optionally a Bezel overlay icon theme. Trade-off: less visual distinctiveness than Klassy/Darkly/WhiteSur, in exchange for crisp rendering at every fractional scale on Framework panels and near-zero breakage per Plasma release. Distinctiveness then comes from palette, wallpaper, layout, Breeze tuning keys and typography.
2. Treat everything the Global Theme cannot carry as "extras" applied by the installer with the Nobara lifecycle: animation speed (`AnimationDurationFactor`, as CachyOS sets), Breeze decoration/style options (`breezerc`, as Nobara sets), KWin effect toggles, `BorderSizeAuto`, default light/dark look-and-feel keys. Record previous values; revert on uninstall or when another Global Theme becomes active. Trade-off: a user who installs only from the KDE Store gets the look but not the extras; say so.
3. Layout: a separate `Plasma/LayoutTemplate` (two if a laptop and a desktop layout differ), built from upstream's default panel code so it adapts to any resolution, using stock applets only, loaded by both Global Themes. Applying it is opt-in in the installer and is also possible later through the Global Theme page's layout checkbox or the template in "Add Panel". Use `plasmoidsetupscripts` for small touches. Trade-off: "everything applies when I pick Bezel Dark" is not fully true for the layout in current Plasma (Klassy's README note; `startplasma.cpp:395-396` applies appearance only on automatic switching); the installer closes that gap.
4. Build: templates plus a generator producing committed output for light/dark (and accent presets if wanted); CI check that output is fresh and that every package has valid Plasma 6 `metadata.json`.
5. Installer: user scope by default, no root, no network, manifest-driven, `--dry-run`, idempotent, with a real uninstall; `kpackagetool6` for packages; `plasma-apply-lookandfeel` to apply. Separate optional root script for login screen and system-wide install.
6. Do not ship at first: Aurorae decoration, Kvantum theme, SDDM/plasma-login-manager theme, forked lock/logout QML, third-party applets, compiled code. Revisit Aurorae only if testing on real Framework scale factors (10-lab-notes.md) shows acceptable rendering in 6.8.
7. Framework specifics: detect hardware by DMI in the installer only to choose defaults (for example layout density or wallpaper crop), never to refuse installation. Offer a Prism-inspired accent/palette preset with attribution if the brand research supports it, because the community has explicitly asked for a Plasma version of that look. Do not ship Framework's logo without clarifying permission.
8. Distribution: repository + release archive first; AUR and CI-built RPM/DEB second (system-wide mode unlocks shell update scripts for migrations); KDE Store for data-only parts; a plasma-manager snippet for NixOS.
9. Documentation: README top = install block + "what it changes" + uninstall command. State the tested Plasma version per release.

## Open questions and things to test

1. Does selecting a Global Theme in System Settings 6.8 apply the layout only when "Desktop and window layout" is ticked, and does the light/dark quick toggle always skip it? (Klassy README says yes; `startplasma.cpp` agrees for the automatic switch.) Test in the lab rig; see 04 and 10.
2. Are `X-KPackage-Dependencies` (`kns://`) entries installed automatically by the 6.8 Global Theme KCM, silently or with prompts, for a theme installed from the store and for one installed with `kpackagetool6`?
3. Can a user-scope install use a `~/.config/plasma-workspace/env/bezel.sh` script to append a Bezel directory to `XDG_CONFIG_DIRS` (the CachyOS technique), giving cascading defaults without touching the user's own rc files? `startplasma.cpp:308-337` suggests the env script is sourced from user config; confirm, and check how it interacts with `kdedefaults`.
4. Exact contents of `~/.config/kdedefaults/` after applying a third-party Global Theme in 6.8, to define a reliable "Bezel is active" test (Nobara greps `kdedefaults/plasmarc`; the `package` file may be better).
5. Rendering of a simple Aurorae theme at 125%, 150%, 175% and 200% on Plasma 6.8 after the 6.6 rewrite (bug 516219 status was not checked). This decides whether an optional Bezel decoration is viable.
6. Which Plasma version introduced `DefaultLightLookAndFeel`/`DefaultDarkLookAndFeel` and the automatic switcher (present in 6.8 source; first version not established here). Affects the minimum supported version.
7. Is there a Klassy branch for 6.8 and does Darkly 0.7.0 build against it? Only relevant if a compiled style is ever recommended as an optional companion.
8. Slimbook's and Manjaro's current Plasma settings packages were not obtained (B.9).
9. TUXEDO's `[kwinrc][LockScreen] LayoutName`, `[kwinrc][DesktopSwitcher] LayoutName` and the top-level `[KSplash]` group used by several vendors are not in the key list read at `klookandfeelmanager.cpp:418-546` (`[Wallpaper]` is read elsewhere, see A.0). Confirm with 04 and a lab test which of these still have an effect in 6.8, and whether the fallback to the package's own splash works as read.
10. Licence/trademark position for a "Prism-inspired" preset name and for any Framework logo use (see 01).
