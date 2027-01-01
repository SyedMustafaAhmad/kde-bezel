# D. Visual rig: making Plasma 6.8 render headless, and what it looks like

Verified against: Plasma 6.8.4 (Frameworks 6.33, Qt 6.12) · Tested: 2027-01-01

Status: IN PROGRESS. Scripts and pictures: `research/lab/visual/`. Scratch copy of the rig: `/tmp/claude-0/s/451550809136/scratchpad/visual/lab/root.x86_64`.

## Verdicts

@@VERDICTS@@

## D1. Compositing without a GPU, DRM or udmabuf

Observed. `research/lab/visual/fake-udmabuf.c` is a 90-line preload library: opening `/dev/udmabuf` returns `/dev/null`, `UDMABUF_CREATE` returns a duplicate of the memfd, `DMA_BUF_IOCTL_SYNC` succeeds. With it:

```
$ LD_PRELOAD=/lab/bin/fake-udmabuf.so kwin_wayland --virtual --width 2256 --height 1504 ...
$ qdbus6 org.kde.KWin /KWin supportInformation
Compositing is active / Compositing Type: OpenGL ES
OpenGL renderer string: llvmpipe (LLVM 23.1.7, 256 bits)
```

`plasmashell` and applications draw through llvmpipe and wl_shm with all QML effects; no software Qt Quick backend is needed. Spectacle's background mode returns a full desktop PNG in about a second. A run with one screenshot takes 20 to 25 s, the six-step shell tour 45 s.

Traps, each of which cost a run:

| Trap | Fix |
|---|---|
| `kwin_wayland` carries the file capability `cap_sys_nice=ep`; the loader ignores `LD_PRELOAD` for such binaries and KWin still says "Found no render device!" | `setcap -r /usr/bin/kwin_wayland` in the rig copy (again after every kwin package update) |
| KWin leaves **blur** off on software rendering (`BlurEffect::enabledByDefault()`, kwin/src/plugins/blur/blur.cpp:411-416), so panels look translucent but unblurred and text shines through | `[Plugins] blurEnabled=true` in the lowest config layer (`rigconf/kwinrc`, appended to `XDG_CONFIG_DIRS`), so that a fixture can still turn it off |
| fade, scale and slide animations are off on software rendering | `ANIM=1` sets `KWIN_EFFECTS_FORCE_ANIMATIONS=1`; not needed for stills |
| Konsole prints "Could not find ''" | `SHELL=/bin/bash` in the session |

The command:

```
LAB=... research/lab/visual/shoot.sh --name demo --fixture DIR --size 2256x1504 --scale 1.5 --theme LOOKANDFEEL_ID --scene SCRIPT --out DIR
```

`--fixture` is a directory copied over an empty home, the theme is applied before the session starts, the scene script sources `lib.sh` (`shot`, `fi_` for mouse and keyboard through KWin's fake-input protocol, `ps_eval` for Plasma scripting, `win_place`, `win_activate`, `app`). `scene-desktop.sh`, `scene-windows.sh` and `scene-tour.sh` (launcher, calendar, context menu, notification, on-screen display, tooltip) are ready to use; `scene-repl.sh` with `do.sh` keeps a session open and runs commands in it one at a time, which is the comfortable way to draw and check a theme.

Verdict: solved by route 1; no virtual machine needed.

## D2. Stock baselines

`scene-windows.sh` with `org.kde.breezedark.desktop` / `org.kde.breeze.desktop` at 2880x1920@2, 2256x1504@1.6 and @1.5, 1920x1200@1.5, 2560x1600@1.5, 3440x1440@1: all render correctly, text and icons sharp at the fractional scales. Kept: `baseline-breeze-dark-2880x1920-scale2.jpg`, `baseline-breeze-light-2256x1504-scale1.5.jpg`, `baseline-breeze-dark-3440x1440-scale1.jpg`.

Seen in them:
- At 1920x1200@1.5 (1280x800 logical) three ordinary windows already overlap heavily; a taller panel costs real space there.
- On 3440x1440 the stock panel runs the full width with everything at the two ends.
- Konsole keeps its dark terminal under Breeze Light (its built-in profile does not follow the scheme), so a light screenshot always contains a dark terminal unless a profile is shipped.
- The rig has no network, audio, Bluetooth or battery widgets, so the tray shows only the arrow.

## D3. System Settings, Global Theme page

Fixture: two test themes with their own `preview.png` (`mkfix.py`). Pictures: `kcm-global-theme-apply-dialog.jpg`, `kcm-global-theme-dark-mode-at-night.jpg`.

Observed, labels word for word:

1. Page title "Global Theme", toolbar: toggle "Switch to Dark Mode at Night", "Save Current Theme…", "Get New…"; footer "Help", "Defaults". Direct start: `systemsettings kcm_lookandfeel`. Sidebar siblings: Colors, Application Style, Plasma Style, Window Decorations, Icons, Pointers, System Sounds, Splash Screen, Boot Splash Screen.
2. Third-party themes appear after the three Breeze ones with their own preview and name.
3. **A single click on a tile opens the dialog at once.** Title "Apply NAME?", text "The following will be applied by this Global Theme:", ticked "Appearance settings", unticked "Desktop and window layout", buttons "Choose what to apply…", "Apply", "Cancel".
4. "Choose what to apply…" shows "Layout settings: [ ] Desktop layout" and "Appearance settings: [x] Colors [x] Application Style [x] Icons [x] Plasma Style [x] Splash Screen", and the button becomes "Show fewer options…". The layout and splash boxes are offered although the test theme has neither.
5. After "Apply" the change is live within seconds: colours, panel, icons. The dialog closes and no page-level Apply is needed.
6. Switching "Switch to Dark Mode at Night" on replaces the grid with "The chosen light Global Theme will be used during the day, and the dark one will be used at night.", a button "Configure Day/Night Cycle…", two tiles "Light" and "Dark" and "[x] Wait until idleness before switching: 5 seconds". Here the page-level "Apply" **is** needed. With the pair registered beforehand both tiles were already the test themes.

Click path for the README: System Settings > Global Theme > click the tile > leave "Appearance settings" ticked and "Desktop and window layout" unticked > Apply.

Verdict: works as the design assumes; registering the pair pre-fills the day/night page.

## D5. Default wallpaper: which route, and how to refresh it live

Fixtures: `mkfix.py`; script: `scene-wallpaper-live.sh`; results: `results-wallpaper-live.txt`. The two test variants have clearly different wallpapers (dark purple `40,0,60`, light yellow `255,250,180`), so one pixel tells which one is on screen. The desktop's `Image` was never set.

**Route A: wallpaper named only in the Plasma Style's `plasmarc`** (the design under test)

| Situation | Screen shows |
|---|---|
| fresh session, test theme already active (dark / light) | the test wallpaper, correct variant |
| session started on Breeze Dark, test theme applied live | Breeze's wallpaper |
| ... then wallpaper plugin switched away and back | still Breeze's |
| ... then `Image` rewritten as empty | still Breeze's |
| ... then `plasmashell` restarted | the test wallpaper |

Cause [source]: `ThemePrivate::processWallpaperSettings()` (libplasma/src/plasma/private/theme_p.cpp:298-302) returns early once a non-default name has been read, so a running process keeps the first Plasma Style wallpaper it ever saw. It can only be refreshed by restarting plasmashell.

**Route B: each Global Theme names a wallpaper in `[Wallpaper] Image`**

| Situation | Screen shows |
|---|---|
| test theme applied live, nothing else | old wallpaper |
| ... then plugin switched away and back (two `evaluateScript` calls) | the test wallpaper, `Image` still absent from the config |
| ... or `Image` set to a dummy value and back to empty (one call is enough) | the test wallpaper, config now has an empty `Image=` line |
| light/dark switch between the two variants afterwards | follows by itself within 5 s, no action needed (both packages have `images/` and `images_dark/`) |
| Breeze applied, nothing else | the test wallpaper stays |
| ... then the same refresh | Breeze's wallpaper is back |

Both assignments of `wallpaperPlugin` in **one** script do nothing: the setter is only executed when the script object is destroyed (plasma-workspace/shell/scripting/containment.cpp:50-63, 93-96), so the second value wins and equals the current one.

The refresh used:

```js
// only for desktops whose Image is unset; does not store a picture
for (const d of desktops()) { if (d.wallpaperPlugin != "org.kde.image") continue;
  d.currentConfigGroup = ["Wallpaper","org.kde.image","General"];
  if (d.readConfig("Image", "") == "") { d.writeConfig("Image", "file:///x"); d.writeConfig("Image", ""); } }
```

(The `readConfig` guard was added for the write-up and not run; the two `writeConfig` lines were.) A screenshot taken straight after showed the new wallpaper, no blank frame was caught. The plugin switch shows a plain colour for about 0.3 s.

**Shared art without the deletion hazard.** Each variant names its own package (`VisTestWallDark`, `VisTestWallLight`) whose files are symbolic links into a third package that no theme names. Plasma follows both kinds of link (link to the `contents` directory, or one link per file). Deleting "VisTest Light" in System Settings while "VisTest Dark" was active removed its Global Theme, colour scheme, Plasma Style and its link package; the shared art and the dark variant stayed intact (tested with per-file links). The delete dialog reads "Delete Permanently / Do you really want to permanently delete this theme?" with "Delete Permanently" and "Cancel"; it does not mention the extra removals. The bin button of the active theme is greyed out.

**Lock screen.** `kscreenlocker_greet --testing` showed the theme's default wallpaper in both variants without any setting of its own. Its clock is always white with a faint shadow: on the light test wallpaper it was hard to read.

Verdict: design point 3 fails for live switching as written; use route B with per-variant link packages, and keep the `plasmarc` entry only as a second fallback. Design point 4 is solved by the script above.

## D4. A minimal Plasma Style, then file by file

Generator: `stylegen.py` (nine-patch frames written from parameters; radius 12, outline 2, outline colour `ColorScheme-Highlight`, fill opacity 0.85, `solid/` twins at 1.0). Wallpaper: hard diagonal stripes (`stripes.py`), which make missing blur and a misplaced blur mask obvious. Scenes: `scene-style.sh` (surfaces and panel states), `scene-rank.sh` (small controls). Scales 1.5, 1.6, 2.

### The four backgrounds

Observed with only `widgets/panel-background`, `dialogs/background`, `widgets/background`, `widgets/tooltip` and their `solid/` twins:

| Surface | Result |
|---|---|
| panel floating / docked | own shape; docked keeps only the outline on the screen side, corners square |
| panel opacity adaptive / translucent | translucent file, blurred behind |
| panel opacity opaque | `solid/` file, no wallpaper tint |
| launcher, calendar, tray popup, notification, KRunner, on-screen display | all from `dialogs/background`; consistent at once |
| tooltip | own shape |
| desktop widgets | own shape but **never blurred**: the stripes shine through at 0.85. Give `widgets/background` a much higher opacity than the dialogs |
| desktop context menu | **unchanged**: it is drawn by the Breeze application style, 5 px corners, no outline of ours |
| blur effect off | panel readable but the wallpaper pattern runs through it; 0.85 is about the lowest usable opacity without blur |

Where Breeze still shows with four files: every highlight and selection (4 px corners), the task buttons (square tiles with a top line), tab underline, text fields, buttons, sliders, switches, scroll bars, checkboxes, menus.

**Outline evenness** (pixels read out with `outline.py`; picture `style-outline-corners-zoom-8x.png`):

| Scale | 2 px outline on screen | Judgement |
|---|---|---|
| 1.5 | exactly 3 full pixels on all four sides | perfect |
| 1.6 | 2 full pixels + 1 nearly full + 1 faint on the inner side; same on all sides | soft inner edge, not noticeable at normal distance |
| 2 | exactly 4 full pixels | perfect |

A 1 px outline would be 1.5 or 1.6 pixels wide and therefore always blurred [inferred]; 2 px is the right width for 1.5.

**Blur mask**: aligned with the 12 px corners when the `mask-*` pieces have the same radius. The blur region is made of whole pixels, so a faint staircase of at most one pixel can be seen outside the curve at 8x magnification, and at 1.6 a one-pixel fringe along the bottom edge. Not visible at 1x.

**Colour classes.** `ColorScheme-Highlight` is the scheme's *Selection background*; `ColorScheme-ButtonFocus` is *DecorationFocus* of the button set. Breeze mixes them: view items, tabs, tasks, check marks and the busy ring use ButtonFocus, buttons, sliders and switches use Highlight. In the test scheme only DecorationFocus was changed and the shell came out half magenta, half blue. **The colour scheme must give Selection background and the Decoration colours the same accent, or the shell looks broken even with stock Breeze files.**

**Margins trap.** Without `PREFIX-hint-*-margin` elements the content margin equals the corner size. The first `widgets/tasks` test had 8 px corners and hints only on `normal-`; the task icons shrank from 32 to about 22 logical pixels. Every prefix (also `south-`, `north-`, `west-`, `east-`) needs its hints.
