# Distribution, installation and versioning for Bezel

Verified against: Plasma 6.8.4 (KDE Frameworks 6.33) · Researched: 2027-01-01

Evidence tags: [source] read in current KDE source (paths are relative to the local source checkout, branch Plasma/6.8 for Plasma repositories and master for Frameworks); [docs] official documentation or an official page; [tested] executed; [community] forum, blog or third-party repository; [unverified] from memory or a single weak source.

## Key takeaways for Bezel

(Being written: the detailed sections below are already reliable.)

## 1. How KDE Plasma is versioned

### 1.1 Version numbers

Plasma uses `MAJOR.MINOR.PATCH`, for example 6.8.4. [docs] https://community.kde.org/Schedules/Plasma_6

| Part | Meaning | Example |
|---|---|---|
| MAJOR | Tied to the Qt major version. Plasma 6 = Qt 6, first released 2024-02-28. Plasma 7 is "as yet unscheduled". | 6 |
| MINOR | Feature release. New features, new defaults, occasional removals. | 6.8 (2026-10-14) |
| PATCH | Bug-fix release of a feature release. No new features, no string changes. | 6.8.4 (2026-12-01) |
| x.y.80 / .90 / .91 | Pre-release numbers of the *next* minor: soft freeze, Beta 1, Beta 2. 6.8.90 is "6.9 Beta 1". | 6.8.90 (2027-01-19) |

### 1.2 Cadence

- Three feature releases per year, one every four months ("New releases are planned to occur regularly at four month intervals, so usually three releases per year"). In practice: February, June, October. [docs] https://community.kde.org/Schedules/Plasma_6 (section Cadence)
- Each feature release gets six bug-fix releases, spaced on Tuesdays at Fibonacci intervals of 1, 1, 2, 3, 5 and 8 weeks. After x.y.6 (about five months after x.y.0) the series is dead unless it is the LTS. [docs] same page, section Bugfix releases
- Two public betas, four and two weeks before the final release; soft feature freeze two weeks before Beta 1. [docs]
- Long-term support exists again: **Plasma 6.6 is the current LTS**, supported until about February 2029 (6.6.8 on 2027-02-16, 6.6.9 on 2027-10-12, 6.6.10 on 2028-10-31, final 6.6.11 on 2029-02-17). It is a commercial arrangement between Kubuntu Focus and Techpaladin Software, published through KDE. There was no LTS for 6.0 to 6.5. [docs] https://community.kde.org/Schedules/Plasma_6 (section Long-term support releases and the Future releases table)

Release dates actually observed (all [docs], same schedule page):

| Series | x.y.0 | Last bug-fix | Notes |
|---|---|---|---|
| 6.0 | 2024-02-28 | 6.0.5, 2024-05-21 | "Megarelease" with Frameworks 6 and Gear 24.02 |
| 6.1 | 2024-06-18 | 6.1.5, 2024-09-10 | |
| 6.2 | 2024-10-08 | 6.2.5, 2024-12-31 | |
| 6.3 | 2025-02-11 | 6.3.6, 2025-07-08 | Shipped by Debian 13 (see section 3) |
| 6.4 | 2025-06-17 | 6.4.6, 2025-11-11 | |
| 6.5 | 2025-10-21 | 6.5.6, 2026-03-10 | |
| 6.6 | 2026-02-17 | 6.6.7 on 2026-10-16; LTS until 2029-02 | LTS |
| 6.7 | 2026-06-16 | 6.7.6 on 2026-11-03; extra 6.7.7 on 2027-01-19 | Last series with an X11 session; 6.7.7 "marks the termination of support for the X11 window manager" |
| 6.8 | 2026-10-14 | 6.8.4 on 2026-12-01 (current); 6.8.5 on 2027-01-05; last 6.8.6 on 2027-03-16 | Wayland-only session; released on KDE's 30th anniversary |
| 6.9 | planned 2027-02-23 | planned 6.9.6 on 2027-07-13 | Beta 1 on 2027-01-19, soft freeze 2027-01-05 |

### 1.3 Coupling to KDE Frameworks and Qt

- KDE Frameworks (KF) is a separate product released **monthly** (6.0 in February 2024; 6.33 current in December 2026). Each Plasma feature release requires "the latest KDE Frameworks available at beta time and an agreed upon version of Qt". [docs] https://community.kde.org/Schedules/Plasma_6 (section Dependencies)
- Plasma bug-fix releases do not raise the Frameworks requirement, but distributions normally ship newer Frameworks underneath an older Plasma. A theme therefore cannot infer the Frameworks version from the Plasma version.
- Several theme-relevant libraries are Frameworks, not Plasma: `kpackage` (package installer), `knewstuff` (Get New... dialogs), `kcolorscheme`, `ksvg` (SVG theming engine), `kiconthemes`, `breeze-icons`. Others are Plasma products released with Plasma: `libplasma`, `plasma-workspace` (global theme machinery), `kwin`, `breeze`, `aurorae`, `kdecoration`, `sddm-kcm`, `plasma-login-manager`, `union`.

| Plasma | Minimum Qt | Minimum KDE Frameworks |
|---|---|---|
| 6.0 | 6.6 | 6.0 |
| 6.1 | 6.6 (6.7 recommended) | 6.2 |
| 6.2 | 6.7 | 6.5 |
| 6.3 | 6.7 (6.8 recommended) | 6.10 |
| 6.4 | 6.8 | 6.14 |
| 6.5 | 6.9 | 6.18 |
| 6.6 (LTS) | 6.10 | 6.22 |
| 6.7 | 6.10 | 6.26 |
| 6.8 | 6.11 | 6.30 |
| 6.9 (planned) | 6.12 | 6.34 |

[docs] https://community.kde.org/Schedules/Plasma_6 (table "Versioned dependencies for Plasma 6 feature releases")

### 1.4 What "Plasma 6 compatible" means for a theme

- There is no formal theme ABI. The contract is the set of file formats: the SVG element names of a Plasma Style, the `.colors` INI keys, the Aurorae `.rc` keys, the look-and-feel package layout, the QML imports used by splash, lock and login screens. These are stable within Plasma 6 in the sense that nothing was removed between 6.0 and 6.8 that breaks a static theme, but every feature release adds or changes details (section 2).
- The parts that break are the ones that contain **code**: QML splash screens, lock screens, SDDM themes, layout scripts and widgets. They depend on QML module versions and on private Breeze components.
- The only hard version gate in the package system is for widgets (`X-Plasma-API-Minimum-Version`, section 4). Plasma Styles carry an informational `X-Plasma-API` value. Global themes carry no version gate at all.
- The KDE Store separates Plasma 5 and Plasma 6 content by **store category** (and for Plasma Styles by a tag), not by anything inside the package (section 5).

## 2. Theme-relevant changes, Plasma 6.0 to 6.8

Sources: the curated per-version lists at https://community.kde.org/Plasma/Plasma_6 [docs] and the release announcements at https://kde.org/announcements/plasma/6/6.N.0/ [docs]. Items marked [source] were additionally confirmed in the 6.8 source tree.

| Version | Date | Change relevant to a theme | Consequence for Bezel |
|---|---|---|---|
| 6.0 | 2024-02 | Panels float by default; new panel settings UI; new "Dodge Windows" auto-hide mode. | A layout script must state floating explicitly if Bezel wants a fixed opinion. |
| 6.0 | 2024-02 | Icons in Plasma Styles are no longer honoured: "all icons now come from the systemwide icon theme". | A Plasma Style cannot restyle tray or widget icons. That needs an icon theme. |
| 6.0 | 2024-02 | Sound themes introduced; "Ocean" replaces "Oxygen" as default. | A sound theme is an optional, separately installed component. |
| 6.0 | 2024-02 | Wallpaper settings available in System Settings; Wayland is the default session; Overview and Desktop Grid merged; Breeze refreshed ("fewer frames"); `-symbolic` icon lookups always prefer the symbolic icon. | Baseline look that every Plasma 6 user has. |
| 6.0 | 2024-02 | Widgets without `X-Plasma-API-Minimum-Version: "6.0"` are refused. New store categories for Plasma 6 content. | See sections 4 and 5. |
| 6.1 | 2024-06 | Edit Mode overhaul (desktop zooms out); keyboard backlight can follow the accent colour; Shake Cursor on by default; triple buffering. | None for static assets. |
| 6.2 | 2024-10 | SVG cursor themes: "Initial implementation of SVG cursor theming, and ported the Breeze themes to use it". | A cursor theme can ship scalable SVG cursors, but only Plasma 6.2+ renders them; XCursor bitmaps are still needed as a fallback for other toolkits. |
| 6.2 | 2024-10 | Accent colour respected by the Breeze Dark Plasma style and Breeze Twilight; accent colours tweaked; dialogs and pop-ups unified; Breeze windows drag only from header areas by default. | A Plasma Style that follows the system colour scheme gets accent support without extra work. |
| 6.3 | 2025-02 | Fractional-scaling overhaul: KWin snaps to the pixel grid. Panels can be cloned; panel opacity and screen are scriptable; desktop widgets slightly translucent; Task Manager group indicator follows the accent colour. | Hairline borders and 1 px strokes in SVG assets behave better from 6.3. Layout scripts can set panel opacity from 6.3. Relevant to Framework 13 (2.8K at 175 to 200 percent). |
| 6.4 | 2025-06 | Breeze Dark colour scheme made darker; new "Animations" page in System Settings grouping animation settings; darkened background behind authentication dialogs; lock screen UI shown on one screen at a time. | Animation settings have an official, documented home from 6.4 (see 05-beyond-theming-configuration.md). |
| 6.5 | 2025-10 | Day/night global theme switching; day/night wallpaper switching; option to prefer the light or dark variant of a dynamic wallpaper; the user can choose which global themes appear on the Quick Settings page. | This is the feature that makes a "Bezel Light" plus "Bezel Dark" pair first-class. Minimum version for automatic switching is 6.5. |
| 6.5 | 2025-10 | Breeze decoration rounds the bottom corners too; splash and login made faster (shorter login animation). | Window decoration and splash timing assumptions changed. |
| 6.6 | 2026-02 | "Create your own global themes from current settings" in System Settings. | Users can snapshot a customised Bezel; also a quick way to bootstrap the `defaults` file. |
| 6.6 | 2026-02 | Plasma Login Manager: "Initial release of plasma-login-manager, a replacement for SDDM" (optional). | Two possible login managers from 6.6 on; an SDDM theme does not theme PLM. See 03-plasma-theming-layers.md. |
| 6.4 | 2025-06 | Aurorae (the SVG window-decoration engine) and the X11 window manager are split out of KWin into their own tarballs, `aurorae` and `kwin-x11` (first present in https://download.kde.org/stable/plasma/6.4.0/, absent in 6.3.0). [docs] | Aurorae themes keep the same install path (`aurorae/themes`); distributions may package `aurorae` separately, so it is a dependency to name in the README. |
| 6.6 | 2026-02 | Aurorae "was rewritten, fixing many bugs and performance issues". | Re-test any Aurorae theme on 6.6+; do not assume 6.5 rendering. |
| 6.6 | 2026-02 | Frame colour intensity setting; font installation through Discover; smoother animations on high-refresh screens. | |
| 6.7 | 2026-06 | Light/dark toggle in the Brightness and Color widget that switches between the light and dark **global themes**. | A user-visible one-click switch between Bezel Light and Bezel Dark, if both are registered as the day and night themes. |
| 6.7 | 2026-06 | Union theming system: tech preview (Qt Quick only), off by default. Sliding notification animation; rounded list highlights and click effects in Breeze. Oxygen and Air revived with light, dark and twilight global themes. | Oxygen is a maintained reference for a non-Breeze full theme inside KDE. |
| 6.8 | 2026-10 | X11 session removed: "support for starting X11 sessions in Plasma is being retired". Applications still run through XWayland. | Bezel can be Wayland-only for 6.8+. If 6.6 LTS is supported, X11 sessions still exist there. |
| 6.8 | 2026-10 | Union beta: also styles Qt Widgets apps; selectable as "Breeze (Union)" under Application Style; still not the default. | Do not build on Union yet; plan for it (section 2.1). |
| 6.8 | 2026-10 | Window rules can add shadows, outlines and rounded corners to client-side-decorated windows (used for Steam). | Possible polish item for a full package. |

### 2.1 Announced for 6.9 and beyond

Plasma 6.9 is scheduled for 2027-02-23 (Qt 6.12, Frameworks 6.34). From the curated 6.9 list at https://community.kde.org/Plasma/Plasma_6 [docs]:

| 6.9 item | Why a theme cares |
|---|---|
| "System Settings Font management page has been turned into a standalone app, and removed from System Settings" | README instructions that point at System Settings > Fonts > Font Management go stale. |
| New QML-based Task Switching page "incorporating settings for Overview"; new Date and Time page | Screenshots and click-paths in documentation change. |
| "Option to apply system colors to Adwaita apps" | GTK/libadwaita apps can follow the Bezel colour scheme without a separate GTK theme. |
| "Customizable OSD positioning", window tiling animations, Wobbly Windows presets | More KWin settings a full package might want to set. |
| New "busy spinner" launch feedback; the "Blinking" pointer launch feedback animation is removed | A `kcminputrc`/launch-feedback default set by Bezel must not name the removed mode. |
| XWayland started on demand | No impact on static assets. |
| Automatic brightness on by default with an ambient light sensor | Framework laptops have one; unrelated to theming but visible to users. |
| Rearrangeable System Tray icons, "tiny icons" option | Layout scripts that configure the tray may gain keys. |

- **Union** is the long-term replacement for the three separate styling systems (Plasma Style SVG, Qt Quick style, Qt Widgets style) with one CSS-based input. As of 6.8 it is a beta, off by default, and only the "Breeze (Union)" style ships. No release has been named for making it the default. [docs] https://kde.org/announcements/plasma/6/6.8.0/ A Bezel Union style is a future deliverable, not a launch deliverable.
- **Plasma 7** has no schedule ("until the (as yet unscheduled) release of Plasma 7"). [docs] https://community.kde.org/Schedules/Plasma_6 One concrete Plasma 7 note in source: `# TODO Plasma 7: Drop aurorae.knsrc, use knsrc file provided by KWin.` [source] aurorae/plasma-apply-aurorae.cmake:3
- **X11**: 6.7.7 (2027-01-19) is the last release that contains an X11 session. Only the 6.6 LTS carries X11 after that.
## 3. Which Plasma versions distributions ship

Queried on 2027-01-01 from each distribution's own package index. "Ships Plasma?" means a KDE edition exists or Plasma is the default.

| Distribution (release) | Plasma version | Evidence | Framework status |
|---|---|---|---|
| Fedora 45 KDE Plasma Desktop (current) | 6.8.4 | `plasma-workspace-6.8.4-2.fc45`, stable 2026-12-12. [docs] https://bodhi.fedoraproject.org/updates/?packages=plasma-workspace | **Officially supported, including the KDE edition** (see below) |
| Fedora 44 (previous, still supported) | 6.8.4 | `plasma-workspace-6.8.4-1.fc44`. [docs] same | Officially supported |
| Fedora 43 (reaching end of life) | 6.7.6 | `plasma-workspace-6.7.6-1.fc43`, 2026-11-20. [docs] same | |
| Fedora Kinoite 44/45 (immutable) | same as Fedora | Built from the same RPMs. [unverified] not queried separately | Same base as Fedora |
| Bazzite (immutable, Fedora-based) | follows Fedora Kinoite; expect 6.8.x | Not queried directly. [unverified] | Listed by Framework per platform; see 02-framework-hardware-targets.md |
| Kubuntu 26.04 LTS "resolute" | 6.6.4 at release, 6.6.7 in updates | Launchpad: `4:6.6.4-0ubuntu2` (Release), `4:6.6.7-0ubuntu0.1` (Updates). [docs] https://api.launchpad.net/1.0/ubuntu/+archive/primary?ws.op=getPublishedSources&source_name=plasma-workspace&exact_match=true&status=Published | Ubuntu is officially supported; "Kubuntu is technically considered untested" |
| Kubuntu 26.10 "stonking" | 6.7.5 | `4:6.7.5-0ubuntu1`. [docs] same | |
| Kubuntu 25.10 "questing" | 6.4.5 | `4:6.4.5-0ubuntu4`. [docs] same | Interim release, past or near end of life |
| Kubuntu 24.04 LTS "noble" | **5.27.12 (Plasma 5)** | `4:5.27.12-0ubuntu0.1`. [docs] same | Still in LTS support until 2029; cannot run Bezel |
| Debian 13 "trixie" (stable) | 6.3.6 | `4:6.3.6-2`. [docs] https://sources.debian.org/api/src/plasma-workspace/ | Community |
| Debian "forky" (testing) / sid | 6.7.4 | `4:6.7.4-3`; 6.8.4 only in experimental. [docs] same | |
| openSUSE Tumbleweed | 6.8.4 | `plasma6-workspace-6.8.4-1.1`. [docs] https://download.opensuse.org/tumbleweed/repo/oss/x86_64/ | Community |
| openSUSE Leap 16.1 | 6.6.4 | `plasma6-workspace-6.6.4-bp161.1.2`. [docs] https://download.opensuse.org/distribution/leap/16.1/repo/oss/x86_64/ | |
| openSUSE Leap 16.0 | 6.4.2 | `plasma6-workspace-6.4.2-bp160.1.2` (release repository; update repository not checked). [docs] https://download.opensuse.org/distribution/leap/16.0/repo/oss/x86_64/ | |
| openSUSE Kalpa (immutable) | follows Tumbleweed | [unverified] | |
| Arch Linux | 6.8.4 | `plasma-workspace 6.8.4-1` (2026-12-06), `kpackage 6.33.0-1`. [docs] https://archlinux.org/packages/extra/x86_64/plasma-workspace/ | Community |
| CachyOS | follows Arch; expect 6.8.4 | [unverified] not queried | Community |
| NixOS 26.11 (stable) and unstable | 6.8.4 | `pkgs/kde/generated/sources/plasma.json` on branch `nixos-26.11`. [docs] https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-26.11/pkgs/kde/generated/sources/plasma.json | Community |
| NixOS 26.05 | 6.6.6 | same file on branch `nixos-26.05`. [docs] | |
| SteamOS 3.8 (stable since June 2026) | 6.4.3 | Press coverage of the 3.8 release: "moves from Plasma 6.2.5 to 6.4.3". [community] https://www.gamingonlinux.com/2026/06/steamos-3-8-is-out-with-initial-steam-machine-support-desktop-mode-upgrades-new-graphics-drivers/ | Not a Framework target, but a large Plasma population |
| KDE neon User, KDE Linux | latest stable (6.8.x) | By design these track the newest release. [unverified] not queried | |
| EPEL 10.4 (RHEL/Alma/Rocky 10) | 6.7.5 | `plasma-workspace-6.7.5-2.el10_4`. [docs] Bodhi, same URL as Fedora | |

### 3.1 What Framework supports

"We officially support Ubuntu and Fedora. ... An exception to this is Fedora, where we officially support the KDE Plasma desktop environment as we actively test against it. While Kubuntu is technically considered untested, its Ubuntu base should closely reflect the officially supported Ubuntu experience." [docs] https://knowledgebase.frame.work/en_us/officially-supported-vs-compatible-linux-distributions-ByVPFgyTs (last updated 2026-07-08)

Per-device lists of community-supported distributions (Bazzite, Arch, NixOS, Linux Mint, Bluefin and others) live on frame.work/linux, which could not be read directly; 02-framework-hardware-targets.md covers them. The consequence for this document: **Fedora KDE is the one Plasma system Framework itself tests**, so it is the reference platform, and Bazzite (Fedora Kinoite underneath) is the most likely immutable system among Framework users, particularly on the Framework Desktop and Laptop 16.

### 3.2 Recommended minimum version

| Candidate floor | Gains | Loses |
|---|---|---|
| 6.8 (current only) | Wayland-only, one code path, newest features | Kubuntu 26.04 LTS, Leap 16.x, NixOS 26.05, Debian 13, SteamOS, EPEL |
| **6.6 (recommended)** | Kubuntu 26.04 LTS (6.6), Leap 16.1 (6.6), NixOS 26.05 (6.6), plus everything newer; it is KDE's own LTS until 2029; it has day/night global theme switching (6.5), user-created global themes and Plasma Login Manager (6.6) | Debian 13 (6.3), Leap 16.0 (6.4), SteamOS 3.8 (6.4), Kubuntu 25.10 (6.4) |
| 6.5 | Adds nothing in practice: no mainstream distribution is parked on 6.5 | |
| 6.3 or 6.4 | Debian 13, SteamOS 3.8, Leap 16.0 | No day/night global theme switching (the Light/Dark pair must then be switched by hand or by script); pre-rewrite Aurorae (before 6.6); more test matrix |

Recommendation: **declare Plasma 6.6 as the minimum, develop and test on 6.8, and treat 6.4 to 6.5 as "may work, unsupported"**. Reasons: (1) Fedora KDE, the only Framework-tested Plasma system, is on 6.8; (2) the only long-lived systems below 6.8 that matter are all on exactly 6.6, which KDE maintains until 2029; (3) 6.5 is the first release where a Light/Dark global theme pair is a native concept, and that pair is the product's core idea; (4) supporting 6.6 means the X11 session still exists on some systems, so nothing in Bezel may *require* Wayland-only behaviour, but nothing needs X11-specific work either. Debian 13 users can still install by script; the README should say it is untested there.
## 4. Theme package metadata and versioning

### 4.1 Which components are "packages"

KPackage (a KDE Framework) defines package types, each with a default install root below `~/.local/share` (user) or `/usr/share` (system). [source] call sites of `setDefaultPackageRoot`:

| KPackage type (`-t`) | Root under the data dir | Defined in |
|---|---|---|
| `Plasma/LookAndFeel` (Global Theme, also Splash Screen) | `plasma/look-and-feel/` | plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:22 |
| `Plasma/Theme` (Plasma Style) | `plasma/desktoptheme/` | libplasma/src/plasma/packagestructure/plasma_theme_packagestructure.cpp:25 |
| `Plasma/Wallpaper` (wallpaper *plugin*, QML) | `plasma/wallpapers/` | libplasma/src/plasma/packagestructure/qmlWallpaper/wallpaper.cpp:34 |
| `Wallpaper/Images` (wallpaper image package) | `wallpapers/` | plasma-workspace/shell/packageplugins/wallpaperimages/ |
| `Plasma/Applet` (widget) | `plasma/plasmoids/` | libplasma/src/plasma/packagestructure/plasma_applet_packagestructure.cpp:24 |
| `Plasma/LayoutTemplate` | `plasma/layout-templates/` | plasma-workspace/shell/packageplugins/layouttemplate/layouttemplate.cpp:18 |
| `KWin/Script`, `KWin/Effect`, `KWin/WindowSwitcher` | `kwin/scripts/`, `kwin/effects/`, `kwin/tabbox/` | kwin/src/plugins/kpackage/*/ |
| Aurorae theme (KWin package plugin) | `aurorae/themes/` | kwin/src/plugins/kpackage/aurorae/aurorae.cpp:18 |

Colour schemes, icon themes, cursor themes, SDDM themes, Plymouth themes, fonts, sound themes, GTK themes and Konsole profiles are **not** KPackages. They are plain files or directories with their own formats.

### 4.2 `metadata.json` fields

Real example from the shipped Breeze Dark global theme (plasma-workspace/lookandfeel/org.kde.breezedark/metadata.json) [source]:

```json
{
    "KPackageStructure": "Plasma/LookAndFeel",
    "KPlugin": {
        "Authors": [ { "Email": "plasma-devel@kde.org", "Name": "..." } ],
        "Category": "",
        "Description": "...",
        "Id": "org.kde.breezedark.desktop",
        "License": "GPLv2+",
        "Name": "Breeze Dark",
        "Website": "https://www.kde.org"
    }
}
```

| Key | Where | Required | Effect in 6.8 | Evidence |
|---|---|---|---|---|
| `KPackageStructure` | top level | Yes in practice | Names the package type. On update, a type mismatch with the installed copy is an error ("The new package has a different type from the old version already installed"). | [source] kpackage/src/kpackage/private/packagejobthread.cpp:279 |
| `KPlugin.Id` | KPlugin | Yes | Becomes the install directory name. Must match `^[\w\-\.]+$` (letters, digits, underscore, hyphen, period). If empty, the archive's base file name is used; an id of `metadata` is rejected. | [source] packagejobthread.cpp:244-262 |
| `KPlugin.Name` | KPlugin | Yes | Display name in System Settings ("Bezel Dark"). Translatable as `Name[xx]`. | [source] Breeze metadata |
| `KPlugin.Description` | KPlugin | Recommended | Subtitle in lists. | |
| `KPlugin.Version` | KPlugin | **Yes for updates** | Compared with `QVersionNumber` on every update. If the new version is not strictly greater, nothing is copied (see 4.4). Use plain numeric `X.Y.Z`. | [source] kpackage/src/kpackage/private/utils.h:33-38 |
| `KPlugin.Authors`, `License`, `Website`, `Category` | KPlugin | Optional | Shown in "About" style UI; used when generating AppStream data. `License` is free text here (Breeze uses "GPLv2+"); use an SPDX identifier. | [source] kpackage/src/kpackagetool/kpackagetool.cpp:374-411 |
| `X-KPackage-Dependencies` | **top level**, array of strings | Optional | Other store items installed first. Syntax in section 5.5. | [source] packagejobthread.cpp:303-318 |
| `X-Plasma-API-Minimum-Version` | top level | **Widgets only** | A widget without `"6.0"` is refused: "This widget was written for an unknown older version of Plasma and is not compatible with Plasma 6". Not read for global themes or Plasma Styles. | [source] libplasma/src/plasmaquick/appletquickitem.cpp:565-585; [docs] develop-kde-org/content/docs/plasma/widget/setup.md:61 |
| `X-Plasma-API` | top level | Plasma Style only | Parsed into major.minor.revision of the *theme format* (defaults to 1.0.0). The documented value for current themes is still `"5.0"`; there is no `6.0` theme-format level. | [source] libplasma/src/plasma/private/theme_p.cpp:427-443; [docs] develop-kde-org/content/docs/plasma/theme/theme-details.md:68 |
| `X-Plasma-MainScript`, `X-Plasma-APIVersion`, `X-KDE-fallbackPackage`, `Keywords`, `ServiceTypes`, `EnabledByDefault` | various | No | Seen in most third-party global themes, copied forward from Plasma 5 templates. Not read by the look-and-feel package structure in 6.8 (the fallback is set in code, lookandfeel.cpp:58). Harmless; omit them. | [source] plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp; [community] archives listed in 5.5 |

There is **no** minimum-Plasma-version key for global themes. A Bezel package cannot declare "needs 6.6"; an older Plasma will install it and ignore what it does not understand. Version gating has to happen in the installer script and in the README.

### 4.3 How Plasma 5 and Plasma 6 packages are told apart

| Mechanism | Detail | Evidence |
|---|---|---|
| Metadata file format | KPackage in KF6 reads `metadata.json` only. The Plasma 5 `metadata.desktop` is converted on the fly **only** for `Plasma/Theme` and `Plasma/Applet`. A global theme that ships only `metadata.desktop` is not a valid Plasma 6 package. | [source] kpackage/src/kpackage/package.cpp:38,182; libplasma/src/plasma/packagestructure/plasma_theme_packagestructure.cpp:66-70; plasma_applet_packagestructure.cpp:44 |
| Store category | Plasma 6 dialogs query different categories: `Global Themes (Plasma 6)`, `Plasma 6 Splashscreens`, `Plasma 6 Window Decorations`, `Plasma 6 Extensions`, `KWin Effects/Scripts/Switching Layouts Plasma 6`. | [source] knsrc files, section 5.2 |
| Shared categories | Colour schemes, Plasma Styles, icons, cursors, wallpapers, SDDM themes and Plymouth themes use the **same** category for Plasma 5 and 6. | [source] same |
| Store tags | Files and entries can carry `plasma##majorversion=6`. Sampled: 25 of the 40 newest Plasma Styles and all of the top 25 global themes carry it. The Plasma Styles dialog additionally filters on a differently named tag, `plasma##version==5`, which only rejects entries that explicitly carry `plasma##version` with another value. | [source] plasma-workspace/kcms/desktoptheme/plasma-themes.knsrc; knewstuff/src/core/tagsfilterchecker.cpp (EqualityValidator); [tested] OCS API query of category 104 |
| Widgets | `X-Plasma-API-Minimum-Version`. | see 4.2 |
| Tool name | `kpackagetool6` (Plasma 6) versus `kpackagetool5`; `plasmapkg2` is gone. | [docs] https://archlinux.org/packages/extra/x86_64/kpackage/ file list |

### 4.4 Install, update and downgrade behaviour

From `PackageJobThread::installPackage` [source] kpackage/src/kpackage/private/packagejobthread.cpp:161-330:

| Situation | Result |
|---|---|
| Source is a directory | Installed as is (copied). |
| Source is an archive | Accepted types: zip, tar, tar.gz, tar.bz2, tar.xz, tar.lzma. Extracted to a temp dir; if the archive has exactly one top-level directory, that directory is the package root. Any other extension, including `.tar.zst`, fails with "unsupported archive format". |
| `--install` and the target directory already exists | Error "... already exists". Nothing changes. |
| `--upgrade` and new `Version` > installed `Version` | Old copy is removed, new copy installed. |
| `--upgrade` and new `Version` <= installed `Version` (including equal, or both empty) | Error "Not installing version X of ID. Version Y already installed." Nothing changes. |
| Package invalid for its type (a required file is missing) | Error "Package is not considered valid". |
| Any `X-KPackage-Dependencies` entry fails | Whole install fails with "Could not install dependency". The one exception is a dependency on `sddmtheme.knsrc` when that knsrc file is not installed: it is skipped with a warning. |

Two consequences that matter:

1. **Every release must bump `KPlugin.Version`.** The Get New... dialogs and Discover install KPackage-type items through `KPackage::PackageJob::update`. When KPackage answers "newer version already installed", KNewStuff marks the entry as updated anyway and the files on disk stay old ("let's just make a small fib and say we totally installed that"). [source] knewstuff/src/core/installation.cpp:314-352
2. Versions are compared with `QVersionNumber::fromString`, which reads the leading numeric dotted part. `1.2.0` and `1.2.0-beta1` compare equal. Use strictly numeric versions and never re-release the same number.
## Recommendations for Bezel

(Being written.)

## Open questions and things to test

(Being written.)
