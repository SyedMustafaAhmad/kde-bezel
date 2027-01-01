# Distribution, installation and versioning for Bezel

Verified against: Plasma 6.8.4 (KDE Frameworks 6.33) · Researched: 2027-01-01

Evidence tags: [source] read in current KDE source (paths are relative to the local source checkout, branch Plasma/6.8 for Plasma repositories and master for Frameworks); [docs] official documentation or an official page; [tested] executed; [community] forum, blog or third-party repository; [unverified] from memory or a single weak source.

## Key takeaways for Bezel

1. **Target Plasma 6.6 as the minimum and build on 6.8.** Fedora KDE, the only Plasma system Framework itself tests, ships 6.8.4; every long-lived system below that (Kubuntu 26.04 LTS, openSUSE Leap 16.1, NixOS 26.05) ships exactly 6.6, which is KDE's LTS until February 2029. Debian 13 (6.3.6) and SteamOS 3.8 (6.4.3) fall below the line; Kubuntu 24.04 LTS is still Plasma 5.
2. **Plasma ships three feature releases a year** (February, June, October), each with six bug-fix releases over about five months. Plasma 6.9 is due 2027-02-23 (Beta 1 on 2027-01-19). Frameworks is a separate monthly product; Plasma 7 is unscheduled.
3. **The Light/Dark pair is a native Plasma concept only from 6.5** (day/night global theme switching), with a panel toggle from 6.7 and user-created global themes from 6.6. That is the strongest technical reason for the 6.6 floor.
4. **A global theme package cannot declare a minimum Plasma version.** `X-Plasma-API-Minimum-Version` is enforced for widgets only. Version checks must live in the installer and the README.
5. **Every release must raise `KPlugin.Version` in every `metadata.json`.** KPackage refuses to overwrite an equal or newer version, and the Get New/Discover update path then reports success while leaving the old files in place.
6. **The KDE Store can do a one-click multi-part install, but it is the fragile path.** It works through `X-KPackage-Dependencies` (`kns://KNSRC/api.kde-look.org/ENTRY-ID`), needs one store product per component, and a single failed dependency aborts the global theme install and leaves a half-installed set. This is the most common complaint about store themes.
7. **The store cannot deliver "everything applied automatically".** It installs and applies what a global theme covers; it does not select the SDDM theme, cannot touch Plasma Login Manager or Plymouth, and carries no settings beyond the global theme's own reach.
8. **Nearly everything installs without root** into `~/.local/share` (global theme, colour schemes, Plasma Style, Aurorae decoration, wallpapers, cursors, icons, splash, KWin scripts, Konsole schemes, fonts for the user). Root is needed only for the login screen (SDDM or Plasma Login Manager), Plymouth, system-wide fonts and compiled styles.
9. **Immutable systems (Kinoite, Bazzite, Kalpa, SteamOS) work for the user-level part and not for the root part** unless Bezel is delivered as a distribution package that can be layered. With Plasma Login Manager the greeter only sees system-wide theme files, and Plasma Login Manager is already the default login manager on Fedora KDE 44 and 45, Kinoite, Bazzite, Aurora, KDE neon, Arch and new CachyOS installs (section 3).
10. **The recommended delivery is one repository with an offline, user-level installer script**, run by a single command shown at the top of the README, that installs standard packages into standard paths (so "Bezel Dark" and "Bezel Light" appear in System Settings like any other theme) and then applies the extra settings Plasma's theme system cannot carry, recording them for a clean uninstall.
11. **Deleting a user-installed global theme in System Settings also deletes the colour scheme, Plasma Style and wallpaper its `defaults` file names.** If Bezel Light and Bezel Dark share those, removing one breaks the other. Design the package split with this in mind.
12. **The dependency helper lives in `frameworkintegration`**, not in KPackage or KNewStuff. Where that package is missing, any theme with `X-KPackage-Dependencies` fails to install, including through `kpackagetool6`. Packages the installer handles itself should therefore carry no such key.
13. **Plasma 5 and Plasma 6 store content is separated by category** ("Global Themes (Plasma 6)" is OCS category 722) and by a `plasma##majorversion=6` tag; `metadata.desktop`-only global themes are not valid Plasma 6 packages.
14. **Updates**: store-installed items update through Discover; package-manager installs update with the system; script installs have no channel and must be re-run. All three need the same numeric version in the same places.
15. **Upload to the store is a manual web form**; there is no documented official upload API, only a third-party tool that logs in with a password.
16. **Licensing**: KDE's own theme files are GPL-2.0-or-later or LGPL (QML, SVG, colour schemes) and CC-BY-SA-4.0 (wallpapers, sounds). GPL-3.0-or-later for Bezel's packages and code, CC-BY-SA-4.0 for stand-alone artwork, and upstream licences kept on adapted files is the layout with the fewest traps.
17. **No existing KDE Store item or AUR package is named "Bezel"** (outside the Linux desktop the name is used by a watch marketplace with a reported class 9 US trademark, a macOS phone-mirroring app and a RetroArch artwork project; see 11.3). Package ids are permanent, must match `^[\w\-\.]+$`, and need no `.desktop` suffix.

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
- Long-term support exists again: **Plasma 6.6 is the current LTS**, supported until about February 2029 (6.6.8 on 2027-02-16, 6.6.9 on 2027-10-12, 6.6.10 on 2028-10-31, final 6.6.11 on 2029-02-17). It is a commercial arrangement between Kubuntu Focus and Techpaladin Software, published through KDE. No earlier Plasma 6 series is marked LTS on the schedule page. [docs] https://community.kde.org/Schedules/Plasma_6 (section Long-term support releases and the Future releases table)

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

- KDE Frameworks (KF) is a separate product released **monthly** (6.0 in February 2024; 6.33.0 is what Arch ships on 2027-01-01, https://archlinux.org/packages/extra/x86_64/kpackage/). Each Plasma feature release requires "the latest KDE Frameworks available at beta time and an agreed upon version of Qt". [docs] https://community.kde.org/Schedules/Plasma_6 (section Dependencies)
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
| 6.1 | 2024-06 | Edit Mode overhaul (desktop zooms out); keyboard backlight can follow the accent colour; Shake Cursor effect; triple buffering on Wayland. | None for static assets. |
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
| Fedora Kinoite 44/45 (immutable) | same as Fedora | Built from the same RPMs; the image component lists of `quay.io/fedora/fedora-kinoite:44` and `:45` (2027-01-01) contain `plasma-workspace`, `plasma-login-manager`, `kf6-frameworkintegration`, `qt6-qttools`, `konsole` and no `sddm`. [tested] package names only, versions not in the manifest | Same base as Fedora |
| Bazzite and Aurora (immutable, Fedora-based) | 6.8.4 | `ghcr.io/ublue-os/bazzite:stable` (45.20261228) and `ghcr.io/ublue-os/aurora:stable` (45.20261229.1): `libkworkspace6.so.6.8.4` in the plasma-workspace layer; Konsole 26.12.0; `plasma-login-manager` present, `sddm` absent. [tested] image manifests and layer file lists | Listed by Framework per platform; see 02-framework-hardware-targets.md |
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
| CachyOS | 6.8.4 | `plasma-workspace-6.8.4-1.1-x86_64_v3` in `cachyos-extra-v3`. [docs] https://mirror.cachyos.org/repo/x86_64_v3/cachyos-extra-v3/ | Community |
| NixOS 26.11 (stable) and unstable | 6.8.4 | `pkgs/kde/generated/sources/plasma.json` on branch `nixos-26.11`. [docs] https://raw.githubusercontent.com/NixOS/nixpkgs/nixos-26.11/pkgs/kde/generated/sources/plasma.json | Community |
| NixOS 26.05 | 6.6.6 | same file on branch `nixos-26.05`. [docs] | |
| SteamOS 3.8 (stable since June 2026) | 6.4.3 | Press coverage of the 3.8 release: "moves from Plasma 6.2.5 to 6.4.3". [community] https://www.gamingonlinux.com/2026/06/steamos-3-8-is-out-with-initial-steam-machine-support-desktop-mode-upgrades-new-graphics-drivers/ | Not a Framework target, but a large Plasma population |
| KDE neon User | 6.8.1 in the newest ISO (2026-10-25); archive expected at 6.8.4 | ISO manifest `neon-user-desk-20261025-1825.manifest` (still based on Ubuntu 24.04); the package archive answered HTTP 502 on 2027-01-01. [docs] https://files.kde.org/neon/images/desk/user/ | |
| KDE Linux | Plasma git master, not a release | Built with kde-builder on an Arch base; erofs root image. [source] invent.kde.org/kde-linux/kde-linux `build.sh`, `mkosi.conf` | |
| EPEL 10.4 (RHEL/Alma/Rocky 10) | 6.7.5 | `plasma-workspace-6.7.5-2.el10_4`. [docs] Bodhi, same URL as Fedora | |

Login manager, dependency helper and D-Bus tool per distribution were queried separately on 2027-01-01 (full table with sources in `verification/C-external-facts.md`, section 2):

- **Plasma Login Manager is the default** on Fedora KDE 44 and 45 (comps group `kde-desktop`), Kinoite, Bazzite, Aurora, KDE neon, Arch (`plasma-meta`, archinstall) and new CachyOS installs. **SDDM is the default** on Kubuntu 26.04 and 26.10, Debian 13 and testing, openSUSE Tumbleweed and Leap 16.x, NixOS (graphical installer), KDE Linux and SteamOS.
- **`frameworkintegration`** is a hard dependency of plasma-workspace on Fedora, Debian, Ubuntu and openSUSE and is in the NixOS module; on Arch, CachyOS and SteamOS it is pulled in only by `breeze`.
- **Qt D-Bus tool name**: `qdbus6` on Arch, CachyOS, SteamOS, Debian, Ubuntu and openSUSE; `qdbus-qt6` on Fedora, Kinoite, Bazzite and Aurora; `qdbus` on NixOS. `busctl` is present wherever systemd is; `gdbus` is a separate package on openSUSE, Debian and Ubuntu.
- **Konsole** ranges from 25.12.3 (Kubuntu 26.04) to 26.12.0 (Fedora, Arch, Tumbleweed) inside the Plasma 6.6+ window.

### 3.1 What Framework supports

"We officially support Ubuntu and Fedora. ... An exception to this is Fedora, where we officially support the KDE Plasma desktop environment as we actively test against it. While Kubuntu is technically considered untested, its Ubuntu base should closely reflect the officially supported Ubuntu experience." [docs] https://knowledgebase.frame.work/en_us/officially-supported-vs-compatible-linux-distributions-ByVPFgyTs (last updated 2026-07-08)

Per-device lists of community-supported distributions (Bazzite, Arch, NixOS, Linux Mint, Bluefin and others) live on frame.work/linux; 02-framework-hardware-targets.md covers them. The consequence for this document: **Fedora KDE is the one Plasma system Framework itself tests**, so it is the reference platform, and Bazzite (Fedora Kinoite underneath) is the most likely immutable system among Framework users, particularly on the Framework Desktop and Laptop 16.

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
| `X-Plasma-APIVersion` | top level | Keep as `"2"` | Read by the screen locker: the greeter checks that the look-and-feel package (or its fallback) declares API version 2 or higher. Plasma's own tools write `"2"` when they generate a global theme. | [source] kscreenlocker/greeter/greeterapp.cpp:83-98; plasma-workspace/libklookandfeel/klookandfeelmanifest.cpp:288 |
| `X-Plasma-MainScript`, `X-KDE-fallbackPackage`, `Keywords`, `ServiceTypes`, `EnabledByDefault` | various | No | Seen in most third-party global themes, copied forward from Plasma 5 templates. `X-KDE-fallbackPackage` is not read anywhere in the 6.8 trees checked: the fallback to `org.kde.breeze.desktop` is set in code. Harmless; may be omitted. | [source] plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:11,53-61; [community] archives listed in 5.5 |

There is **no** minimum-Plasma-version key for global themes. A Bezel package cannot declare "needs 6.6"; an older Plasma will install it and ignore what it does not understand. Version gating has to happen in the installer script and in the README.

### 4.3 How Plasma 5 and Plasma 6 packages are told apart

| Mechanism | Detail | Evidence |
|---|---|---|
| Metadata file format | KPackage in KF6 reads `metadata.json` only. The Plasma 5 `metadata.desktop` is converted on the fly **only** for `Plasma/Theme` and `Plasma/Applet`. A global theme that ships only `metadata.desktop` is not a valid Plasma 6 package. | [source] kpackage/src/kpackage/package.cpp:38,182; libplasma/src/plasma/packagestructure/plasma_theme_packagestructure.cpp:66-70; plasma_applet_packagestructure.cpp:44 |
| Store category | Plasma 6 dialogs query different categories: `Global Themes (Plasma 6)`, `Plasma 6 Splashscreens`, `Plasma 6 Window Decorations`, `Plasma 6 Extensions`, `KWin Effects/Scripts/Switching Layouts Plasma 6`. | [source] knsrc files, section 5.2 |
| Shared categories | Colour schemes, Plasma Styles, icons, cursors, wallpapers, SDDM themes and Plymouth themes use the **same** category for Plasma 5 and 6. | [source] same |
| Store tags | Files and entries can carry `plasma##majorversion=6`. Sampled: 25 of the 40 newest Plasma Styles and all of the top 25 global themes carry it. The Plasma Styles dialog additionally filters on a differently named tag, `plasma##version==5`, which only rejects entries that explicitly carry `plasma##version` with another value. | [source] plasma-workspace/kcms/desktoptheme/plasma-themes.knsrc; knewstuff/src/core/tagsfilterchecker.cpp (EqualityValidator); [tested] OCS API query of category 104 |
| Widgets | `X-Plasma-API-Minimum-Version`. | see 4.2 |
| Tool name | `kpackagetool6` (KF6) versus `kpackagetool5` (KF5). | [docs] https://archlinux.org/packages/extra/x86_64/kpackage/ file list |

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
## 5. The KDE Store (store.kde.org / Pling / OpenDesktop)

### 5.1 What it is

- store.kde.org is a KDE-branded view of the Pling/OpenDesktop content platform (operated by the Pling/OpenDesktop company rather than by KDE's own infrastructure team [unverified]). kde-look.org and pling.com show the same products. Plasma talks to it through the OCS (Open Collaboration Services) API at `https://api.kde-look.org/ocs/v1/`, the single provider listed in `https://autoconfig.kde.org/ocs/providers.xml`. [tested] both URLs fetched 2027-01-01
- Content is user-submitted and not reviewed before it appears. After a global theme deleted user files in March 2024, KDE publicly warned that global themes and widgets "can and will run arbitrary code". [community] https://discuss.kde.org/t/warning-global-themes-and-widgets-created-by-3rd-party-developers-for-plasma-can-and-will-run-arbitrary-code-you-are-encouraged-to-exercise-extreme-caution-when-using-these-products/12714 and https://planet.kde.org/david-edmundson-2024-03-20-trusting-content-on-the-kde-store
- In Plasma this shows up as `ContentWarning=Executables` in the knsrc files of every category that can contain QML or scripts (global themes, splash screens, SDDM themes, Plymouth themes, window decorations, widgets, KWin scripts). [source] knsrc files below; the key's meaning ("content that can include executable scripts such as JavaScript or QML") is documented in knewstuff/README.md:167-172

### 5.2 Categories and install behaviour (from the knsrc files in Plasma 6.8)

A `.knsrc` file is the configuration of one "Get New ..." dialog. `Categories` is the OCS category name (not the name shown on the website). The "Store name" and id columns come from `https://api.kde-look.org/ocs/v1/content/categories` [tested].

| Component | knsrc file | OCS category (`Categories=`) | Store name (id) | Install mode | Lands in | Apply command (`AdoptionCommand`) |
|---|---|---|---|---|---|---|
| Global Theme | plasma-workspace/kcms/lookandfeel/lookandfeel.knsrc | `Global Themes (Plasma 6)` | Global Themes (Plasma 6) (722) | `Uncompress=kpackage`, `KPackageStructure=Plasma/LookAndFeel` | `~/.local/share/plasma/look-and-feel/ID/` | `plasma-apply-lookandfeel --apply %f` |
| Plasma Style | plasma-workspace/kcms/desktoptheme/plasma-themes.knsrc | `Plasma Theme` | Plasma Themes (104) | kpackage, `Plasma/Theme`; `TagFilter=ghns_excluded!=1,plasma##version==5` | `~/.local/share/plasma/desktoptheme/ID/` | `plasma-apply-desktoptheme %f` |
| Colour Scheme | plasma-workspace/kcms/colors/colorschemes.knsrc | `KDE Color Scheme KDE4` | Plasma Color Schemes (112) | `Uncompress=archive`, `TargetDir=color-schemes` | `~/.local/share/color-schemes/` | `plasma-apply-colorscheme %f` |
| Window Decoration | kwin/src/kcms/decoration/window-decorations.knsrc.cmake | `Plasma 6 Window Decorations` | Plasma 6 Window Decorations (717) | `Uncompress=archive`, `TargetDir=aurorae/themes` | `~/.local/share/aurorae/themes/NAME/` | `kwin-applywindowdecoration %f` (in libexec) |
| Window Decoration (legacy alias) | aurorae/aurorae.knsrc.cmake | `Window Decoration Aurorae`; `AliasFor=window-decorations` | Plasma Window Decorations (114) | same | same | `plasma-apply-aurorae %f` (in libexec) |
| Icons | plasma-workspace/kcms/icons/icons.knsrc | `KDE Icon Theme` | Full Icon Themes (132) | `Uncompress=true`, `TargetDir=icons` | `~/.local/share/icons/` | `plasma-changeicons %d` (in libexec) |
| Cursors | plasma-workspace/kcms/cursortheme/xcursor/xcursor.knsrc | `X11 Mouse Theme` | Cursors (107) | `Uncompress=subdir-archive`, `InstallPath=.icons` | `~/.icons/` | `plasma-apply-cursortheme %f` |
| Wallpaper | plasma-workspace/wallpapers/image/wallpaper.knsrc | `KDE Wallpaper 800x600`, `... 1024x768`, `... 1280x1024`, `... 1440x900`, `... 1600x1200`, `KDE Wallpaper (other)` | shown on the site as subject categories: Abstract (296), Animals (297), Nature (298), Wallpapers KDE Plasma (299), Beaches and Oceans (307), Wallpapers Linux/Tux (360) | `Uncompress=subdir-archive`, `TargetDir=wallpapers` | `~/.local/share/wallpapers/` | `plasma-apply-wallpaperimage %f` |
| Splash Screen | plasma-desktop/kcms/ksplash/ksplash.knsrc | `Plasma 6 Splashscreens` | Plasma 6 Splashscreens (716) | kpackage, `Plasma/LookAndFeel` | `~/.local/share/plasma/look-and-feel/ID/` | none |
| SDDM login theme | sddm-kcm/sddmtheme.knsrc | `SDDM Theme` | SDDM Login Themes (101) | `InstallationCommand=sddmthemeinstaller -i %f` (asks for the administrator password through KAuth/polkit) | system SDDM theme directory | none |
| Plymouth boot splash | plymouth-kcm/src/plymouth.knsrc | `Plymouth Themes` | Plymouth Themes (108) | `InstallationCommand=kplymouththemeinstaller -i %f` (root) | `/usr/share/plymouth/themes/` | none |
| GTK theme | plasma-workspace/kcms/style/gtk_themes.knsrc | `GTK 3.x Theme/Style` | GTK3/4 Themes (135) | `Uncompress=always`, `InstallPath=.themes` | `~/.themes/` | none |
| Fonts | plasma-workspace/kcms/kfontinst/kcmfontinst/kfontinst.knsrc | `KDE-Look.org Fonts` (own provider file) | | `Uncompress=archive`, `TargetDir=kfontinst` | `~/.local/share/kfontinst/` (then handled by the font installer) | none |
| Konsole colour scheme | konsole/data/konsole.knsrc | `Konsole Color Schemes` | Konsole Color Schemes (462) | `Uncompress=archive`, `TargetDir=konsole` | `~/.local/share/konsole/` | none |
| Widgets | plasma-workspace/components/shellprivate/plasmoids.knsrc | `Plasma 6 Extensions` | Plasma 6 Extensions (705) and children | kpackage, `Plasma/Applet` | `~/.local/share/plasma/plasmoids/ID/` | none |
| Wallpaper plugin | plasma-workspace/components/shellprivate/wallpaperplugin.knsrc | `Plasma Wallpaper Plugin6` | Plasma 6 Wallpaper Plugins (715) | kpackage, `Plasma/Wallpaper` | `~/.local/share/plasma/wallpapers/ID/` | none |
| KWin effects, scripts, task switchers | kwin/src/kcms/{effects,scripts,tabbox}/*.knsrc | `KWin Effects Plasma 6`, `Kwin Scripts Plasma 6`, `Kwin Switching Layouts Plasma 6` | (719, 720, 721) | kpackage | `~/.local/share/kwin/{effects,scripts,tabbox}/ID/` | none |

All rows [source], read from the named files in the 6.8 trees. Notes:

- **No knsrc exists for**: Plasma Login Manager (it has no theme format; see section 6), Kvantum themes (third-party engine, and no Kvantum category is exposed through the api.kde-look.org category list), sound themes, application styles (compiled plugins), Union styles.
- `Uncompress` semantics [docs] knewstuff/README.md:156-165: `archive` = unpack if it is an archive, otherwise copy the file as is (so a bare `.colors` file or a single image works); `subdir`/`subdir-archive` = unpack into a subdirectory named after the payload file; `always`/`true` = must be an archive; `kpackage` = hand the archive to KPackage (section 4.4 rules apply).
- In KF6, `TargetDir` means a directory under the user's XDG data dir; `InstallPath` is relative to the home directory. [docs] knewstuff/README.md:136-154

### 5.3 Archive layout per category

| Category | Upload this | Top level of the archive | Why |
|---|---|---|---|
| Global Themes (Plasma 6) | `ID.tar.gz` (or .tar.xz/.zip) | Exactly one directory, containing `metadata.json` and `contents/` | KPackage uses a single top-level directory as the package root; `Id` in metadata decides the install name. [source] packagejobthread.cpp:229-236 |
| Plasma Themes | `ID.tar.gz` | One directory with `metadata.json` (or legacy `metadata.desktop`), `plasmarc`, `colors`, `widgets/`, `dialogs/` ... | same |
| Plasma 6 Splashscreens | `ID.tar.gz` | One directory with `metadata.json` and `contents/splash/Splash.qml` | Same package type as a global theme. |
| Plasma Color Schemes | the bare `Name.colors` file | (no archive needed) | 33 of 40 newest entries upload a bare `.colors` file. [tested] OCS query of category 112 |
| Plasma 6 Window Decorations | `Name.tar.gz` | One directory `Name/` containing the theme's rc file and SVGs (exact file list in 09-style-colors-decorations.md) | Unpacked straight into `aurorae/themes/`; the directory name is the theme id. |
| Wallpapers | a single image, or `Name.tar.gz` with one directory `Name/` holding `metadata.json` and `contents/images/WxH.ext` (and optionally `contents/images_dark/`) | | `subdir-archive` unpacks into a subdirectory named after the file. [source] plasma-workspace/shell/packageplugins/wallpaperimages/wallpaperpackage.cpp:25-45 |
| Full Icon Themes, Cursors | `Name.tar.gz` / `.tar.xz` | One directory `Name/` with `index.theme` | Unpacked into `icons/` or `~/.icons/`. |
| SDDM Login Themes | `Name.tar.gz` | One directory `Name/` with `metadata.desktop`, `Main.qml`, `theme.conf` | `sddmthemeinstaller` copies the archive's directories into the SDDM themes directory as root. [source] sddm-kcm/sddmauthhelper.cpp:366-455 |
| Plymouth Themes | `Name.tar.gz` | One directory `Name/` with `Name.plymouth` | [source] plymouth-kcm/src/helper.cpp:203-215 |

Archive formats actually used by the 40 newest entries per category: `.tar.gz` dominates everywhere, then `.zip` and `.tar.xz`. `.tar.zst` is not accepted by KPackage. [tested] OCS queries; [source] packagejobthread.cpp:196-213

### 5.4 Plasma 6 tagging

- Global themes, splash screens, window decorations, widgets and KWin add-ons are separated by **category** (the "Plasma 6" categories above). Uploading a global theme to category 121 "Global Themes (Plasma 5)" makes it invisible to Plasma 6.
- In addition, each uploaded file and each product can be tagged with a Plasma major version. The OCS data shows `plasma##majorversion=6` on entries (`tags`) and on files (`downloadtags`). All 25 most-downloaded Plasma 6 global themes carry it. [tested]
- The 6.8 Global Theme dialog does not require that tag: `lookandfeel.knsrc` has `Categories=Global Themes (Plasma 6)` and no `TagFilter`, so the category alone decides visibility. The only tag filter present in the knsrc files checked is the Plasma Styles one (`TagFilter=ghns_excluded!=1,plasma##version==5` plus `DownloadTagFilter=plasma##version==5`, a different key), which means a Plasma Style upload must carry that file tag to be offered. Treat "select Plasma 6 for every file in the upload form" as mandatory hygiene regardless. See Open questions.

### 5.5 Dependencies between store items: `X-KPackage-Dependencies`

Exact syntax, confirmed in the handler source and in seven popular archives:

```json
{
    "KPackageStructure": "Plasma/LookAndFeel",
    "KPlugin": { "Id": "com.example.bezel.dark", "Name": "Bezel Dark", "Version": "1.0.0" },
    "X-KPackage-Dependencies": [
        "kns://colorschemes.knsrc/api.kde-look.org/1234567",
        "kns://plasma-themes.knsrc/api.kde-look.org/1234568",
        "kns://aurorae.knsrc/api.kde-look.org/1234569",
        "kns://wallpaper.knsrc/api.kde-look.org/1234570",
        "kns://icons.knsrc/api.kde-look.org/1234571",
        "kns://xcursor.knsrc/api.kde-look.org/1234572",
        "kns://sddmtheme.knsrc/api.kde-look.org/1234573"
    ]
}
```

- Form: `kns://KNSRC-FILE-NAME/PROVIDER-ID/ENTRY-ID[?linkid=N]`. The host part is the knsrc file name as installed in `/usr/share/knsrcfiles/`; the provider id is `api.kde-look.org`; the entry id is the number in the product URL (`store.kde.org/p/ENTRY-ID`). `linkid` selects which file of a multi-file product to install and defaults to 1. [source] https://invent.kde.org/frameworks/frameworkintegration/-/blob/master/src/kpackage-install-handlers/kns/main.cpp (lines 74-109); knewstuff/src/tools/knewstuff-dialog/main.cpp:34-37
- The key is a **top-level** JSON array, not inside `KPlugin`. [source] packagejobthread.cpp:305
- It is processed by KPackage for every install path: the Get New dialog, Discover, and `kpackagetool6 -i`. KPackage runs the helper `knshandler` from `LIBEXECDIR/kf6/kpackagehandlers/`, which is shipped by the **frameworkintegration** framework, not by kpackage or knewstuff (Arch: `/usr/lib/kf6/kpackagehandlers/knshandler` in package `frameworkintegration`). [source] packagejobthread.cpp:131-158; [docs] https://archlinux.org/packages/extra/x86_64/frameworkintegration/ file list
- `knshandler` looks up the entry online, installs it through the matching knsrc configuration, and answers yes/no prompts through desktop notifications. It is headless; there is no progress UI. [source] handler main.cpp lines 111-200
- Real examples [community], archives downloaded from the store on 2027-01-01:

| Global theme (store id) | Dependencies declared |
|---|---|
| Sweet KDE (1294729), 1.5 M downloads | colorschemes, plasma-themes, aurorae, icons, wallpaper, sddmtheme, xcursor, two plasmoids, and two other **lookandfeel** entries (2157756, 2166424) |
| Layan (1325243) | colorschemes, plasma-themes, aurorae, wallpaper, sddmtheme, icons, xcursor |
| WhiteSur-dark (1400424) | colorschemes, plasma-themes, aurorae, wallpaper, sddmtheme, icons, xcursor |
| Orchis-dark (1458927) | same seven kinds |
| We10XOS-dark (1368860) | same seven kinds |
| Otto (1360125) | colorschemes, plasma-themes, aurorae, wallpaper, icons |
| Edna (1367060) | colorschemes, plasma-themes, aurorae, icons, xcursor, wallpaper |

Every one of them uses `aurorae.knsrc`, not `window-decorations.knsrc`. That works because `aurorae.knsrc` is still installed as an alias (`AliasFor=window-decorations`), but the source marks it for removal in Plasma 7.

**Failure mode, which is the main user complaint about store global themes.** If any one dependency cannot be installed (entry deleted or renamed by its author, store unreachable, knsrc file missing on that distribution, handler missing), KPackage aborts the whole install with `Could not install dependency: 'kns://...'`. Dependencies processed before the failure stay installed, so the user ends up with a Plasma Style and icons but no global theme. Only a missing `sddmtheme.knsrc` is tolerated. [source] packagejobthread.cpp:303-318. Reports:

- "Installation of /tmp/xpFEed-Sweet.tar.xz failed: Could not install dependency: 'kns://lookandfeel.knsrc/api.kde-look.org/2166424'. However the theme still installs, shows up in ~/.local/share/plasma/desktoptheme/" (Debian 13, December 2025). [community] https://discuss.kde.org/t/42380
- Same error on CachyOS with Plasma 6.5.0 and on Plasma 6.3.6 with a `plasmoids.knsrc` dependency. [community] https://discuss.kde.org/t/41034

### 5.6 Updates

- Discover has a KNewStuff backend that loads every installed knsrc file and reports updates for items installed through Get New or as dependencies. [source] https://invent.kde.org/plasma/discover/-/blob/Plasma/6.8/libdiscover/backends/KNSBackend/KNSBackend.cpp (lines 87-88, 165-183, 334, 437)
- An item is "updateable" when the store's **version string or release date** differs from what was recorded at install time. [source] knewstuff/src/attica/atticarequester.cpp:224-229. So the version field typed into the store form matters, and so does `KPlugin.Version` inside the archive (section 4.4): they must both move.
- Items copied into place by a script are not in the KNewStuff registry (`~/.local/share/knewstuff3/*.knsregistry`) and are never offered updates.
- Known defect: "Deleting installed themes doesn't work. They re-appear." in Discover's Installed page (bug 515053, confirmed, reported against 6.5.5). [docs] https://bugs.kde.org/show_bug.cgi?id=515053

### 5.7 Publishing in practice

| Step | Detail | Evidence |
|---|---|---|
| Account | One OpenDesktop/Pling account is used for store.kde.org and pling.com. Users report that some e-mail providers were refused at registration in 2025 and that the "My Products" link leads to pling.com and asks for a second login. | [community] https://discuss.kde.org/t/how-to-upload-to-kde-store/36690 |
| Create a product | `https://store.kde.org/product/add`: a three-step form (details and category, files, publish). One product per store item; several files can be attached to one product. | [community] same thread |
| Fields that matter | Category (must be the Plasma 6 category), licence (chosen from a list), version string, changelog, "original product" flag (appears as the tag `original-product`), source/homepage links, per-file tags (Plasma version). | [tested] tag names seen in OCS data; [community] same thread |
| Visibility | A new product showed up in the in-app dialog within the same day in the reported case. | [community] same thread |
| Moderation | No pre-publication review; products can be reported and removed afterwards; the site carries a disclaimer that content is not audited. | [community] sources in 5.1 |
| Terms | "Publishing Terms" (version of 2015-09-15) at https://www.opendesktop.org/terms/publishing: the uploader is "fully and solely responsible" for the files, grants a "non-exclusive, worldwide, royalty free" licence to store and offer them, must not infringe "trademarks, service marks, trade names and logos" nor "impersonate or pretend affiliation with any person or entity"; files can be removed "without warning". | [docs] read 2027-01-01 |
| Automation | No official upload API is documented for the KDE Store. A third-party tool, `pling-publisher` (PyPI, version 0.1.32 released 2026-12-26), uploads a file to an existing product with a username and password (`pling publish --username ... --password ... --project-id ... --file ...`). An old KDE task records that the OCS API itself does not support updating content. | [community] https://pypi.org/project/pling-publisher/ ; https://phabricator.kde.org/T10181 |
| Payout | Pling pays creators per download; irrelevant for Bezel but the reason many store products split into many items. | [docs] https://www.pling.com/faq-pling |

### 5.8 What the store can and cannot do for Bezel

| Goal | Store alone? |
|---|---|
| User finds "Bezel Dark" in System Settings > Global Theme > Get New | Yes, once published in category 722 |
| One click installs global theme plus colours, Plasma Style, decoration, wallpaper, cursors, icons | Yes, through `X-KPackage-Dependencies`, but it needs seven or more separate store products and is only as reliable as the weakest one |
| Global theme is applied after install | Only when the user presses "Use" (`AdoptionCommand`); then the normal Global Theme apply logic runs (see 04-global-theme-internals.md) |
| SDDM theme installed | Yes as a dependency (password prompt), **not selected** automatically |
| Settings outside the global theme's reach (animation speed, KWin tweaks, fonts, Kvantum, GTK) | No |
| Plymouth, Plasma Login Manager, system-wide install | No |
| Works on immutable systems | Yes for everything under the home directory; no for SDDM/Plymouth |
## 6. Install-path table

`~/.local/share` stands for `$XDG_DATA_HOME`; `/usr/share` stands for any directory in `$XDG_DATA_DIRS` (normally `/usr/local/share` and `/usr/share`). "Root?" refers to the system path; the user path never needs root.

| Component | User path (no root) | System path | Install command or GUI route | Apply command | Root needed? |
|---|---|---|---|---|---|
| Global Theme | `~/.local/share/plasma/look-and-feel/ID/` | `/usr/share/plasma/look-and-feel/ID/` | `kpackagetool6 -t Plasma/LookAndFeel -i DIR-or-ARCHIVE` (`-u` to upgrade, `-r ID` to remove, `-g` for system); System Settings > Colors & Themes > Global Theme > Get New; plain copy | `plasma-apply-lookandfeel -a ID` (`--list`, `--resetLayout`, and `--keep-auto` to leave automatic day/night switching on; `lookandfeeltool` is a wrapper kept for compatibility) [source] plasma-workspace/kcms/lookandfeel/tool/lnftool.cpp:41-53 | No |
| Colour Scheme | `~/.local/share/color-schemes/Name.colors` | `/usr/share/color-schemes/` | plain copy; Colors page > Install from File / Get New | `plasma-apply-colorscheme Name` | No |
| Plasma Style | `~/.local/share/plasma/desktoptheme/ID/` | `/usr/share/plasma/desktoptheme/ID/` | `kpackagetool6 -t Plasma/Theme -i ...`; plain copy; Plasma Style page > Install from File / Get New | `plasma-apply-desktoptheme ID` | No |
| Window Decoration (Aurorae) | `~/.local/share/aurorae/themes/Name/` | `/usr/share/aurorae/themes/Name/` | plain copy; Window Decorations page > Get New | `kwin-applywindowdecoration` in libexec (not on PATH), or write `kwinrc` `[org.kde.kdecoration2]` `library=org.kde.kwin.aurorae`, `theme=__aurorae__svg__Name` and reload KWin [unverified key values: see 09-style-colors-decorations.md] | No |
| Icon theme | `~/.local/share/icons/Name/` | `/usr/share/icons/Name/` | plain copy; Icons page > Install from File / Get New | `plasma-changeicons Name` in libexec (not on PATH) | No |
| Cursor theme | `~/.local/share/icons/Name/` or `~/.icons/Name/` (the Get New dialog uses `~/.icons`) | `/usr/share/icons/Name/` | plain copy; Cursors page > Install from File / Get New | `plasma-apply-cursortheme Name` | No for the session; the login screen and some XWayland/Flatpak apps only see system-wide cursors |
| Wallpaper (image or package) | `~/.local/share/wallpapers/Name/` | `/usr/share/wallpapers/Name/` | plain copy; `kpackagetool6 -t Wallpaper/Images -i ...`; Wallpaper page > Get New / Add Image | `plasma-apply-wallpaperimage PATH` | No |
| Splash screen | inside the global theme: `.../look-and-feel/ID/contents/splash/Splash.qml` | same under `/usr/share` | comes with the global theme; or separate `Plasma/LookAndFeel` package | `ksplashrc` `[KSplash] Theme=ID` (set by the global theme) | No |
| Lock screen look | not a separately installable theme in 6.8: the lock screen QML is part of the shell package (plasma-desktop/desktoppackage/contents/lockscreen/). Wallpaper and settings live in `kscreenlockerrc`. [source] | | configuration only | see 03-plasma-theming-layers.md | No |
| Layout (panels, widgets) | inside the global theme: `contents/layouts/org.kde.plasma.desktop-layout.js` | same | comes with the global theme | applied only if the user ticks "Desktop and window layout"; it **deletes the current desktops, panels and widgets** [source] plasma-workspace/kcms/lookandfeel/ui/SimpleOptions.qml:64 | No |
| KWin script / effect / task switcher | `~/.local/share/kwin/{scripts,effects,tabbox}/ID/` | `/usr/share/kwin/...` | `kpackagetool6 -t KWin/Script` (or `KWin/Effect`, `KWin/WindowSwitcher`) `-i ...` | `kwinrc` `[Plugins] IDEnabled=true` and reconfigure KWin | No |
| Widget (plasmoid) | `~/.local/share/plasma/plasmoids/ID/` | `/usr/share/plasma/plasmoids/ID/` | `kpackagetool6 -t Plasma/Applet -i ...` | added by layout script | No |
| Konsole colour scheme / profile | `~/.local/share/konsole/Name.colorscheme`, `Name.profile` | `/usr/share/konsole/` | plain copy | `konsolerc` `[Desktop Entry] DefaultProfile=Name.profile` | No |
| Fonts | `~/.local/share/fonts/` | `/usr/share/fonts/` or `/usr/local/share/fonts/` | plain copy then `fc-cache -f`; System Settings font management (a standalone app from 6.9); distribution package | `kdeglobals` `[General] font=...` and related keys | User fonts: no. Login screen, Plymouth and other users: yes |
| Sound theme | `~/.local/share/sounds/Name/` | `/usr/share/sounds/Name/` | plain copy | `kdeglobals` `[Sounds] Theme=Name` [source] plasma-workspace/kcms/soundtheme/soundthemesettings.kcfg:9-13 | No |
| GTK theme | `~/.themes/Name/` or `~/.local/share/themes/Name/` | `/usr/share/themes/Name/` | plain copy; Application Style > Configure GNOME/GTK Application Style > Get New | through kde-gtk-config; Breeze GTK follows the colour scheme automatically | No |
| Kvantum theme (third-party engine) | `~/.config/Kvantum/Name/` | `/usr/share/Kvantum/Name/` | plain copy; Kvantum Manager | `~/.config/Kvantum/kvantum.kvconfig` `[General] theme=Name`, and application style set to `kvantum` | No, but the Kvantum engine itself must be installed as a distribution package |
| Application style (Qt Widgets / Qt Quick C++ plugin such as Breeze, Klassy, Darkly) | not practical | `/usr/lib*/qt6/plugins/styles/*.so`, `/usr/lib*/qt6/plugins/org.kde.kdecoration3/` (plugin namespace per kwin/src/decorations/decorationbridge.cpp:38) | distribution package or compile from source | `kdeglobals` `[KDE] widgetStyle=Name` | **Yes** (binary, must match the Qt version) |
| SDDM login theme | none (SDDM runs as its own user before login) | `/usr/share/sddm/themes/Name/` or the directory named by `[Theme] ThemeDir` in the SDDM configuration | `sddmthemeinstaller -i ARCHIVE` (polkit prompt); Login Screen (SDDM) page > Install from File / Get New; distribution package | `/etc/sddm.conf.d/kde_settings.conf` `[Theme] Current=Name` (written by the KCM through a root helper) | **Yes** |
| Plasma Login Manager (6.6+) | none | no theme packages; it is a Plasma-based greeter configured by `/etc/plasmalogin.conf` over `/usr/lib/plasmalogin/defaults.conf` | Its settings page has "Apply Plasma Settings", which copies colour scheme, cursor theme and size, Plasma Style, fonts and more to the greeter user | "theme and font files must be installed globally to be reflected on the Plasma login screen" | **Yes** (root helper, and system-wide theme files) |
| Plymouth boot splash | none | `/usr/share/plymouth/themes/Name/` | `kplymouththemeinstaller -i ARCHIVE`; Boot Splash Screen page; distribution package | `plymouth-set-default-theme Name` plus initramfs rebuild | **Yes**, and the initramfs must be rebuilt |
| GRUB / systemd-boot theme | none | `/boot/grub/themes/` etc. | manual | bootloader config | **Yes** |

Evidence: package roots [source] section 4.1; knsrc targets [source] section 5.2; tool names [docs] file lists of the Arch packages `plasma-workspace`, `kpackage`, `sddm-kcm`, `plymouth-kcm` (https://archlinux.org/packages/extra/x86_64/plasma-workspace/ and siblings); `kpackagetool6` options [source] kpackage/src/kpackagetool/options.h; SDDM theme directory logic [source] sddm-kcm/src/themesmodel.cpp:150-157 and sddm-kcm/sddmauthhelper.cpp:379; Plasma Login Manager [source] plasma-login-manager/README.md:3,58 and plasma-login-manager/src/frontend/kcm/ui/main.qml:64-67.

Things worth knowing about the root-only rows:

- The Plymouth KCM helper only knows two initramfs tools: it runs `/usr/sbin/update-initramfs -u` if present and `/usr/bin/mkinitcpio -P` if present. There is no dracut branch, so on Fedora (dracut) the helper itself does not rebuild the initramfs. [source] plymouth-kcm/src/helper.cpp:156-173. A Bezel installer that offers Plymouth must handle dracut (`dracut -f`) and, on Fedora Atomic, `rpm-ostree initramfs --enable`. [unverified] the Atomic command is from memory.
- With Plasma Login Manager, a user-level install is invisible to the greeter. A user on Fedora Kinoite reported exactly this: PLM showed default Breeze because `/usr` is read-only and the themes were only in the home directory. [community] https://discuss.kde.org/t/49468
- Deleting a user-installed global theme in System Settings also deletes what its `defaults` file points to in the user's data directory: the colour scheme file, the Plasma Style directory, the wallpaper and the task switcher. [source] plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:563-647; plasma-workspace/kcms/lookandfeel/ui/ConfirmDeletionDialog.qml:32 (`kcm.removeRow(pluginId, true)`). If Bezel Light and Bezel Dark share one Plasma Style or wallpaper package, deleting one theme in the UI removes files the other needs. System-installed themes cannot be deleted from the UI at all.

### 6.1 Immutable and unusual systems

| System | `/usr` | What works | What does not | Notes |
|---|---|---|---|---|
| Fedora Kinoite, Bazzite (rpm-ostree / bootc) | read-only | Everything under the home directory | SDDM theme in `/usr/share/sddm/themes`, Plymouth, system fonts, compiled styles | `/etc` is writable and `/usr/local` is a writable, persistent location on Fedora Atomic. An SDDM theme can be placed outside `/usr` and pointed to with `[Theme] ThemeDir=` in `/etc/sddm.conf.d/`. RPMs can be layered with `rpm-ostree install`. [unverified] Atomic filesystem details are from memory and must be tested; the `ThemeDir` key is [source] sddm-kcm/src/themesmodel.cpp:150 |
| openSUSE Kalpa (transactional-update) | read-only snapshot | home directory | same as above | System changes need `transactional-update` and a reboot. [unverified] |
| SteamOS 3.8 | read-only, replaced on every OS update | home directory | anything in `/usr` (lost on update even if unlocked) | Plasma 6.4.3: below the recommended minimum. |
| NixOS | no FHS `/usr` | home directory install works like anywhere else; `kpackagetool6` is present when Plasma is enabled | scripts that write to `/usr/share`; scripts with `#!/bin/bash` and hard-coded paths | The NixOS Plasma module exports `KPACKAGE_DEP_RESOLVERS_PATH` pointing at frameworkintegration's `kpackagehandlers`, so store dependencies are meant to work. [community] NixOS module `nixos/modules/services/desktop-managers/plasma6.nix` (seen in a search excerpt, not read in full). A proper system-wide install is a Nix derivation plus `services.displayManager.sddm.theme`. Use `#!/usr/bin/env bash`. |
| Flatpak applications (all systems) | n/a | Qt/KDE Flatpaks read the colour scheme from `kdeglobals` through the portal/host config | custom Plasma Styles, Kvantum, cursors in `~/.local/share/icons` unless the Flatpak has filesystem access | Cursor and icon visibility inside Flatpaks is a known weak spot. [unverified] |
## 7. Install-method options for Bezel

### 7.1 What successful projects do

| Project | Primary install path | Where files go | Notes | Evidence |
|---|---|---|---|---|
| vinceliuice themes (WhiteSur, Orchis, Layan; each 200 k to 800 k store downloads) | `git clone` + `./install.sh`; also published on the store as seven linked products per theme | root: `/usr/share/...`; non-root: `~/.local/share/...` and `~/.config/Kvantum` (decided by `$UID`) | Plain `cp -r`; no kpackagetool; nothing is applied; README is 40 to 60 lines; icons and cursors are separate repositories | [community] https://raw.githubusercontent.com/vinceliuice/Orchis-kde/main/install.sh (lines 4-52) and README |
| catppuccin/kde | `git clone --depth=1 ... && ./install.sh`, interactive (flavour, accent, decoration) with a non-interactive form `./install.sh 1 13 2 auto` | user dirs only (`${XDG_DATA_HOME:-$HOME/.local/share}/...`) | Builds the global theme archive, installs with `kpackagetool6 -t Plasma/LookAndFeel -i ... \|\| -u ...`, applies with `plasma-apply-lookandfeel -a`, sets one KWin key with `kwriteconfig6`; downloads cursors from a GitHub release at install time; README documents the single setting it changes outside theme dirs | [community] https://raw.githubusercontent.com/catppuccin/kde/main/install.sh (lines 94-97, 276-284, 406-410, 435, 542-543) and README |
| EliverLara Sweet / Nordic (top of the store) | KDE Store, one global theme product with up to eleven dependencies | user dirs through KNewStuff | The dependency chain is the source of the failure reports in 5.5 | [community] Sweet `metadata.json`; https://discuss.kde.org/t/42380 |
| Papirus icons | Distribution packages first (PPA), then `wget -qO- URL \| sh` with `DESTDIR`, `TAG`, `EXTRA_THEMES` environment variables; same command updates; separate uninstall one-liner | `/usr/share/icons` by default, `~/.local/share/icons` documented for KDE | The pattern "one command, env vars for options, same command to update, mirror command to uninstall" | [community] https://raw.githubusercontent.com/PapirusDevelopmentTeam/papirus-icon-theme/master/README.md (lines 44-106) |
| Bibata cursors | Release tarball to unpack; distribution packages listed by distro | `~/.local/share/icons` or `/usr/share/icons` | AUR `-bin` package downloads the release tarball with a pinned sha256 | [community] https://aur.archlinux.org/cgit/aur.git/plain/PKGBUILD?h=bibata-cursor-theme-bin |
| ML4W Hyprland dotfiles | `bash <(curl -s URL)` with separate stable and rolling URLs; states supported distributions in one line | whole-desktop configuration | Example of a full-rice installer that users accept | [community] https://raw.githubusercontent.com/mylinuxforwork/dotfiles/main/README.md (lines 13-24) |
| Klassy, Darkly (compiled styles) | distribution packages per distro, else build from source with a long dependency list | system | Shows the cost of shipping compiled code: most of the README is per-distribution dependency lists | [community] READMEs of paulmcauley/klassy and Bali10050/Darkly |

### 7.2 What users complain about

| Complaint | Cause | Evidence |
|---|---|---|
| "Could not install dependency: kns://..." and a half-installed theme | One store dependency missing or unreachable; no rollback | [community] https://discuss.kde.org/t/41034 , https://discuss.kde.org/t/42380 ; [source] packagejobthread.cpp:303-318 |
| Install script fails when the store or GitHub is down | Scripts that download at install time | [community] catppuccin/kde README, Notes item 2 |
| Login screen does not change | SDDM theme needs root and a separate selection; PLM needs system-wide files | [community] https://discuss.kde.org/t/40285 , https://discuss.kde.org/t/49468 |
| "My panels are gone" | Applying a global theme's layout deletes the current layout | [source] plasma-workspace/kcms/lookandfeel/ui/SimpleOptions.qml:64 |
| Leftovers after removal; themes re-appear | Files installed outside the registry; Discover bug 515053 | [docs] https://bugs.kde.org/show_bug.cgi?id=515053 ; [community] https://discuss.kde.org/t/48104 |
| Theme broke after a Plasma update | QML in splash/SDDM/widgets tied to an older Plasma | [community] https://discuss.kde.org/t/41034 |
| Distrust of store content | Unreviewed uploads; the March 2024 data-loss incident | [community] sources in 5.1; https://discuss.kde.org/t/22689 |
| Needs Kvantum or a compiled style that the distribution does not package | Dependence on third-party engines | [community] Orchis, WhiteSur READMEs ("Recommendations") |

### 7.3 Options assessed

Scale: effort for the maintainer; trust as perceived by a careful user; immutable = Fedora Kinoite, Bazzite, Kalpa, SteamOS, NixOS.

| Option | Effort | Trust | Update story | Uninstall story | Immutable systems | Covers everything? |
|---|---|---|---|---|---|---|
| (a) KDE Store + Get New Global Themes | Medium to high: 7+ products to keep in sync, manual web uploads or a third-party uploader, per-file Plasma 6 tags | In-app and familiar, but the store is unreviewed and shows an "executables" warning | Good when it works: Discover offers updates; requires bumping both the store version and `KPlugin.Version` | Get New > Installed > Uninstall per item; "Delete" in Global Theme removes linked user files | Works (home directory only) | No: no settings beyond the global theme, SDDM not selected, no PLM or Plymouth, no fonts |
| (b1) One-line `curl ... \| bash` | Low once the script exists | Lowest: unreviewed code piped to a shell | Re-run the same command | Mirror one-liner or `--uninstall` | Works if the script stays in the home directory | Yes, limited only by what is scriptable |
| (b2) Download, inspect, run (`curl -fsSLO`, `sha256sum -c`, `less`, `bash install.sh`) | Same script | Better: pinned release, checksum, readable | Same | Same | Same | Yes |
| (c) `git clone` + `./install.sh` | Low | Good: full source visible; the norm for Plasma themes | `git pull && ./install.sh` | `./install.sh --uninstall` | Works | Yes |
| (d) Release archive + `kpackagetool6` | Low (CI builds the archives) | Good: no code executed; checksums | Manual: download and `kpackagetool6 -u` | `kpackagetool6 -r ID` plus manual deletes | Works | Partly: KPackage types only; colour schemes, Aurorae, cursors are plain copies |
| (e1) AUR | Low: one PKGBUILD, `arch=(any)`, copy into `$pkgdir/usr/share` | High among Arch/CachyOS users | pacman/AUR helper | `pacman -R` | n/a | System-wide files yes; per-user settings no (needs a post-install apply step) |
| (e2) Fedora COPR | Medium: spec file, builds per Fedora release | High on Fedora | dnf / rpm-ostree | `dnf remove` | Kinoite/Bazzite: `rpm-ostree install` layering, needs reboot; the only clean way to get SDDM/PLM/Plymouth assets into `/usr` there | Same as e1 |
| (e3) openSUSE OBS | Medium; OBS can also build Fedora, Debian and Ubuntu packages from one project | High | zypper | zypper | Kalpa via transactional-update | Same |
| (e4) Debian/Ubuntu package or PPA | Medium to high (Debian packaging rules) | High | apt | apt | n/a | Same |
| (e5) Nix flake / nixpkgs derivation | Medium; different mental model | High for NixOS users | flake update | declarative | The native way on NixOS | Same; settings would go through plasma-manager [unverified] |
| (f) Small GUI or TUI installer | High (a real program to maintain) | Depends on distribution channel | In-app | In-app | Works if user-level | Yes, with the best UX for choices (accent, layout yes/no, login screen yes/no) |

Why the store alone does not meet the brief: the owner wants "select Bezel Dark and everything is applied". A global theme applies what Plasma's Global Theme machinery knows about (see 04-global-theme-internals.md); animation speed, extra KWin settings, fonts, login screen selection and anything root-owned are outside it, and the store's dependency mechanism is the most failure-prone part of the ecosystem. Why a script alone does not meet it either: the owner also wants the themes to appear in System Settings as normal entries and to survive without the script. The two combine well, because a script can install standard packages into standard locations.

### 7.4 Recommended shape (detail in Recommendations)

1. **One self-contained repository and one installer script**, user-level by default, no network access after the download, no root unless the user asks for the login-screen step.
2. The installer installs ordinary packages into the ordinary paths of section 6, so "Bezel Dark" and "Bezel Light" appear under Global Theme, Colors, Plasma Style, Window Decorations and Wallpaper exactly as store items would.
3. The global themes are complete on their own for the Plasma-native part; the script adds the part Plasma cannot carry and records what it changed so it can undo it.
4. Release archives with checksums for people who will not run a script; AUR and COPR packages as the second wave; a KDE Store listing last, built so that it cannot half-install (see Recommendations for how).

Framework's officially supported systems: Fedora KDE (6.8.4) works with every option; Ubuntu's Kubuntu 26.04 LTS (6.6.x) works with a to d and a PPA/OBS package; Kubuntu 24.04 LTS is Plasma 5 and is out of scope; Bazzite and Kinoite work with the user-level script, with the login screen as the documented exception.
## 8. README and install UX patterns

### 8.1 What the studied READMEs do

READMEs read through raw.githubusercontent.com on 2027-01-01 [community]: catppuccin/kde, vinceliuice/Orchis-kde, vinceliuice/WhiteSur-kde, EliverLara/Sweet, PapirusDevelopmentTeam/papirus-icon-theme, ful1e5/Bibata_Cursor, vinceliuice/Tela-icon-theme, mylinuxforwork/dotfiles, paulmcauley/klassy, Bali10050/Darkly, HimDek/Utterly-Nord-Plasma.

| Pattern | Who does it | Keep for Bezel? |
|---|---|---|
| Install section within the first screen; a single fenced command | Orchis and WhiteSur (`./install.sh` at line 12 to 15 of a 40 to 60 line README); ML4W ("Quick Installation", line 13) | Yes, and stricter: the command is the first thing after the title and one preview image |
| One preview image first, further previews collapsed in `<details>` | catppuccin (hero image, then four collapsed flavour previews) | Yes |
| A one-line statement of supported systems | ML4W: "Arch, Fedora, Ubuntu and openSuse Tumbleweed are directly supported." | Yes: "Requires KDE Plasma 6.6 or newer. Tested on Fedora KDE 45 and Kubuntu 26.04." |
| Non-interactive form of the installer documented next to the interactive one | catppuccin (`./install.sh 1 13 2 auto`) | Yes: flags, and sensible defaults so that no flag is needed |
| Environment variables or flags to choose destination and version; "use the exact same command to update" | Papirus (`DESTDIR`, `TAG`) | Yes: say explicitly that re-running updates |
| Uninstall command directly under install | Papirus (mirror one-liner) | Yes; the others have none, which is a recurring complaint |
| States exactly which settings outside the theme directories are changed | catppuccin: "this is the only setting the installer changes outside the theme directories" | Yes, as a table: this is what earns trust for a full-rice installer |
| Version-compatibility note with the tag to check out for older Plasma | catppuccin ("If you are using KDE 5.27 or below ... `git checkout v0.2.5`") | Yes, as a small compatibility table |
| Distribution packages listed per distro with copy-paste commands | Papirus, Bibata, Tela | Later, when packages exist |
| Separate "Recommendations" section for optional extras (icons, Kvantum) | vinceliuice | Yes, but Bezel should not *need* any of them |
| Long dependency and build instructions before anything visible | Klassy, Darkly | Avoid: comes from shipping compiled code |
| Donation block and badges above the install command | Bibata (two notices and a sponsor section before the title), several others | Avoid above the fold |
| Repository lists what is included as a short bullet list | vinceliuice ("In this repository you'll find: Aurorae Themes, Kvantum Themes, ...") | Yes, as "What you get" |

Anti-patterns seen: install command below long variant galleries (Bibata: "How to get it" at line 133); network fetches during install with a note that the store may be down (catppuccin); no uninstall; no statement of Plasma version; README preview images that are the only documentation of what will change.

### 8.2 Recommended README skeleton (structure only)

```markdown
# Bezel

<one-sentence description: unofficial KDE Plasma theme for Framework devices>

![Bezel Dark and Bezel Light side by side](docs/preview.png)

## Install

    <ONE COMMAND: placeholder for the release-pinned installer command>

Requires KDE Plasma 6.6 or newer. No root needed. Re-run the same command to update.
Then open System Settings > Colors & Themes > Global Theme and pick **Bezel Dark** or **Bezel Light**
(the installer offers to do this for you).

<details><summary>Prefer to read the script first?</summary>
<download, verify checksum, inspect, run: 4 lines>
</details>

<details><summary>Other ways to install</summary>
- git clone + ./install.sh
- Release archive + kpackagetool6 (no script)
- Arch/CachyOS (AUR), Fedora/Bazzite (COPR), NixOS: <placeholders>
- KDE Store: <placeholder, when published>
</details>

## Uninstall

    <ONE COMMAND: placeholder>

Restores the settings recorded at install time and removes every file Bezel installed.

## What you get

| Part | Installed as | Applied by |
|---|---|---|
| <Global themes, colour schemes, Plasma Style, window decoration, wallpapers, cursors, splash, ...> | <path> | <global theme / installer> |

## What the installer changes

| File | Setting | Value | Why |
|---|---|---|---|
| <only settings outside what the Global Theme itself applies; placeholder rows> | | | |

Every change is optional: <placeholder for flags such as --no-layout, --no-tweaks, --login-screen>.

## Compatibility

| Bezel | Plasma | Notes |
|---|---|---|
| <1.x> | <6.6 to 6.9> | <tested distributions> |

Framework devices: <placeholder table: device, display, recommended scale, notes>
Other hardware and resolutions: <one sentence>

## Login screen and boot splash (optional, needs administrator rights)

<placeholder: what it does, the command, immutable-system notes>

## Troubleshooting

<5 to 8 placeholders: theme not listed; panels changed; login screen unchanged; Flatpak apps; GTK apps; reset to Breeze>

## Building from source

<placeholder: how assets are generated, `make` targets>

## Not affiliated with Framework

<placeholder: trademark and affiliation statement; see 01-framework-brand-and-design.md>

## Licence

<placeholder: code licence, artwork licence, third-party notices>
```

Rules the skeleton encodes: the install command is visible without scrolling on a laptop screen; exactly one command per fenced block so the copy button copies something runnable; nothing above the command except the title, one sentence and one image; every alternative is collapsed; uninstall has equal prominence; the "what changes" table is the honesty contract of a full-package theme.
## 9. Versioning and release engineering for the theme

### 9.1 Version scheme

Use numeric `MAJOR.MINOR.PATCH` everywhere (git tag `vX.Y.Z`, `KPlugin.Version` in every `metadata.json`, store version field, package versions). Numeric only, because KPackage compares with `QVersionNumber` (section 4.4).

| Bump | When (theme semantics) |
|---|---|
| MAJOR | A change a user would experience as a different product or that needs manual action: package ids or names change, a component is dropped, the minimum Plasma version rises, the layout is restructured, the installer's recorded-state format changes incompatibly |
| MINOR | New component, new wallpaper or variant, new optional setting, support for a new Plasma feature release, visible palette refinements |
| PATCH | Fixes: contrast, SVG glitches, metadata, installer bugs, compatibility with a Plasma bug-fix release |

- One version for the whole project. Every package in a release carries the same `Version`, even if its content did not change, so that `kpackagetool6 -u` and store updates always proceed.
- Pre-releases: do not put them in `metadata.json` (suffixes are ignored by the comparison). Tag them in git as `vX.Y.Z-rc.N` and give the packages a lower numeric version such as `X.Y.(Z-1).90N`, following KDE's own x.y.90 convention (section 1.1).

### 9.2 Compatibility table and support policy

Keep a table in the README and a machine-readable copy (for example `compat.json`) that the installer reads to warn or stop:

| Bezel | Minimum Plasma | Tested up to | Status |
|---|---|---|---|
| 1.x (placeholder) | 6.6 | 6.8 (6.9 after its release on 2027-02-23) | supported |

Policy that matches KDE's cadence: test against each Plasma beta (Beta 1 is four weeks before release: 6.9 Beta 1 on 2027-01-19); publish a Bezel patch release in the week of each Plasma x.y.0 if anything moved; support the current Plasma release, the previous one, and the LTS (6.6 until 2029-02).

The installer should read the running version (`plasmashell --version`, or `kpackagetool6 --version` for Frameworks) and refuse below the minimum with a clear message, because the packages themselves cannot express a minimum (section 4.2).

### 9.3 Repository, tags, releases

- `CHANGELOG.md` in Keep a Changelog form, one section per version, with a "Plasma compatibility" line per release.
- Annotated, signed tags `vX.Y.Z`.
- A release carries built artefacts, not just the source snapshot:

| Artefact | Purpose |
|---|---|
| `bezel-X.Y.Z.tar.gz` | Everything, ready for the installer (what the one-line command downloads) |
| One archive per store product (`ID.tar.gz`, `Name.colors`, ...) laid out as in section 5.3 | Manual `kpackagetool6` installs and store uploads |
| `install.sh` as a separate asset | So the "inspect first" path downloads exactly the released script |
| `SHA256SUMS` and a detached signature (`SHA256SUMS.sig` via minisign or cosign, or `.asc` via GPG) | Verification; AUR `-bin` style packages pin these hashes |

- The one-line installer should fetch a **tagged release**, not the default branch, and verify the archive checksum before unpacking. The command in the README changes only when the bootstrap script's location changes.

### 9.4 Continuous integration

| Job | What it checks | Tooling (all available in a container) |
|---|---|---|
| Build assets | Regenerate every derived file from sources (colour schemes, SVG recolours, PNG previews, wallpaper sizes) and fail if the working tree differs from what is committed | the project's own generator; `git diff --exit-code` |
| Lint metadata | Every `metadata.json` parses; `KPlugin.Id` matches its directory and the regex `^[\w\-\.]+$`; `Version` equals the project version; `KPackageStructure` correct; `X-KPackage-Dependencies` absent unless intended | `jq`, a short script |
| Lint colour schemes | Required groups and keys present; values are `R,G,B`; WCAG contrast of text on background pairs above a threshold; the Light and Dark schemes define the same key set | script; key list from 09-style-colors-decorations.md |
| Lint SVG | Required element ids present in Plasma Style and Aurorae SVGs; no embedded rasters or external references; files are plain SVG or valid svgz | script with an XML parser; element lists from 03 and 09 |
| Package validation | `kpackagetool6 -t TYPE -i ARCHIVE -p TMPDIR` succeeds for each package; `kpackagetool6 --list -p TMPDIR` shows the expected ids; `kpackagetool6 --appstream-metainfo` output validates | Fedora or KDE neon container with `kf6-kpackage` and `plasma-workspace` installed; `appstreamcli validate` |
| Installer test | Run `install.sh` into a temporary `$HOME` with `XDG_DATA_HOME`/`XDG_CONFIG_HOME` set; assert the file list; run again (idempotent); run `--uninstall`; assert the home directory is back to the initial state | `bash`, `diff -r`; `shellcheck` and `shfmt` for the script itself |
| Matrix | Repeat package validation and installer test on containers with Plasma 6.6 (Kubuntu 26.04), 6.8 (Fedora 45) and the development branch (KDE neon Unstable or KDE Linux) | container images |
| Release | On tag: build artefacts, write `SHA256SUMS`, sign, attach to the release | forge CI |

[docs] `kpackagetool6` options (`--packageroot/-p`, `--list`, `--appstream-metainfo`): kpackage/src/kpackagetool/options.h. Whether `kpackagetool6` runs headless in a container without a session bus was not tested here; see Open questions.

A rendering test (start a nested KWin, apply the theme, screenshot) is valuable but belongs to a later phase; 10-lab-notes.md covers what a real session needs.

### 9.5 Reproducible assets

- Commit both the sources and the generated outputs, and make CI prove they match. Users who clone get a working tree without a toolchain; reviewers can see asset diffs.
- Pin tool versions in the build container (Inkscape or resvg, optimisers, fonts used for rendering text in previews), because SVG-to-PNG output changes between renderer versions.
- Build archives deterministically: sorted file order, fixed mtime (`SOURCE_DATE_EPOCH`), numeric owner 0, `gzip -n`. Then the checksums in a release can be reproduced by anyone.
- Prefer SVG and text formats in the packages themselves; generate raster files only where a format demands it (preview PNGs, XCursor bitmaps, wallpaper rasters). See 07-wallpapers-and-assets.md.
## 10. Licensing

### 10.1 What KDE's own theme material is licensed under

| Material | Location | Licence as declared | Evidence |
|---|---|---|---|
| Breeze colour schemes | breeze/colors/*.colors | LGPL-2.0-or-later (SPDX header in each file) | [source] breeze/colors/BreezeDark.colors:1-8 |
| Breeze Plasma Style (SVG) | libplasma/src/desktoptheme/breeze/ | "LGPL" in its metadata | [source] libplasma/src/desktoptheme/breeze/metadata.json.cmake |
| Breeze global theme packages (defaults, layouts, splash) | plasma-workspace/lookandfeel/ | Metadata says "GPLv2+"; QML and scripts carry GPL-2.0-or-later, LGPL-2.0-or-later or "LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL" per file; `Splash.qml` is GPL-2.0-or-later | [source] SPDX headers under plasma-workspace/lookandfeel/ |
| Lock screen QML | plasma-desktop/desktoppackage/contents/lockscreen/ | GPL-2.0-or-later (7 files), LGPL-2.0-or-later (1 file) | [source] SPDX headers |
| Breeze SDDM theme | plasma-desktop/sddm-theme/ | LGPL-2.0-or-later (5 files), GPL-2.0-or-later (4 files) | [source] SPDX headers |
| Breeze wallpaper "Next" | breeze/wallpapers/Next/ | CC-BY-SA-4.0 | [source] breeze/wallpapers/Next/metadata.json:57 |
| Breeze cursors | breeze/cursors/Breeze/ | `COPYING` (GPL text) plus `COPYING-ICONS` (the Breeze icon theme licence) | [source] breeze/cursors/Breeze/COPYING, COPYING-ICONS |
| Aurorae engine and its example theme | aurorae/ | GPL-2.0-or-later, MIT, CC0-1.0 | [source] aurorae/LICENSES/ |
| Ocean sound theme | ocean-sound-theme/ | CC-BY-SA-4.0 (sounds), BSD-2-Clause and CC0-1.0 (build files) | [source] ocean-sound-theme/LICENSES/ |
| Union | union/ | LGPL family, GPL-2.0-only/3.0-only, BSD, MIT, CC0 | [source] union/LICENSES/ |

KDE repositories follow the REUSE convention: a `LICENSES/` directory with one text per SPDX identifier and an `SPDX-License-Identifier` line in every file.

### 10.2 Obligations if Bezel adapts KDE material

| If Bezel... | Then |
|---|---|
| copies or modifies Breeze QML for splash, logout, lock screen or an SDDM theme | Those files stay under their GPL-2.0-or-later / LGPL terms: keep the copyright and SPDX lines, add Bezel's own copyright line for the changes, ship the licence text. A package that mixes them with other files can be distributed as GPL-3.0-or-later as a whole ("or later" permits this). It cannot be relicensed MIT or CC0. |
| starts a Plasma Style from the Breeze SVGs | Modified files stay LGPL (2.0-or-later as far as the Breeze metadata indicates; confirm per file in the breeze/libplasma history before relying on the exact version). Distributing the editable SVG satisfies the source requirement. |
| derives a colour scheme from `BreezeDark.colors` | LGPL-2.0-or-later applies to the copied file. A scheme written from the key list with its own values is Bezel's own work; the key names are an interface, not creative content. [unverified] legal judgement, not legal advice |
| reuses a Breeze wallpaper or Ocean sounds | CC-BY-SA-4.0: attribution and share-alike. |
| only uses the formats (writes its own QML, SVG and colours from scratch) | No KDE licence obligations; free choice of licence. |

Using a different licence per file is normal and is exactly what the KDE trees do. Provenance matters more than the headline licence: record, per adapted file, which upstream file and commit it came from.

### 10.3 Fonts and third-party assets

- Do not bundle a font unless its licence allows redistribution. Fonts under the SIL Open Font License 1.1 may be bundled and redistributed with their licence file and copyright notice, may not be sold on their own, and modified versions may not use a Reserved Font Name. [unverified] summary of OFL-1.1 from memory; read the licence shipped with the chosen font.
- Prefer naming a font that distributions package and falling back gracefully, over shipping font binaries in the theme. If fonts are bundled, install them to `~/.local/share/fonts/` together with the licence file.
- The Framework name and logo are trademarks; no open-source licence on Bezel's files grants or removes trademark rights. See 01-framework-brand-and-design.md for what may be used.

### 10.4 What the KDE Store requires

- The product form requires choosing a licence from a fixed list, and the choice appears as a tag on the product (`gplv3`, `lgplv3`, `mit-license` and similar were observed). [tested] OCS data for categories 104 and 722
- Popular global themes declare GPL-3 ("GPLv3", "GPL 3+", "GPL3.0") in their metadata; Catppuccin is MIT; Edna is LGPL-3 per its store tag. [community] archives in 5.5; AUR PKGBUILDs
- The full publishing terms were not retrieved. [unverified]

### 10.5 Recommended licence layout

| Bucket | Files | Licence | Reason |
|---|---|---|---|
| Theme packages and code | installer and build scripts, QML, layout scripts, Plasma Style and decoration SVGs, colour schemes, metadata | **GPL-3.0-or-later** | Compatible with inbound GPL-2.0-or-later and LGPL material from Breeze, so adapting KDE files is always allowed; the most common choice among Plasma themes; accepted by every distribution |
| Artwork that stands alone | wallpapers, preview images, illustrations, the Bezel mark | **CC-BY-SA-4.0** | KDE's own convention for wallpapers; explicit attribution terms; one-way compatible into GPL-3.0 if a wallpaper must be embedded in a GPL package |
| Trivial configuration and CI | CI workflows, editor config, packaging recipes, `compat.json` | **CC0-1.0** (or MIT) | Nothing worth restricting; lets distributions copy packaging freely |
| Files adapted from KDE | any | **upstream licence kept**, upstream notices kept | Required |

Alternative: MIT for the first bucket. Benefit: anyone, including a hardware vendor, can reuse Bezel without copyleft. Cost: no Breeze QML or SVG may be copied in, which makes the splash, login and lock screen work slower, and contributions that borrow from KDE must be rejected. Decide before the first adapted file lands; relicensing later requires every contributor's consent.

Mechanics: adopt REUSE from the first commit (`LICENSES/GPL-3.0-or-later.txt`, `LICENSES/CC-BY-SA-4.0.txt`, `LICENSES/CC0-1.0.txt`, SPDX headers in text files, `REUSE.toml` for binaries and SVGs), run `reuse lint` in CI, and use SPDX identifiers in `KPlugin.License`.
## 11. Naming and identifiers

### 11.1 How KDE names things

| Component | Identifier | Display name | Evidence |
|---|---|---|---|
| Global theme | `KPlugin.Id`, also the directory name: `org.kde.breeze.desktop`, `org.kde.breezedark.desktop`, `org.kde.breezetwilight.desktop` | `KPlugin.Name`: "Breeze", "Breeze Dark", "Breeze Twilight" | [source] plasma-workspace/lookandfeel/*/metadata.json |
| Plasma Style | directory name and `KPlugin.Id`: `default`, `breeze-dark`, `breeze-light` | `KPlugin.Name` | [source] libplasma/src/desktoptheme/ |
| Colour scheme | file base name: `BreezeDark.colors` | `[General] Name=` inside the file | [source] breeze/colors/ |
| Aurorae decoration | directory name; referenced in `kwinrc` with a prefix | name in its metadata | see 09-style-colors-decorations.md |
| Icon and cursor themes | directory name | `Name=` in `index.theme` | freedesktop icon theme convention |
| Wallpaper | directory name: `Next` | `KPlugin.Name` | [source] breeze/wallpapers/Next/ |

The `.desktop` suffix in `org.kde.breeze.desktop` is historical: it is simply part of the id string. Nothing requires it. The only hard rules are the character set (`^[\w\-\.]+$`) and uniqueness, since the id is the install directory. [source] kpackage/src/kpackage/private/packagejobthread.cpp:254-262. Third-party themes use bare names (`Sweet`, `Otto`) or reverse-DNS without the suffix (`com.github.vinceliuice.Layan`). [community] archives in 5.5. The id `org.kde.breeze.desktop` is hard-coded as the fallback package, which is why it can never change; that constraint does not apply to third parties. [source] plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:11

Do not use the `org.kde.` prefix: it signals a KDE-maintained package. Do not use a `work.frame.` or `com.framework.` style prefix: Bezel is unofficial.

### 11.2 Recommended identifiers (placeholders for the owner to confirm)

| Component | Id / file name | Display name |
|---|---|---|
| Global theme, dark | `REVERSE-DNS.bezel.dark` (for example `io.github.OWNER.bezel.dark`) | Bezel Dark |
| Global theme, light | `REVERSE-DNS.bezel.light` | Bezel Light |
| Colour schemes | `BezelDark.colors`, `BezelLight.colors` | Bezel Dark, Bezel Light |
| Plasma Style | `bezel` (one style that follows the colour scheme) or `bezel-dark` / `bezel-light` | Bezel |
| Window decoration | `Bezel` (and `BezelLight` if colours are baked in) | Bezel |
| Wallpaper package | `Bezel` (with `images/` and `images_dark/`) | Bezel |
| Cursor theme | `Bezel-cursors` (and `Bezel-cursors-light`) | Bezel |
| SDDM theme | `bezel` | Bezel |
| Repository, AUR, COPR, Nix attribute | `bezel-kde` (AUR convention adds `-git` for a VCS package) | |

- Reverse-DNS ids avoid collisions with other people's "Bezel"; short names are friendlier in paths. A reverse-DNS id for the two global themes and short names for the rest is a reasonable split, because only the global theme id is typed by users (`plasma-apply-lookandfeel -a ...`) and it is the id most likely to collide.
- Ids are permanent. Renaming a package id orphans the installed copy and breaks `kpackagetool6 -u`, the store update path, and any user configuration that references the old name.
- Display names "Bezel Dark" and "Bezel Light" follow the Breeze pattern and sort together in System Settings.

### 11.3 Collision check

- KDE Store, all categories, full-text search for "bezel" through the OCS API: 10 hits, none named Bezel; every hit only mentions the word in its description (for example "Hex Minimal Dark" GRUB themes, "Spiro Clock", "PC-DOS" SDDM theme). [tested] `https://api.kde-look.org/ocs/v1/content/data?search=bezel` on 2027-01-01
- AUR: no package with "bezel" in its name. Arch official repositories: none. [tested] AUR RPC and archlinux.org package search, same day
- Also free on 2027-01-01: gnome-look.org and pling.com (same catalogue), extensions.gnome.org, Debian source names. [tested] Taken elsewhere: `bezel` on PyPI and npm (dormant libraries), "The Bezel Project" (RetroArch artwork), the macOS/iOS phone-mirroring app "Bezel" (Nonstrict), and Bezel Inc. (watch marketplace), for which trademark aggregators list a live US word mark BEZEL, serial 99071112, in classes 9, 14 and 35 (not verified at the USPTO). [community] Details in `verification/C-external-facts.md`, section 6.
- Not checked: GitHub/GitLab project names, Flathub, nixpkgs, the USPTO and EUIPO registers themselves. The class 9 registration is the one item the owner should look at before publishing.
## Recommendations for Bezel

### R1. Support window

Minimum Plasma 6.6; develop and take screenshots on 6.8; run CI against 6.6, 6.8 and the development branch; test each Plasma beta (next: 6.9 Beta 1, 2027-01-19). State 6.4 to 6.5 as untested. Trade-off: Debian 13 and SteamOS users are left out until their next release; in exchange the Light/Dark pair can rely on native day/night switching and on the rewritten Aurorae.

### R2. Two layers, one repository

| Layer | Contents | Works without the installer? |
|---|---|---|
| A. Standard packages | Two global themes (Bezel Dark, Bezel Light), two colour schemes, Plasma Style, Aurorae decoration, wallpaper package with light and dark images, cursor theme, splash (inside the global themes), optional SDDM theme | Yes. Each is a normal package in a normal path and shows up in System Settings. Selecting "Bezel Dark" applies everything a global theme can apply. |
| B. Installer (`install.sh`, later also exposed as a `bezel` command) | Copies layer A from the unpacked release (no downloads), offers to apply a variant with `plasma-apply-lookandfeel`, applies the extra settings with `kwriteconfig6`, optionally performs the root step for the login screen, and writes a state file (what was installed, previous values of every changed key) | n/a |

This answers the owner's requirement directly: pick "Bezel Dark" in System Settings and the native part applies itself; the "automated process" for the rest is the installer, and because the extra settings (animation speed, KWin behaviour, fonts) do not differ between light and dark, applying them once at install time keeps later Light/Dark switching fully native, including automatic day/night switching.

Trade-off: settings applied by the installer are invisible to Plasma's theme pages, so uninstall must restore them from the state file, and the README must list them.

### R3. Install commands

1. Primary, at the top of the README: a single command that downloads a bootstrap script from a **tagged release**, which downloads the release archive, verifies its SHA-256, unpacks to a temporary directory and runs the installer in user mode. No `sudo` in the command.
2. Directly beneath, collapsed: download, verify, read, run (four lines).
3. `git clone` + `./install.sh` for contributors.
4. Release archives + `kpackagetool6` for people who refuse scripts.

Installer behaviour to specify before coding: non-interactive by default with safe defaults (install everything user-level, do **not** replace the panel layout unless `--layout` is given, do not touch the login screen unless `--login-screen` is given); `--dark`/`--light` to apply; `--no-apply`; `--uninstall`; `--dry-run` that prints every file and key; idempotent re-run as the update path; refuses on Plasma below the minimum; `#!/usr/bin/env bash`; no writes outside `$XDG_DATA_HOME`, `$XDG_CONFIG_HOME` and its own state directory in user mode.

Trade-off: piping a script to a shell is the least trusted pattern; pinning to a tag, verifying a checksum, keeping the script short and offering the inspect-first path are the mitigations.

### R4. Package design rules that follow from the source code

- No `X-KPackage-Dependencies` in the packages the installer ships. The installer installs all parts itself, and the key would make `kpackagetool6` go online and fail without `frameworkintegration`.
- Same numeric `Version` in every package, raised on every release.
- `metadata.json` only (no `metadata.desktop`), with `KPackageStructure`, `KPlugin.Id`, `Name`, `Description`, `Version`, `License` (SPDX), `Authors`, `Website`, and `"X-Plasma-APIVersion": "2"`.
- Decide deliberately whether Light and Dark share a Plasma Style and a wallpaper package (section 6, deletion behaviour). Sharing is cleaner and smaller; separate copies survive a user deleting one variant in System Settings. A middle path: share, and have the installer's repair/update run restore anything missing.
- `.tar.gz` archives with exactly one top-level directory named after the id.

### R5. Login screen and boot splash

Treat as an explicit, separate, opt-in step with its own README section. For SDDM: install the theme system-wide and select it through a drop-in in `/etc/sddm.conf.d/`. For Plasma Login Manager (6.6+): install the theme files system-wide and direct the user to "Apply Plasma Settings". On immutable systems, deliver this part as a layered package. Leave Plymouth for a later release: it needs an initramfs rebuild whose tooling differs per distribution, and a failure there is a boot problem.

### R6. Distribution packages (second wave)

Order by the Framework audience: Fedora COPR first (covers Fedora KDE, Kinoite and Bazzite through layering, and is the only clean way to put login-screen assets in `/usr` there), AUR `bezel-kde` and `bezel-kde-git` (Arch, CachyOS), then an OBS project that builds for openSUSE, Debian and Ubuntu from one spec/debian directory, then a Nix flake. All are `noarch`/`arch=(any)` packages that copy into `/usr/share`. Ship the same script in the package as an apply-only command for the per-user settings. Trade-off: each channel is a maintenance obligation; do not start one that will not be kept current.

### R7. KDE Store (last)

Publish once ids and structure are stable. Use the store for discovery and for users who only want the Plasma-native part. To keep it from half-installing: keep the number of dependent products small (a colour scheme can travel inside the global theme package as its `contents/colors` file, per plasma-workspace/shell/packageplugins/lookandfeel/lookandfeel.cpp:30 [source]; the splash is already inside), depend only on Bezel's own products, never on another global theme, never on third-party items, and never delete or re-create a product that is referenced. Build the store variant of `metadata.json` (with the `kns://` list) in CI from the same sources as the installer variant (without it). Tag every file as Plasma 6. Put the repository link and the one-line installer in the product description for the full package.

### R8. Release engineering

Single project version; annotated signed tags; release artefacts with `SHA256SUMS` and a signature; deterministic archives; CI as in section 9.4 including an install/uninstall round-trip into an empty home directory; REUSE compliance; a compatibility table maintained in the README and in a small data file the installer reads.

### R9. Licensing

GPL-3.0-or-later for packages and code, CC-BY-SA-4.0 for stand-alone artwork, CC0-1.0 for trivial configuration, upstream licences kept on anything adapted from Breeze, REUSE layout from the first commit. Make the MIT-versus-GPL decision before any Breeze file is adapted.

### R10. README

Use the skeleton in section 8.2: title, one sentence, one image, one command, the requirements line, then uninstall. Everything else below or collapsed. Include the "What the installer changes" table and the affiliation disclaimer.

### R11. Avoid at launch

Kvantum or any compiled style as a requirement; downloads during install; store dependencies on other people's items; a GUI installer (revisit after the script has proven the flow); a Union style (revisit when Union becomes the default).
## Open questions and things to test

| # | Question | How to settle it |
|---|---|---|
| 1 | Do the 6.8 Get New dialogs hide files that lack the `plasma##majorversion=6` tag, or is category placement alone enough? Only the Plasma Styles knsrc has a tag filter, and it uses a different key (`plasma##version==5`). | Run a Get New dialog with `QT_LOGGING_RULES="kf.newstuff*=true"` and watch the OCS requests and "excluded by filter" messages; upload a test product with and without the tag. |
| 2 | Why does the dependency `kns://lookandfeel.knsrc/.../2166424` fail for Sweet on several systems (a global theme depending on a global theme)? | Install Sweet in the lab with KNewStuff debug logging. Regardless of the answer, Bezel should not depend on `lookandfeel.knsrc` entries. |
| 3 | Does `kpackagetool6` run headless in a container (no session bus, no display) for install, list and AppStream generation? | Try it in Fedora 45 and Kubuntu 26.04 containers; fall back to `dbus-run-session` and `QT_QPA_PLATFORM=offscreen` if needed. |
| 4 | Is `frameworkintegration` (and therefore `knshandler`) installed by default on Fedora KDE 45, Kubuntu 26.04 and Bazzite? | Answered 2027-01-01: yes on all three (Fedora 45: `plasma-workspace` Requires `kf6-frameworkintegration`; Kubuntu 26.04: `plasma-workspace` Depends `frameworkintegration6`; Bazzite: present in the image). Not guaranteed on a minimal Arch install without `breeze`. See `verification/C-external-facts.md`. |
| 5 | On Fedora Kinoite and Bazzite, are theme files under `/usr/local/share/...` found by Plasma, by the Plasma Login Manager greeter and by SDDM (with `ThemeDir`)? Which login manager does each ship by default in the current release? | The default is answered: Plasma Login Manager on both, no SDDM package in either image (`verification/C-external-facts.md`). The path question still needs a lab test on a Kinoite/Bazzite image; see also 03-plasma-theming-layers.md. |
| 6 | Confirm the deletion behaviour in 6.8: deleting "Bezel Dark" in System Settings removes the shared Plasma Style and wallpaper from the user's data directory. | Install two test global themes sharing a style; delete one; inspect the directory. Covered by source reading only so far. |
| 7 | Exact `kwinrc` keys and value format to select an Aurorae theme from a script, and whether `kwin-applywindowdecoration` is safe to call from an installer. | 09-style-colors-decorations.md and the lab. |
| 8 | What do the KDE Store publishing terms require (licence list, originality, trademark rules, use of third-party brand names such as "Framework")? Is two-factor login enforced, which would block password-based upload tools? | Terms read (section 5.7): no infringement of trademarks or logos, no pretended affiliation; no licence list in the terms themselves. The upload form and two-factor login still need a browser walk-through with a test account. |
| 9 | Does `pling-publisher` (or another tool) reliably replace files on an existing product and set the per-file Plasma 6 tag? | Try against a throwaway product. |
| 10 | Does Discover on each target distribution offer updates for store add-ons by default, and does bug 515053 (deleted themes re-appear) still reproduce on 6.8? | Lab. |
| 11 | How do `?linkid=N` dependencies behave when a product's files are re-ordered after an update? | Test with a two-file product; safer to give each dependency its own product. |
| 12 | Which Plasma version do Bazzite, CachyOS, KDE neon and KDE Linux ship today (assumed 6.8.x, not queried), and does openSUSE Leap 16.0's update repository carry something newer than 6.4.2? | Query their package indexes. |
| 13 | What changes in 6.9 affect Bezel (new Task Switching page, OSD positioning, Adwaita colour option, removed "Blinking" launch feedback)? | Re-check the curated list and the beta on 2027-01-19. |
| 14 | Name and trademark clearance for "Bezel" outside the KDE Store and AUR, and the wording of the non-affiliation notice. | Forge and trademark database search; 01-framework-brand-and-design.md. |
| 15 | Can the initramfs step for Plymouth be made safe across dracut, mkinitcpio, initramfs-tools and rpm-ostree? | Prototype later; the KDE helper itself only handles two of them. |
| 16 | Is a bare pipe-to-shell one-liner acceptable to the owner as the headline command, or should the headline be the two-step verified form? | Owner decision. |
