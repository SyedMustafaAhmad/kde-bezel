# Framework hardware targets: what the devices demand of a Plasma theme

Verified against: Plasma 6.8 (sources on branch Plasma/6.8, KWin commit d898dcc) · Researched: 2027-01-01

Scope: the displays, graphics, input devices and sensors of Framework computers, and what each of them forces on a desktop theme. Brand and visual language are in `01-framework-brand-and-design.md`; wallpaper packaging mechanics are in `07-wallpapers-and-assets.md`; what a Global Theme may legitimately configure is in `04-global-theme-internals.md` and `05-beyond-theming-configuration.md`.

Evidence tags: [source] read in current source code (paths relative to SRC); [docs] official Framework or KDE documentation or announcement (Framework blog posts are read from the full-text mirror that Framework staff post on community.frame.work); [tested] computed or run here; [community] forum, press review or third party; [unverified] memory or a single weak source.

Access note: frame.work refuses automated clients and that was respected. Framework's own numbers come from the staff-posted blog mirrors on community.frame.work, guides.frame.work, the FrameworkComputer GitHub organisation (repositories `linux-docs`, `Framework-Laptop-12/13/16`), and search-engine result text for frame.work product pages (tagged [docs, search snippet] because the page itself was not read).

## Key takeaways for Bezel

1. **Four laptop panel geometries, three aspect classes.** 13.5" 3:2 at 2256x1504 (201 PPI, glossy and matte versions) and at 2880x1920 (256 PPI, two different panels); 12.2" 16:10 at 1920x1200 (186 PPI, touch and stylus); 16" 16:10 at 2560x1600 (189 PPI). The Framework Desktop and bare mainboards have no panel and meet every external monitor shape. [docs]
2. **Fractional scaling is the normal case, not the exception.** KWin 6.8's automatic scale works out to 160 % on the 2256x1504 panel, 150 % on the Laptop 12 and Laptop 16, and 200 % only on the two 2.8K panels (`kwin/src/outputconfigurationstore.cpp:896-978`; computed, not observed on hardware). Community reports cluster at 125 to 160 % on the non-2.8K panels. Bezel must be designed and reviewed at 150 % and 160 % first. [source][community]
3. **The smallest realistic canvas is 1280x800 logical pixels** (Laptop 12 at 150 %). Every layout, launcher, lock screen and splash must fit it. [tested: arithmetic]
4. **Hairlines do not survive.** One logical pixel is 1.25, 1.5, 1.6 or 1.75 device pixels at the common scales. Breeze's decoration snaps to the device grid (1 px becomes 2 device px at 150 % and above); unsnapped SVG or QML lines go soft. Separate surfaces by fill and spacing, not by 1 px outlines. [source]
5. **Sizes that are multiples of 20 logical px land on whole device pixels at 125, 150, 160, 175 and 200 %.** A 40 px panel is pixel-exact on every Framework default scale; Plasma's default 44 px is not at 160 %. [tested: arithmetic]
6. **A Breeze-style wallpaper set crops the primary target.** With only 16:9, 32:9 and phone masters, Plasma's chooser gives the Laptop 13 a 16:9 image and cuts away 15.6 % of it (10 % on the 16:10 models). One 3:2 master (`5760x3840`) fixes that; six masters (3:2, 16:9, 21:9, 32:9, 9:16, 2:3) keep at least 83 % of the picture on all 31 tested shapes. [source][tested: formula replicated]
7. **Only one panel has rounded corners, and Plasma has no concept of them.** The 2024 2.8K panel (non-Pro) is rounded 3 mm at the top (about 30 device px, 15 logical px at 200 %) and 1 mm at the bottom. No setting or API for a display corner radius exists in Plasma 6.8. The Laptop 13 Pro panel is square. Keep content 6 logical px clear of top corners; floating panels (8 px inset) are already safe. Do not style the theme around the radius. [docs][source]
8. **The Laptop 16 is wide gamut (100 % DCI-P3) and Plasma's default colour profile is "None", which assumes sRGB.** sRGB theme colours, including an orange accent, are therefore shown over-saturated there until the user selects "Built-in" or an ICC profile. All Laptop 13 panels are sRGB; the Laptop 12 covers only about 65 to 69 % of sRGB and dulls saturated colours. A theme cannot and should not set the colour profile. [source][docs][community]
9. **Framework ships no Linux ICC profiles.** A Laptop 16 profile exists inside the Windows driver bundle; Notebookcheck profiles circulate on the forum. Do not redistribute either. [community]
10. **Blur is enabled by default on every Framework GPU** (KWin only disables it for software rendering and very old or embedded GPUs). A KWin developer measured a Framework 13 at about 4.5 W idle and showed that GPU compositing of changing content "often uses a lot of power"; surfaces that are obstructed or touched by an effect cannot be offloaded to display hardware. Small blurred areas (panel, pop-ups) are cheap; large translucent surfaces over moving content are the expensive pattern. No blur-on versus blur-off measurement on Framework hardware exists. [source][docs]
11. **Bezel must stay readable with blur off.** A confirmed KDE bug records themes whose text becomes unreadable when blur is unavailable. Opaque fallbacks are mandatory. [community]
12. **Refresh rates range from 60 to 165 Hz, with VRR on three panels.** KWin's default VRR policy for a new display is "Never". Animation durations are time-based, so they feel the same everywhere but cost two to three times the frames on 120 and 165 Hz panels; keep them short. [source]
13. **Touch matters now.** The Laptop 12 (touch, stylus, tablet hinge) ships from the factory with Fedora KDE Plasma, and the Laptop 13 Pro has a touch panel. Plasma's touch mode (`kwinrc [Input] TabletMode`, default `auto`) enlarges controls and tray icons by itself; nothing in Bezel may depend on hover, and the panel should be at least 40 to 44 logical px for finger use. [source][docs]
14. **Fingerprint works on the lock screen and for sudo, not at login.** Framework's own KDE guide says so, and the login manager source has no fingerprint code. Do not draw fingerprint affordances on the login screen; never remove the lock screen's message area. [docs][source]
15. **Current keyboards carry a Framework gear logo on the Super key.** Pressing it opens the launcher. The gear is a trademark, so Bezel's launcher icon must be an original mark. [community]
16. **Framework's official guides change nothing in Plasma's appearance.** The only KDE guide (Laptop 12, Fedora KDE) covers updates, touchpad, fingerprint and tablet mode and asks the user to pick light or dark at first boot. GNOME guides suggest 200 % plus 0.8 font scaling, which is the GNOME workaround for what Plasma does natively at about 160 %. Bezel must not touch: display scale, fonts DPI, touchpad options, power profiles, adaptive backlight modulation, virtual keyboard choice, colour profile. [docs]
17. **Power profiles are someone else's job.** Plasma talks to the `org.freedesktop.UPower.PowerProfiles` D-Bus interface, served by power-profiles-daemon or by Fedora's tuned-ppd. A theme must not install or configure either. [source][docs]
18. **No Framework panel is an HDR panel.** Plasma exposes an HDR switch on the Laptop 13 Pro anyway and owners who used it turned it off. Ship 8-bit sRGB assets. [community][source]

## 1. Every Framework display

### 1.1 The lineup that matters (as of 2027-01-01)

| Product | Generations (mainboards) | Built-in display | Notes |
|---|---|---|---|
| Framework Laptop 13 | 11th Gen (2021), 12th Gen (2022), 13th Gen and Ryzen 7040 (2023), Core Ultra Series 1 (2024), Ryzen AI 300 (2025) | 13.5" 3:2, one of three panels (rows A, B, C below) | Any display kit fits any generation, so panel and mainboard combine freely. [docs: community.frame.work/t/51758, /t/52395] |
| Framework Laptop Chromebook Edition | 12th Gen (2022) | Row A | ChromeOS product; can run Linux, rare target. [docs: community.frame.work/t/22864] |
| Framework Laptop 13 Pro | Core Ultra Series 3 (announced 2026-04-21, shipping from June 2026); an AMD Ryzen AI 300 variant is named in Framework's Linux guides | Row D | New CNC aluminium chassis, haptic touchpad, touch display. The display kit and mainboard also drop into older Laptop 13 chassis. [docs: community.frame.work/t/81951; linux-docs `framework13/FW-13-Pro-Fedora-all-AMD-Ryzen-AI 300-Series.md`] |
| Framework Laptop 12 | 13th Gen Core i3/i5 (2025), Core Series 3 (announced 2026-08-18, batch 1 October 2026) | Row E (same panel in both generations) | Convertible with 360 degree hinge, touch and stylus. Second generation is sold pre-loaded with Fedora 44 KDE Plasma Desktop. [docs: community.frame.work/t/65009, /t/84179] |
| Framework Laptop 16 | Ryzen 7040 (shipped 2024), Ryzen AI 300 (2025) | Row F or G | Expansion-bay graphics modules: Radeon RX 7700S, GeForce RTX 5070. [docs: community.frame.work/t/31433, /t/74547] |
| Framework Desktop | Ryzen AI Max 300 series (2025); a "400 Series" is named in Framework's Linux guides | none | 4.5 L Mini-ITX desktop; always on external monitors, so every monitor class in section 2 applies. [docs: linux-docs `framework-desktop/Fedora-all.md` line 1: "both 300 and 400 Series"] |
| Mainboards in third-party cases (Cooler Master case and others) | any Laptop 13 mainboard | none | Same situation as the Desktop: external monitors only. [docs: community.frame.work/t/28157] |

### 1.2 Display table

PPI is computed from resolution and diagonal [tested]. "Plasma default scale" is what KWin 6.8 picks for a new, never-configured output (`kwin/src/outputconfigurationstore.cpp:896-978`, laptop target 125 DPI, rounded to 5 % steps, snapped to an integer when within 0.06) [source]; it was computed here from nominal panel dimensions, not read off real hardware, so a panel whose EDID reports a slightly different physical size can land one 5 % step away [tested: arithmetic only].

| Row | Panel (part) | Used in | Size | Resolution | Aspect | PPI | Refresh / VRR | Gamut | Brightness, contrast | HDR | Touch / stylus | Corners | Surface | Plasma default scale | Scale people actually run |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A | Original display, BOE NE135FBM-N41 (glossy) | Laptop 13 11th/12th Gen, Chromebook Edition | 13.5" | 2256x1504 | 3:2 | 201 | 60 Hz fixed, no VRR | 100 % sRGB | >400 nit (RTINGS measured 438), 1500:1 | no | no / no | square | glossy | 160 % | 125 % and 150 % both common; some 100 % |
| B | Matte display, BOE NE135FBM-N41 (matte) | Laptop 13 from 2023; still the base option | 13.5" | 2256x1504 | 3:2 | 201 | 60 Hz fixed, no VRR | 100 % sRGB ("same resolution, color gamut, contrast, and brightness") | >400 nit, 1500:1 | no | no / no | square | matte | 160 % | as row A |
| C | 2.8K display, BOE NE135A1M-NY1 | Laptop 13 option from 2024 | 13.5" | 2880x1920 | 3:2 | 256 | 60 and 120 Hz modes, VRR (range not published; see notes) | 100 % sRGB | 500 nit (RTINGS measured 478), 1500:1 | no | no / no | **rounded: top 3 mm, bottom 1 mm** | matte | 200 % | 200 % (Framework's stated intent), a minority at 150 to 175 % for more space |
| D | Laptop 13 Pro touchscreen 2.8K (fully custom, LTPS backplane) | Laptop 13 Pro; retrofits older Laptop 13 | 13.5" | 2880x1920 | 3:2 | 256 | 30 to 120 Hz VRR | 100 % sRGB, per-unit calibration (Tom's Hardware: 114.3 % sRGB volume, 81 % DCI-P3) | up to 700 nit (600 minimum; Notebookcheck measured close to 800), 1800:1 | not supported, but Plasma shows an HDR toggle (see notes) | in-cell touch / no active stylus (community statement; nothing announced by Framework) | square ("eliminated the rounded corners") | matte anti-glare polariser | 200 % | 200 % |
| E | Laptop 12 touch display | Laptop 12, both generations | 12.2" | 1920x1200 | 16:10 | 186 | 60 Hz, no VRR | narrow: about 65 to 69 % sRGB measured (Tom's Hardware 64.9 %, Short Circuit lab 66.6 %, forum 68 to 69 %) | >400 nit (Tom's Hardware measured 451) | no | 10-point touch / stylus, MPP 2.0 or USI 2.0 selected in BIOS | square | glossy per Tom's Guide's review ("overly glossy"); one spec snippet says matte | 150 % | 125 % and 150 % |
| F | Laptop 16 display, BOE NE160QDM-NZ6 | Laptop 16 (Ryzen 7040) | 16.0" | 2560x1600 | 16:10 | 189 | up to 165 Hz, VRR (FreeSync) | **100 % DCI-P3 (wide gamut)** | 500 nit, 1500:1, 9 ms rise+fall | no | no / no | square | matte | 150 % | 150 % is the norm; 160 % and 125 % reported |
| G | Laptop 16 Display Kit (2nd gen) | Laptop 16 (2025) | 16.0" | 2560x1600 | 16:10 | 189 | up to 165 Hz, VRR, plus NVIDIA G-SYNC when driven by the RTX 5070 module | 100 % DCI-P3 | 500 nit, 1500:1 | no | no / no | square | matte | 150 % | as row F |
| - | Framework Desktop, bare mainboards | - | - | - | - | - | - | - | - | - | - | - | - | per monitor (96 DPI target) | per monitor |

Evidence per row:

- **A, B.** Panel part number and "Original or Matte" sharing one part: FrameworkComputer/Framework-Laptop-13 `Display/README.md` [docs]. Matte "maintains the same resolution, color gamut, contrast, and brightness of the original display": community.frame.work/t/28157 [docs]. "3:2 aspect ratio, 1500:1 contrast, 100% sRGB color gamut": community.frame.work/t/52395 [docs]. Measured 438 cd/m2 (RTINGS, via search snippet of rtings.com/laptop/learn/framework-new-display) [community]. 60 Hz fixed: universally reported, no Framework statement located [community]. Notebookcheck measured 99.4 % sRGB and 69.9 % Display P3 on the 13.5" panel (search snippet) [community].
- **C.** "2880x1920 resolution at 256 PPI ... allows for a streamlined experience in Linux through 2:1 display scaling. The 120 Hz refresh rate with variable refresh rate support, 500 nit brightness, 1500:1 contrast, and anti-glare matte surface ... the corners are rounded (the top corners by 3mm and bottom corners by 1mm). This is because we repurposed and customized a panel that was originally designed for another company": community.frame.work/t/51758 [docs]. The donor design is the Lenovo ThinkBook 13x G4 panel ("100% sRGB, 120Hz"): community.frame.work/t/52395 post 45 [community]. Part number: Framework-Laptop-13 `Display/README.md` [docs]. RTINGS: "Both displays are sRGB panels" [community]. VRR lower bound: not published by Framework; 48 Hz is the figure usually quoted for this class of panel [unverified].
- **D.** "13.5" 3:2 display with 2880x1920 resolution ... 1800:1 contrast, per-unit color calibration, 30-120Hz variable refresh rate, up to 700nit brightness, and a novel anti-glare matte polarizer ... We've also eliminated the rounded corners from the last generation. We used an LTPS backplane ... using in-cell touch technology": community.frame.work/t/81951 [docs]. "700nit typical brightness (600nit minimum), 30-120Hz refresh rate, and 100% sRGB color gamut": frame.work spec text via search snippet [docs, search snippet]. Notebookcheck "almost 800 nits" and "doesn't support HDR" [community]. Tom's Hardware gamut figures [community]. Owners report that Plasma on Fedora offers an HDR switch for this panel, that enabling it looks "too bright and washed out", and one wake-from-sleep glitch with HDR on: community.frame.work/t/84145 [community]. A user measured about 0.5 W lower idle draw at 60 Hz versus 120 Hz and another 0.5 W with VRR on: community.frame.work/t/83435 [community]. Stylus: customers asked in the launch thread and no stylus is sold for it; a community member answered "The F13Pro doesn't have stylus support, just finger touch" (community.frame.work/t/84343, post 2); no staff confirmation either way was found [community].
- **E.** "We also customized the 1920x1200 display to deliver >400 nit brightness along with touch and stylus support": community.frame.work/t/65009 [docs]. Second generation keeps "the touchscreen with stylus support"; owners confirm "Battery and screen are the same": community.frame.work/t/84179 [docs][community]. MPP/USI switch in BIOS and Ilitek touch controller: FrameworkComputer/Framework-Laptop-12 `Display/README.md` [docs]. Gamut measurements: Tom's Hardware, forum thread community.frame.work/t/71025 [community]. Surface finish: a spec-sheet snippet reads "400Nits 60Hz Touch Matte" [docs, search snippet]; contradicted by Tom's Guide's review, which lists the display as overly glossy [community, search summary], so plan for a glossy panel.
- **F, G.** "2560x1600 resolution, a 100% DCI-P3 color gamut, variable refresh rate up to 165Hz, 9ms rise+fall time, 1500:1 contrast, and an unusually high 500 nit brightness ... the same matte top surface": community.frame.work/t/31433 [docs]. "we've updated our 165Hz 2560x1600 panel to support NVIDIA G-SYNC": community.frame.work/t/74547 [docs]; "G-Sync requires NVIDIA GeForce RTX 5070 Laptop GPU and Display Kit (2nd gen)" [docs, search snippet]. Panel part number NE160QDM-NZ6: community.frame.work/t/52904 [community]. The second-generation connector adds NVIDIA DDS, panel self refresh and overdrive pins: FrameworkComputer/Framework-Laptop-16 `Display/README.md` [docs].

### 1.3 What the table means in logical pixels

A theme is laid out in logical pixels (device pixels divided by scale). These are the working areas Bezel must look right in [tested: arithmetic]:

| Panel | 100 % | 125 % | 150 % | 160 % | 175 % | 200 % |
|---|---|---|---|---|---|---|
| 2256x1504 (A, B) | 2256x1504 | 1805x1203 | 1504x1003 | **1410x940** | 1289x859 | 1128x752 |
| 2880x1920 (C, D) | 2880x1920 | 2304x1536 | 1920x1280 | 1800x1200 | 1646x1097 | **1440x960** |
| 1920x1200 (E) | 1920x1200 | 1536x960 | **1280x800** | 1200x750 | 1097x686 | 960x600 |
| 2560x1600 (F, G) | 2560x1600 | 2048x1280 | **1707x1067** | 1600x1000 | 1463x914 | 1280x800 |

Bold = the scale KWin 6.8 chooses by default. Consequences:

- The smallest realistic canvas is **1280x800 logical** (Laptop 12 at its default 150 %). Every panel layout, launcher, lock screen and splash must fit 1280x800 without clipping. At 1128x752 (old panel at 200 %) nothing may break, but it need not be optimal.
- On three of the four laptop panels the default scale is **fractional** (150 % or 160 %). Only the 2.8K panels give Bezel an integer 2x grid. Fractional scaling is therefore the normal case for Framework users, not an edge case (section 3).
- KWin's automatic choice changed over Plasma 6's life: the current code rounds to 5 % steps (`const double steps = 5`, outputconfigurationstore.cpp:962-963) [source]; older releases offered coarser steps, so long-time users often sit on 125 %, 150 % or 175 % from an earlier default or their own choice [unverified for the exact release in which the step changed].
- Community evidence for the "actually run" column: Laptop 13 original panel "I'm using mine at 150%", "125% Looks amazing", "I'm using 100%" (community.frame.work/t/6254); Laptop 16 "Default for me is fractional scaling at 150%" on Fedora 40 KDE (t/53784), "you will probably want to use wayland and 150% scaling" (t/52904), "160% (150% was giving me odd font rendering errors)" (t/52193); 2.8K "I doubt I'll use 2x scaling ... I'll probably go with 1.5x" (t/51758 reply) [community].
- KWin's other defaults for a fresh output, relevant later: VRR policy Never (line 755), HDR off (756), wide colour gamut off (758), auto-rotation only in tablet mode (759), colour profile source sRGB, shown as "None" in System Settings (760), colour accuracy "Prefer efficiency" (764), automatic brightness off (772) [source: kwin/src/outputconfigurationstore.cpp].

## 2. Aspect ratios and the wallpaper render matrix

### 2.1 What screens a Framework owner will put Bezel on

| Class | Aspect (w/h) | Typical resolutions | Where it comes from |
|---|---|---|---|
| 3:2 | 1.500 | 2256x1504, 2880x1920 | Every Laptop 13 and 13 Pro. The signature Framework shape. |
| 16:10 | 1.600 | 1920x1200, 2560x1600, 2880x1800, 3840x2400 | Laptop 12, Laptop 16, many productivity monitors. |
| 16:9 | 1.778 | 1366x768, 1920x1080, 2560x1440, 3840x2160, 5120x2880, 7680x4320 | Most external monitors and TVs: the Desktop's normal case. |
| "21:9" ultrawide | 2.370 to 2.400 | 2560x1080 (2.370), 3440x1440 (2.389), 3840x1600 (2.400), 5120x2160 (2.370) | Docked laptops, Desktop. |
| 32:9 super ultrawide | 3.556 | 3840x1080, 5120x1440 | Desktop, gaming set-ups. |
| 4:3 and 5:4 | 1.333, 1.250 | 1024x768, 1600x1200, 2048x1536; 1280x1024 | Old monitors, projectors. |
| Portrait | 0.5625 (9:16), 0.625 (10:16), 0.667 (2:3), 0.75 | 1080x1920, 1440x2560, 2160x3840, 1200x1920, 1600x2560, 1504x2256, 1920x2880 | Rotated external monitors; Laptop 12 folded into tablet posture and rotated; any laptop rotated by hand. |
| Mixed density | any | for example 2880x1920 at 200 % beside 2560x1440 at 100 % | The ordinary docked-laptop case. Plasma keeps scale and wallpaper per screen, so one package must serve both. |

The Framework Desktop (Ryzen AI Max) drives up to four displays from HDMI, two DisplayPort and two USB4 ports [unverified: port list from memory, not re-read]; the second-generation Laptop 12 drives "two 4k 60Hz displays" from its Thunderbolt 4 slots (community.frame.work/t/84179) [docs]; the 2025 Laptop 16 supports "four simultaneous display outputs" (community.frame.work/t/74547) [docs]. Multi-monitor is normal for this audience.

### 2.2 How Plasma picks an image from a wallpaper package

A wallpaper package holds several files named by size in `contents/images/` (and `contents/images_dark/` for the dark variant). For each screen Plasma picks the file with the smallest distance (`plasma-workspace/wallpapers/image/plugin/finder/packagefinder.cpp:25-34`) [source]:

```
distance = |candidateAspect - screenAspect| * 25000 + widthDelta
widthDelta = candidateWidth - screenWidth            if the candidate is at least as wide
           = (screenWidth - candidateWidth) * 2      if it would have to be scaled up
```

So aspect ratio dominates (a difference of 0.1 in aspect costs as much as 2500 px of width), then the smallest image that is still at least as wide as the screen wins. Breeze's own default wallpaper "Next" ships only three files per variant: `5120x2880` (16:9), `7680x2160` (32:9) and `1440x2960` (phone portrait) (`breeze/wallpapers/Next/contents/images/`) [source]. Whether the "screen size" fed into this function is in device pixels or logical pixels was not traced; it does not change the choice of master when every master is larger than any target. See `07-wallpapers-and-assets.md` for the package format.

### 2.3 What the Breeze set does to Framework screens, and three alternatives

The selection function was reimplemented and run against 31 target resolutions for four candidate sets, assuming the default fill mode (scale and crop) [tested: script replicating the formula above; not run inside Plasma]. "Kept" is the share of the master image that remains visible after cropping.

| Target | A: Breeze-like (5120x2880, 7680x2160, 1440x2960) | B: four masters (+5760x3840, 2880x5120) | C: six masters (+6880x2880, 3840x5760) | D: eight masters (+5120x3200, 4096x3072) |
|---|---|---|---|---|
| 3:2 laptops (2256x1504, 2880x1920) | 16:9 master, 84.4 % kept | 3:2 master, 100 % | 100 % | 100 % |
| 16:10 (1920x1200 ... 3840x2400) | 16:9 master, 90.0 % | 3:2 master, 93.8 % | 93.8 % | 16:10 master, 100 % |
| 16:9 up to 5K | 100 % | 100 % | 100 % | 100 % |
| 16:9 6K and 8K | upscaled 1.18x and 1.5x | same | same | same |
| 21:9 family | 16:9 master, 74 to 75 % | 74 to 75 % | ultrawide master, 99.2 to 100 % | 99.2 to 100 % |
| 32:9 | 100 % | 100 % | 100 % | 100 % |
| 4:3 | 16:9 master, 75.0 % | 3:2 master, 88.9 % | 88.9 % | 4:3 master, 100 % |
| 5:4 | 70.3 % | 83.3 % | 83.3 % | 93.8 % |
| Portrait 9:16 | phone master, 86.5 %, upscaled at 4K | 9:16 master, 100 % | 100 % | 100 % |
| Portrait 10:16 | 77.8 %, upscaled | 90.0 % | 90.0 % | 90.0 % |
| Portrait 2:3 (rotated Laptop 13) | 73.0 %, upscaled | 84.4 % | 2:3 master, 100 % | 100 % |
| Portrait 3:4 | 64.9 %, upscaled | 75.0 % | 88.9 % | 88.9 % |
| Worst case kept | 64.9 % | 74.1 % | 83.3 % | 88.9 % |
| Targets that get upscaled | 7 | 2 (6K, 8K) | 2 | 2 |

Reading: with a Breeze-like set, the Framework Laptop 13 (the primary target) loses 15.6 % of the picture and the Laptop 12 and 16 lose 10 %, because no 3:2 or 16:10 file exists. Adding a single 3:2 master fixes the primary target completely and improves 16:10, 4:3 and 5:4 as a side effect.

### 2.4 Proposed render matrix

Because the artwork is planned as vector art, the masters should be **separate renders of one parametric composition** (each aspect laid out natively), not crops of one bitmap. Recommended set C, per colour variant (light and dark):

| File name | Aspect | Serves | Why this size |
|---|---|---|---|
| `5760x3840` | 3:2 | Laptop 13 and 13 Pro natively; 16:10 with a 6 % crop; 4:3 and 5:4 with an 11 to 17 % crop | Exactly 2x the 2.8K panel, so it downsamples by a clean factor of two there and by 2.55 on the 2256x1504 panel. The primary master: design this one first. |
| `5120x2880` | 16:9 | All 16:9 monitors up to 5K | Same size Breeze uses; covers 5K natively. |
| `6880x2880` | 2.389 | 2560x1080, 3440x1440, 3840x1600, 5120x2160 | Exactly 2x 3440x1440; the other ultrawides differ in aspect by less than 0.02 and lose under 1 %. |
| `7680x2160` | 32:9 | 3840x1080, 5120x1440 | Same as Breeze. |
| `2880x5120` | 9:16 | Rotated 16:9 and 16:10 monitors | Portrait needs its own composition; a cropped landscape image keeps only a third of the picture. |
| `3840x5760` | 2:3 | Rotated Laptop 13, rotated 4:3 | Completes the Framework case in tablet-style use. |

Optional additions (set D) if file size allows: `5120x3200` (16:10, makes Laptop 12 and 16 crop-free) and `4096x3072` (4:3). If only one more master is affordable, add `5120x3200`, because two Framework products are 16:10.

Design rules that follow from the matrix:

- **Universal safe area.** Keep the focal motif inside a centred box no wider than 1.25 times the image height (the 5:4 shape). That box survives every landscape crop in the table. Everything outside it must be background that can be cut anywhere.
- **Nothing important in the corners or along the bottom or top 60 logical pixels.** Panels, desktop icons and (on one panel) rounded display corners live there.
- **No fine one-pixel detail in wallpapers.** Every master is downsampled by a non-integer factor on most screens (for example 5760 to 2256 is 2.553), so hairlines shimmer or vanish. Use shapes at least 4 px wide in master pixels, or gradients.
- **6K and 8K screens** get a 1.18x and 1.5x upscale of the 16:9 master. Flat vector-style art tolerates that. If it must be crisp, render the 16:9 master at 7680x4320 instead; the selection function will still choose it for smaller 16:9 screens only if no smaller 16:9 file exists, so ship one or the other, not both, unless the extra megabytes are acceptable.
- **Light and dark variants** go in `images/` and `images_dark/` with identical file names so Plasma can switch them with the colour scheme (`packagefinder.cpp` checks both paths, around line 67) [source].
- **Colour:** author in sRGB, 8 bit. No Framework panel is an HDR panel (section 8).

## 3. Fractional scaling on these panels

### 3.1 The facts (Plasma 6.8 Wayland)

| Topic | Fact | Evidence |
|---|---|---|
| Fractional scale protocol | KWin implements `wp-fractional-scale-v1` and a v2. Native Wayland clients that support it (Qt 6, so all Plasma shell surfaces and KDE apps) render directly at the fractional device pixel ratio: text and vector shapes are sharp, nothing is bitmap-scaled. | `kwin/src/wayland/fractionalscale_v1.cpp`, `fractionalscale_v2.cpp` exist [source]; behaviour of Qt clients [unverified here, widely documented] |
| Default scale | Chosen per output from physical DPI (section 1.2). 150 % or 160 % on three of four Framework laptop panels. | `kwin/src/outputconfigurationstore.cpp:896-978` [source] |
| X11 applications | Setting "Legacy applications (X11)": "Apply scaling themselves" (default, `kdeglobals` group `KScreen`, key `XwaylandClientsScale=true`) or "Scaled by the system". With the first, apps that understand scaling are crisp and others are tiny; with the second, "they will always look slightly blurry". XWayland has one global scale, so with mixed-scale monitors X11 apps are resampled on all but one screen. | `kscreen/kcm/globalscalesettings.kcfg:6-10`, `kscreen/kcm/ui/Panel.qml:79-98` [source]; KDE developer explanation at discuss.kde.org/t/47791 post 5 [community] |
| Window decorations (Breeze) | Breeze snaps every metric to the device pixel grid: `snapToPixelGrid(value, scale) = round(value * scale) / scale` (KDecoration3, "since 6.3"). The window outline is `max(1 device px, snapToPixelGrid(1, scale))`. | `kdecoration/src/scalehelpers.h:14-32`, `breeze/kdecoration/breezedecoration.cpp:307-481, 875` [source] |
| Window decorations (Aurorae, SVG based) | Not verified here. Aurorae themes are stretched SVG frames; there is no equivalent per-metric snapping visible in the Breeze sense. See `09-style-colors-decorations.md`; treat soft edges at 125 to 175 % as likely until tested. | [unverified] |
| Plasma style SVGs (panel, dialogs, widgets) | KSvg renders frame pieces at `size * devicePixelRatio` in device pixels, so SVG artwork is rasterised at the real resolution, not upscaled. But a border drawn 1 logical px wide in the SVG becomes 1.25, 1.5, 1.6 or 1.75 device px wide and is anti-aliased. | `ksvg/src/ksvg/framesvg.cpp:646-701` [source] |
| Icons | The HIG requires monochrome icons to be "pixel-perfect, with their lines and objects aligned to a regular" grid and warns misalignment "makes it look blurry when scaled". A 22 px icon with 1 px strokes is rendered at 33 px with 1.5 px strokes at 150 %. | `develop-kde-org/content/hig/icons/monochrome/_index.md:58-66` [docs] |

### 3.2 What a one-pixel line becomes

| Scale | 1 logical px in device px | Breeze-style snapped result | Unsnapped SVG or QML result |
|---|---|---|---|
| 100 % | 1 | 1 px, crisp | crisp |
| 125 % | 1.25 | 1 px | 1 px solid plus a 25 % grey fringe |
| 150 % | 1.5 | 2 px | 1 px solid plus a 50 % fringe: visibly soft |
| 160 % | 1.6 | 2 px | soft |
| 175 % | 1.75 | 2 px | soft |
| 200 % | 2 | 2 px, crisp | crisp |

(The snapped column is `round(1 * scale)` from the formula above [tested: arithmetic].) The consequence: a hairline that is elegant at 200 % on the 2.8K panel is either doubled in visual weight or blurred on the Laptop 12, Laptop 16 and the original Laptop 13 panel. A theme built on hairlines looks good on exactly one Framework display.

### 3.3 Sizes that land on whole device pixels

A logical length L is an integer number of device pixels at scale s only when L*s is an integer [tested: arithmetic].

| Logical size | 125 % | 150 % | 160 % | 175 % | 200 % | Verdict |
|---|---|---|---|---|---|---|
| 36 | 45 | 54 | 57.6 | 63 | 72 | fractional at 160 % |
| **40** | 50 | 60 | 64 | 70 | 80 | **integer everywhere** |
| 44 (Plasma default panel) | 55 | 66 | 70.4 | 77 | 88 | fractional at 160 % |
| 48 | 60 | 72 | 76.8 | 84 | 96 | fractional at 160 % |
| **60** | 75 | 90 | 96 | 105 | 120 | **integer everywhere** |
| any multiple of 4 | ok | ok | only multiples of 5 | ok | ok | safe except at 160 % |
| any multiple of 20 | ok | ok | ok | ok | ok | safe at all common scales |

Plasma rounds window and panel geometry itself, so a "bad" thickness does not produce a blurry panel; it produces a panel whose thickness is off by a fraction of a logical pixel and whose internal centring can be half a device pixel off. Choosing sizes from the multiple-of-4 (better: multiple-of-20) family removes that class of defect on every Framework default scale, including the 160 % that KWin now picks for the original 2256x1504 panel.

### 3.4 Known blurry or fragile spots

- X11 apps under "Scaled by the system", and X11 apps on the non-reference monitor in mixed-scale set-ups (bugs.kde.org 474738, 476102) [community]. Not fixable by a theme. Bezel must not change `XwaylandClientsScale`.
- One-pixel artefacts in XWayland apps with "Apply scaling themselves" were reported as bugs.kde.org 490075 (resolved fixed) [community].
- Community members still report occasional fractional-scale rendering quirks at 150 % and pick 160 % instead ("150% was giving me odd font rendering errors", community.frame.work/t/52193, Plasma 6.0 era) [community].
- GTK 3 applications render at the next integer scale and are downsampled by the compositor, which softens 1 px borders in the GTK theme [unverified]. Keep the Breeze GTK theme (see `09-style-colors-decorations.md`) rather than shipping a custom GTK theme with hairlines.
- SVG-based window decorations and any Plasma style element that encodes a border as a thin stroke (section 3.1).

### 3.5 What this means for Bezel's visual language

- Separate surfaces by **fill contrast and spacing**, not by hairline outlines. Where an outline is needed, draw it as a filled shape at least 2 logical px thick or let Breeze's snapped outline do it.
- In Plasma style SVGs, put borders in the dedicated border elements and keep their hint sizes integers; do not rely on sub-pixel highlights ("1 px inner glow") that only resolve at 200 %.
- Corner radii: use values that stay visually round at 1.25x (for example 6, 8, 12 logical px). A 2 or 3 px radius degenerates into a blurred notch at 125 %.
- Icons: reuse Breeze icons (already hinted at 16, 22, 32 px). If Bezel draws its own handful of icons (launcher, a few panel glyphs), use strokes of 1.5 to 2 px at 22 px size so they survive 150 %.
- Review every screenshot at **150 % on 1920x1200** and **160 % on 2256x1504**, not only at 200 % on 2880x1920. The fractional cases are the majority.

## 4. Rounded display corners (13-inch 2.8K panel, row C only)

### 4.1 Geometry

Framework: "the corners are rounded (the top corners by 3mm and bottom corners by 1mm). This is because we repurposed and customized a panel that was originally designed for another company" (community.frame.work/t/51758) [docs]. The Laptop 13 Pro panel "eliminated the rounded corners from the last generation" (community.frame.work/t/81951) [docs]. So exactly one panel in the lineup is affected, and it is the one sold as the 2.8K option on the non-Pro Laptop 13 from 2024.

At 256 PPI, 1 mm is 10.1 device pixels [tested: arithmetic]:

| Corner | Radius | Device px | Logical px at 200 % | at 175 % | at 150 % | Inset needed for an element to be fully visible (0.293 x radius) |
|---|---|---|---|---|---|---|
| Top left, top right | 3 mm | about 30 | 15 | 17 | 20 | 8.9 device px = 4.4 logical px at 200 %, 5.9 at 150 % |
| Bottom left, bottom right | 1 mm | about 10 | 5 | 6 | 7 | 3 device px = 1.5 logical px at 200 % |

The framebuffer is still a full rectangle: the missing pixels are simply not there physically. The pointer can travel into the hidden corner and screen-corner triggers still fire at the exact corner coordinate.

### 4.2 Does Plasma know about it?

No. A search of KWin, KScreen, libplasma, plasma-workspace and plasma-desktop on the Plasma/6.8 branch for any display corner radius property found nothing (`grep -ri "corner radius"` style patterns across `kwin/src`, `kscreen`, `libplasma`, `plasma-workspace`, `plasma-desktop`; every hit concerns window corners) [source]. Web and bug-tracker searches likewise return only window-corner features (Plasma 6.5 rounds the bottom corners of Breeze-decorated windows in KWin; blogs.kde.org/2025/07/19/this-week-in-plasma-rounded-bottom-corners/) [docs]. There is no setting, no EDID field consumed for it, and no way for a theme to query it. Owners asked the same of Windows: "if the OS itself knows the pixels don't physically exist" (community.frame.work/t/56227) [community].

### 4.3 Reported problems

- Content placed at the exact top-left origin is clipped: "LUKS prompts me for my disk encryption password and places the prompt at the very top-left corner of the screen, like literally at 0,0 and a good chunk of the first letter of the prompt is cut off" (community.frame.work/t/51819) [community].
- Windows 11: "it's cutting off stuff in the upper corners" (community.frame.work/t/56227) [community].
- Many owners do not notice in normal use, particularly where the top of the screen is dark: "on Gnome the top bar is always black and it is impossible to see the rounded corners" (community.frame.work/t/51819) [community].
- The display bezel's inner corners are square, so a lit pixel area with 3 mm round corners sits inside a square opening; a bright wallpaper or a bright maximised window makes the mismatch visible, a dark top edge hides it [community: same thread].

No KDE-specific complaint thread was found on either forum. Reasons are structural: Plasma's default panel is at the bottom, where the radius is only 1 mm, and Plasma's panels float by default.

### 4.4 Interaction with Plasma's panel

A floating panel is inset from the screen edges by the `fixedMargins` of the Plasma style's `floating` panel prefix, or 8 logical px when the style has none (`plasma-desktop/desktoppackage/contents/views/Panel.qml:55-58`) [source]. 8 logical px at 200 % is 16 device px, well clear of the 8.9 device px needed at the top corners. When a window is maximised the panel "de-floats" and its background reaches the screen corner; only background pixels are lost, provided panel content starts at least 5 to 6 logical px from the panel's ends.

### 4.5 Guidance

- Never place text, icons or a logo within 6 logical px of a top screen corner or 2 logical px of a bottom corner. This applies to the lock screen, the login screen, the splash screen and any top panel layout.
- If Bezel offers a top-panel layout, give the panel's first and last widget a small spacer or rely on floating margins; test it de-floated with a maximised window.
- Do not try to "match" the display radius with panel or window radii. Only one panel has it, the top and bottom radii differ, and the successor panel is square.
- Prefer dark or mid-tone colour at the very top edge of wallpapers, lock screen and splash so the corner cut is not outlined by a bright field. This is an aesthetic nicety, not a requirement.
- Hot corners and edge triggers need no special handling.

## 5. Graphics classes and the cost of blur, transparency and animation

### 5.1 What is inside the machines

GPU model names below are from general knowledge of the processor families and were not re-verified one by one [unverified] unless a source is given; the class they fall into is not in doubt.

| Device | Graphics | Class | Driver | Notes for a theme |
|---|---|---|---|---|
| Laptop 13, 11th to 13th Gen Intel | Iris Xe (80 or 96 EU) | older integrated | i915 (Mesa) | Weakest Laptop 13 GPUs; drive 2256x1504 at 60 Hz, or 2880x1920 at 120 Hz if the owner retrofitted the 2.8K panel (5.5 megapixels, 120 times a second). |
| Laptop 13, Core Ultra Series 1 | Intel Arc integrated | modern integrated | i915/xe | Comfortable. |
| Laptop 13, Ryzen 7040 and Ryzen AI 300 | Radeon 760M/780M, 840M to 890M | strong integrated | amdgpu | Framework's guides disable Panel Self Refresh and Panel Replay on some AMD generations (section 7), which removes one idle-power optimisation regardless of theme. |
| Laptop 13 Pro, Core Ultra Series 3 | Intel Xe3 integrated ("Xe3 graphics cores", community.frame.work/t/84179) [docs] | strong integrated | xe | 30 to 120 Hz VRR panel designed for low power; owners report idle near 4 to 5.5 W (community.frame.work/t/84145, /t/83435) [community]. |
| Laptop 12, 13th Gen i3/i5 | Intel UHD / Iris Xe (U-series) | **weakest in the lineup** | i915 | 1920x1200 at 60 Hz only, so the pixel load is small. |
| Laptop 12, Core Series 3 | Xe3, reduced core count [docs: t/84179] | modern integrated | xe | Ships with Plasma from the factory. |
| Laptop 16 | Radeon 780M or 860M/890M integrated, plus optional Radeon RX 7700S or GeForce RTX 5070 (8 GB) module [docs: t/74547] | hybrid: integrated plus discrete | amdgpu; nvidia proprietary for the RTX module | The desktop normally composites on the integrated GPU; the 2025 mainboard has a mux that lets the discrete GPU drive the internal panel directly. 2560x1600 at 165 Hz. A discrete GPU that fails to power down costs far more than any theme choice (bugs.kde.org 521833: idle went from 3-4 W to 12-14 W on a hybrid NVIDIA laptop) [community]. |
| Desktop | Radeon 8050S/8060S (Ryzen AI Max) | desktop-class integrated, mains powered | amdgpu | No battery: effects are free. The constraint is multi-monitor at 4K and above. |

Every one of these is far above KWin's exclusion list for the blur effect, which disables blur by default only on software rendering, Intel older than Sandy Bridge, and some Mali and VideoCore chips (`kwin/src/plugins/blur/blur.cpp:411-425`; `kwin/src/plugins/blur/metadata.json:55,112`) [source]. **Blur is on by default on every Framework computer.** Its defaults are strength 15, noise 5, saturation 150 (`kwin/src/plugins/blur/blur.kcfg:8-15`) [source].

### 5.2 What KWin's developers say about cost

The most relevant primary source is a KWin developer's write-up of hardware-plane offloading, measured **on a Framework Laptop 13** (planet.kde.org, "More KMS offloading, with overlay planes", 2025-10-23) [docs]:

- "While compositing everything with the GPU allows for fancy features, color management, blur, wobbly windows and more, it does require the GPU to process lots of data ... it always takes some amount of time, and often uses a lot of power."
- A surface can be handed directly to display hardware (skipping GPU compositing) only if it uses a GPU buffer, "needs to be completely unobstructed", and "can't be currently modified by any KWin effect".
- Measured at 50 % brightness: idle about **4.5 W** (about 13.5 h). 4K SDR video in Firefox **13.3 W without overlays, 11.5 W with** (4.6 h versus 5.3 h); 1080p 11 W versus 9.6 W.
- "If presenting the Wayland surface requires color transformations, we have to fall back to compositing everything on the GPU."
- Status: the feature shipped switched off behind `KWIN_USE_OVERLAYS`. In the 6.8 release branch it is still off unless that variable is set: `DrmOutput::recommendsOverlayUse()` returns false for release builds (`kwin/src/backends/drm/drm_output.cpp:388-400`, `kwin/src/compositor.cpp:69, 932`) [source].

What follows for a theme (inference from the rules above, not a measurement):

- A static desktop costs nothing extra for blur: KWin repaints only damaged regions, so a blurred panel is recomputed only when something behind or inside it changes [unverified: general compositor behaviour, not re-read in source].
- The expensive pattern is **a large translucent, blurred surface over constantly changing content**: translucent window backgrounds (terminal, file manager, whole-window "glass" styles), a translucent panel overlapping a playing video, or a blurred lock screen over an animated wallpaper. At 2880x1920 and 120 Hz that is up to 660 megapixels per second through a multi-pass blur.
- Anything that sits on top of a video or game, or applies an effect to it, also blocks the direct-scanout path that KWin is building for power saving. A floating translucent panel over a maximised (not full-screen) video window is exactly such an obstruction, now and more so once overlays are enabled by default.
- Small blurred areas (panel, pop-ups, notifications, OSD, tooltips) are the intended use and are cheap.

### 5.3 Other measurements and reports

| Item | Figure | Source |
|---|---|---|
| 120 Hz versus 60 Hz on the Laptop 13 Pro panel | about 0.5 W at idle; VRR (30 to 120 Hz) saves about another 0.5 W | community.frame.work/t/83435 [community, one user] |
| Idle on Laptop 13 Pro, Fedora KDE, low brightness | about 4 W (powertop) | community.frame.work/t/84145 [community] |
| KWin versus other window managers on one Framework 16 | "Kwin is pulling an insane amount of power ... every other window manager is pulling significantly less"; cause not established in the thread | community.frame.work/t/63399 [community, unresolved] |
| Blur too slow for a Raspberry Pi 5; themes unreadable with blur off | Confirmed wish-list bug: "some themes that use blur seem not prepared to handle it well if it's disabled, leading e.g. to impossible to read text in title bars" | bugs.kde.org 507501 [community] |
| userbase "Desktop Effects Performance" page | Says blur is "enabled by default for all hardware except Intel hardware": outdated, contradicted by current source | userbase.kde.org/Desktop_Effects_Performance [docs, stale] |

No controlled measurement of "Plasma with blur versus without blur" on Framework hardware was found. That number has to be measured (see open questions).

### 5.4 Animation

Animation cost is proportional to how long and how large the animated region is, and to the refresh rate (120 and 165 Hz panels render two to three times the frames of a 60 Hz panel during an animation). Durations are in milliseconds, so they do not get slower or faster with refresh rate. Short animations (150 to 250 ms) are both the cheaper and the "snappier" choice; the global animation speed is a single setting a Global Theme can influence (see `05-beyond-theming-configuration.md`). Touchpad gestures drive the overview and desktop-switch animations interactively (section 6), so animations must not be disabled outright.

## 6. Input and sensors

### 6.1 Summary table

| Hardware | Which devices | Plasma 6.8 support | What a theme can and cannot do |
|---|---|---|---|
| Touchpad (mechanical click; haptic with four piezo elements on Laptop 13 Pro) | all laptops | libinput. KWin registers fixed multi-finger gestures: three- and four-finger horizontal swipes switch virtual desktops, three-finger vertical swipes also move between desktops, effects such as Overview register their own swipe and pinch gestures, and a three-finger pinch zooms (`kwin/src/virtualdesktops.cpp:811-828`, `kwin/src/effect/effecttogglablestate.cpp:212`, `kwin/src/plugins/zoom/zoom.cpp:76-81`) [source]. | Gestures are registered in code, not in theme data. The theme's job is to keep the effects they drive enabled and good-looking (Overview, desktop slide), since they follow the fingers 1:1. Tap-to-click, natural scrolling and speed are personal: Framework's guides tell users to set them themselves (section 7). Do not set them. |
| Touchscreen | Laptop 12 (10-point), Laptop 13 Pro | Touch works everywhere; touchscreen three-finger swipes for desktops (`virtualdesktops.cpp:827-828`) and screen-edge swipes [source]. | No hover on touch: nothing in Bezel may be discoverable only by hovering. |
| Tablet-mode switch (360 degree hinge) | Laptop 12 | `TabletModeManager` listens to the switch; `kwinrc` group `Input`, key `TabletMode` = `auto` (default), `on`, `off` (`kwin/src/tabletmodemanager.cpp:131-145`); UI at System Settings, General Behaviour, "Touch Mode" (`plasma-desktop/kcms/workspaceoptions/ui/main.qml:356-406`). Auto-rotation defaults to "only in tablet mode" (`kwin/src/outputconfigurationstore.cpp:759`) [source]. Requires `iio-sensor-proxy` and, on Core Series 3, a module load-order fix (Framework guides, section 7) [docs]. | In touch mode Plasma enlarges itself: Breeze Quick Controls add padding (`qqc2-breeze-style/style/qtquickcontrols/ItemDelegate.qml:24`, `Slider.qml:23`), hover is disabled (`libplasma/src/declarativeimports/plasmacomponents3/Button.qml:34`), system tray icons are "Automatically set to Large when in Touch Mode" (`plasma-workspace/applets/systemtray/qml/ConfigGeneral.qml:306-307`) [source]. Bezel's Plasma style must therefore look right with enlarged controls, and its panel must tolerate larger tray icons. Leave `TabletMode` on `auto`. |
| Stylus (MPP 2.0 or USI 2.0, chosen in BIOS) | Laptop 12 | Wayland tablet protocol; "Drawing Tablet" settings module: button mapping, pressure curve, calibration (Framework's openSUSE guide describes it) [docs]. | Nothing to theme. |
| On-screen keyboard | Laptop 12 in tablet posture | Plasma Keyboard is new in Plasma 6.6 (kde.org/announcements/plasma/6/6.6.0) [docs]; must be selected under Keyboard, Virtual Keyboard; Framework's Arch/CachyOS and NixOS guides install `plasma-keyboard`, the openSUSE guide prefers Maliit [docs]. On the factory Fedora image it "appears when you enter any text field" in tablet mode (guides.frame.work Guide 856, step 9) [docs]. | Bezel should not change the input method. Check that lock screen and launcher layouts leave room when the keyboard covers the lower 40 % of a 1280x800 logical screen. |
| Fingerprint reader | Laptop 13 (all), 13 Pro, 16; Laptop 12 Core Series 3 (Core 5/7, in the power button) | Enrolment in System Settings, Users (`plasma-workspace/kcms/users/src/fingerprintmodel.cpp`, fprintd D-Bus). The lock screen runs separate PAM services for password, fingerprint, smartcard and face in parallel (`kscreenlocker/greeter/worker/config-worker.h.in:8-18`) [source]. **Login is different:** Framework's own KDE guide says "KDE Plasma does not provide for fingerprint login. It does provide for screen unlock from a locked screen or software requiring sudo permissions" (guides.frame.work Guide 856, step 8) [docs]; no fingerprint reference exists in the `plasma-login-manager` tree [source: grep]. | Do not draw a fingerprint affordance on the login screen. If Bezel ever customises the lock screen it must keep the message area where "place your finger" prompts and failures appear. Breeze's look-and-feel package on 6.8 contains only `defaults`, `layouts`, `previews`, `splash` (`plasma-workspace/lookandfeel/org.kde.breeze/contents/`), i.e. no lock-screen QML to override; see `04-global-theme-internals.md` for what that means. |
| Keyboard Super key | all laptops | Framework has shipped three legends: Windows logo (early keyboards), the word "Super" (Linux keyboards), and since the 2025 second-generation keyboards a **Framework gear logo**: "US English w/ Framework logo super key" (community.frame.work/t/70893); Laptop 16 page: "Most include a Framework logo super key - no Windows logo in sight" (quoted in t/74547) [community][docs, quoted]. Pressing Meta alone opens the launcher in Plasma. | The key under the user's finger carries the gear; it is tempting to put the gear on the launcher button. Do not: it is a registered trademark (see `01-framework-brand-and-design.md`). An original Bezel mark that echoes a frame or module is the safe equivalent. |
| Keyboard backlight | Laptop 13, 16; optional on Laptop 12 Core Series 3 (ZMK firmware) [docs: t/84179] | Plasma brightness applet controls it where the kernel exposes it. | None. |
| Ambient light sensor | Laptop 13 and 16 expose one through IIO (community.frame.work/t/16746, /t/52765, /t/80061) [community]; Laptop 12 not confirmed | Plasma 6.6 added "Optional automatic screen brightness on devices with ambient light sensors" (kde.org/announcements/plasma/6/6.6.0) [docs]. In 6.8 it is a per-display checkbox "Automatically adapt to environment" (`kscreen/kcm/ui/OutputPanel.qml:579`), off by default (`kwin/src/outputconfigurationstore.cpp:772`) [source]. | It is a per-output KWin setting, not part of any theme. Design consequence: the same colours are viewed from a few nits to 700+ nits, so contrast must come from lightness differences that survive a dim backlight. |
| LED Matrix input modules | Laptop 16 | Driven over USB by Framework's own tools; no Plasma integration [unverified]. | Out of scope for a theme. |
| Power profiles | all | PowerDevil talks to the D-Bus name `org.freedesktop.UPower.PowerProfiles` (powerdevil `daemon/actions/bundled/powerprofile.cpp:32-33`, branch Plasma/6.8, read from invent.kde.org) [source]. Both power-profiles-daemon and Fedora's `tuned-ppd` provide that interface, so the Plasma battery applet's Power Saver / Balanced / Performance slider works with either. Fedora uses tuned with `tuned-ppd.service` and `/etc/tuned/ppd.conf` (Framework `linux-docs/Tuned-PPD-Customizer-Script/readme.md`) [docs]. Framework recommends "`power-profiles-daemon` over `tlp`" for the AMD Laptop 16 (`linux-docs/framework16/framework16-7040-series-nixos.md:5`) [docs]. | A theme must never install, enable or configure a power daemon, and must not set the active profile. It may only look good in all three states. |

### 6.2 Touch-target arithmetic for the Laptop 12

At the default 150 % on the 186 PPI panel, 1 logical px = 1.5 device px = 0.205 mm [tested: arithmetic].

| Element | Logical px | Physical size at 150 % | At 125 % | Comment |
|---|---|---|---|---|
| Comfortable finger target (common guidance: 7 to 10 mm) | 44 | 9.0 mm | 7.5 mm | meets it |
| Proposed panel thickness | 40 | 8.2 mm | 6.8 mm | adequate at 150 %, marginal at 125 % |
| Plasma default panel | 44 | 9.0 mm | 7.5 mm | fine |
| Breeze title-bar button at its default size (assumed about 20 px; not measured here) | 20 | 4.1 mm | 3.4 mm | small for fingers; Breeze offers larger button sizes (see `09-style-colors-decorations.md`) [unverified size] |

If Bezel ships device-flavoured layouts, the Laptop 12 flavour should use the larger title-bar button size and a panel of at least 44 logical px. Otherwise keep one layout and let Plasma's touch mode do the enlarging.

## 7. Framework's official Linux guides: what they tell KDE users to change

Sources: the FrameworkComputer/linux-docs repository (main branch, downloaded 2027-01-01, 135 Markdown files) and guides.frame.work Guide 856 (the Fedora KDE guide, version 1.23) [docs]. Officially documented distributions in that repository: Fedora, Ubuntu, NixOS, Arch/CachyOS, openSUSE Tumbleweed, with older Linux Mint and Manjaro pages. Bazzite and Project Bluefin are listed as "officially supported by Framework" (`linux-docs/log-helper/readme.md:99`) [docs], but the repository contains no Bazzite set-up page, so there is nothing Framework asks Bazzite users to change. Bazzite matters to Bezel for two other reasons: its default desktop is KDE Plasma and it is an image-based system with a read-only `/usr` [unverified: general knowledge of Bazzite], so a per-user install is the only option there (see `06-distribution-install-versioning.md`), and it leads the Framework Desktop polls (see `01-framework-brand-and-design.md`, takeaway 15).

### 7.1 Everything the guides change that touches the desktop

| Guide | Instruction | Desktop it targets | Relevance to Bezel |
|---|---|---|---|
| Fedora and Ubuntu guides for Laptop 12, 13, 13 Pro, 16, Desktop | "Enable improved fractional scaling support [in] GNOME environment using Wayland" (a Mutter experimental feature) | GNOME only | None for Plasma; Plasma has fractional scaling built in. Confirms that fractional scaling is expected on these panels. |
| Same guides, "Bonus Step (for former Mac users)" | "Goto Displays, set scaling to 200%. This will look too large" then reduce GNOME font scaling "from 1.00 to 0.80" | GNOME only | Reveals the preference: many users want about 160 % effective size on the 2256x1504 panel, which is what KWin now picks by default. On Plasma the equivalent is simply choosing the scale; **Bezel must not set font DPI or font sizes to emulate this.** The Desktop page adds "Your own display may vary". |
| Same guides | Enable tap-to-click | GNOME | Plasma: user preference in Touchpad settings. Do not set. |
| Guide 856, Fedora KDE on Laptop 12 Core Series 3 (factory image and OEM ISO) | First boot: "toggle dark theme if you want it"; update with `dnf` and `fwupdmgr`; in Discover, untick the firmware sources; "make any tweaks you may need" in Touchpad settings; enrol fingerprint; tablet mode works out of the box | Plasma | The only official KDE guide. It changes **no** scaling, font, refresh-rate or colour setting. The user is asked to choose light or dark at first boot, so Bezel needs both variants and should respect the choice already made. |
| `framework12/Arch-CachyOS-Setup.md` | Install `iio-sensor-proxy`; add `softdep soc_button_array pre: pinctrl_intel_platform`; install `plasma-keyboard` and select it under Keyboard, Virtual Keyboard | Plasma | System packages and kernel modules: outside a theme. Bezel must not alter the virtual keyboard selection. |
| `framework12/openSUSE-Tumbleweed.md` | "Use the Wayland session. Automatic rotation and the tablet UI are Wayland-only features in Plasma"; install Maliit or use Plasma Keyboard ("Plasma 6.6+"); Drawing Tablet settings for the pen | Plasma | Confirms Wayland as the only session worth targeting on convertibles. |
| `framework12/debugging.md` | "GNOME, KDE, Windows all rotate the screen only if the system is in tablet mode" | both | Matches KWin's default auto-rotation policy. |
| `framework13/Ryzen-AI-300-Series.md`, `framework16/AI-300/framework16-ai-300-nixos.md` | Kernel parameters for amdgpu: `dcdebugmask=0x410` (disables PSR and Panel Replay), `sg_display=0`, `abmlevel=0` | kernel | Adaptive backlight modulation is deliberately switched off by Framework on these machines. KWin has its own "Adaptive Backlight Modulation" slider (`kscreen/kcm/ui/OutputPanel.qml:483`, default 0 at `kwin/src/outputconfigurationstore.cpp:775`) [source]. Bezel must leave it at 0. |
| `Fedora37-11thGen.md`, `Fedora37-12thGen.md` (old) | `i915.enable_psr=0` | kernel | Historic. |
| `framework13/Fedora41-amd-fw13.md` | Edit the tuned "balanced" profile (audio power-save timeout) | system | Shows Fedora's power stack is tuned. Do not touch. |
| `Tuned-PPD-Customizer-Script` | Remap which tuned profile the desktop's Power Saver and Performance entries select; suggests the TunedSwitcher Flatpak "compatible with GNOME/KDE" | system | Power profiles belong to the user and the distribution. |

### 7.2 What the guides do not say

No official Framework guide tells a Plasma user to change display scale, fonts, font hinting, variable refresh rate, HDR, colour profile, compositor settings or animation speed [docs: full-text search of the repository for "fractional", "scaling", "vrr", "variable refresh", "icc", "color profile", "kde", "plasma"]. The knowledge-base battery article for Fedora (knowledgebase.frame.work/en_us/optimizing-fedora-battery-life-r1baXZh) could not be read as text (script-rendered page) [unverified].

There is therefore nothing in Framework's instructions that a well-behaved theme would fight, provided Bezel stays out of four areas the guides treat as the user's or the system's: display scale and fonts, touchpad behaviour, power profiles and backlight modulation, and virtual-keyboard selection.

## 8. Colour: gamut, ICC profiles and Plasma colour management

### 8.1 Which panel is which

| Panel | Gamut class | Consequence for sRGB-authored theme colours when Plasma's colour profile is left at the default "None" |
|---|---|---|
| A, B: 2256x1504 | sRGB (about 99 to 100 % sRGB, about 70 % P3) | Shown essentially as authored. |
| C: 2.8K | sRGB ("Both displays are sRGB panels", RTINGS) | As authored. |
| D: 13 Pro | sRGB, slightly wider (81 % DCI-P3 measured), factory calibrated per unit | Very slightly more vivid than authored; negligible. |
| E: Laptop 12 | **sub-sRGB**, about 65 to 69 % | Saturated colours are clipped to what the panel can show: oranges and reds look duller and closer together. Users report a tint on some units and trade ICC files (community.frame.work/t/75461, /t/71025) [community]. |
| F, G: Laptop 16 | **wide gamut, 100 % DCI-P3** | **Over-saturated.** See 8.3. |
| External monitors on the Desktop | anything from sRGB office panels to P3 and HDR panels | Unknown per user. |

### 8.2 Does Framework provide ICC profiles?

- Not for Linux. Nothing in `linux-docs` mentions a colour profile [docs: repository search].
- For the Laptop 16, the Windows driver bundle installs one: "The Framework driver package for Windows should automatically install the ICC profile for the display ... If you're on Linux, you can extract the ICC profile from the .exe driver package and apply it in your desktop environment" (community.frame.work/t/51560 post 2) [community]. A community member republished the extracted file and wrote a how-to; for Plasma Wayland the instruction is "Open System Settings, search for Display Configuration and there is a section for applying the needed color profile" (community.frame.work/t/52904) [community]. The same thread states the panel is "not calibrated from factory".
- Notebookcheck publishes a measured ICC per review unit (Laptop 16: `BOE_CQ_______NE160QDM_NZ6.icm`; Laptop 13 Pro: `CSW1322.icm`) and forum members pass these around (t/52904, t/84145, t/56317) [community]. These describe one unit; forum posts note unit-to-unit variation.
- The Laptop 13 Pro has "per-unit color calibration" done at the factory (community.frame.work/t/81951) [docs], so it needs no profile for ordinary use.

Licensing of Framework's Windows ICC file and of Notebookcheck's files is not stated anywhere found. Bezel should not redistribute them.

### 8.3 What Plasma 6.8 does with sRGB content

The per-display "Color profile" setting has three values: "None", "ICC profile", "Built-in" (`kscreen/kcm/ui/ColorProfileSelector.qml:28-47`) [source]. They map to KWin's `ColorProfileSource { sRGB, ICC, EDID }` (`kwin/src/core/backendoutput.h:115-119`) [source].

| Setting | What KWin assumes about the panel | Result for a theme colour such as an sRGB orange |
|---|---|---|
| **None** (default for every new display: `kwin/src/outputconfigurationstore.cpp:760`) | The panel *is* sRGB: BT.709 primaries, gamma 2.2 (`kwin/src/backends/drm/drm_output.cpp:484-485, 502-505`: "all the default values are for this case") | The RGB numbers are sent unchanged. On an sRGB panel that is correct. **On the Laptop 16's P3 panel the same numbers drive wider primaries, so the colour is displayed more saturated than designed** (reds and oranges shift most, because the P3 red primary is markedly deeper than sRGB's). |
| **Built-in** | Native primaries are read from the EDID (`drm_output.cpp:526-533`) | sRGB content is mapped into the panel's gamut and looks as authored. The KCM warns: "built-in color profiles are sometimes wrong, and often inaccurate" (`ColorProfileSelector.qml:68`). |
| **ICC profile** | Native primaries and tone response from the file (`drm_output.cpp:506-524`); under "Prefer efficiency" (the default, `outputconfigurationstore.cpp:764`) the profile is simplified "to matrix+shaper" (`kscreen/kcm/ui/OutputPanel.qml:366`) | As authored, as accurate as the profile. |

With Built-in or ICC selected (or HDR on), a slider "sRGB color intensity" appears (`OutputPanel.qml:431-433`); it interpolates the gamut used for SDR content between sRGB (0, the default: `kwin/src/core/backendoutput.h:496`) and the panel's native gamut (`drm_output.cpp:551`) [source]. That is the supported way for a user who *likes* vivid colour to get it deliberately.

So the answer to "would an orange accent look over-saturated without a profile?" is: **yes on the Laptop 16, by default**, because Plasma's default is "None" and that panel is DCI-P3. It would look as designed on every Laptop 13 panel, slightly dull on the Laptop 12, and unpredictable on external monitors. This is [source]-verified logic plus panel specifications; the visual magnitude on a real Laptop 16 was not observed here.

### 8.4 HDR

No Framework panel is sold as HDR. Plasma nevertheless offers the HDR switch on the Laptop 13 Pro; owners who enabled it saw a "too bright and washed out" picture and a wake-from-sleep glitch, and turned it off (community.frame.work/t/84145) [community]. HDR is off by default (`outputconfigurationstore.cpp:756`) [source]. Bezel's assets should be plain 8-bit sRGB.

### 8.5 What a theme author should do

1. **Author every colour in sRGB and treat sRGB as the contract.** Plasma colour schemes, SVG fills and PNG wallpapers are interpreted as sRGB by KWin.
2. **Pick the accent with margin on both sides.** The accent must still read as "Framework orange" when pushed towards P3 red-orange (Laptop 16 at "None") and when flattened on a 65 % sRGB panel (Laptop 12). In practice: avoid maximum-chroma values, keep the accent's lightness clearly separated from its background so that contrast does not depend on saturation, and never encode meaning in two hues that differ only in chroma (for example orange versus red-orange for "warning" versus "error").
3. **Check contrast by luminance** (WCAG-style ratios) for text on accent and accent on surface; luminance is preserved far better than chroma across these panels.
4. **Do not ship or install ICC profiles, and do not change the colour profile setting.** It is a per-output KWin setting outside any theme's scope (it lives with the display configuration, not in a Global Theme), units vary, and the licences are unclear.
5. **Document one tip for Laptop 16 owners** near the top of the README's hardware notes: System Settings, Display & Monitor, Color profile: "Built-in" (or a measured ICC) makes Bezel's colours match the screenshots.
6. **Take screenshots and previews on an sRGB panel**, and say so, so Laptop 16 users understand any difference.
7. Wallpapers: export PNG in sRGB; avoid huge fields of fully saturated orange, which is where the Laptop 16's over-saturation and the Laptop 12's clipping are most visible. Dark neutral fields with small accent areas are robust on all panels.
8. Pure black (`#000000`) on these IPS panels (1500:1 to 1800:1 contrast) is a dark grey glow in a dark room, not true black. A near-black surface (for example `#191919`, as used by the employee-made Prism theme noted in `01-framework-brand-and-design.md`) hides backlight non-uniformity better than `#000000` and costs nothing: LCD power does not depend on pixel colour.

## Recommendations for Bezel

### Design targets

1. **Adopt three reference configurations for every design review and screenshot:** (a) 2880x1920 at 200 % (1440x960 logical, the flagship), (b) 2256x1504 at 160 % (1410x940 logical, the most common older Laptop 13), (c) 1920x1200 at 150 % in touch mode (1280x800 logical, the Laptop 12 that ships with Plasma). Add (d) 2560x1600 at 150 % with the colour profile at "None" to see the P3 over-saturation, and (e) a 3440x1440 or 3840x2160 external monitor at 100 % for the Desktop. Trade-off: five configurations is more work per change; it is the minimum that covers the real spread.
2. **Build the visual language on fills, spacing and generous radii, not hairlines.** Use 2 logical px where a line is unavoidable. Trade-off: slightly heavier look at 200 % than a hairline design would give on the 2.8K panel, in exchange for looking the same on the other three panels.
3. **Use a 40 logical px floating bottom panel as the default layout** (integer at every default scale; 8.2 mm tall on the Laptop 12; clear of rounded corners). Consider 44 px if touch comfort on the Laptop 12 is judged more important than pixel exactness at 160 %. Trade-off: 40 px is 4 px thinner than Plasma's default, so tray icons are a little smaller.
4. **Keep blur, but only behind small chrome** (panel, pop-ups, notifications, OSD), at or near KWin's default strength, and provide fully opaque fallbacks in the Plasma style so that the theme is legible with blur disabled. Do not make application windows translucent by default. Offer a documented "solid" variant or a one-line switch for users who want maximum battery life. Trade-off: less "glass" spectacle; in return no battery regression and no readability failures.
5. **Short animations.** Set the global animation speed no slower than Plasma's default; prefer slightly faster. Never zero, because touchpad and touchscreen gestures need the effects they drive.
6. **Accent colour:** choose an sRGB orange with some chroma headroom, verify text contrast by luminance, and test it at "None" on a P3 panel and on a 65 % sRGB panel (or simulate both). Keep accent areas small.
7. **Near-black, not black,** for dark surfaces; mid-to-dark tones at the very top edge of wallpapers and lock screen.

### Wallpapers

8. **Ship six masters per variant** (`5760x3840`, `5120x2880`, `6880x2880`, `7680x2160`, `2880x5120`, `3840x5760`) rendered natively from one vector composition, in `images/` and `images_dark/`. Add `5120x3200` if size allows. Keep the motif inside a centred 5:4 safe box and free of fine detail. Trade-off: twelve to fourteen large PNGs increase the download; flat vector art compresses well, and `07-wallpapers-and-assets.md` covers formats.

### Behaviour boundaries

9. **Never write these from the Global Theme or installer:** display scale, font DPI or sizes, `XwaylandClientsScale`, VRR policy, HDR, colour profile, adaptive backlight modulation, automatic brightness, touchpad options, `TabletMode`, virtual keyboard, power profile, and anything requiring root. They are per-device or per-user, and several are explicitly set by Framework's guides or the factory image. Trade-off: "applies every single setting" stops short of hardware settings; this is what keeps Bezel safe on a Laptop 12 and a Desktop alike.
10. **One theme, not per-device themes.** The differences between devices (scale, touch mode, gamut) are handled by Plasma itself. At most, offer an optional "touch-friendly" layout (44 px panel, larger title-bar buttons) that a Laptop 12 owner can pick. Trade-off: no device-specific flourishes; far less to maintain and test.
11. **Launcher icon: an original Bezel mark**, not the gear that is printed on the Super key.
12. **README hardware notes (short, below the install instructions):** Laptop 16: set Color profile to "Built-in" for accurate colours. Laptop 12: works with touch mode; nothing to configure. 2.8K (2024) panel: rounded corners are a property of the panel. Wayland session assumed.

### Testing without owning every device

13. Every resolution and scale in section 1.3 can be reproduced on one development machine by setting a custom mode and scale on a real or virtual output [unverified: method belongs to `10-lab-notes.md`]; touch mode can be forced with `TabletMode=on` (`kwin/src/tabletmodemanager.cpp:135-145`) [source]; the rounded-corner case needs only a masked screenshot. The Laptop 16 colour case can be previewed offline by reinterpreting a screenshot's RGB values as Display P3 and converting them to sRGB, which shows the direction and rough size of the shift; a check on a real Laptop 16 by a community volunteer is worth asking for before release.

## Open questions and things to test

| # | Question | Why it matters | How to settle it |
|---|---|---|---|
| 1 | What scale does Plasma 6.8 actually pick on each real panel? The figures here are computed from nominal sizes; the EDID's millimetre values decide. | The 160 % (versus 150 %) default on the 2256x1504 panel drives the "multiples of 20" sizing advice. | Ask owners for `kscreen-doctor -o` output on a fresh user account, or feed the real EDIDs to a virtual output. |
| 2 | VRR ranges of the 2.8K (2024) and Laptop 16 panels. | Only affects notes to users; no theme impact. | `drm_info` or `edid-decode` from an owner. |
| 3 | Is the Laptop 12 panel matte or glossy, and does it have an ambient light sensor? | Glare changes how dark surfaces look; ALS determines whether auto-brightness applies. | Finish: Tom's Guide's review says glossy, one spec snippet says "Touch Matte"; an owner's photo would close it. Ambient light sensor: nothing found. |
| 4 | Does the Laptop 13 Pro display accept a stylus? | Touch-target and hover assumptions. | Framework spec page or staff answer; none found. A community member says finger touch only (community.frame.work/t/84343). |
| 5 | How strong is the over-saturation of an sRGB orange on the Laptop 16 at "None", and does the EDID "Built-in" profile correct it well on that panel? | Decides how conservative the accent's chroma must be and what the README tells Laptop 16 owners. | Photograph or colorimeter reading from an owner with both settings; compare with a simulated P3 stretch. |
| 6 | Power cost of Bezel's blur and translucency versus an opaque variant on a Laptop 13 (Intel and AMD) and a Laptop 12. | No measurement exists; the recommendation to keep blur to small chrome is inferential. | Same method as the KWin developer: average battery voltage times current from sysfs over 15 minutes, at 50 % brightness, idle and with a video under a translucent panel; blur on versus off. |
| 7 | Does Aurorae (SVG window decoration) snap to the device pixel grid at 150 and 160 %? | Determines whether Bezel may ship an Aurorae decoration or should configure Breeze. | Covered by `09-style-colors-decorations.md`; confirm with screenshots at 150 % and 160 % zoomed to pixel level. |
| 8 | Is the size passed to the wallpaper chooser in device or logical pixels, and is it the rotated size for portrait screens? | Confirms that the portrait masters are selected on rotated screens. | Read the caller of `findPreferredImageInPackage` or rotate a virtual output with a test package; see `07-wallpapers-and-assets.md`. |
| 9 | How does Plasma treat a wallpaper PNG with an embedded non-sRGB profile? | Decides whether masters must be stripped of profiles. | Test with a Display P3 tagged PNG; safest is to export untagged or sRGB-tagged. |
| 10 | Does a de-floated top panel on the rounded 2.8K panel visibly clip the first widget? | Validates the 6 logical px rule. | Mask a screenshot with a 30 px (top) and 10 px (bottom) device-pixel corner radius at 2880x1920; no hardware needed. |
| 11 | Are hardware overlay planes enabled by default in a later Plasma release, and do floating translucent panels then block video offload? | Could turn "translucent panel over video" from slightly to clearly worse for battery. | Re-read `DrmOutput::recommendsOverlayUse()` on each new Plasma branch; measure as in item 6. |
| 12 | Framework's knowledge-base article on Fedora battery life: does it say anything about desktop effects or refresh rate? | Completes the "must not fight official instructions" audit. | Read the page in a browser; it is script-rendered and could not be reduced to text here. |
| 13 | Ports and maximum display count of the Framework Desktop, and the GPU model names in section 5.1. | Low; written from general knowledge. | Framework Desktop deep-dive post (community.frame.work/t/66002) and the spec pages. |
| 14 | Which Plasma release changed automatic scale rounding to 5 % steps? | Explains why long-time users sit on 150 % while new installs get 160 %. | KWin git history of `outputconfigurationstore.cpp` (the local clone is shallow). |
