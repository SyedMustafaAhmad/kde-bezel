# Plasma 6.6 check: does the design hold on the minimum version?

Verified against: Plasma 6.6.7, KWin 6.6.7, Frameworks 6.24.0, Qt 6.10.2 (Ubuntu 26.04 "resolute" + updates) · Tested: 2027-01-01

Status: complete. Comparison baseline: Plasma 6.8.4 (`A-rig-experiments.md`, `10-lab-notes.md`); where a 6.8.4 result was missing it was measured here too, in a throwaway copy of the Arch rig.
Scripts, raw results and pictures: `research/lab/plasma66/`. "Observed" means run in the rig; "source" means read in the 6.6 branch; "inferred" is marked as such.

## Verdicts

| id | question | answer | evidence |
|---|---|---|---|
| F1a | Does a Plasma 6.6 session run in a chroot here? | **Yes.** `kwin_wayland --virtual` + `plasmashell` + `kded6`, and also a complete first login through the real `startplasma-wayland` | section F1, F6 |
| F1b | Does KWin 6.6 composite without a GPU and without `/dev/udmabuf`? | **Yes, with QPainter** (6.8 cannot, without tricks). With KWin running as a window in Xvfb this gives full-desktop pictures. No blur or other OpenGL effects | F1; `shots/f1-*.jpg` |
| F2a | Keys of `contents/defaults`: which are applied, where | Same as 6.8.4, except: **theme fonts are not applied**; `[General] ColorSchemeHash` is not written by an apply; `Trolltech.conf`, `gtkrc`, `gtkrc-2.0` are additionally written in `~/.config` | `results/e2-apply-diff.txt` |
| F2b | What stays behind after switching back to Breeze | Same list as 6.8.4 minus the font keys, plus the three extra files above (rewritten with Breeze colours) | same |
| F2c | Accent overrides the theme; clear-then-apply fixes it | Same as 6.8.4. New: a **real** wallpaper-derived accent was produced here and behaves as the simulated one did | `results/x1-accent.txt`, `x1-live.txt` |
| F2d | Pair keys, `--keep-auto`, automatic switcher | Same as 6.8.4 | `results/x2-pair.txt`, `x23-live.txt` |
| F2e | Dark Mode switch in the Brightness and Color applet | **Does not exist in 6.6** (present from 6.7) | `results/x2-toggle.txt`; source |
| F2f | Writes of `~/.config/kdedefaults/package` per apply | Same: one `CLOSE_WRITE` per apply, none for a colour scheme change | `results/x23-live.txt` |
| F2g | Ledger functions with Frameworks 6.24 | Same results in every case. Only difference: `kreadconfig6` has no `--include-globals`, `--dump`, `--dump-defaults` (ledger.sh does not use them) | `results/x4-ledger.txt` |
| F2h | Scheme `[Colors:Header][Inactive]` | **Kept** on 6.6 (6.8 replaces it with the Window colours) | `results/x5-update.txt` |
| F2i | Global Theme without `[Wallpaper]` + Plasma Style that names the package (`defaultWallpaperTheme=NAME`) | **Broken on 6.6**: always falls through to "Next", even after a restart. Works on 6.8.4. 6.7 has the 6.6 code (source) | `results/f2-default-6.6.txt`, `f2-default-6.8.txt` |
| F2j | The same route, applied live from Breeze or Kubuntu | **Does not work on 6.6 or 6.8.4**: plasmashell reads a style's wallpaper name once per process | `results/f2-default-live-6.6.txt`, `-6.8.txt`, `f6-sticky.txt` |
| F2k | Global Theme that names the package in `[Wallpaper] Image` | Works on both versions, live, after a refresh | same files |
| F2l | Live refresh of an empty `Image` | One script that writes `Image=<anything>` and then `Image=""` works. `reloadConfig()` and toggling `wallpaperPlugin` within one script do not | `results/f2-wallpaper2.txt` |
| F3a | `floating`, `height`, `lengthMode`, `alignment`, `opacity`, `hiding`, `--resetLayout` | All work; same values as 6.8.4. `windowsgobelow` reads back as `none`, as on 6.8.4 | `results/f3-scripting.txt`, `shots/f3-*.jpg` |
| F3b | `floatingApplets` set on 6.6 | Silent no-op: the script goes on, nothing is stored. The property reads `undefined`, which is a reliable feature test | `results/f3-scripting.txt` |
| F4 | Wallpaper selection | **Identical to 6.8.4** for 14 screen sizes, 4 packages, light and dark scheme; `images_dark` honoured; `#dark`, `#light` honoured | `results/f4-picks-6.6.txt` (byte-identical to the 6.8.4 run after removing 6.6's `?<time>` suffix) |
| F5 | Is the on-disk style cache (KSvg before 6.31) a practical problem? | **No.** A restart of plasmashell never showed a stale picture, even with identical file dates. In the running session: re-apply the Global Theme if the file dates changed; switch the style away and back if they did not | `results/f5-*.txt` |
| F6a | Kubuntu: active theme and where it is configured | `org.kubuntu.desktop`, in a **system config layer** `/usr/share/kubuntu-default-settings/kf5-settings/kdeglobals`, appended to `XDG_CONFIG_DIRS`. The same file already registers **its own light/dark pair** | F6 |
| F6b | Kubuntu: is the wallpaper explicit? | **Yes.** The layout script writes `Image=file:///usr/share/wallpapers/Kubuntu#day-night` into the user's applets file at first login. The assumption "never chosen = empty Image" is false on Kubuntu | F6, `results/f6-first-login.txt` |
| F7 | curl, wget, `~/.local/bin` | curl and wget are both on the 26.04.1 ISO. `~/.local/bin` is on PATH only if it exists at login, so not in the session in which Bezel creates it | F7 |

## F1. The rig

Built with `debootstrap` from `https://archive.ubuntu.com/ubuntu` (pockets resolute, -updates, -security; signatures checked against `ubuntu-archive-keyring.gpg`), no recommended packages, 2.3 GB. Full version list: `results/versions.txt`. Breeze, knighttime and plasma-integration are 6.6.5, kde-gtk-config 6.6.4: Ubuntu updates packages one by one, so "Plasma 6.6.7" on Kubuntu is a mix.

Observed `supportInformation`: `Compositing is active`, `Compositing Type: QPainter`, loaded effects `outputlocator zoom screenedge highlightwindow kscreen`. Source: `VirtualBackend::supportedCompositors()` and `X11WindowedBackend::supportedCompositors()` still offer QPainter in 6.6.

Pictures: KWin's own ScreenShot2 interface answers "Screenshot got cancelled" under QPainter (it needs an EGL backend, source `plugins/screenshot/screenshot.cpp`). `lab/plasma66/session66.sh` with `XVFB=1` runs KWin as a window in Xvfb with `-fbdir`; `shot66.sh` converts the frame buffer file.

Traps:
- `rig.sh` sets a PATH without `/usr/sbin`; apt needs it (`apt66.sh`).
- KWin's private Qt platform plug-in refuses to load when the executable is renamed: the path must end in `kwin_wayland`.
- The QML runtime is `/usr/bin/qml6`, not `/usr/lib/qt6/bin/qml`.
- Ubuntu 26.04 uses the Rust coreutils and mawk. The ledger functions and test scripts ran unchanged.

Verdict: a complete second test target exists, and it can take pictures that the 6.8 rig could not at the time of `10-lab-notes.md`.

## F2. Applying, pairing, ledger

Commands: the existing scripts `lab/v2/x1-accent.sh`, `x2-pair.sh`, `x4-ledger.sh`, `x5-update.sh` (offscreen), `x23-live.sh`, `x1-live.sh`, `x5-live.sh` (session with kded6), `lab/e2/run-e2.sh kpackagetool`, run unmodified, then `diff` against the stored 6.8.4 results.

Differences found (everything else was identical apart from times and bus names):

| Topic | 6.6.7 | 6.8.4 |
|---|---|---|
| Fonts in `contents/defaults` | none of `font fixed smallestReadableFont toolBarFont menuFont activeFont` written | written |
| `ColorSchemeHash` after an apply | absent; written at the next login (observed in `f6-relogin.txt`). The login code compares the hash and sets the colours again once (source `startkde/startplasma.cpp`) | written by the apply |
| `[Colors:Header][Inactive] BackgroundNormal`, file says 255,0,255 | 255,0,255 | 32,35,38 (the Window colour) |
| `kreadconfig6` options | `--default --type` | also `--dump --dump-defaults --include-globals` |
| Cache files | `plasma_theme_<style>.kcache` (16 MB) and `ksvg-elements` | neither seen in the same run (`x5-live`) |
| Extra files | `Trolltech.conf`, `gtkrc`, `gtkrc-2.0` | none |
| Dark Mode switch | no `DarkModeControl` in powerdevil | present |

inotify showed two `MODIFY` events per apply instead of one; the code is the same in both versions (one truncate, one write), so this is probably event merging [inferred]. It is one more reason for `PathChanged=` and against `PathModified=` in the path unit: the first `MODIFY` is an empty file.

Verdict: same as 6.8.4 for everything the design relies on, except the wallpaper route below.

### Default wallpaper named by the Plasma Style

Fixtures: `mkfix66.sh` (flat test colours: F66Wall light = yellow, dark = purple). The real image plug-in was asked with an empty source (`f2-default.sh`, same script on both versions):

| How the default is declared | 6.6.7 | 6.8.4 |
|---|---|---|
| style plasmarc `defaultWallpaperTheme=F66Wall` | **Next** | F66Wall |
| same + symlink `~/.local/share/F66Wall -> wallpapers/F66Wall` | F66Wall | F66Wall |
| style plasmarc `wallpapers/F66Wall` | F66Wall | Next |
| style plasmarc with an absolute path | F66Wall | Next |
| Global Theme `[Wallpaper] Image=F66Wall` | F66Wall | F66Wall |
| Global Theme `[Wallpaper] Image=F66Wall#dark` | Next | Next |

Cause [source]: 6.6 and 6.7 hand the bare name to `package.setPath(theme.defaultWallpaperTheme())` (`libkworkspace/defaultwallpaper.cpp`), and the wallpaper package type has no default root there, so it looks in `~/.local/share/F66Wall`. 6.8 looks in `wallpapers/`. Kubuntu's own styles use the bare form, so that line has no effect for them either.

Second problem, on **both** versions (`default-live.sh`, one long-running process, themes switched from outside; symlink in place, so only the live behaviour is tested):

```
style only: start Breeze, switch to test dark, then light      Next | Next | Next
style only: start test dark, switch to Breeze, then test light F66Wall | Next | F66Wall
Global Theme names F66User: start Breeze, dark, light          Next | F66User | F66User
```

Cause [source]: `ThemePrivate::processWallpaperSettings()` (`libplasma/src/plasma/private/theme_p.cpp:298-316`) returns early once it holds a name other than "default". Stock Breeze's style already says `Next`, so the first theme change in any normal session is ignored until plasmashell restarts. Seen on screen in a real Kubuntu session (`f6-sticky.txt`): refreshed after apply = Next, after `plasmashell --replace` = F66Wall. The same cause and result were found independently on 6.8.4 in `D-visual-rig.md` (Route A).

Third, smaller: plasmashell keeps the parsed `contents/defaults` of a theme in memory. In `f6-sticky.txt` a `[Wallpaper]` group added to a theme whose file had been read earlier was not seen in the same process.

Refresh actions (`f2-wallpaper2.sh`, colour read from the screen; each tried while the desktop was stale):

| Action | Refreshed? |
|---|---|
| theme change alone | no (but light/dark inside the **same** package follows at once) |
| `desktop.reloadConfig()` | no |
| `wallpaperPlugin` to `org.kde.color` and back, one script | no, when `Image=` was present but empty |
| the same in two scripts, 1 s apart | not tested while stale here; works on 6.8.4 according to `D-visual-rig.md` |
| `writeConfig("Image", X); writeConfig("Image", "")` in one script | **yes** |
| `plasmashell --replace` | yes |

The working action leaves an empty `Image=` line in the applets file, which Plasma treats as "default".

Verdict: point 3 of the design does not stand. On 6.6 it never works; on 6.8 it works only from the next plasmashell start.

## F3. Scripting

`f3-scripting.sh`, `evaluateScript` on the stock panel. All of `floating height lengthMode minimumLength maximumLength alignment opacity hiding` read back as set and are visible in the pictures (`shots/f3-panel-scripting-and-minimal-style.jpg`: stock; custom 900 px, left, opaque, not floating; fit, centred, translucent, floating; after `--resetLayout`).

```
in p: false, typeof: undefined
after =true: true typeof boolean        <- only an expando on this JavaScript object
script went on
read back in a new script: undefined
```
- Setting `floatingApplets` also works without error in strict mode and in a theme's layout script; the widgets added after that line are created.
- Writing `[PlasmaViews][Panel N] floatingApplets=1` by hand is ignored but stays in the file. After an upgrade to 6.7 it would take effect [inferred].
- `applicationVersion` is `6.6.7`: usable for version checks inside scripts.
- `~/.config/plasmashellrc` still held the old values 2 s after a script changed the panel. A ledger must read panel values through the script, not from the file.
- A style without `[AdaptiveTransparency] enabled=true` makes new panels report `opacity=translucent`.

Verdict: same as 6.8.4; guard `floatingApplets` with `if (panel.floatingApplets !== undefined)`.

## F4. Wallpaper selection

`f4-picks.sh` (real `MediaProxy`), run on both versions: the output files are identical. 6.6 appends `?<time>` to picture URLs, 6.8.4 does not. In dark mode the dark set is searched on its own, for example 2560x1600 takes `images_dark/2880x1920.png` when no 16:10 dark file exists.

Verdict: identical; one wallpaper package serves both versions.

## F5. Style cache

`f5-stylecache.sh`, `f5-samedate.sh`, `f5-restart.sh`: the panel SVG gets a new colour per step, the panel colour is read from the screen.

| Action after replacing the file | date of the new file differs | date identical |
|---|---|---|
| nothing (6 s) | old picture | not tested |
| `plasma-apply-lookandfeel -a ID --keep-auto` | **new** | old picture |
| `plasma-apply-desktoptheme default`, then back | new | **new** |
| plasmashell restarted | new | new (4 of 4, every style file dated 2026-06-01) |
| touch the SVG, then re-apply the Global Theme | | new |

`plasma-apply-desktoptheme <same name>` answers "already set". Deleting the cache or raising the version in `metadata.json` was never necessary. Limits: one element (panel background), one process, one resolution.

Verdict: not a practical problem. Copy files with current dates (`cp` without `-p`, or `touch`), then re-apply the Global Theme.

## F6. Kubuntu's defaults

Packages: `kubuntu-settings-desktop 1:26.04.13`, `kubuntu-wallpapers 26.04.3`, installed in a copy of the rig. First login: `/etc/skel` copied to a fresh home, `bash --login`, real `startplasma-wayland` in Xvfb (`f6-firstlogin.sh`, `f6-collect.sh`). No systemd user session, no SDDM.

Mechanism: `/etc/xdg/plasma-workspace/env/env.sh` sets, if unset, `XDG_CONFIG_DIRS=/etc/xdg:/usr/share/kubuntu-default-settings/kf5-settings`; Plasma puts `~/.config/kdedefaults` in front (observed in plasmashell's environment). That last directory holds:

| File | Settings that matter for Bezel |
|---|---|
| `kdeglobals` | `LookAndFeelPackage=org.kubuntu.desktop`, `DefaultLightLookAndFeel=org.kubuntulight.desktop`, `DefaultDarkLookAndFeel=org.kubuntudark.desktop`, `AutomaticLookAndFeel=false`, `SingleClick=false`, `contrast=4`, `frameContrast=0.2` |
| `kwinrc` | `[Plugins]` overview, translucency and wobbly windows **on**; `[Effect-translucency] MoveResize=75` |
| `breezerc` | `[Windeco] DrawTitleBarSeparator=false` |
| `kcminputrc` | `cursorSize=30` |
| `kscreenlockerrc` | lock screen picture explicit: `file:///usr/share/wallpapers/Kubuntu/#day-night` |
| `ksplashrc` | `Engine=none`, `Theme=none`; overridden by the theme's `Engine=KSplashQML` in `kdedefaults` |
| `konsolerc` | `DefaultProfile=kubuntu.profile` |

After the first login:
- `kdedefaults/package` = `org.kubuntu.desktop`; Plasma Style `kubuntu` (own dark `colors` file, so a dark panel on a light desktop); BreezeLight, breeze icons.
- The user's `kdeglobals` holds colours, `[WM]` and `ColorSchemeHash`, and **none** of `LookAndFeelPackage`, `Default…LookAndFeel`, `AccentColor`.
- Panel: bottom, height 54, **not floating**, fill, adaptive, `[kickoff, pager, icontasks, marginsseparator, systemtray, digitalclock, showdesktop]`.
- Desktop: `DynamicMode=1`, `Image=file:///usr/share/wallpapers/Kubuntu#day-night`. The light and dark variants write `file:///usr/share/wallpapers/Kubuntu` with `DynamicMode=0` (source: their layout scripts).
- Picture: `shots/f6-kubuntu-first-login.jpg`.

Applying and removing a third-party theme there (`f6-switch.sh`):

| Step | Result |
|---|---|
| test theme applied | panel and colours change, **Kubuntu's wallpaper stays** |
| pair keys written to the user file | effective pair = test themes |
| pair keys deleted with lower layers hidden | effective pair = Kubuntu's pair again: the ledger rule is right |
| `plasma-apply-lookandfeel -a org.kubuntu.desktop` | theme back, `LookAndFeelPackage=org.kubuntu.desktop` now explicit in the user file (was absent) |
| `-a org.kde.breeze.desktop` | stored explicitly on Kubuntu (on a stock system this key is removed) |
| original `Image` value written back | Kubuntu's wallpaper back |
| second login with the test theme active | theme, colours and package file persist (the pair keys had been deleted before) |

Verdict: the ledger approach works; two assumptions (empty `Image`, no registered pair) do not hold on Kubuntu.

## F7. Tools on a default Kubuntu 26.04 desktop

- Manifest of `kubuntu-26.04.1-desktop-amd64` (from cdimage.ubuntu.com; `SHA256SUMS` signature good, but it covers only the ISO, not the manifest): `curl 8.18.0`, `wget 1.25.0`, `git`, `jq`, `rsync`, `unzip`, `python3 3.14`, `python3-gi`, `kpackagetool6`, `libkf6config-bin` (kreadconfig6, kwriteconfig6), `qdbus-qt6`, `libglib2.0-bin`, `libnotify-bin`, `konsole 25.12.3`, `plasma-welcome` are present. `inotify-tools`, `flatpak`, `plasma-sdk` are not.
- curl is a direct *Recommends* of `kubuntu-desktop 1.496`; `apt-get install -s --install-recommends kubuntu-desktop` pulls in curl, wget, git and jq. An installation without recommended packages has none of them guaranteed.
- `libkf6config-bin` and `qdbus-qt6` are hard dependencies of `plasma-workspace`: always there.
- The installer's "minimal" option removes applications (LibreOffice, KDE Connect, vim, snapd, ...), not curl or wget (source: calamares `pkgselect_context.conf`; that the following `autoremove` spares them is inferred).
- PATH: `/etc/skel/.profile` adds `~/.local/bin` only `if [ -d ... ]`. Observed: absent from plasmashell's PATH at the first login, present at the next login after creating the directory. This used a bash login shell, as SDDM does for bash users [inferred for SDDM].

Verdict: `curl | bash` works on a default Kubuntu. The installer must print or use the full path `~/.local/bin/bezel` in the first session.

## What this changes in the design

1. **Name the wallpaper in the Global Theme, not in the Plasma Style.** Use `[Wallpaper] Image=` in `contents/defaults`. The style route never works on 6.6/6.7 and never works live on any version. It may stay as a fallback, but then needs the symlink on 6.6/6.7.
2. **Protect against deletion another way:** give each variant its own wallpaper package name, as real copies, each with `images` and `images_dark`. Do not use a symlink between them: removal runs `QDir::removeRecursively()` on the resolved path and would probably empty the shared target [inferred, not run].
3. **The sync must refresh the default wallpaper** with the "write a value, then write empty" script after every change into or out of Bezel. `reloadConfig()` is not enough.
4. **"Not chosen by the user" needs a wider test than "Image is empty".** Treat values under `/usr/share/wallpapers/` (with or without `file://`, trailing slash or `#fragment`) as vendor defaults, record the exact string together with `DynamicMode`, and put both back.
5. **Uninstall returns to the recorded theme id, not to Breeze,** read from `kdedefaults/package` before the first apply. Afterwards delete the user-layer `LookAndFeelPackage` if it was absent in the baseline.
6. **Baseline reads must separate user layer and effective value.** Kubuntu's pair, effects, `breezerc` and cursor size live in a lower layer. Extras such as `[Plugins]` effects override a vendor choice there, not a user choice.
7. **The path unit's environment needs the session's `XDG_CONFIG_DIRS`**, otherwise effective values on Kubuntu read as absent [inferred; check under systemd].
8. **Keep fonts out of the Global Themes:** they would apply on 6.8.4 and not on 6.6.
9. **Write the same colours in `[Colors:Header][Inactive]` and `[Colors:Window]`**, so that 6.6 and 6.8 look alike.
10. **Guard `floatingApplets`** in scripts, and do not write the key by hand on 6.6.
11. **Updates:** install files with current dates, re-apply the Global Theme; no cache deletion, no version trick.
12. **Documentation:** the Dark Mode switch of the system tray exists from 6.7; on 6.6 describe the Quick Settings page and the automatic mode only.

The product code that appeared in the repository during these tests (`bin/bezel`, read only, not run here) still ships `defaultWallpaperTheme=Bezel` in both styles, but sets the desktop's `Image` explicitly and treats `/usr/...` values as vendor defaults. That avoids items 1 and 4 for existing desktops. On 6.6 and 6.7 a desktop that is added later (new monitor or activity) would still get "Next" [inferred].

## How to rebuild this rig

Debian or Ubuntu host, root, about 3 GB (6 GB with the Kubuntu copy), 5 minutes:

```sh
export LAB66=/var/tmp/lab66; mkdir -p "$LAB66"
cd research/lab/plasma66
./00-build-rig66.sh                      # behind a TLS proxy: EXTRA_CA=/path/ca.crt HTTPS_PROXY=... ./00-build-rig66.sh
. ./env.sh                               # sets LAB, RIG_ROOT, RIG_SHARE and $RIG
$RIG /bin/bash -c 'mkdir -p /lab/homes /lab/sessions /lab/v2; /repo/v2/mkfix.sh /lab/v2/fix; /repo/plasma66/mkfix66.sh /lab/f66'
$RIG dbus-run-session -- /repo/plasma66/f2-default.sh                                   # offscreen test
$RIG /usr/bin/env FRESH=1 KDED=1 XVFB=1 PRE=/repo/plasma66/pre66.sh \
     /repo/plasma66/session66.sh demo 1920x1200 /repo/plasma66/f3-scripting.sh          # live session with pictures
./01-kubuntu-copy.sh && . ./kubuntu-env.sh
$RIG /repo/plasma66/f6-firstlogin.sh kub1 /repo/plasma66/f6-collect.sh                  # Kubuntu first login
```

`00-build-rig66.sh` ran end to end once; `python3 python3-gi systemsettings xvfb konsole` were installed afterwards and then added to its package list. `01-kubuntu-copy.sh` was assembled from commands run one by one and then run once over the existing copy. For the 6.8.4 comparison run `f2-default.sh`, `default-live.sh` and `f4-picks.sh` in the Arch rig after copying `/lab/f66` and `/lab/v2` into its share.

## Still open

- OpenGL on 6.6 (blur, contrast, rounded corners, animations): this rig has QPainter only.
- systemd on 6.6: path unit, `XDG_CONFIG_DIRS` of user services, a login across a schedule boundary.
- Deleting a Global Theme from System Settings on 6.6, by clicking; the code was read only.
- 6.7: the wallpaper verdict rests on source only.
- Whether re-applying the Global Theme also refreshes changed style pictures on 6.8 (it does on 6.6).
- First login through SDDM from the real ISO, including `plasma-welcome` and installer choices.
- openSUSE Leap 16.1 and NixOS 26.05 ship Plasma 6.6 with other defaults; not tested here.
