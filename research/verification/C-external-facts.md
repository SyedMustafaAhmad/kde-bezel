# Verification C: external facts against a second source

Verified against: Plasma 6.8.4 · Checked: 2027-01-01

Scope: items 1 to 7 of the external-facts check. "Queried" means the value was read today from a package index, image manifest, wiki source or forum post with the command shown; "assumed" means it was not. frame.work itself was not contacted (it refuses automated clients); Framework's own words come from community.frame.work raw posts, knowledgebase.frame.work and KDE's announcement pages. Downloads went to a scratch directory (`dl/verify-ext/`, untrusted, never executed); the query scripts are kept in `research/verification/tools-C/`.

Status: all seven items checked; gaps are listed under "Still open".

## Verdicts

| id | claim | verdict | evidence |
|---|---|---|---|
| 1a | Plasma 6.6 is a long-term-support release, supported until about February 2029 | CONFIRMED | Schedule wiki "Long-term support releases" section; kde.org 6.6.7 announcement calls 6.6 the "Long-Term Support (LTS) series"; last scheduled release 6.6.11 on 2029-02-17 |
| 1b | End of the 6.7 and 6.8 bug-fix series; 6.9 dates (Beta 1 2027-01-19, 6.9.0 2027-02-23) | CONFIRMED | Same wiki source: 6.7.7 on 2027-01-19 is the last 6.7; 6.8.5 on 2027-01-05 and 6.8.6 on 2027-03-16 (last 6.8); 6.9.0 on 2027-02-23, last 6.9.6 on 2027-07-13 |
| 1c | "Plasma ships three feature releases a year (February, June, October)" | CONFIRMED | Wiki "Cadence": "four month intervals, so usually three releases per year"; 6.6.0 2026-02-17, 6.7.0 2026-06-16, 6.8.0 2026-10-14 |
| 1d | Plasma 6.8 pairs with Frameworks 6.33 and Qt 6.12 (context line) | PARTLY | Wiki dependency table gives the build minimums: 6.8 needs Qt 6.11 and Frameworks 6.30; Qt 6.12 and Frameworks 6.34 are the minimums of 6.9. What distributions ship next to 6.8.4 is in the matrix (item 2) |
| 2a | Plasma versions per distribution in file 06 section 3 | CONFIRMED | Every version that file 06 lists was re-read from a package index or image today and matches; the rows it marked "not queried" (Kinoite, Bazzite, Aurora, CachyOS, KDE neon, KDE Linux) are now queried, see matrix |
| 2b | "Fedora KDE ... ships 6.8.4" on both supported Fedora releases | CONFIRMED | Fedora 44 updates and Fedora 45 updates repodata: `plasma-workspace-6.8.4-1.fc44`, `plasma-workspace-6.8.4-2.fc45` (Fedora 45 GA tree, composed 2026-10-28, had 6.8.1) |
| 2c | Default login manager: SDDM is still the common case | REFUTED | Plasma Login Manager is the default on Fedora KDE 44 and 45, Kinoite 44 and 45, Bazzite, Aurora, KDE neon, Arch (`plasma-meta`, archinstall) and new CachyOS installs. SDDM remains on Kubuntu 26.04 and 26.10, Debian 13 and testing, openSUSE Tumbleweed and Leap 16.x, NixOS, KDE Linux and SteamOS |
| 2d | `frameworkintegration` (knshandler) is present on a default Plasma install | PARTLY | Hard dependency of plasma-workspace on Fedora, Debian, Ubuntu and openSUSE; present in the Kinoite, Bazzite, Aurora and neon images; explicit in the NixOS module. On Arch, CachyOS and SteamOS it arrives only through `breeze` (not through plasma-workspace or plasma-desktop), so a minimal Arch install without `breeze` lacks it |
| 2e | One Qt D-Bus tool name can be relied on | REFUTED | `qdbus6` on Arch, CachyOS, SteamOS, Debian, Ubuntu, openSUSE; `qdbus-qt6` on Fedora, Kinoite, Bazzite and Aurora (no `/usr/bin/qdbus6` there); plain `qdbus` on NixOS (assumed from the module comment). `busctl` (systemd) is in every system of the matrix; `gdbus` is a separate package on openSUSE (`glib2-tools`) and Debian/Ubuntu (`libglib2.0-bin`) |
| 2f | Immutable targets: Kinoite, Bazzite, Aurora, KDE Linux, SteamOS have a read-only /usr | CONFIRMED | By image type only: all five are delivered as bootc/ostree or erofs/A-B images (manifests read); none was booted here |
| 3a | Laptop 13 Pro announced 2026-04-21 | CONFIRMED | Staff post `community.frame.work/raw/81951` #1 dated 2026-04-21 18:31 UTC; Phoronix, Tom's Hardware, Engadget coverage of the same day (search) |
| 3b | Second-generation Laptop 12 (Intel Core Series 3) announced 2026-08-18, batch 1 in October | CONFIRMED | Staff post `raw/84179` #1 dated 2026-08-18 15:32 UTC: "Batch 1 shipping in October"; GamingOnLinux (2026/08), Fedora Magazine, Notebookcheck (search) |
| 3c | Laptop 12 is sold pre-built with Fedora KDE Plasma pre-loaded | CONFIRMED | `raw/84179` #1: "we're introducing pre-built configurations with Fedora 44 KDE Plasma Desktop pre-loaded"; #29 (staff): "it's standard Fedora KDE not Kinoite"; OEM image post `raw/86307` (2026-11-19) |
| 3d | Framework is a KDE Patron since 2026-03-27 | CONFIRMED | `ev.kde.org/2026/03/27/framework-becomes-kde-patron/` (page date 2026-03-27), with both quotes used in file 01 |
| 3e | Officially supported distributions are Ubuntu and Fedora, with Fedora KDE Plasma as the named exception | CONFIRMED | Knowledge-base article, last updated 2026-07-08, quoted below |
| 3f | Bazzite is "officially supported" | UNCONFIRMED | The knowledge-base article names only Ubuntu and Fedora as officially supported; per-platform lists are on frame.work/linux, which was not read |
| 3g | Orange is `#FF7447` | PARTLY | One relayed statement: forum user reports that staff member Destroya said on Discord "the colour is ff7447" (`raw/67218` #6, 2025-04-25), about the Laptop 16 bezel. No Framework-published value; second source is only the employee-made gnome-prism theme (not re-read here) |
| 3h | Staff statement on using the Framework name (thread 51704) | CONFIRMED | Post #3 by Destroya (forum flags: staff, admin, title "Framework Team"), quoted below |
| 3i | Founder statement on the logo (thread 2360) | CONFIRMED | Post #10 by nrp (staff, admin, "Framework Team"), quoted below; the context is stickers made with the logo |
| 3j | KDE e.V. president called the Laptop 12 "the first Framework device to ship with KDE and Plasma software" | CONFIRMED | `raw/84179` #1, line 19, quoted below |
| 4a | Panel resolutions, refresh rates and gamut in file 02 rows C, D, E, F, G | CONFIRMED | Framework's own launch posts (`raw/51758`, `raw/81951`, `raw/65009`, `raw/31433`, `raw/74547`) re-read; quotes below |
| 4b | Only the 2024 2.8K panel has rounded corners; the Laptop 13 Pro panel is square | CONFIRMED | `raw/51758`: "the corners are rounded (the top corners by 3mm and bottom corners by 1mm)"; `raw/81951`: "We've also eliminated the rounded corners from the last generation" |
| 4c | Laptop 13 Pro: touch yes, stylus "not announced" | PARTLY | Touch confirmed ("in-cell touch technology"). Stylus: a community member states "The F13Pro doesn't have stylus support, just finger touch" (`raw/84343` #2, 2026-08-24); no staff statement found |
| 4d | Laptop 12 surface finish "reported matte" | REFUTED | Weak evidence: Tom's Guide's review lists the display as "overly glossy" (search result summary; the review page itself was not opened). Treat the Laptop 12 as a glossy touch panel |
| 4e | Laptop 12: 1920x1200, 60 Hz, touch and stylus, narrow gamut | CONFIRMED | `raw/65009`: "We also customized the 1920x1200 display to deliver >400 nit brightness along with touch and stylus support"; RTINGS: 60 Hz, poor colour gamut (search); Tom's Hardware measured 451 nit (search) |
| 4f | Laptop 12 ambient light sensor | UNCONFIRMED | Nothing found in the forum search or reviews |
| 4g | Rows A and B (2256x1504, 60 Hz, 100 % sRGB) and the VRR lower bound of panel C | UNCONFIRMED | Not re-read in this pass; file 02's own sources stand |
| 5a | KWin 6.8 needs a DRM render node or `/dev/udmabuf` to composite, also with `--virtual` | CONFIRMED | `kwin/src/core/gpumanager.cpp:79-92` (software device only if `/dev/udmabuf` opens), `:232-258` (otherwise udev render nodes or `KWIN_RENDER_NODES`), `kwin/src/compositor.cpp:256-264` ("Found no render device!"), `kwin/src/core/renderdevice.cpp:377-400` (software device = Mesa `EGL_MESA_device_software` + udmabuf allocator) |
| 5b | A GitHub-hosted Ubuntu runner can provide what KWin needs | PARTLY | Confirmed for the kernel, unconfirmed end to end. Runner image `ubuntu-24.04` 20261129.29.1 runs kernel 7.0.0-1020-azure; that kernel's config has `CONFIG_UDMABUF=y`, `CONFIG_DRM_VGEM=m`, `CONFIG_DRM_VKMS=m`, `CONFIG_DRM_VIRTIO_GPU=m`, `CONFIG_KVM=m`, and `vgem.ko`/`vkms.ko` are in the base `linux-modules` package. No job was run on a runner |
| 5c | KDE's own CI runs KWin headless with kernel help | CONFIRMED | KDE's Linux CI image build script: "# KWin's autotests need VKMS" → `vkms` and "# and a render node" → `vgem` in `/etc/modules-load.d/`; jobs run in QEMU/KVM guests (`vm-runner`, video model `qxl`); tests get `LIBGL_ALWAYS_SOFTWARE=true`; the Selenium runner starts `kwin_wayland --no-lockscreen --virtual --exit-with-session` and records video |
| 5d | A QEMU guest with a virtual GPU is the normal route | PARTLY | It is the route for whole-system tests (KDE Linux openQA: boot, SDDM login, Plasma Welcome) and KDE's CI itself runs inside KVM guests. For desktop screenshots it is not required: inside the guest KDE uses `vkms` + `vgem` + llvmpipe, which a hosted runner can load directly |
| 6a | No KDE Store item, AUR or Arch package is named "Bezel" | CONFIRMED | OCS search on api.kde-look.org, api.gnome-look.org and api.pling.com (10 description-only hits each, none named Bezel); AUR RPC name search 0; archlinux.org search 0; sources.debian.org 0; extensions.gnome.org 0 |
| 6b | "Bezel" is free of collisions | PARTLY | No collision with a Linux desktop theme or a well-known Linux application. Collisions outside that space: a live US word mark BEZEL of Bezel Inc. (watch marketplace) that an aggregator lists in classes 9, 14 and 35 (USPTO record not opened); the macOS and iOS phone-mirroring app "Bezel" (Nonstrict); "The Bezel Project" (RetroPie/RetroArch artwork); the near-homophone Bazel (build tool); `bezel` on PyPI and npm |
| 7a | Publishing terms of the store could not be retrieved | REFUTED | `https://www.opendesktop.org/terms/publishing` (reached from `pling.com/terms/publishing`) is plain HTML: "Publishing Terms Version: September 15th, 2015"; key clauses quoted below |
| 7b | Plasma 6 global themes are found by category 722 and tagged `plasma##majorversion=6` | CONFIRMED | OCS category list: 722 "Global Themes (Plasma 6)" (399 products), 716 "Plasma 6 Splashscreens", 717 "Plasma 6 Window Decorations"; the six most-downloaded products in 722 all carry the tag; `lookandfeel.knsrc` filters by category only (no `TagFilter`) |
| 7c | Upload is a manual web form; no official upload API; third-party `pling-publisher` exists | PARTLY | `pypi.org/pypi/pling-publisher/json`: version 0.1.32, uploaded 2026-12-26, repository `dmzoneill/pling-publisher` (confirmed). The absence of an official API and the shape of the web form were not re-checked (store pages need a browser) |
| 7d | The only Framework items on the KDE Store are a 2021 splash screen and a 2026 applet | PARTLY | OCS search "framework" (215 products, all pages read) finds three: `framework_splashscreen` (1666723, 2021), `FrameWidge` (2372171, Plasma 6 applet, 2026-11-09) and a 2024 wallpaper that uses the logo, "zerosketchbook's 'Dawn' and the Framework logo" (2149021). No Framework-oriented global theme, colour scheme or Plasma Style exists |

## 1. Plasma schedule

Sources: `curl "https://community.kde.org/index.php?title=Schedules/Plasma_6&action=raw"` (35,914 bytes; last edited 2026-12-23, previous edit 2026-12-01 "Moved 6.8.4 to History") and `https://kde.org/announcements/plasma/6/6.6.7/`, `.../6.8.4/`, `.../6.6.0/`, `.../6.8.0/` (all HTTP 200; `6.8.5` and `6.6.8` are 404, so neither is out).

- Wiki, "Long-term support releases", verbatim: "Plasma 6.6 is the current LTS release, supported until approximately February 2029. This LTS product is a commercial partnership between KDE Patrons Kubuntu Focus and Techpaladin Software [...] though anyone in the KDE community should feel free to contribute, participate in building it or shipping it."
- kde.org, 6.6.7 announcement (Friday, 16 October 2026), verbatim: "KDE today announces the release of Plasma 6.6.7: the first bugfix release in the Plasma 6.6 Long-Term Support (LTS) series, which will still receive bugfixes and backports for a period of 3 years." The two sources disagree slightly on the length: the schedule's last entry is 2029-02-17 (three years after 6.6.0, two years and four months after 6.6.7). Plan on February 2029.
- Wiki, "Cadence": "New releases are planned to occur regularly at four month intervals, so usually three releases per year."

| Series | First release | Releases already out | Still scheduled | End of series |
|---|---|---|---|---|
| 6.6 (LTS) | 6.6.0 2026-02-17 | 6.6.1 to 6.6.6 (last 2026-07-07), 6.6.7 2026-10-16 (first LTS-phase release) | 6.6.8 2027-02-16, 6.6.9 2027-10-12, 6.6.10 2028-10-31, 6.6.11 2029-02-17 ("Final LTS release") | 2029-02-17 |
| 6.7 | 6.7.0 2026-06-16 | 6.7.1 to 6.7.6 (6.7.6 2026-11-03) | 6.7.7 2027-01-19 ("Last scheduled release of Plasma 6.7", an extra seventh release) | 2027-01-19 |
| 6.8 | 6.8.0 2026-10-14 (moved from 2026-10-06) | 6.8.1 2026-10-20, 6.8.2 2026-10-27, 6.8.3 2026-11-10, 6.8.4 2026-12-01 | 6.8.5 2027-01-05, 6.8.6 2027-03-16 ("Last scheduled release of Plasma 6.8") | 2027-03-16 |
| 6.9 | soft freeze 2027-01-05, Beta 1 (6.8.90) 2027-01-19, Beta 2 2027-02-02, tarballs 2027-02-18, 6.9.0 2027-02-23 | none | 6.9.1 2027-03-02, 6.9.2 2027-03-09, 6.9.3 2027-03-23, 6.9.4 2027-04-13, 6.9.5 2027-05-18, 6.9.6 2027-07-13 (last) | 2027-07-13 |

Versioned dependencies (wiki table "Versioned dependencies for Plasma 6 feature releases"; these are build minimums): 6.6 = Qt 6.10 + Frameworks 6.22; 6.7 = Qt 6.10 + Frameworks 6.26; 6.8 = Qt 6.11 + Frameworks 6.30; 6.9 = Qt 6.12 + Frameworks 6.34.

Consequences: after 2027-03-16 the only maintained series are 6.9 and the 6.6 LTS, so a "6.6 minimum" means "LTS plus current", and 6.7 and 6.8 become unmaintained upstream within eleven weeks of today. The 6.6 LTS is built against Frameworks 6.22 and Qt 6.10 at the minimum, so nothing Bezel relies on may need a Frameworks API newer than 6.22.

## 2. Distribution matrix

Legend: **Q** = queried today from the source named in the last column; **A** = assumed (reason given). "FI" = the `frameworkintegration` package that ships `kpackagehandlers/knshandler` (file lists confirm the path: Debian and Ubuntu `/usr/lib/x86_64-linux-gnu/libexec/kf6/kpackagehandlers/knshandler`, Arch `/usr/lib/kf6/kpackagehandlers/knshandler`, Fedora-based images `/usr/libexec/kf6/kpackagehandlers/knshandler`). "busctl" is part of the `systemd` package everywhere it was checked.

| System | Plasma | Default login manager | FI by default | Qt D-Bus tool | busctl / gdbus | Konsole | /usr read-only | Source |
|---|---|---|---|---|---|---|---|---|
| Fedora 45 KDE | 6.8.4 (GA tree 6.8.1) **Q** | Plasma Login Manager **Q** (comps group `kde-desktop`: `plasma-login-manager` mandatory, no `sddm`) | yes **Q** (`plasma-workspace` Requires `kf6-frameworkintegration`) | `/usr/bin/qdbus-qt6` **Q** (`qt6-qttools` 6.12.1, required by plasma-workspace); no `qdbus6` | busctl **Q**, gdbus **Q** (`glib2`) | 26.12.0 **Q** | no **A** (package-based) | `dl.fedoraproject.org/pub/fedora/linux/{releases,updates}/45/Everything/x86_64` primary.xml + comps, repodata of 2027-01-01 |
| Fedora 44 KDE | 6.8.4 (GA tree 6.6.4) **Q** | Plasma Login Manager **Q** (same comps entry) | yes **Q** | `qdbus-qt6` **Q** (`qt6-qttools` 6.11.3) | busctl **Q**, gdbus **Q** | 26.12.0 **Q** (GA 25.12.3) | no **A** | same, `/44/` |
| Fedora Kinoite 45 / 44 | 6.8.4 **A** (same RPM repository; image component list has names, not versions) | Plasma Login Manager **Q** (`plasma-login-manager` in image, `sddm` absent) | yes **Q** | `qdbus-qt6` **A** (`qt6-qttools` is in the image **Q**) | busctl, gdbus **A** | 26.12.0 **A**; `konsole` is in the image **Q** | yes **A** (ostree/bootc image) | `quay.io/fedora/fedora-kinoite:45` and `:44`, images 45.20270101.0 and 44.20270101.0, layer annotation `ostree.components` |
| Bazzite (desktop, `stable`) | 6.8.4 **Q** (`libkworkspace6.so.6.8.4` in the plasma-workspace layer) | Plasma Login Manager **Q** (`plasma-login-manager` present; `sddm`, `sddm-kcm`, `sddm-breeze` absent) | yes **Q** (knshandler file seen in layer) | `/usr/bin/qdbus-qt6` **Q** | busctl, gdbus **A** (`systemd`, `glib2` in image **Q**) | 26.12.0 **Q** (`libkonsoleprivate.so.26.12.0`); Ptyxis is absent | yes **A** (bootc image) | `ghcr.io/ublue-os/bazzite:stable`, version 45.20261228, created 2026-12-28; layer annotation `org.chunkah.component` and layer file lists |
| Aurora (`stable`) | 6.8.4 **Q** | Plasma Login Manager **Q** (same pattern) | yes **Q** | `/usr/bin/qdbus-qt6` **Q** | **A** | 26.12.0 **Q** | yes **A** (bootc image) | `ghcr.io/ublue-os/aurora:stable`, version 45.20261229.1 |
| Arch Linux | 6.8.4-1 **Q** | Plasma Login Manager **Q** for the recommended path (`plasma-meta` depends on `plasma-login-manager`; archinstall `default_greeter_type` = `PlasmaLoginManager`). The `plasma` group contains both `plasma-login-manager` and `sddm-kcm`; nothing is enabled automatically | only via `breeze` **Q** (`frameworkintegration` 6.33.0 "Required by: breeze, oxygen"; plasma-workspace and plasma-desktop do not depend on it) | `/usr/bin/qdbus6` **Q** (`qt6-tools` 6.12.1, dependency of plasma-workspace) | busctl **Q** (`systemd`), gdbus **Q** (`glib2`) | 26.12.0-1 **Q** | no | `archlinux.org/packages/.../json/` and `/files/json/`; `raw.githubusercontent.com/archlinux/archinstall/master/archinstall/default_profiles/desktops/plasma.py` |
| CachyOS | 6.8.4-1.1 **Q** | Plasma Login Manager **Q** (installer group "KDE-Desktop" on the default branch lists `plasma-login-manager`; Calamares `displaymanager.conf` tries `plasmalogin` first, then `sddm`). The older branch `cachyos-systemd-qt6` still lists `sddm`, `sddm-kcm`, `cachyos-themes-sddm`, so systems installed earlier in 2026 have SDDM | **A** via `breeze` (depends on Arch's dependency chain) | `qdbus6` **A** (Arch packaging; `qt6-tools` 6.12.1-1.1 **Q**) | **A** | 26.12.0-1.1 **Q** | no | `mirror.cachyos.org/repo/x86_64_v3/cachyos-extra-v3/`; `raw.githubusercontent.com/CachyOS/cachyos-calamares/HEAD/src/modules/netinstall/netinstall.yaml` and `.../displaymanager/displaymanager.conf`; `CachyOS/CachyOS-Live-ISO/master/archiso/packages_desktop.x86_64` |
| Kubuntu 26.04 LTS | 6.6.4 at release, 6.6.7 in updates since 2026-11-17 **Q** | SDDM **Q** (`kubuntu-desktop` Depends `sddm`; no `plasma-login-manager` package in the archive) | yes **Q** (`plasma-workspace` and `kubuntu-desktop` Depend on `frameworkintegration6` 6.24.0) | `/usr/bin/qdbus6` **Q** (package `qdbus-qt6` 6.10.2, dependency of plasma-workspace) | busctl **A** (systemd); gdbus is in `libglib2.0-bin` **A** | 25.12.3 **Q** | no | Launchpad `getPublishedSources`; `packages.ubuntu.com/resolute/...` (its `-updates` page lags: it showed 6.6.6) |
| Kubuntu 26.10 | 6.7.5 **Q** | SDDM **Q** | yes **Q** (`frameworkintegration6` 6.29.0) | `qdbus6` **Q** (6.11.2) | **A** | 26.08.1 **Q** | no | same, suite `stonking`. Ubuntu 27.04 "tenacious" is also still on 6.7.5 (2026-12-29) |
| Debian 13 | 6.3.6 **Q** | SDDM **Q** (`task-kde-desktop` Depends `sddm`) | yes **Q** (`plasma-workspace` Depends `frameworkintegration6` 6.13.0) | `qdbus6` **Q** (6.8.2) | **A** | 25.04.2 **Q** | no | `packages.debian.org/trixie/...` |
| Debian testing (forky) | 6.7.4 **Q** | SDDM **Q** (`task-kde-desktop` Recommends `sddm`; `plasma-login-manager` 6.7.4 exists but nothing pulls it) | yes **Q** (6.32.0) | `qdbus6` **Q** (6.11.2) | **A** | 26.12.0 **Q** | no | `packages.debian.org/forky/...` |
| openSUSE Tumbleweed | 6.8.4 **Q** | SDDM **Q** (`patterns-kde-kde_plasma` Recommends `sddm-qt6`); `plasma6-login-manager` 6.8.4 is packaged, and the Kalpa pattern requires it | yes **Q** (`plasma6-workspace` Requires `kf6-frameworkintegration-plugin`) | `/usr/bin/qdbus6` **Q** (`qt6-tools-qdbus`, required by plasma6-workspace) | busctl **Q**; gdbus in `glib2-tools` **Q** (separate package) | 26.12.0 **Q** | no (Kalpa: yes **A**) | `download.opensuse.org/tumbleweed/repo/oss` primary.xml |
| openSUSE Leap 16.1 | 6.6.4 **Q** | SDDM **Q**; no Plasma Login Manager package | yes **Q** (6.25.0) | `qdbus6` **Q** (6.11.0) | as above **Q** | 26.04.1 **Q** | no | `.../distribution/leap/16.1/repo/oss/x86_64` (release tree only; update repository not read) |
| openSUSE Leap 16.0 | 6.4.2 **Q** | SDDM **Q** | yes **Q** (6.16.0) | `qdbus6` **Q** (6.9.1) | as above **Q** | 25.04.3 **Q** | no | `.../leap/16.0/repo/oss/x86_64` |
| NixOS 26.11 (stable) | 6.8.4 **Q** | SDDM **Q** for the graphical installer (`services.displayManager.sddm.enable = true;` in the Calamares module); otherwise whatever the user declares | yes **Q** (`frameworkintegration` in the plasma6 module's package list, plus `KPACKAGE_DEP_RESOLVERS_PATH` pointing at its `kpackagehandlers`) | `qdbus` **A** (module line "`(lib.getBin qttools) # Expose qdbus in PATH`"; the unsuffixed upstream name was not seen in a store path) | **A** | 26.08.3 **Q** | `/nix/store` read-only, `/usr` almost empty **A** | `raw.githubusercontent.com/NixOS/nixpkgs/nixos-26.11/pkgs/kde/generated/sources/{plasma,gear,frameworks}.json`, `nixos/modules/services/desktop-managers/plasma6.nix`, `pkgs/by-name/ca/calamares-nixos-extensions/src/modules/nixos/main.py` |
| NixOS unstable | 6.8.4 **Q** | as above **Q** | yes **Q** (6.33.0) | `qdbus` **A** | **A** | 26.12.0 **Q** | as above | same, branch `nixos-unstable` |
| NixOS 26.05 (previous stable) | 6.6.6 **Q** | as above **Q** | yes **Q** (6.26.0) | `qdbus` **A** | **A** | 26.04.3 **Q** | as above | same, branch `nixos-26.05` |
| KDE neon User | 6.8.1 in the newest ISO (2026-10-25) **Q**; the live archive answered HTTP 502, so the current archive version is **A** (6.8.4 expected) | Plasma Login Manager **Q** (manifest has `plasmalogin 6.8.1` and no `sddm` package; `kde-config-sddm` is still installed) | yes **Q** (`kf6-frameworkintegration` 6.31.0) | **A** `qdbus6` (monolithic `qt6-tools` 6.11.1 is installed **Q**; file list not readable) | gdbus **Q** (`libglib2.0-bin`), busctl **Q** (`systemd`) | 26.08.2 **Q** | no | `files.kde.org/neon/images/desk/user/20261025-1825/neon-user-desk-20261025-1825.manifest`; base is still Ubuntu 24.04 (noble) |
| KDE Linux | git master of Plasma (built with kde-builder), not a release **Q** | SDDM **Q** (openQA test `kdelinux/sddm/sddm_password_login`: "Types password at SDDM") | **A** (built from source with the rest of Frameworks) | `qdbus6` **A** (Arch base) | **A** | git master **A** | yes **Q** (root file system is an erofs image, `build.sh:56`) | `invent.kde.org/kde-linux/kde-linux` master: `mkosi.conf`, `build.sh`, `openqa/tests.md` |
| SteamOS 3.8 (stable) | 6.4.3 **Q** | SDDM **A** (patched `sddm` 0.21.0-7.x packages in `holo-main`; session starts by autologin) | **A** via `breeze` (`frameworkintegration` 6.16.0 is in the repository **Q**) | `qdbus6` **A** (Arch packaging, `qt6-tools` 6.9.1) | **A** | 25.04.3 **Q** | yes **A** (A/B image, `steamos-readonly`) | `steamdeck-packages.steamos.cloud/archlinux-mirror/{extra,jupiter,holo}-3.8/os/x86_64/` |
| SteamOS 3.9 / 3.10 (repositories exist; release status not checked) | 6.7.3 / 6.8.2 **Q** | **A** | **A** | **A** | **A** | 26.04.3 / 26.08.2 **Q** | yes **A** | same mirror, `extra-3.9`, `extra-3.10`, `extra-main` |

Commands (scripts in `research/verification/tools-C/`): `rpmmd.py` streams an rpm-md `primary.xml.zst` and prints package versions, who requires a capability and which package owns a `/usr/bin` file; `ghcr.py` and `ghcr2.py` read an OCI manifest and config with an anonymous pull token and list the files of single layers with `tar -t` (nothing extracted or run); `pkgsite.py` reads `packages.ubuntu.com` and `packages.debian.org` pages; `arch.py` reads the Arch JSON endpoints.

What the matrix changes:

1. **Plasma Login Manager is already the default where Framework users are**: Fedora KDE 44 and 45 (the Framework-tested system and the factory image of the Laptop 12), Bazzite, Aurora, Arch's recommended install, new CachyOS installs and KDE neon. On the Fedora-based images and neon there is no SDDM package at all, so an SDDM theme would have nowhere to go. SDDM is the default on Kubuntu, Debian, openSUSE, NixOS, KDE Linux and SteamOS, and on CachyOS systems installed before the switch. Any optional login-screen component must handle both, and on image-based systems it cannot be installed from the user level at all.
2. **The D-Bus tool name splits three ways** (`qdbus6`, `qdbus-qt6`, `qdbus`). The installer must probe for all three or use `busctl --user`, which exists wherever systemd does. `gdbus` is not guaranteed on openSUSE, Debian or Ubuntu.
3. **Konsole 25.04 to 26.12 is the range** inside the Plasma 6.6+ window: 25.12.3 (Kubuntu 26.04), 26.04.x (Leap 16.1, NixOS 26.05), 26.08.x (Kubuntu 26.10, NixOS 26.11, neon ISO), 26.12.0 (Fedora, Bazzite, Aurora, Arch, CachyOS, Tumbleweed, Debian testing).
4. **Frameworks under Plasma 6.6 is as old as 6.24** (Kubuntu 26.04: `frameworkintegration6` 6.24.0, `kpackagetool6` 6.24.0) and 6.25 (Leap 16.1). Fedora 44 and 45 both carry Frameworks 6.33 and Qt 6.11.3 / 6.12.1 under Plasma 6.8.4.
5. **NixOS finds the dependency helper through an environment variable**, `KPACKAGE_DEP_RESOLVERS_PATH` (read at `kpackage/src/kpackage/private/packagejobthread.cpp:134`). This is the only distribution in the matrix where the helper is not on the compiled-in path.

## 3. Framework facts

All forum text was read with `curl https://community.frame.work/raw/ID`; author roles with `curl https://community.frame.work/posts/by_number/TOPIC/POST.json` (fields `staff`, `admin`, `user_title`).

**Thread 51704, "Using the trademarked "Framework" text in projects"** (opened 2024-05-28, 3 posts, not closed).
- Post #1 (Martin_Janu) asks: "Can I use it as part of the project name? I.e., "Framework USB Keyboard"? I think it makes it sound like an official product, but I'm not sure about the legal aspect." and "Can it be used as a simple identifier inside other projects?"
- Post #3, Destroya, 2024-05-28 20:01:16 UTC (`staff: true`, `admin: true`, `user_title: "Framework Team"`), complete and verbatim, including the typo: "Hey Martin, thanks for working on this project! To answer your question, please do not use Framework as the 'product name' but using is as an identifier ( such as "Framework compatible" or "designed for Framework Laptop") should be fine."
- Limits of this statement: it is one forum reply by a community-facing staff member to a student keyboard project; the asker himself says "This may be more of a question for Legal". It is guidance, not a licence.

**Thread 2360, "Framework gadget and stickers"** (opened 2021-06-16, 34 posts, not closed).
- Post #9 (njf), verbatim: "Perhaps you should check with @nrp that he is happy for you to create stickers using their logo. I imagine he may be but I assume the logo is trademarked and it may depend upon how you intend to use it. (I am a (non-US) retired lawyer!)"
- Post #10, nrp (founder; `staff: true`, `admin: true`, `user_title: "Framework Team"`), 2021-08-08 18:49:25 UTC, complete and verbatim: "If you're creating stuff for personal use or non-commercial sharing with friends, feel free to go ahead."
- The sentence does not contain the word "logo"; the logo is the subject of post #9, which it answers. A public theme download is neither "personal use" nor "sharing with friends", so file 01's reading (do not ship the logo) holds.

**Knowledge base** (`curl https://knowledgebase.frame.work/en_us/officially-supported-vs-compatible-linux-distributions-ByVPFgyTs.md`, "Last updated: 2026-07-08T00:51:25.333Z"), verbatim:
- "We officially support Ubuntu and Fedora. For specific versions and releases, please refer to the platform links on our [**Linux compatibility page**](https://frame.work/linux)."
- "Please note that official support applies to the default, stock installation of these distributions. If you modify your installation with custom kernels or alternate desktop environments, our support team may ask you to test your hardware using a live USB of a stock configuration to verify if an issue is hardware-related."
- "An exception to this is _Fedora, where we officially support the KDE Plasma desktop environment_ as we actively test against it. While Kubuntu is technically considered untested, its Ubuntu base should closely reflect the officially supported Ubuntu experience."
- Bazzite is not named on this page. Whether frame.work/linux lists it as official for some products could not be checked.

**Laptop 12, second generation** (`raw/84179`, post #1 by staff account catastrophic, 2026-08-18 15:32:27 UTC):
- "Series 3 processors, Thunderbolt 4, Wi-Fi 7, options for fingerprint reader and backlit keyboard, and for the first time, a pre-built version with Fedora Linux preloaded. [Pre-orders are open today] [...] with Batch 1 shipping in October."
- "This generation, we're introducing pre-built configurations with Fedora 44 KDE Plasma Desktop pre-loaded. This means you can get up and running on Linux right out of the box with no further setup needed. We've been working closely with the teams at Fedora and KDE to make sure the experience is excelle[nt]"
- ""It's really exciting to see this device become the first Framework device to ship with KDE and Plasma software. We have put a lot of effort into making sure our software is fun to use with touch and pen input." - Aleix Pol, President of KDE e.V."
- Post #29 (same account, 2026-08-18): "the Fedora Workstation is GNOME, it's standard Fedora KDE not Kinoite".
- `raw/86307` (Matt_Hartley, 2026-11-19): "Fedora KDE Plasma Desktop 44 OEM is released!"
- Second sources (search): gamingonlinux.com/2026/08/framework-laptop-12-gets-fedora-kde-linux-on-pre-builts-along-with-a-new-intel-core-series-3-processors/, fedoramagazine.org/framework-laptop-12-arrives-with-fedora-pre-installed/, Notebookcheck.
- Matrix consequence: a factory Laptop 12 runs Fedora 44 KDE, which today carries Plasma 6.8.4, Plasma Login Manager and `qdbus-qt6` (item 2).

**Laptop 13 Pro** (`raw/81951`, post #1 by Iroh, 2026-04-21 18:31:32 UTC): "This is also our first ever Ubuntu Certified system, and we're offering pre-built configurations with Ubuntu pre-loaded."; "Our internal prompt when we kicked off this product was to build the "MacBook Pro for Linux users.""; starting at "$1,199 USD for DIY Edition". Second sources (search): phoronix.com/news/framework-laptop-13-pro, Tom's Hardware, Engadget, all 2026-04-21.

**Lineup** at 2027-01-01 as file 01 section 4 gives it (Laptop 12 first and second generation, Laptop 13, Laptop 13 Pro, Laptop 16, Desktop): the two 2026 launches are confirmed above; the other rows were not re-checked in this pass and no fourth-quarter 2026 product was found in the forum search.

**KDE Patron** (`curl -L https://ev.kde.org/2026/03/27/framework-becomes-kde-patron/`; title "Framework Becomes a KDE Patron - KDE e.V.", date 2026-03-27): ""KDE is extremely popular in the Framework community, and we're excited to help support KDE's efforts to make the best possible Linux desktop."; ""I am excited to see Framework become a KDE Patron," says Aleix Pol, President of KDE e.V."; "Furthermore, Framework's commitment to repairability strongly aligns with our values and is vital for building a more sustainable industry."

**Orange** (`raw/67218`, topic about "the hex code for the orange on the 16' laptop screen bezel"): post #6, Crawford_da_Silva, 2025-04-25 05:53:41 UTC, verbatim: "Destroya on the #Framework-discussion Discord answered that the colour is ff7447." Post #2 objects that a plastic has no hex value ("What you're looking for is a RAL or Pantone color code"). So `#FF7447` is a second-hand report of one staff answer about one plastic part. It is the best value available and should be described in Bezel's documentation as "the value a Framework staff member gave for the orange bezel", not as "Framework's brand orange".

## 4. Display facts marked uncertain in file 02

Primary source quotes re-read today (`curl https://community.frame.work/raw/ID`):

- Row C, 2.8K panel of 2024 (`raw/51758`, Destroya, 2024-05-29): "The new 2.8k display option with 2880x1920 resolution at 256 PPI [...] allows for a streamlined experience in Linux through 2:1 display scaling. The 120 Hz refresh rate with variable refresh rate support, 500 nit brightness, 1500:1 contrast, and anti-glare matte surface [...] the corners are rounded (the top corners by 3mm and bottom corners by 1mm). This is because we repurposed and customized a panel that was originally designed for another company."
- Row D, Laptop 13 Pro (`raw/81951`, 2026-04-21): "This is still a 13.5" 3:2 display with 2880x1920 resolution [...] We now have 1800:1 contrast, per-unit color calibration, 30-120Hz variable refresh rate, up to 700nit brightness, and a novel anti-glare matte polarizer [...] We've also eliminated the rounded corners from the last generation. We used an LTPS backplane [...] Finally, using in-cell touch technology, we were also able to integrate touch support". The post does not mention a stylus; customers ask about it in the same thread (for example post #25) and the only answer found is a community one: "The F13Pro doesn't have stylus support, just finger touch. The only styluses that will work are those cheap and thick capacitive pens that mimic a finger." (`raw/84343` #2, Jonathan_Haas, not staff).
- Row E, Laptop 12 (`raw/65009`, Matt_Hartley, 2025-02-25): "We also customized the 1920x1200 display to deliver >400 nit brightness along with touch and stylus support." Press (search summaries, pages not opened): Tom's Guide lists the display as overly glossy; RTINGS lists a 60 Hz display with slow response and poor colour gamut; Tom's Hardware measured 451 nit on the Core Series 3 model. One Tom's Hardware sentence calls the panel "1080p"; Framework's own "1920x1200" stands.
- Rows F and G, Laptop 16 (`raw/31433`, 2023-05-24): "The Framework Laptop 16 has 2560x1600 resolution, a 100% DCI-P3 color gamut, variable refresh rate up to 165Hz, 9ms rise+fall time, 1500:1 contrast, and an unusually high 500 nit brightness."; (`raw/74547`, 2025-08-26): "we've updated our 165Hz 2560x1600 panel to support NVIDIA G-SYNC", and a reply quoting support: "The 2nd Gen Display comes with updated firmware that enables G-Sync support."

| Panel | Resolution | Refresh | Gamut | Touch | Stylus | Corners | Status of each cell |
|---|---|---|---|---|---|---|---|
| Laptop 13, 2256x1504 (glossy and matte) | 2256x1504 | 60 Hz | 100 % sRGB | no | no | square | not re-checked in this pass |
| Laptop 13, 2.8K (2024) | 2880x1920 | 120 Hz with VRR | sRGB (Framework's post gives no gamut figure) | no | no | **rounded: top 3 mm, bottom 1 mm** | confirmed from Framework's post, except gamut (file 02's RTINGS source) and the VRR floor (unknown) |
| Laptop 13 Pro | 2880x1920 | 30 to 120 Hz VRR | 100 % sRGB per spec snippet; "per-unit color calibration" in the post | yes, in-cell | no active stylus (community statement only) | square | confirmed, stylus cell is community-only |
| Laptop 12 | 1920x1200 | 60 Hz | narrow, below sRGB | yes | yes (MPP 2.0 or USI 2.0 per file 02) | square (assumed; no source says otherwise) | confirmed, finish is glossy per Tom's Guide, ambient light sensor unknown |
| Laptop 16 (both generations) | 2560x1600 | up to 165 Hz VRR; G-SYNC on the second-generation kit | 100 % DCI-P3 | no | no | square (assumed) | confirmed |

## 5. Automated screenshots in continuous integration

**What KWin 6.8 requires** (source, branch Plasma/6.8):
- `kwin/src/core/gpumanager.cpp:79-92`: the constructor opens `/dev/udmabuf`; only if that succeeds does it call `RenderDevice::createSoftwareDevice()`. `:232-258`: other devices come from `KWIN_RENDER_NODES` or from udev's list of DRM render nodes.
- `kwin/src/core/renderdevice.cpp:377-400`: the software device is the EGL device that advertises `EGL_MESA_device_software` (Mesa llvmpipe), paired with a `UDmabufAllocator`.
- `kwin/src/compositor.cpp:256-264`: no device → `Found no render device!` → no compositing. `kwin/src/backends/virtual/virtual_egl_backend.cpp` allocates through the chosen render device, so `--virtual` does not remove the requirement.
- So there are exactly two ways in: (a) `/dev/udmabuf` readable and writable by the KWin user plus Mesa with llvmpipe; (b) any DRM render node (`/dev/dri/renderD*`), which the `vgem` module provides without hardware. `vkms` alone does not help a `--virtual` session: it is a mode-setting device for KWin's DRM backend tests.

**How KDE does it** (all read today):
- `invent.kde.org/sysadmin/ci-images`, `suse-qt612/build.sh:555-558`, verbatim: `# KWin's autotests need VKMS` / `echo "vkms" > /etc/modules-load.d/vkms.conf` / `# and a render node` / `echo "vgem" > /etc/modules-load.d/vgem.conf`.
- Same repository, `README.md` and `vm-runner/templates/linux/vm-domain-template.xml`: Linux CI jobs run in QEMU/KVM guests (`<domain type="kvm">`, `<model type="qxl" ...>`), created per job by `vm-runner`. That is why KDE can load kernel modules in CI.
- `invent.kde.org/sysadmin/ci-utilities`, `components/TestHandler.py:56-57`: "Always use software libgl instead of hardware" → `LIBGL_ALWAYS_SOFTWARE=true`; `:65-74`: Xvfb plus openbox for X11 tests.
- `invent.kde.org/sdk/selenium-webdriver-at-spi`, `run.rb:116-139`: GUI tests of Plasma components run inside `kwin_wayland --no-lockscreen [--virtual when LIBGL_ALWAYS_SOFTWARE is set] --exit-with-session ...`, with `KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1` and `KWIN_WAYLAND_NO_PERMISSION_CHECKS=1`; `:191-219` records a video of each test. This is the closest upstream precedent for "nested virtual KWin, software GL, capture the screen".
- `kwin/autotests/integration/CMakeLists.txt:177-182`: the DRM tests hold a `RESOURCE_LOCK "vkms"`; `drm_test.cpp:391` skips with "No suitable KMS devices found!" when the module is missing.
- KDE Linux (`invent.kde.org/kde-linux/kde-linux`, `openqa/tests.md`, `.gitlab-ci.yml:22`): images are "given to OpenQA for testing"; the suites boot the image in a virtual machine, check the UEFI screen, Plymouth, SDDM login and the desktop by needle matching, and drive applications with Selenium. There is a `suse-openqa-worker` image in `ci-images`. This is whole-system testing; it is how a login screen or boot splash would be screenshotted.

**What a GitHub-hosted runner offers** (read today):
- `raw.githubusercontent.com/actions/runner-images/main/images/ubuntu/Ubuntu2404-Readme.md`: "OS Version: 24.04.5 LTS", "Kernel Version: 7.0.0-1020-azure", "Image Version: 20261129.29.1".
- Kernel configuration extracted from `linux-modules-7.0.0-1020-azure_7.0.0-1020.21~24.04.2_amd64.deb` (`dpkg-deb --fsys-tarfile | tar -xO ./boot/config-7.0.0-1020-azure`; the package was only read): `CONFIG_UDMABUF=y`, `CONFIG_DRM=y`, `CONFIG_DRM_VGEM=m`, `CONFIG_DRM_VKMS=m`, `CONFIG_DRM_VIRTIO_GPU=m`, `CONFIG_DRM_HYPERV=m`, `CONFIG_KVM=m`, `CONFIG_MODULES=y`. The same package contains `kernel/drivers/gpu/drm/vgem/vgem.ko.zst` and `.../vkms/vkms.ko.zst`, so no `linux-modules-extra` install is needed.
- `docs.github.com/en/actions/reference/runners/github-hosted-runners`: standard Linux runner for public repositories = 4 CPU, 16 GB RAM, 14 GB SSD; "The Linux and macOS virtual machines both run using passwordless sudo."; "GitHub-hosted Linux runners support hardware acceleration for Android SDK tools" (that is `/dev/kvm`).

**Most practical option (recommended):** on `ubuntu-24.04` hosted runners, run the existing rig in a container that carries the target Plasma (Fedora 45 or Arch for 6.8, Kubuntu 26.04 for 6.6) and pass the host's `/dev/udmabuf` into it; as a second path load `vgem` for a render node. Sketch, not executed:

```
sudo chmod 666 /dev/udmabuf            # built into the runner kernel
sudo modprobe vgem                     # optional: gives /dev/dri/renderD128, as on KDE's CI
docker run --device /dev/udmabuf --device /dev/dri ... IMAGE rig/session.sh ...
# inside: LIBGL_ALWAYS_SOFTWARE=true kwin_wayland --virtual --width W --height H ... ; plasmashell ; spectacle -b -n -f -o out.png
```

Evidence grade for each part:
- Known: the runner kernel has udmabuf built in and ships vgem and vkms; sudo is available; KWin takes either path; KDE's CI uses vkms + vgem + llvmpipe + `kwin_wayland --virtual` and captures the screen.
- Guess (not run anywhere in this research): that `/dev/udmabuf` is present with usable permissions on the runner and can be passed into a container; that KWin 6.8's software device works with the container's Mesa; that `plasmashell` plus blur and a full-screen capture finish within the 4-core budget; that screenshots are stable enough for image comparison (llvmpipe output is deterministic for a given Mesa version, but fonts and animations need pinning). The first CI job should therefore be a ten-line probe: `ls -l /dev/udmabuf /dev/dri; sudo modprobe vgem vkms; ls -l /dev/dri`, then the rig's own `kwin.log` check for "Found no render device".
- Fallback if the container route fails: a KVM guest on the same runner (`/dev/kvm` is documented) booting a Fedora KDE or KDE Linux image with `virtio-gpu` or `qxl`, driven over SSH or openQA. This is the only route for the login screen and boot splash, and it costs minutes per run and an image download. Use it for an occasional release check, not for every push.
- GitLab-hosted or other container-only runners: no module loading and usually no device nodes, so only the lab's "tier 1" (logic tests, labwc application screenshots) works there.

## 6. The name "Bezel"

Queried today:

| Where | Query | Result |
|---|---|---|
| KDE Store | `https://api.kde-look.org/ocs/v1/content/data?search=bezel&format=json&pagesize=100` | 10 products, none with "bezel" in the name (Spiro Clock, Hex Minimal Light/Dark, HTML Widget Host, Multi-monitor Slideshow, System Speedometer, Oxicolor, PC-DOS, Atari TOS 4 GEM Theme, LookClear-Flat) |
| gnome-look.org, pling.com | same query on `api.gnome-look.org` and `api.pling.com` | same 10, no name hit (one shared catalogue) |
| GNOME Shell extensions | `https://extensions.gnome.org/extension-query/?search=bezel` | 0 |
| AUR | `https://aur.archlinux.org/rpc/v5/search/bezel?by=name` | 0 (one description hit, `muzak`, "bells of bezelea") |
| Arch repositories | `https://archlinux.org/packages/search/json/?q=bezel` | 0 |
| Debian sources | `https://sources.debian.org/api/search/bezel/` | no exact, no other |
| PyPI | `https://pypi.org/pypi/bezel/json` | `bezel 1.0dev-r162`, "A game development library for Python (graphics with PyGame)", dormant |
| npm | `https://registry.npmjs.org/bezel` | `bezel 0.0.3`, a project template generator, dormant |
| Not queried | Fedora (mdapi answered 400 for the name, which is its "no such package"), Flathub, nixpkgs, crates.io (403), GitHub project search (blocked) | assumed free, not proven |

Other uses of the name (web search; pages not opened, so treat details as reported):

- **Bezel Inc.**, luxury watch marketplace (getbezel.com, iOS app "Bezel - Authenticated Watches"). Trademark aggregators list a live US word mark BEZEL, serial 99071112, owner Bezel Inc., classes 9, 14 and 35, registration date given as 2026-05-26 (https://trademarkdir.com/trademark/bezel-99071112, https://markinton.com/trademark/bezel-99071112). Class 9 is the class that covers downloadable software. Not verified on the USPTO site. A second serial, 88829635, appears on the same aggregator and was not examined.
- **Bezel** by Nonstrict B.V., a phone-mirroring app for macOS, iOS and visionOS (https://nonstrict.eu/bezel; version 4.0 in 2026). Well known among Apple developers; no Linux version.
- **The Bezel Project**, artwork packs and an installer for RetroArch and RetroPie (`raw.githubusercontent.com/thebezelproject/BezelProject/master/README.md` read: "a downloader for Retroarach system bezel packs"). Linux-adjacent; the word "bezel" is also the generic RetroArch term for screen-border overlays.
- **Bazel**, the build tool: different spelling, same sound. Expect search-engine and speech confusion, and never name a package or binary `bazel`-like.
- **Framework's own part**: the "Bezel" is a product in Framework's Marketplace (the swappable display frame). That is the point of the name, and it is a generic hardware term, but a repository called only "bezel" could be read as Framework's own. The descriptor ("an unofficial Plasma theme designed for Framework computers") must always travel with the name.

Assessment: no collision inside the KDE, GTK or Linux desktop-theme space, and no well-known Linux application of that name. The one item that deserves a decision by the owner is the registered word mark in class 9. A free, non-commercial desktop theme is far from a watch marketplace, and "bezel" is a descriptive English word, but this is a legal question that research cannot close. Practical mitigations that cost nothing: use distinctive identifiers (`bezel-plasma`, `org.<owner>.bezel.dark`), never present "Bezel" alone as a brand with a logo lock-up, and keep the descriptor in the store title (for example "Bezel Dark (Plasma theme for Framework laptops)").

## 7. The KDE Store

**Terms.** `curl -L https://www.pling.com/terms/publishing` redirects to `https://www.opendesktop.org/terms/publishing` (HTTP 200, 20 KB, no script challenge). Header: "Publishing Terms Version: September 15th, 2015". Clauses that matter for Bezel, verbatim:
- "You are fully and solely responsible for the Files You wish to offer through our Service."
- Licence to the operator: You grant "the non-exclusive, worldwide, royalty free right (license), including the right for Opendesktop.org to sublicense this right to third parties, to store and offer Your File as part of our Service." and "We do not claim any ownership, intellectual property rights or other rights whatsoever outside the scope of what is necessary to transfer and offer your Files as part of our Service."
- "You are not allowed to use our Service to infringe on any rights, including privacy or intellectual property rights"; the rights named are "trademarks, service marks, trade names and logos".
- "You agree not to: impersonate or pretend affiliation with any person or entity".
- "Opendesktop.org reserves the right to investigate and/or remove, without warning, any Files from its servers or block You from accessing the Website or Service".
- Consequence: shipping the Framework logo or a title that reads as an official Framework product would breach the store's own terms (trademark and "pretend affiliation"), independently of Framework's position. The general terms (`/terms`, 10 KB) were fetched but not analysed.

**Categories and tags** (`https://api.kde-look.org/ocs/v1/content/categories?format=json` and `...content/data?categories=722&sortmode=down`):
- 722 "Global Themes (Plasma 6)", 399 products; 716 "Plasma 6 Splashscreens"; 717 "Plasma 6 Window Decorations"; 104 "Plasma Theme" (Plasma Styles, not split by version); 462 "Konsole Color Schemes"; 101 "SDDM Theme". There is no category for Plasma Login Manager.
- The six most-downloaded products of 722 (Sweet KDE, WhiteSur-Dark, Layan, Nordic KDE, McMojave LAF, Ant-Dark KDE) all carry the product tag `plasma##majorversion=6`; file tags seen are of the form `data##mimetype=application/x-xz`.
- In Plasma 6.8 source, `plasma-workspace/kcms/lookandfeel/lookandfeel.knsrc` has `Categories=Global Themes (Plasma 6)` and no `TagFilter`; `plasma-desktop/kcms/ksplash/ksplash.knsrc` has `Categories=Plasma 6 Splashscreens`; `plasma-workspace/kcms/desktoptheme/plasma-themes.knsrc` has `TagFilter=ghns_excluded!=1,plasma##version==5` and `DownloadTagFilter=plasma##version==5`; `plasma-workspace/kcms/colors/colorschemes.knsrc` still uses `Categories=KDE Color Scheme KDE4`; `konsole/data/konsole.knsrc` uses `Categories=Konsole Color Schemes`. So for a global theme the category decides visibility; for a Plasma Style the file must carry the tag `plasma##version=5` (that is the value the 6.8 dialog filters on, odd as it looks) or the Get New dialog will not offer it.

**Automated upload.** `https://pypi.org/pypi/pling-publisher/json`: `pling-publisher` 0.1.32, files uploaded 2026-12-26, repository `github.com/dmzoneill/pling-publisher` (third party, logs in with account credentials). No official upload endpoint was found in the OCS paths tried; this stays "none documented". An automated release job would have to store the account password as a secret and depends on an unofficial tool, so the store upload should stay a manual release step.

**Framework products on the store** (`...content/data?search=framework&pagesize=100&page=0..2`, 215 products, each name, description and tag list matched against "framework laptop", "frame.work", "frameworklaptop", "framework 12/13/16", "framework desktop"):

| Id | Name | Category | Author | Dates | Downloads |
|---|---|---|---|---|---|
| 1666723 | framework_splashscreen | Plasma Splashscreens (Plasma 5 category; tag `plasma##majorversion=5`) | teunishuman | created 2021-12-17 | 2142 |
| 2149021 | zerosketchbook's 'Dawn' and the Framework logo | Wallpaper Other | helpimnotdrowning | 2024-04-23 | 4 |
| 2372171 | FrameWidge | Plasma 6 Applets (tags `fan-control`, `frameworklaptop`, `battery`) | shrippen | changed 2026-11-09 | 75 |

No global theme, colour scheme, Plasma Style, window decoration, icon theme, Konsole scheme or login theme for Framework hardware exists on the store. The field is open, and the only Plasma 6 item is a hardware-control widget.

## Corrections to the research files

Edited in place today (minimal changes; pre-edit copies of the four files were kept in the scratch directory):

| File | Section | What was wrong or missing | What is right |
|---|---|---|---|
| `01-framework-brand-and-design.md` | Key takeaway 3 | "The only Framework items on the KDE Store are a 2021 splash screen and a 2026 ... applet" | Three items: the splash screen, the applet and a 2024 wallpaper that uses the gear logo (id 2149021) |
| `01-framework-brand-and-design.md` | 5.1, Bazzite row | Status "not settled" | The knowledge-base article names only Ubuntu and Fedora as officially supported; treat Bazzite as community-supported until frame.work/linux is read |
| `01-framework-brand-and-design.md` | 5.1, last paragraph | Plasma release of Fedora 44/45 KDE "was not checked here" | Both carry 6.8.4, with Plasma Login Manager and `qdbus-qt6` |
| `02-framework-hardware-targets.md` | 1.2 row D, evidence D, open question 4 | Laptop 13 Pro stylus: "not announced", no answer found | A community member states finger touch only (topic 84343 post 2); still no staff statement |
| `02-framework-hardware-targets.md` | 1.2 row E, evidence E, open question 3 | Laptop 12 surface "reported matte" | Tom's Guide's review lists it as overly glossy; plan for glossy |
| `06-distribution-install-versioning.md` | 3, table | Kinoite, Bazzite, CachyOS, KDE neon, KDE Linux rows were "[unverified] not queried" | Queried values inserted (Bazzite and Aurora 6.8.4; CachyOS 6.8.4; neon ISO 6.8.1 on an Ubuntu 24.04 base; KDE Linux is git master) |
| `06-distribution-install-versioning.md` | 3, new paragraph before 3.1 | Login manager, dependency helper and D-Bus tool per distribution were missing | Summary added, pointing to this file |
| `06-distribution-install-versioning.md` | Key takeaway 9 | Did not say where Plasma Login Manager is already the default | Sentence added |
| `06-distribution-install-versioning.md` | 5.4 | "Whether the 6.8 dialogs require that tag is not settled" | `lookandfeel.knsrc` has no `TagFilter`; the category decides. Plasma Styles are filtered on `plasma##version==5` |
| `06-distribution-install-versioning.md` | 5.7, Terms row | "its text was not retrieved" | Terms read and quoted (opendesktop.org/terms/publishing, version 2015-09-15) |
| `06-distribution-install-versioning.md` | 11.3 and key takeaway 17 | Trademarks and other stores "not checked" | Other stores checked; Bezel Inc. class 9 word mark, Nonstrict's app and The Bezel Project recorded |
| `06-distribution-install-versioning.md` | Open questions 4, 5, 8 | Open | Answered or narrowed, with the remaining part stated |
| `08-prior-art.md` | Key takeaways (Framework prior art) and D.4 | "The only Framework item for Plasma is a splash screen" | Two more store items added (FrameWidge applet, logo wallpaper); neither is a theme |

Not edited (files not assigned here); please apply:

| File | Section | What is wrong | What is right |
|---|---|---|---|
| `03-plasma-theming-layers.md`, `05-beyond-theming-configuration.md`, `10-lab-notes.md` (wherever a D-Bus command is given) | any `qdbus6 ...` or `qdbus ...` example | One tool name is assumed | Three names exist (`qdbus6`, `qdbus-qt6`, `qdbus`); Fedora, Kinoite, Bazzite and Aurora have only `qdbus-qt6`. Probe in that order or use `busctl --user` |
| `03-plasma-theming-layers.md` and any plan text on the login screen | SDDM treated as the usual login manager | see item 2 | Plasma Login Manager is the default on Fedora KDE 44/45, Kinoite, Bazzite, Aurora, neon, Arch and new CachyOS installs; those images contain no `sddm` package |
| `10-lab-notes.md` | Takeaway 16, section 10 "Tier 2", open question 3 | "Does a hosted CI runner expose `/dev/udmabuf` or a DRM render node?" is open | GitHub's `ubuntu-24.04` runner kernel (7.0.0-1020-azure) has `CONFIG_UDMABUF=y` and ships `vgem.ko` and `vkms.ko`; KDE's CI loads `vkms` and `vgem`. Still to run: the probe job |
| `08-prior-art.md` | B.3 CachyOS (already says SDDM is "transitional") | no error | Confirmed from the installer: default branch lists `plasma-login-manager`, older branch lists `sddm` |
| Task context line ("Frameworks 6.33, Qt 6.12" next to Plasma 6.8.4) | n/a | Reads like a fixed pairing | 6.8 needs Frameworks 6.30 and Qt 6.11 at minimum; distributions pair 6.8.4 with Frameworks 6.33 and Qt 6.11.3 (Fedora 44) or 6.12.1 (Fedora 45, Arch, Tumbleweed) |

## New findings that change the design

1. **The login screen is a Plasma Login Manager problem first, not an SDDM problem.** Fedora KDE 44 and 45 (the Framework-tested system and the Laptop 12 factory image), Kinoite, Bazzite, Aurora, KDE neon, Arch's recommended install and new CachyOS installs ship Plasma Login Manager and, on the Fedora-based images and neon, no SDDM package at all. An "SDDM theme" as the optional root component would miss the reference platform. Any login-screen work must target Plasma Login Manager first (system-wide files plus its "Apply Plasma Settings" path), keep SDDM as the second target (Kubuntu, Debian, openSUSE, NixOS, SteamOS), and stay out of the default install.
2. **The extras tool cannot call one `qdbus` binary.** Names are `qdbus6` (Arch family, Debian, Ubuntu, openSUSE), `qdbus-qt6` (Fedora family including Bazzite and Aurora) and `qdbus` (NixOS). Use a probe list or `busctl --user`, which exists on every system in the matrix; do not rely on `gdbus`.
3. **The store dependency route is not blocked by a missing helper on mainstream systems**, because `frameworkintegration` is a hard dependency of plasma-workspace on Fedora, Debian, Ubuntu and openSUSE. It can be missing on minimal Arch-family installs without `breeze`. Since Bezel keeps Breeze, `breeze` is a de-facto requirement anyway and the installer should check for it.
4. **Automated full-desktop screenshots look feasible on free hosted runners without a virtual machine.** The GitHub `ubuntu-24.04` runner kernel has udmabuf built in and ships `vgem` and `vkms`; KDE's own CI uses exactly `vkms` + `vgem` + llvmpipe + `kwin_wayland --virtual`. This moves the lab's "tier 2" from "needs special hardware" to "needs a probe job". It is not proven until that job runs.
5. **Support window arithmetic:** 6.7 ends on 2027-01-19 and 6.8 on 2027-03-16; 6.9.0 arrives on 2027-02-23. A first Bezel release in early 2027 will meet 6.9 on Fedora, Arch, CachyOS and Tumbleweed within weeks, while Kubuntu 26.04, Leap 16.1 and NixOS 26.05 stay on the 6.6 LTS until 2029. The test matrix that matters is therefore 6.6 and 6.9, with 6.8 as the development base; Kubuntu 26.10 (6.7.5) and Debian testing (6.7.4) sit on a series that is about to lose upstream support.
6. **Plasma 6.6 systems carry Frameworks 6.24 to 6.26 and Konsole 25.12 to 26.04.** Anything the theme or extras tool uses must exist in those versions, not only in Frameworks 6.33 and Konsole 26.12.
7. **The name has one item for the owner to decide:** a reported live US word mark BEZEL in class 9 (software) held by a watch marketplace. Nothing in the Linux desktop space collides. Use distinctive identifiers and always pair the name with its descriptor.
8. **The KDE Store's own terms forbid pretending affiliation and infringing trademarks or logos.** This gives a second, independent reason for "no Framework logo, no Framework in the product name", besides the staff statement in thread 51704.
9. **`#FF7447` is a relayed value for one plastic part**, not a published brand colour. Documentation should describe it that way, and the colour should stay a replaceable accent.
10. **Hardware facts that touch design:** the Laptop 12 (the model that ships with Plasma) has a glossy, narrow-gamut, 60 Hz touch panel with stylus; the Laptop 13 Pro has touch but, by community report, no active stylus. Dark, saturated surfaces will show reflections and dull colour on the Laptop 12, which argues for checking contrast with some margin.

## Still open

- Run the CI probe on a hosted runner: `ls -l /dev/udmabuf /dev/dri`, `sudo modprobe vgem vkms`, then the rig with the devices passed into the container; confirm KWin composites and a full-desktop capture works. Everything in item 5 beyond the kernel configuration is unproven.
- USPTO and EUIPO records for BEZEL (serial 99071112 and 88829635) were not opened; the class 9 scope and status come from aggregators.
- frame.work pages were not read: the per-product Linux lists (Bazzite's status), the wallpaper page and its licence, any brand or trademark policy, and the Laptop 12 and 13 Pro specification sheets.
- No Framework-published hex value for the orange exists; gnome-prism's use of the same value was not re-read in this pass.
- Laptop 12: ambient light sensor unknown; glossy finish rests on one review summary. Laptop 13 Pro: stylus answer is community-only. VRR floor of the 2024 2.8K panel and the 60 Hz claim for the 2256x1504 panels were not re-checked.
- Kinoite: Plasma and Konsole versions are inferred from the shared RPM repository; the image manifest gives package names only.
- KDE neon: the package archive answered HTTP 502; the value is from the 2026-10-25 ISO manifest. Which binary name neon's `qt6-tools` installs was not read.
- NixOS: the `qdbus` binary name is inferred from a module comment. SteamOS: login manager, helper presence and tool name are inferred from Arch packaging; whether SteamOS 3.9 or 3.10 is released was not checked.
- CachyOS: the installer's default branch was read, not an installed system; the `breeze` dependency chain for `frameworkintegration` is assumed.
- openSUSE Leap 16.0 and 16.1: only the release repositories were read, not the update repositories.
- KDE Store: the upload form, per-file tag choices offered there, two-factor login and any official upload endpoint were not examined; the general terms page was fetched but not analysed.
- Lineup rows other than the two 2026 launches (Laptop 13, Laptop 16, Desktop, accessories) were not re-checked against a second source.
