# D. Visual rig: making Plasma 6.8 render headless, and what it looks like

Verified against: Plasma 6.8.4 (Frameworks 6.33, Qt 6.12) · Tested: 2027-01-01

Status: complete; open points at the end. Scripts and pictures: `research/lab/visual/`. All fixtures are crude test material (`org.example.vistest.*`), not part of the theme.

## Verdicts

| id | question | answer | evidence |
|---|---|---|---|
| D1 | Can `kwin_wayland --virtual` composite without DRM and udmabuf? | **Yes.** A small preload library is enough; OpenGL through llvmpipe, blur works, a desktop PNG in about one second | section D1, `fake-udmabuf.c`, `shoot.sh` |
| D2 | Do the stock desktops render at the Framework resolutions and scales? | Yes, all six combinations | `baseline-*.jpg` |
| D3a | How does choosing a theme in System Settings go? | One click on the tile opens the dialog; "Appearance settings" ticked, "Desktop and window layout" unticked; Apply; live in seconds | `kcm-global-theme-apply-dialog.jpg` |
| D3b | Does the registered pair show up under "Switch to Dark Mode at Night"? | Yes, both tiles are pre-filled; this page needs its own Apply | `kcm-global-theme-dark-mode-at-night.jpg` |
| D4a | Do four backgrounds change the whole shell outline? | Yes: panel, launcher, calendar, tray, notification, OSD, KRunner, tooltip, widgets. Not the desktop context menu (application style) | section D4 |
| D4b | Is the blur mask aligned with 12 px corners? | Yes, within one physical pixel | `style-outline-corners-zoom-8x.png` |
| D4c | Is a 2 px outline even at fractional scales? | 1.5 and 2: pixel-exact. 1.6: soft inner edge, same on all sides | pixel rows in section D4 |
| D4d | Are desktop widgets blurred? | **No**, never; they need a nearly opaque background | section D4 |
| D4e | Which extra files matter most? | plasmoidheading, button, viewitem, tasks, tabbar, then lineedit, line, slider/scrollbar; listitem is practically invisible | table in section D4 |
| D5a | Fresh session, wallpaper only in the Plasma Style's `plasmarc`: shown, right variant? | Yes / yes | `results-wallpaper-live.txt` |
| D5b | Does that route work when the theme is applied in a running session? | **No.** No refresh trick helps; only a restart of plasmashell | same |
| D5c | And with `[Wallpaper] Image` in the Global Theme? | Yes, after one harmless script call; no picture is stored; leaving works the same way | same |
| D5d | Live light/dark switch | Follows by itself, when the package has `images/` and `images_dark/` | same |
| D5e | Lock screen | Shows the theme default in both variants without a setting | section D5 |
| D6a | Is a native-size PNG pixel-exact? | At 1, 1.6 and 2 yes on every panel. At 1.5 yes on 1920x1200 and 2880x1920, **no** on 2256x1504 and 2560x1600 | section D6 |
| D6b | Is an SVG wallpaper as sharp as a native image? | Yes, pixel-identical to the scale-1 rendering, except the same small softening on 2256x1504 at 1.5 | section D6 |
| D7 | Can the stock Breeze title bar be made recognisably different by configuration? | Only by **colour**. Everything else reads as "Breeze with a setting changed" | `titlebar-breeze-*.jpg` |
| D8 | Panel 40 or 44? | Both sharp at 1.5 and 1.6. 44 is the better choice: at 40 the two-line clock becomes small, for 6 px | `panel-*` |
| D9 | Can the splash be captured headless? | Yes, `ksplashqml --test ID` covers the whole screen for about two seconds | section D9 |
| D10a | Aurorae v2 SVG decoration | Sharp at 1.5, slightly soft at 1.6; the SVG follows the scheme, the **title text does not** | `aurorae-svg-and-union-radius12.jpg` |
| D10b | Union with a changed corner radius | Works in Dolphin and System Settings and looks usable | same |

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

### Adding single files

Each file was added alone to the four-background style and the same seven scenes were shot again. Numbers: percent of pixels that changed on that surface (`rank.py`; text that moved because a margin changed counts too, which inflates `button`).

| file | tasks | launcher | tray | calendar | notif | krunner | gallery |
|---|---|---|---|---|---|---|---|
| rk-full | 32.9 | 26.0 | 7.7 | 15.8 | 18.8 | 22.2 | 29.3 |
| plasmoidheading | 0.0 | 12.5 | 5.5 | 12.6 | 11.7 | 0.0 | 19.6 |
| button | 0.0 | 6.5 | 1.6 | 3.0 | 7.6 | 17.7 | 12.8 |
| viewitem | 0.0 | 5.6 | 0.0 | 2.3 | 0.0 | 6.6 | 5.9 |
| tabbar | 0.0 | 6.1 | 0.6 | 5.5 | 0.0 | 0.0 | 5.2 |
| tasks | 9.0 | 0.1 | 0.1 | 0.1 | 0.0 | 0.0 | 0.3 |
| line | 0.0 | 2.4 | 0.1 | 0.1 | 0.0 | 0.3 | 0.2 |
| lineedit | 0.0 | 0.4 | 0.1 | 0.1 | 0.0 | 1.1 | 0.7 |
| slider | 0.0 | 0.0 | 0.1 | 0.1 | 0.0 | 0.0 | 1.8 |
| scrollbar | 0.0 | 0.0 | 0.1 | 0.1 | 0.0 | 0.0 | 0.6 |
| listitem | 0.0 | 0.0 | 0.1 | 0.1 | 0.0 | 0.0 | 0.2 |

`rk-full` is all of them together, plus `bar_meter_horizontal`, which was not measured alone. In that run the task icons were too small because of the margins trap above; `stylegen.py` is corrected since. Picture (stock / four files / fifteen files): `style-stock-vs-four-vs-fifteen-files.jpg`.

Judged by eye, effort and risk together:

| Rank | File | Why | Work / risk |
|---|---|---|---|
| 1 | `dialogs/background` + solid | every popup, notification, OSD, KRunner | small / low |
| 2 | `widgets/panel-background` + solid | always on screen | small / low (keep the `thick-` margins) |
| 3 | `widgets/tasks` | the busiest part of the panel; also draws the marker on the open launcher, clock and tray | large (6 states x 5 orientations) / medium: margins hints on every prefix |
| 4 | `widgets/viewitem` | every hover and selection in launcher, calendar, KRunner, lists | small / low |
| 5 | `widgets/plasmoidheading` | header and footer bands: the strongest single change inside popups | medium / medium: its corners must follow the dialog's |
| 6 | `widgets/tabbar` | launcher footer, calendar tabs | small / low |
| 7 | `widgets/button` | notification buttons, tool buttons | large (8 states with hints) / medium: wrong margins shift text |
| 8 | `widgets/lineedit` | search fields of launcher and KRunner | medium / medium: `focusframe-` is drawn outside the field and looked clumsy in the test |
| 9 | `widgets/background` + solid | only for desktop widgets; must be nearly opaque | small / low |
| 10 | `widgets/tooltip` + solid | short-lived but frequent | small / low |
| 11 | `widgets/slider`, `widgets/bar_meter_horizontal` | volume, brightness, OSD | small / low |
| 12 | `widgets/line`, `widgets/scrollbar` | finishing touches | tiny / low |

Skip: `listitem` (no visible use on the seven surfaces). `checkmarks`, `radiobutton`, `switch`, `busywidget` can stay Breeze as long as the two accent colours in the scheme agree.

Verdict: about a dozen small files turn the shell into something recognisably its own; stopping at four leaves Breeze's square task tiles and 4 px highlights next to 12 px popups, which looks unfinished.

## D5. Default wallpaper: which route, and how to refresh it live

Fixtures: `mkpairs.sh`; scripts: `scene-wallpaper-refresh.sh`, `scene-wallpaper-live.sh`; results: `results-wallpaper-live.txt`. The two test variants have clearly different wallpapers (dark purple `40,0,60`, light yellow `255,250,180`), so one pixel tells which one is on screen. The desktop's `Image` was never set.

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

Both assignments of `wallpaperPlugin` in **one** script do nothing: the setter is only executed when the script object is destroyed (plasma-workspace/shell/scripting/containment.cpp:50-63, 93-96), so the second value wins and equals the current one. Confirmed on screen with route B.

The refresh used:

```js
// only for desktops whose Image is unset; does not store a picture
for (const d of desktops()) { if (d.wallpaperPlugin != "org.kde.image") continue;
  d.currentConfigGroup = ["Wallpaper","org.kde.image","General"];
  if (d.readConfig("Image", "") == "") { d.writeConfig("Image", "file:///x"); d.writeConfig("Image", ""); } }
```

Run as written (`scene-wallpaper-refresh.sh`): it brought in the new theme's wallpaper, brought Breeze's back after leaving, and left a picture the user had chosen untouched. A screenshot taken straight after showed the new wallpaper, no blank frame was caught. The plugin switch passes through the plain-colour wallpaper for about 0.3 s [inferred from the script].

**Shared art without the deletion hazard.** Each variant names its own package (`VisTestWallDark`, `VisTestWallLight`) whose files are symbolic links into a third package that no theme names. Plasma follows both kinds of link (link to the `contents` directory, or one link per file). Deleting "VisTest Light" in System Settings while "VisTest Dark" was active removed its Global Theme, colour scheme, Plasma Style and its link package; the shared art and the dark variant stayed intact (tested with per-file links). The delete dialog reads "Delete Permanently / Do you really want to permanently delete this theme?" with "Delete Permanently" and "Cancel"; it does not mention the extra removals. The bin button of the active theme is greyed out.

**Lock screen.** `kscreenlocker_greet --testing` showed the theme's default wallpaper in both variants without any setting of its own. Its clock is always white with a faint shadow: on the light test wallpaper it was hard to read.

Verdict: design point 3 fails for live switching as written; use route B with per-variant link packages, and keep the `plasmarc` entry only as a second fallback. Design point 4 is solved by the script above.

## D6. Wallpaper sharpness

Material: `mkwall.py`. A one-pixel checkerboard loses all contrast (uniform grey) as soon as it is resampled, so the test is binary. Top 90 % of the screenshot compared with the PNG.

Package with **only** the native file (`scene-sharp-one.sh`):

| Panel | 1.25 | 1.5 | 1.6 | 1.75 | 2 |
|---|---|---|---|---|---|
| 1920x1200 | exact | exact | exact | resampled | exact |
| 2256x1504 | exact | **resampled** (logical 1504x1003) | exact | exact | exact |
| 2560x1600 | exact | **resampled** (logical 1707x1067) | exact | resampled | exact |
| 2880x1920 | exact | exact | exact | resampled | exact |

Every failing case has a logical size that is not a whole number (pixels divided by scale), so the shell's window is a fraction of a pixel off [inferred cause]; the reverse does not hold, 2256x1504 at 1.25 and 1.75 is exact. The loss is a blend with the neighbouring pixel: irrelevant for soft art, visible on hairlines. Nothing a theme can fix.

Package with **several sizes** (`scene-sharp.sh`): at 1.5 and 1.6 a 2256x1504 screen did not use its own 2256x1504 file and a 1920x1200 screen not its 1920x1200 file; a larger one was taken and scaled down. This agrees with `lab/v2/results/x6-target.txt`: the wallpaper asks for logical size times 2 (the rounded-up scale) at any fractional scale. So native small files are wasted there; one large file per aspect ratio is the right set.

SVG (`3000x2000.svg`, `5120x2880.svg`; 1 px lines and circles): at 2256x1504, 2880x1920 and 3440x1440 the steepest edge and the number of edge pixels at 1.6 and 2 are identical to scale 1 (for 1.6 also in a fresh session, 0.0 % of pixels different). At 2256x1504 with 1.5 the steepest edge drops from 208 to 185 of 255 and 2.3 % of pixels differ.

Verdict: SVG wallpapers are as sharp as native PNGs on every Framework panel.

## D7. How far the stock title bar goes

Pictures: `titlebar-breeze-variants.jpg` (14 variants on Dolphin), `titlebar-breeze-outline-corner-shadow.jpg` (6 on Konsole). 2256x1504 at 1.5, Breeze Dark.

| Setting | Visible effect |
|---|---|
| `[Colors:Header]` and `[WM]` colours | large: title bar and toolbar become one coloured block |
| `ButtonSize` Large | larger symbols, taller bar; after a live change to Small the buttons sat out of line with the title and the bar became taller (not checked in a fresh session) |
| `TitleAlignment` AlignLeft | noticeable, modern |
| `OutlineCloseButton` | a red disc at all times; loud |
| `ShadowSize`, `ShadowStrength` | barely visible on a dark wallpaper; None looks flat |
| `OutlineEnabled=false` | on a dark desktop the window edge disappears; worse |
| `RoundedCorners=false` | only the two **bottom** corners become square (breezedecoration.cpp:453, 486-489) |
| `frameContrast` 0.6 (default 0.2) | a clear light 1 px rim; also affects separators and fields in applications |
| `DrawBackgroundGradient` | barely visible |
| border size Tiny | adds a rim in the title colour, but Dolphin's toolbar then lost the header colour; avoid |

After one `reloadConfig` signal the outline and `frameContrast` changes appeared only with the next one; send the signal twice, or after a short pause.

Honest judgement: no combination changes the shape; the corner radius, the thin symbols and their spacing stay. With header colours and a left-aligned title it looks deliberate and calm, but anybody who knows Plasma will recognise Breeze.

## D8. Panel

Script `scene-panel.sh`; values read back in every run as set.

| Variant | 1280x800 logical (1920x1200@1.5) | 3440x1440@1 |
|---|---|---|
| stock 46, floating, full width | fine | long empty strip |
| 40 | edges and icons sharp at 1.5 and 1.6; clock text shrinks noticeably | clock small |
| 44 | nearly the same look as 46, clock readable | fine |
| fit, centred, translucent | looks like a dock; its width jumps with every window opened | tiny island, far from the corners |
| custom 80 %, at most 1600 px, centred | wastes the corners on a small screen | the best of all variants here |
| docked, opaque | calm, gives the height of the gap back | fine |
| floating, a window maximised | panel docks itself and turns opaque (`adaptive`) | same |

The floating gap is 8 logical px on all sides at every scale (12 px at 1.5). Restyling an existing panel through `evaluateScript` worked without losing widgets.

## D9. Splash

`scene-splash.sh`: `ksplashqml --test org.example.vistest.splash` showed the QML full screen at 2880x1920@2 and 3440x1440@1. Screenshots one and two seconds after the start contain the splash; after three seconds it is over (the stages run through by themselves), so take the picture early. Works with plasmashell already running.

## D10. Two stronger options

**(a) Aurorae v2 SVG** (`mkdeco.py`, 12 px corners, 2 px outline, three button files). The window gets real 12 px corners and an accent outline that follows focus. At 1.5 the outline is 3 clean pixels; at 1.6 there is one soft pixel inside, and button symbols lose some crispness. `ColorScheme-*` classes in `decoration.svg` and the buttons follow the scheme. The title colour does not: `ActiveTextColor` is a fixed value in the rc file (decorationtheme.cpp:60-61), so white text vanished on the light scheme; light and dark each need their own decoration theme. With no border size set, side borders of about 4 px appeared (the theme's own `BorderLeft=4`). Breeze's merged title bar and toolbar area survives only if the SVG fill uses the header colour; the test used the window background.

**(b) Union** (`widgetStyle=Union`, `unionStyle=vistest`, a copy of the shipped Breeze CSS with `--corner-radius` changed from 5px to 12px). Dolphin (Qt Widgets) and System Settings (Qt Quick) both showed the new radius in fields, selections, buttons and frames, with correct spacing and colours. Flaws seen: toolbar and title bar have slightly different greys, and "Normal text" was invisible in the dark preview card of the Colors page. Stability over time, other applications and popups were not tested.

Verdict: a "stronger look" tier is realistic. Union gives far more for far less work (one variable), but it is hidden and labelled in development in 6.8; Aurorae is stable but needs two variants and loses crispness at 1.6.

## What this changes in the design

1. **Design point 3 (wallpaper only in `plasmarc`) does not work for live switching.** It works at login only. Either name the wallpaper in the Global Theme's `[Wallpaper] Image`, or keep writing an explicit path as `bin/bezel` does today. With the Global Theme route the user's `Image` setting stays empty, nothing has to be taken out on leaving, and the lock screen follows without a key of its own.
2. To keep the deletion hazard away, give each variant its own small wallpaper package made of links to the shared pictures (tested with per-file links).
3. **Refresh action:** set `Image` to a dummy value and back to empty in one `evaluateScript`, only on desktops where it is empty. Assigning `wallpaperPlugin` twice in one script (also present in `bin/bezel`, function `show`) is a no-op; the `Image` write beside it does the work.
4. Light/dark switches between the two variants need no wallpaper action.
5. The colour schemes must set Selection background and DecorationFocus/Hover to the same accent.
6. Outline width 2, not 1; radius 12 is safe for the blur mask; desktop widgets nearly opaque; margins hints on every prefix.
7. Draw at least the first eight files of the ranking; four alone look unfinished.
8. Panel height 44; on ultrawide a centred 1600 px panel; never `fit` with a task manager.
9. Ship SVG wallpapers, or one large PNG per aspect ratio; drop native-size small files.
10. The desktop context menu and all application menus stay Breeze-shaped; say so, or move to Union later.
11. README wording: "click the tile, leave the boxes as they are, press Apply".

## How to rebuild this rig

Linux host with root, `unshare`, `setcap`, `curl`, `zstd`; about 5 GB; no GPU and no kernel modules needed.

```sh
export LAB=/var/tmp/bezel-lab
sudo -E research/lab/rig/00-build-rig.sh           # Arch chroot with Plasma, about 10 minutes
sudo -E research/lab/visual/prepare-rig.sh         # adds tools, compiles the two helpers, takes a test picture
sudo -E research/lab/visual/shoot.sh --name demo --fixture MYHOME --theme ID \
     --size 2256x1504 --scale 1.5 --scene research/lab/visual/scene-tour.sh --out /tmp/demo
```

Test fixtures: `sudo -E research/lab/rig/rig.sh --root /repo/visual/mkpairs.sh` writes them to `$LAB/share/fix/`. `MYHOME` is a directory laid out like a home directory (`.local/share/...`, `.config/...`). Run `prepare-rig.sh` again after every kwin update, because the package brings the capability back. Interactive work: start `shoot.sh --scene scene-repl.sh` in the background, then `echo 'shot now' | do.sh`, and `echo '#quit' | do.sh` to end.

`prepare-rig.sh` and `shoot.sh` were run as written on an existing rig; `00-build-rig.sh` followed by `prepare-rig.sh` from nothing was not.

Limits of the pictures: software rendering (colours and geometry are right, timing is not), no Xwayland, no network, audio or battery widgets.

## Still open

- Real GPU output, and the feel of animations.
- Multi-monitor desktops and several activities: `desktops()` covers the current activity only [inferred].
- Deletion with a link to the whole `contents` directory (per-file links are tested).
- Which of `slider` and `bar_meter_horizontal` draws which bar was not separated.
- Whether the small-button misalignment (D7) survives a fresh login.
- The same visual checks on Plasma 6.6: KWin there may need a different way to render in software.
- Union beyond Dolphin and System Settings.
