# 07 - Resolution-independent wallpapers and the asset pipeline

Verified against: Plasma 6.8 (branch Plasma/6.8, plasma-workspace 445921d, breeze bc2d86a, libplasma 0ccccbb; KDE Frameworks master) · Researched: 2027-01-01

> Status: DRAFT IN PROGRESS (interim save). Sections marked TODO are not yet written. Facts below are already verified in source.

## Key takeaways for Bezel (interim)

- Wallpaper package = directory in `share/wallpapers/<Id>/` with `metadata.json` + `contents/images/WIDTHxHEIGHT.ext` (+ optional `contents/images_dark/`, `contents/screenshot.png`). Structure defined in plasma-workspace/shell/packageplugins/wallpaperimages/wallpaperpackage.cpp:23-47 [source].
- The 6.8 default wallpaper ("Next", display name "Hanabi") ships only THREE sizes per variant: 1440x2960, 5120x2880, 7680x2160, all untagged 8-bit RGB PNG (2.6 / 8.1 / 8.8 MB), about 39 MB in total. breeze/wallpapers/Next [source].
- Selection: `distance()` in plasma-workspace/wallpapers/image/plugin/finder/packagefinder.cpp:25-34 = |AR_candidate - AR_screen| * 25000 + width delta (x2 if the candidate is narrower). Lowest wins. Height only counts through aspect ratio.
- Rendering in 6.8 is done by a new C++ item `TransientImage` (plugin/transientimage.cpp), not by QML `Image`. An SVG inside a package is rasterised by QSvgRenderer at screen-cover size (transientimage.cpp:268-278), i.e. natively sharp at any resolution. A bare SVG file chosen as wallpaper is NOT: it is rendered at its intrinsic size if that is smaller than the screen (transientimage.cpp:214-219, 293-303).
- Dark variant: chosen when `qGray(Plasma::Theme palette window colour) < 192` (mediaproxy.cpp:230-237), overridable with URL fragment `#dark`, `#light`, `#day-night` on the `Image` config value (imagepackage/contents/config/main.xml:17-30).
- Fill mode: key `FillMode` (int, default 2 = scaled and cropped) in the containment's `[Wallpaper][org.kde.image][General]` group. "Tiled" is no longer offered in the 6.8 UI (config.qml:157-174) and tile modes render as stretch (transientimage.cpp:535-541).
- Applying a Global Theme does not actively set the desktop wallpaper in 6.8: libklookandfeel only detects the `[Wallpaper] Image` key (klookandfeelmanager.cpp:88) and removes the files on uninstall (621-632). The wallpaper changes only through (a) the desktop layout reset, or (b) desktops whose `Image` key is empty, which resolve the theme default at load time (wallpapers/defaultwallpaper.cpp:10-49).
- The lock screen loads any `Plasma/Wallpaper` plugin (kscreenlocker greeter/greeterapp.cpp:196-197, 334-337); with the default `org.kde.image` and an empty `Image` it also falls through to the Global Theme default wallpaper.

(Sections below: TODO, being written.)
