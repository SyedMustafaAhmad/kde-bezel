# G. Vendor defaults: what each distribution sets before the user touches anything

Verified against: Plasma 6.8.4 and distribution packages current on 2027-01-01 · Tested: 2027-01-01

Scripts and raw results: `research/lab/vendor/` (`results/first-*.txt`, `switch-*.txt`, `probes-*.txt`, `explicit-*.txt`, `lockscreen.txt`, `ids.txt`, `greeter.txt`, `login-proto.txt`).
Paths such as `f45/…` mean the extracted package of that name. Kubuntu is covered in `F-plasma-6.6.md`.

**Method.** Packages and image layers were downloaded, verified (Fedora and openSUSE: RPM signature and digest; Debian: archive signature plus SHA-256; CachyOS: SHA-256 from the repository database; images: layer digest) and read. Then each vendor's *data files* (no programs) were laid over the Arch rig with overlayfs and a new account logged in through the real `/usr/bin/startplasma-wayland`, so the "after first login" columns are observed, not derived. Limits: the Plasma binaries are always Arch's 6.8.4 (Debian testing really ships 6.7.4, neon's newest readable state is 6.8.1), the boot path is the non-systemd one, and vendor programs that run at first login (Bazzite and Aurora user set-up hooks) were read but not run.

## Verdicts

| id | question | answer | evidence |
|---|---|---|---|
| G1a | Does any vendor set the wallpaper explicitly at first login? | Only **Bazzite** (`/usr/share/wallpapers/convergence.jxl`) and **Aurora** (`/usr/share/backgrounds/default.jxl`), through `plasmoidsetupscripts/org.kde.plasma.folder.js` of their theme. Fedora, CachyOS, openSUSE, Debian, Arch leave `Image` unset | `first-*.txt`, observed |
| G1b | Does the lock screen follow Bezel "for free"? | **No on Fedora, Kinoite, Bazzite, Aurora**: a system-layer `kscreenlockerrc` names an image. Yes on Arch, CachyOS, openSUSE, Debian. An empty `Image=` in the user's file makes it follow the theme | `lockscreen.txt`, observed for Fedora and Debian; others read |
| G1c | Which vendor already changes the animation speed? | Only CachyOS: `AnimationDurationFactor=0.25`. openSUSE's `[Compositing] AnimationSpeed=2` is a dead key (not read by KWin 6.8) | package files; `grep` in `kwin/src` |
| G1d | Is Fedora's first user "untouched"? | The account is created by `plasma-setup`, which copies `kdeglobals`, `kwinrc`, `kwinoutputconfig.json` from its own session. Harmless for the tests unless its Dark Theme switch was used, which leaves `LookAndFeelPackage` in the user layer | `first-fedora45-setup-*.txt`; `authhelper.cpp:420-535` |
| G2a | Is "key present in the user's file = chosen by the user" a valid rule? | **No.** Wrong on CachyOS accounts created before 2026-12-09 (animation, icons, cursor, colours came from `/etc/skel`), on every CachyOS account for the splash, on Bazzite and Aurora for the wallpaper, and everywhere for panels | `probes-cachyos-old-account.txt`, observed |
| G2b | Can vendor and user be told apart reliably? | Yes, with five small tests (section 2). Right in 7 of 7 untouched systems and after user changes in 7 of 7; the old CachyOS account is right except panels, which errs to "user's" (safe) | `probes-*.txt`, observed |
| G3a | Does re-applying the vendor theme restore the vendor look? | Colours, icons, cursor, Plasma Style, decoration: yes, everywhere. **Not restored:** CachyOS "no splash", the explicit wallpaper of Bazzite/Aurora if Bezel cleared it, Bazzite's pinned launchers after a layout reset. Left behind: an explicit `LookAndFeelPackage` in the user's file | `switch-*.txt`, `explicit-*.txt`, observed |
| G3b | Which id must the uninstaller return to? | The id that was active at install, read from `~/.config/kdedefaults/package`; fallback the vendor id read from the system layers; fallback `org.kde.breeze.desktop` | `ids.txt`, observed |
| G4 | Which tools can the scripts rely on? | `sha256sum`, `busctl`, systemd user instance: all. `curl`: all except Debian testing. `inotifywait`: none. `notify-send`, `kdialog`: not everywhere | section 4; package-list and image reads |
| G5a | Can the login screen match Bezel without theme support and with a read-only `/usr`? | **Yes.** Copy the theme's parts to `/var/lib/plasmalogin/.local/share`, set one key in that user's `kdeglobals`, set one key in `/etc/plasmalogin.conf`. Colours, accent, Plasma Style and wallpaper all changed | `greeter.txt`, screen pixels, observed |
| G5b | Is System Settings' "Apply Plasma Settings…" enough? | **No, it fails silently:** with the theme installed in the user's home the login screen falls back to light Breeze | `greeter.txt` case `kcmsync`, observed |
| G5c | Does a drop-in in `/etc/plasmalogin.conf.d/` work for the wallpaper? | **No on Fedora, Bazzite, Aurora:** `/usr/lib/plasmalogin/defaults.conf` is read later and wins. Only `/etc/plasmalogin.conf` wins | case `dropin`, observed; `plasmaloginsettings.cpp:43-62` |
| G5d | Does undo work? | Yes: after undo, file list, owners, modes and contents were identical to before | `login-proto.txt`, observed |

## 1. G1: what each vendor sets

### 1.1 Theme on first login

| System (package read) | Active Global Theme, and where it is configured | Colours / icons / cursor | Plasma Style | Decoration | Extra keys in the theme |
|---|---|---|---|---|---|
| Fedora KDE 45 and 44, Kinoite 45 (`kde-settings` 44.1, `plasma-lookandfeel-fedora` 6.8.4) | `org.fedoraproject.fedora.desktop`; `/usr/share/kde-settings/kde-profile/default/xdg/kdeglobals` `[KDE] LookAndFeelPackage` | BreezeLight / breeze / breeze_cursors | **`breeze-dark`** (light applications, dark panel) | Breeze | `[Wallpaper] Image=Fedora` → `Default` → `F45` or `F44` (JPEG XL, light and dark) |
| Bazzite stable 45.20261222 (`steamdeck-kde-presets-desktop`) | `com.valve.vapor.desktop`; **`/etc/xdg/kdeglobals`** (overrides Fedora's file, which is still present) | Vapor / breeze-dark / breeze_cursors | `Vapor` (no colours file, `AdaptiveTransparency`) | Breeze | no `[Wallpaper]`; window switcher |
| Aurora stable 45.20261222 (`get-aurora-dev/common`) | `dev.getaurora.aurora.desktop`; the kde-settings file, replaced | BreezeDark / breeze-dark / breeze_cursors | `default` | Breeze | no `[Wallpaper]`; `auroralight` exists |
| CachyOS (`cachyos-kde-settings` 5.0.1) | `org.cachyos.desktop`; `/usr/share/cachyos-kde-settings/xdg/kdeglobals` | BreezeDark / breeze-dark / **capitaine-cursors** | `default` | Breeze | `[Wallpaper] Image=CachyOS-North`, `thumbnail_grid`, `Placement=Centered` |
| Arch (no settings package) | `org.kde.breeze.desktop` (compiled default) | BreezeLight / breeze / breeze_cursors | `default` | Breeze | upstream |
| openSUSE Tumbleweed (`plasma6-branding-openSUSE`, `plasma6-theme-openSUSE`) | `org.openSUSE.desktop`; `/etc/xdg/kdeglobals` | BreezeClassic / breeze / breeze_cursors | `openSUSE`, which names its wallpaper with **`defaultWallpaperTheme`** | not named in the theme | `[Wallpaper] Image=openSUSEdefault` |
| KDE neon (`neon-settings-2` branch `Neon/release_noble`) | `org.kde.breeze.desktop`: nothing look-related is set | upstream | upstream | upstream | none |
| Debian testing (`desktop-base` 14.0.0~pre3, Plasma 6.7.4) | `org.debian.desktop`; `/usr/share/desktop-base/kf5-settings/kdeglobals` | BreezeLight / breeze / breeze_cursors | **`breeze-dark`** | Breeze | `[Wallpaper] Image=DebianTheme` (alternatives link) |

- Fedora 44 and 45 differ only in the target of `/usr/share/wallpapers/Default` (`diff -r` of the packages).
- Fedora and Debian are a *twilight* look. A Bezel Light with a light panel is a visible change there, not a neutral swap.
- **No system in this table sets `DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel`** (searched in every tree). On stock Fedora the Dark Mode switch therefore already leaves the vendor theme for Breeze Dark. The baseline for both keys is "absent".
- No vendor sets `AccentColor`, `accentColorFromWallpaper` or any `breezerc` `[Common]`/`[Windeco]` key.
- openSUSE's `defaultWallpaperTheme` is prior art for design point 3, and a complication: a running plasmashell keeps the first Plasma Style wallpaper it has seen (D5), so on openSUSE the style route cannot win live.

### 1.2 Layers and everything set outside the theme

| System | Order of `XDG_CONFIG_DIRS` in the session (after `~/.config/kdedefaults`) | Other look-related defaults in these layers | `/etc/skel` |
|---|---|---|---|
| Fedora, Kinoite | `/etc/xdg`, `/usr/share/kde-settings/kde-profile/default/xdg` (set by `/etc/xdg/plasma-workspace/env/env.sh`) | fonts Noto Sans 10 / Noto Sans Mono 10; `kscreenlockerrc` `Image=file:///usr/share/wallpapers/Fedora/`; `kcminputrc cursorTheme`; `kwinrc [Wayland]` on-screen keyboard | nothing KDE |
| Bazzite | same two | `/etc/xdg/kdeglobals`: fonts (fixed = Fira Code), locked `[KDE Control Module Restrictions][$i]`; `/etc/xdg/kscreenlockerrc` `Image=/usr/share/wallpapers/convergence.jxl`; `/etc/xdg/gtk-3.0/settings.ini` `gtk-theme-name=Vapor` (the GTK module wrote `Breeze` into the user's file anyway) | `gtk-4.0/gtk.css`, autostart entry |
| Aurora | same two | fonts; `kscreenlockerrc` `Image=file:///usr/share/wallpapers/Aurora/`; `ksplashrc`; `kwinrc [Plugins] blurEnabled=true`, `[Wayland] EnablePrimarySelection=false` | nothing KDE |
| CachyOS | `/etc/xdg`, `/usr/share/cachyos-kde-settings/xdg` | **`AnimationDurationFactor=0.25`** | **`ksplashrc`: `Engine=none`, `Theme=None`** |
| openSUSE | `/etc/xdg` | fixed font Hack 9; `plasmarc [Theme] name=openSUSE`; two virtual desktops; `kscreenlockerrc` without an image | nothing KDE |
| Debian | `/etc/xdg`, `/usr/share/desktop-base/kf5-settings` | font rendering (`XftSubPixel` etc.); `kscreenlockerrc` without an image | `.face` |
| Arch, neon | `/etc/xdg` | nothing look-related | nothing KDE |

### 1.3 Layout

All use one bottom panel, full width, adaptive opacity, with kickoff, pager, icon tasks, separator, system tray, clock, show desktop (`first-*.txt`).

| System | Layout source | Height at 10 pt | Floating | Written by script into the user's files |
|---|---|---|---|---|
| Fedora, Debian, Aurora | `loadTemplate("org.kde.plasma.desktop.defaultPanel")` | 46 | yes | Fedora: kickoff icon; Aurora: icon, launchers, tray scaling |
| Bazzite | none of its own: Breeze's is used; launchers come from the shell update script `bazzite-pins.js` | 46 | yes | icon, launchers, tray scaling |
| CachyOS | own script, `2*round(gridUnit*2.2/2)` | 40 | yes | icon, launchers |
| openSUSE | own template | 46 | **no** | icon |
| Arch, neon | upstream | 46 | yes (one run in six ended with `floating=0`, see Still open) | none |

### 1.4 What exists in `~/.config` after the first login without any choice (observed)

On **every** system:

- `kdeglobals`: all `[Colors:*]` and `[ColorEffects:*]` groups, `[WM]`, `[General] ColorSchemeHash`, `[KDE] contrast`, `frameContrast`. Absent: `ColorScheme`, `[Icons] Theme`, `widgetStyle`, fonts, `LookAndFeelPackage`, `AccentColor`, `AnimationDurationFactor`.
- `kwinrc`: `[Desktops]`, `[Tiling]`, `[Xwayland] Scale`. `plasmashellrc`: `floating`, `[Defaults] thickness`, `[Updates] performed`. `plasma-org.kde.plasma.desktop-appletsrc`: the whole layout. `gtk-3.0/`, `gtk-4.0/`, `xsettingsd/`, `.gtkrc-2.0`: written by the GTK module.
- `kdedefaults/`: the theme's keys and `package`.

In addition: Bazzite and Aurora: explicit wallpaper `Image`; CachyOS: `ksplashrc`; Fedora with the setup switch used: `[KDE] LookAndFeelPackage` (`…fedoradark.desktop`, or `…fedora.desktop` if switched on and off again).

**Fedora's first user.** Fedora's installer profile hides the account page for KDE (anaconda `data/profile.d/fedora-kde.conf`, read on its main branch) and the comps group makes `plasma-setup` mandatory, so the normal first account is made by `plasma-setup`; the factory Laptop 12 image should behave the same [inferred]. Its helper copies `kdeglobals`, `kwinoutputconfig.json` and `kwinrc` from the setup user's home `/run/plasma-setup` to the new account (`src/auth/authhelper.cpp:420-535`). Fedora patches the Dark Theme switch to `org.fedoraproject.fedoradark.desktop` / `org.fedoraproject.fedora.desktop`. Reproduced in all three positions of the switch.

**On Framework hardware** two vendors edit the panel after login: Bazzite (`/usr/libexec/bazzite-user-setup`) and Aurora (`user-setup.hooks.d/60-framework-kde-launcher.sh`) set the kickoff icon to `framework` when the chassis vendor is Framework. Read, not run.

**Accounts older than the current package.** Until commit `064d7d9` (2026-12-09) CachyOS shipped a complete Plasma configuration in `/etc/skel/.config`, including `AnimationDurationFactor=0.25`, `[Icons] Theme=breeze-dark`, `ColorScheme`, `cursorTheme` and a layout. Nearly every existing CachyOS account has these in its *user* layer. (The `Image=…/north.png` line in that layout belongs to a containment that no longer exists, so the desktop itself has no explicit wallpaper.)

**Verdict G1:** the vendor theme is always configured in a system layer, never in the user's file; the exceptions are wallpaper (Bazzite, Aurora), splash and old accounts (CachyOS), and a Fedora user who used the setup switch.

## 2. G2: tests for "still the vendor's"

Working code: `research/lab/vendor/vendor-tests.sh` (POSIX sh; the panel and wallpaper tests need a running shell, and its helper `js` uses `python3` only to decode the reply). Two primitives:

- **user layer only:** `XDG_CONFIG_DIRS=/nonexistent kreadconfig6 …`
- **system layers only:** `XDG_CONFIG_HOME=/nonexistent XDG_CONFIG_DIRS=<session value without …/kdedefaults> kreadconfig6 …`

| Question | Test, in keys | Why not the naive rule |
|---|---|---|
| Wallpaper, per desktop | plug-in is `org.kde.image` **and** `Image` is empty or unset, **or** `Image` is literally a string that the *vendor theme's own* `contents/plasmoidsetupscripts/*.js` or `contents/layouts/*.js` write, **or** the same line is in `/etc/skel` | Bazzite and Aurora write `Image` into the user's layout. Reading the value from the vendor's script needs no table of paths and survives a new default image. An explicit value that merely equals the theme's default package counts as chosen |
| Panels | `location, hiding, alignment, length mode, opacity, floating, height, widget list` of all panels equals the same string computed from the vendor's layout script (template resolved, height formula evaluated with the current grid unit). Must be exactly one panel | every vendor script and every user action write the same keys in the same file; only the value tells them apart. Any difference means "user's": safe |
| Accent | user layer has no `[General] AccentColor` **and** effective `accentColorFromWallpaper` is not `true` | no vendor sets either; naive rule is right here |
| Animation speed | user layer has no `AnimationDurationFactor`, **or** its value equals the system layers', the vendor theme's `defaults`, or `/etc/skel` | old CachyOS accounts carry `0.25` in the user layer. Settings pages delete a key that equals the default, so an explicit equal value is practically always the vendor's [inferred] |
| Icon theme | same three-way comparison for `[Icons] Theme`. **Only meaningful before a Global Theme is applied**, because applying one deletes the user's key | same, plus the deletion |

Results (`probes-*.txt`), trimmed:

```text
                 untouched: wallpaper panels accent animation icons | after changing all five
arch fedora45 bazzite aurora cachyos opensuse debian:  vendor ×5     | USER ×5     (each of the 7 systems)
old CachyOS account:  vendor  USER(30 px, from skel)  untouched ×3   | USER ×5
   naive test there: animation=0.25 icons=breeze-dark cursor=capitaine-cursors  -> all "chosen", wrong
```

What to do in the special cases:

1. **Bazzite, Aurora wallpaper.** The explicit value survives the theme switch, so Bezel's default never shows (observed: `Image` unchanged after applying the test theme). The sync must record the value and set `Image` to an empty string, then put the recorded value back when Bezel is left. It cannot rely on the vendor theme to restore it: neither theme has a `[Wallpaper]` default, so an empty `Image` under Vapor or Aurora shows Plasma's stock picture. New activities created while the test theme was active had no explicit image (observed).
2. **CachyOS animation.** Untouched, but the vendor is already at 0.25. Do not write a *slower* value over a faster vendor default; treat "system layer sets this key" as "vendor has decided", leave it, and say so in `status`.
3. **CachyOS splash.** Applying any theme that names a splash deletes the user-layer `ksplashrc` keys and turns the splash on (observed). See section 3.
4. **Lock screen on Fedora, Kinoite, Bazzite, Aurora.** Add one extra: if the user layer has no `Image`, write an empty `Image=` to `kscreenlockerrc` `[Greeter][Wallpaper][org.kde.image][General]`; record it; undo by deleting with the lower layers hidden. Both directions observed.
5. **Baseline before the switch.** Icons, cursor, fonts, splash: read them at install time; after the user has picked Bezel they are gone.

## 3. G3: switching away and back

Test (`switch.sh`): vendor → test theme → vendor (appearance only) → vendor with its layout; all look keys and files compared.

| System | Lost when Bezel is picked | Back after re-applying the vendor theme? | Left behind |
|---|---|---|---|
| Arch | nothing beyond the theme | complete | nothing |
| Fedora, Debian | dark panel style | complete | `[KDE] LookAndFeelPackage` in the user layer |
| openSUSE | `openSUSE` style, BreezeClassic | complete | the same, and `kdedefaults/kwinrc` decoration keys (same values as the built-in default) |
| CachyOS | capitaine cursors; **splash off → on** | cursor yes; **splash no** (`Engine=KSplashQML` stays) | the same |
| Bazzite, Aurora | Vapor look; wallpaper only if Bezel clears it | theme yes; **wallpaper no** unless written back. With `--resetLayout` the explicit wallpaper and icon return, but **Bazzite's pinned launchers do not** (the update script runs once per account); Aurora's do | the same, and a window-switcher key equal to the default |

Consequences for the uninstaller:

- **Id to return to:** record `~/.config/kdedefaults/package` at install. It was right in every case. Expected values: `org.fedoraproject.fedora.desktop` (or `…fedoradark.desktop`), `com.valve.vapor.desktop`, `dev.getaurora.aurora.desktop`, `org.cachyos.desktop`, `org.openSUSE.desktop`, `org.debian.desktop`, `org.kde.breeze.desktop`. If that theme is no longer installed, use the vendor id from the system layers, then Breeze.
- **Trap:** the system-layer read depends on the session's `XDG_CONFIG_DIRS`. Without it (ssh, cron) the answer was `org.kde.breeze.desktop` on Fedora, CachyOS and Debian (`ids.txt`). Take the variable from `systemctl --user show-environment` [untested] or record the vendor id at install.
- **After applying the vendor theme, delete `[KDE] LookAndFeelPackage` from the user layer if the baseline did not have it** (lower layers hidden), or the account stays pinned if the vendor renames its theme.
- Write back the recorded `ksplashrc` keys and wallpaper `Image` *after* applying the vendor theme.
- Choosing stock Breeze on Fedora works and survives a new login (`breeze-on-fedora.txt`); it then leaves an explicit key.
- **Never reset a layout in the uninstaller.** It loses Bazzite's launchers.
- **Aurora patches Breeze itself:** it adds `plasmoidsetupscripts` for kickoff and icon tasks to `org.kde.breeze.desktop`. Every theme without such files falls back to them, so a panel created under Bezel on Aurora gets Aurora's icon and launchers (observed). If Bezel's own layout must look the same everywhere, set icon and launchers after creating the widgets, or ship empty files of those names (an empty script is skipped: `shellcorona.cpp:1747-1751`) [second option untested].

## 4. G4: tools on a default installation

Y = present, N = absent. Source per cell: **i** image file list, **p** computed from package lists (default groups with dependencies and recommendations), **m** ISO manifest, **a** assumed.

| System | curl | wget | sha256sum | busctl | notify-send | kdialog | inotifywait | `~/.local/bin` in `PATH` on a fresh login | systemd user instance |
|---|---|---|---|---|---|---|---|---|---|
| Fedora KDE 45 (44 a) | Y p | Y p (is `wget2`) | Y p | Y p | Y p (dependency only) | Y p | N p | Y in bash, always (`/etc/skel/.bashrc`, a: same package as in the images) | Y p |
| Kinoite 45 | Y i | Y i (`wget2`) | Y a (`coreutils` in the component list) | Y i | Y i | Y i | N (not in the layers read) | Y a | Y a |
| Bazzite | Y i | Y i (`wget2`) | Y i | Y i | Y i | Y i | N (not in the layers read) | Y i | Y a |
| Aurora | Y i | Y i (`wget2`) | Y i | Y i | Y i | Y i | N (not in the layers read) | Y a (same Fedora package) | Y a |
| CachyOS | Y p | Y p | Y p | Y p | Y p (dependency only) | Y p | N p | fish: Y (`cachyos-config.fish:25`); bash: N a | Y p |
| Arch (`base` + `plasma-meta`) | Y p | **N** p | Y p | Y p | Y p (dependency only) | **N** p | N p | **N** (`/etc/profile`, skel files read) | Y p |
| openSUSE Tumbleweed | Y p | Y p | Y p | Y p | **N** p | Y p | N p | only if the directory exists at login (`/etc/profile:184`) | Y p |
| KDE neon | Y m | Y m | Y m | Y m | **N** m | Y m | N m | only if it exists at login a | Y m |
| Debian testing | **N** p | Y p | Y p | Y p | **N** p | Y p | N p | only if it exists at login (`/etc/skel/.profile:25`) | Y p |

Consequences: the one-line install needs a `wget -qO-` form for Debian; notifications go through the D-Bus service `org.freedesktop.Notifications` with `busctl`, not `notify-send`; nothing may need `inotifywait` (the systemd path unit does not); call the command by its full path in every message, because on Arch, and on Debian, neon and openSUSE until the next login, `bezel` is not found.

## 5. G5: the login screen (Plasma Login Manager 6.8.4)

### 5.1 What it shows and where that comes from

- `startplasma-login-wayland` runs as user `plasmalogin` (home `/var/lib/plasmalogin`, 0750). It reads `LookAndFeelPackage` from that user's `kdeglobals` and then `/etc/xdg`, and **applies that Global Theme's defaults to the greeter's own `kdedefaults`**, as a desktop login does (`src/frontend/startkde/startplasma.cpp`, `setupPlasmaEnvironment`). There is no day/night logic (that code is commented out).
- The greeter's layout is compiled in (`qrc:/…/Main.qml`): clock, avatar, password field, session and keyboard buttons. No theme format exists for it. It takes colours from the scheme and shapes from the Plasma Style and Breeze components.
- The wallpaper is a separate process that reads `/etc/plasmalogin.conf`; without an image it uses the same default lookup as the desktop.
- `XDG_CONFIG_DIRS` is not set for the greeter, so Fedora's, Aurora's and CachyOS' extra directories do **not** apply.

| System | Login screen by default |
|---|---|
| Fedora, Kinoite | Breeze Light colours; `F45` (`/usr/lib/plasmalogin/defaults.conf`, package `kde-settings-plasmalogin`) |
| Bazzite | **Vapor colours** (because its key is in `/etc/xdg/kdeglobals`); `/usr/share/backgrounds/default.jxl` |
| Aurora | Breeze Light colours although the desktop is dark; `Aurora` |
| CachyOS | Breeze Light colours although the desktop is dark; `Cachy_Topography1.jpg` (`/usr/lib/plasmalogin/plasmalogin.conf.d/10-cachyos.conf`) |
| Arch | Breeze Light, `Next` |

Colours observed in the rig, wallpaper names read from the files. Fedora, Bazzite and Aurora write the key `WallpaperPlugin`; the program reads `WallpaperPluginId`. Harmless, since the default is the same plug-in.

### 5.2 What its settings page writes (`src/frontend/kcm/`)

| Button | Writes | Owner, mode |
|---|---|---|
| Apply (auto-login, default user and session, clock, wallpaper) | `/etc/plasmalogin.conf`, **truncated and rewritten** with the non-default keys; copies the chosen image, or a package's `metadata.json`, `images/`, `images_dark/`, to `/var/lib/plasmalogin/wallpapers/` after emptying that directory | root 0644; `plasmalogin` |
| Apply Plasma Settings… | `/var/lib/plasmalogin/.config/`: `kdeglobals`, `plasmarc`, `plasma-localerc`, `kcminputrc`, `kxkbrc`, `kwinoutputconfig.json`, `fontconfig/fonts.conf`: copies of the user's files; a file the user lacks is deleted; removes `.cache` | `plasmalogin` 0644 |
| Reset to Default Settings | deletes `.config` and `.cache` there | |

All three need an administrator password (`auth_admin`).

| Aspect | Changeable without theme support? |
|---|---|
| Wallpaper | yes, also from a theme in the user's home: the page passes open files, so home permissions do not matter |
| Colours, Plasma Style | only if the theme is visible to the greeter: system-wide or under `/var/lib/plasmalogin/.local/share` |
| Cursor, fonts | yes, if installed system-wide |
| Scaling, arrangement | yes, through the copied `kwinoutputconfig.json` |
| Layout, clock style | no (only clock on or off) |

### 5.3 Tests (`greeter.sh`; real programs, KWin on a virtual output)

| Case | Colours | Wallpaper on screen |
|---|---|---|
| `vendor`: Fedora as shipped | BreezeLight | F45 |
| `kcmsync`: user has picked the test theme from `~/.local/share`, then the files of "Apply Plasma Settings…" are copied | **BreezeLight**, although `LookAndFeelPackage` names the test theme: the package is not found, Breeze's defaults are applied and overwrite the copied colours | F45 |
| `admin`: parts under the greeter's home, key set, `Image` in `/etc/plasmalogin.conf` | test theme, dark, its accent on the focused field | test wallpaper, dark variant |
| `dropin`: same, but `Image` in `/etc/plasmalogin.conf.d/50-test.conf` | test theme | **F45** |
| `noimage`: same without any vendor image (Arch) | test theme | test wallpaper, found through the Plasma Style |

A screenshot of `vendor` and `admin` side by side confirmed field colours and accent (not stored: this folder is text only).

### 5.4 The optional administrator command

`login-proto.sh` is a 30-line test prototype; `login-proto-test.sh` ran it as root with the real `plasmalogin` user. Steps:

1. Back up `/etc/plasmalogin.conf` and the greeter's `.config` to a root-only directory under `/var/lib`.
2. Pipe the chosen variant's Global Theme, Plasma Style, colour scheme and wallpaper into `/var/lib/plasmalogin/.local/share`, **writing as the `plasmalogin` user**: that directory belongs to an unprivileged account (root must not follow links there), and that account cannot read the user's home.
3. As that user set `[KDE] LookAndFeelPackage` in `.config/kdeglobals`; remove its `kdedefaults` and `.cache`.
4. Set `[Greeter][Wallpaper][org.kde.image][General] Image` in `/etc/plasmalogin.conf` with `kwriteconfig6` (one key, so auto-login settings survive; comments in the file are lost, the backup has them).
5. Run `restorecon` where it exists.

- **Read-only `/usr`:** not touched; `/etc` and `/var` are writable on Kinoite, Bazzite and Aurora [by design of those images; not booted].
- **SELinux:** Fedora's policy labels `/var/lib/plasmalogin(/.*)?` as `xdm_var_lib_t` (`selinux-policy-targeted` 45.35, `file_contexts:2383`), the place the settings page itself uses, so the greeter may read it. Not run under enforcing SELinux.
- **Undo:** restore both backups, delete the four copied directories. Listing and contents were identical afterwards (same checksum). If the user presses "Reset to Default Settings", colours return to Breeze and the wallpaper stays.
- **Interplay:** once the parts are in place, "Apply Plasma Settings…" copies a `kdeglobals` that names Bezel and keeps working [inferred].
- **Limits:** one fixed variant for all users of the machine; the copy does not follow a Bezel update, so the command must be run again; only for Plasma Login Manager. SDDM (Kubuntu, Debian, openSUSE) needs separate work.

**Estimate.** Effort: small in code (about 60 lines with checks and messages), dominated by testing on real Fedora with SELinux enforcing, one image-based system and CachyOS. Risk: low to moderate. A wrong id or missing file degrades to Breeze (observed), not to a broken login; the real risks are file ownership and damaging `/etc/plasmalogin.conf`, both handled above. **Recommendation:** not in the default install; ship as a separate, clearly named opt-in (`sudo` command with its own undo) after version 1, and in version 1 document the no-code route for the wallpaper: System Settings > Login Screen > Configure Appearance… > pick the Bezel wallpaper. Warn that "Apply Plasma Settings…" alone does not carry the colours.

## What this changes in the design

1. **Replace the rule** "never overwrite a key present in the user's file" by "never overwrite a value that neither the system layers, the vendor theme, its scripts nor `/etc/skel` put there" (section 2).
2. **Take the baseline at install time**, before the user picks Bezel. Include: active id, vendor id, both `Default…` keys, icon, cursor, fonts, splash (`ksplashrc` Theme and Engine), accent, animation, per-desktop plug-in and `Image`, lock screen `Image`.
3. **The sync must clear the explicit wallpaper on Bazzite and Aurora** and write it back on leaving. Design point 4 ("empty means follow the theme") does not hold there by itself.
4. **Add a lock screen extra** for Fedora, Kinoite, Bazzite and Aurora. The plan's "follows Bezel for free" is false on the reference platform.
5. **The splash key has a side effect on CachyOS.** Either do not ship a splash entry, or record and restore `ksplashrc`, and keep the splash off while Bezel is active if it was off before. Leaving the key out does not help by itself: Plasma then writes the theme id.
6. **Do not slow down CachyOS:** skip the animation extra when a system layer already sets the key.
7. **Uninstall order:** apply recorded id → write back splash, wallpaper, icon and other recorded keys → delete `LookAndFeelPackage` if it was absent → remove files. Never `--resetLayout`.
8. **Panel extras only on an exact match** with the vendor's computed layout; otherwise ask or skip.
9. **On Fedora and Debian the vendor panel is dark with light applications.** Decide deliberately whether Bezel Light keeps a dark panel.
10. **Bezel's layout on Aurora** needs explicit kickoff icon and launchers because Aurora patches Breeze's fallback files.
11. **Login screen:** optional, separate, and feasible without touching `/usr`; not through `/etc/plasmalogin.conf.d/`.
12. Installer text needs a `wget` variant; no dependency on `notify-send`, `kdialog`, `inotifywait` or `PATH`.

## How to rebuild this rig

Needs the Arch rig of `10-lab-notes.md` section 9 (a private copy), root, overlayfs, `curl zstd cpio libarchive-tools skopeo python3 imagemagick`, about 8 GB. Nothing downloaded is executed except KDE scripts inside the rig.

```sh
cd research/lab/vendor; export W=/var/tmp/vendor DL=$W/dl VR_WORK=$W VR_TREES=$W/trees VR_SHARE=$W/share; mkdir -p $DL $VR_TREES $VR_SHARE/bin; chown 1000:1000 $VR_SHARE
cp -a -x "$LAB/root.x86_64" $W/root.x86_64; setcap -r $W/root.x86_64/usr/bin/kwin_wayland     # the preload below is ignored otherwise
# copy fake-udmabuf.so and fakeinput, built with ../visual/build-tools.sh, to $VR_SHARE/bin (software rendering, screenshots)
F=https://dl.fedoraproject.org/pub/fedora/linux; P="kde-settings kde-settings-plasma kde-settings-plasmalogin plasma-lookandfeel-fedora plasma-login-manager desktop-backgrounds-kde f4[45]-backgrounds-kde"
(cd $DL; T=$OLDPWD/tools
 for r in 44 45; do for t in updates/$r/Everything/x86_64 releases/$r/Everything/x86_64/os; do python3 -I $T/rpmget.py get $F/$t f$r $P; done; done      # the first hit (updates) is kept
 python3 -I $T/rpmget.py get https://download.opensuse.org/tumbleweed/repo/oss tw plasma6-branding-openSUSE plasma6-theme-openSUSE wallpaper-branding-openSUSE
 for i in bazzite aurora; do mkdir -p img-$i; python3 -I $T/layers.py ghcr.io/ublue-os/$i:stable img-$i 45; done                                      # 2 GB each
 mkdir -p deb cachy/x; cd deb; curl -sSfL https://deb.debian.org/debian/dists/testing/main/binary-amd64/Packages.xz | xz -d > Packages; python3 -I $T/debget.py https://deb.debian.org/debian/ Packages desktop-base)
# CachyOS: download cachyos-kde-settings from https://mirror.cachyos.org/repo/x86_64/cachyos/, check its sum against cachyos.db, unpack into $DL/cachy/x
tools/trees.sh && ./runall.sh                                                                  # rewrites results/
```

The old CachyOS account additionally needs `etc/skel` of `cachyos-kde-settings` at commit `064d7d9~1` in `$VR_SHARE/oldskel`. `trees.sh` and `runall.sh` were assembled from commands that were run one by one; they are syntax-checked, not run end to end.

## Still open

- No real machine or virtual machine of any of these systems was booted. To confirm on hardware: Fedora 45 KDE after `plasma-setup`; the login screen change with SELinux enforcing; Bazzite and Aurora set-up hooks.
- The factory image of Laptop 12 was not available; that it uses `plasma-setup` is inferred from Fedora's package group.
- Older Bazzite, Aurora and openSUSE accounts may hold earlier vendor values in the user layer, as old CachyOS accounts do. Their history was not searched. Such values are treated as the user's (safe: the wallpaper then stays).
- Debian: tested with Plasma 6.8.4 instead of its 6.7.4, where the Plasma Style wallpaper route is broken (F2-wall).
- KDE neon: settings read from its packaging branch; the archive did not serve the package index. The result is the same as Arch.
- Whether an empty `plasmoidsetupscripts` file blocks Aurora's fallback; whether `systemctl --user show-environment` always carries `XDG_CONFIG_DIRS`.
- In one of six fresh Arch logins the shell reported `floating=true` during the session but `plasmashellrc` ended with `floating=0`, and the next login had a non-floating panel. It did not recur in five further logins, nor in about 25 logins of the other systems; cause unknown. The panel test then says "user's", which is the safe side.
- Widget-level choices (pinned launchers, kickoff icon) have no vendor test; Bezel should not touch them on existing panels.
