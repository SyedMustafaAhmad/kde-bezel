# 07 - Resolution-independent wallpapers and the asset pipeline

Verified against: Plasma 6.8.4 (branch Plasma/6.8: plasma-workspace 445921d, breeze bc2d86a, libplasma 0ccccbb, plasma-login-manager f5cd6f2; KDE Frameworks master = 6.33; Qt >= 6.11 required, Qt 6.12.1 used for rendering tests) · Researched: 2027-01-01

Evidence tags: [source] read in current source (paths relative to the local source root, `file:line`); [docs] official documentation; [tested] executed here; [community] forum/blog/third party; [unverified] memory or a single weak source. Tests of QtSvg were run with Qt 6.12.1 (PySide6 wheel, `QT_QPA_PLATFORM=offscreen`, raster paint engine) using the exact call sequence of Plasma's wallpaper code; timings are from a shared CPU and are only meaningful relative to each other.

## Key takeaways for Bezel

1. **One wallpaper package serves both themes.** A wallpaper is a directory `share/wallpapers/<Name>/` holding `metadata.json`, `contents/images/WIDTHxHEIGHT.ext` and optionally `contents/images_dark/WIDTHxHEIGHT.ext`. Plasma picks the dark set automatically when the Plasma Style is dark, so "Bezel Light" and "Bezel Dark" should both point at a single package `Bezel`. (plasma-workspace/shell/packageplugins/wallpaperimages/wallpaperpackage.cpp:23-47; plasma-workspace/wallpapers/image/plugin/utils/mediaproxy.cpp:363-386) [source]
2. **Applying a Global Theme does not actively set the wallpaper in 6.8.** The library only detects `[Wallpaper] Image=` in the theme's `defaults` file and deletes the wallpaper on uninstall; there is no apply step. The wallpaper changes only (a) when the user also applies the desktop layout (which wipes panels and desktops), or (b) on desktops whose `Image` key is empty, which resolve the theme default when the wallpaper item is created (normally next login). A one-line explicit step (`plasma-apply-wallpaperimage <package dir>`) is needed for an instant, seamless switch. (plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:88, 410-419, 621-632; plasma-workspace/wallpapers/defaultwallpaper.cpp:10-49) [source]
3. **Ship PNG.** In 6.8 only formats whose Qt handler reports no animation support (PNG, JPEG) take the efficient static path. AVIF, JPEG XL, WebP and GIF are classified as "animated" from the file suffix alone and are rendered through QML `AnimatedImage` instead. AVIF/JXL also depend on how the distribution built kimageformats. (mediaproxy.cpp:302-311; kimageformats/src/imageformats/avif.cpp:1138, jxl.cpp:1707) [source]
4. **Selection is aspect-ratio first.** `distance = |AR_file - AR_screen| * 25000 + width_delta` (delta doubled when the file is narrower than the screen); the file name, not the pixel content, is what is compared. One master per aspect-ratio family, each at least as wide as the largest screen of that family, gives every screen the right file. (plasma-workspace/wallpapers/image/plugin/finder/packagefinder.cpp:25-34, 178-229) [source]
5. **Stock Breeze is weak exactly where Framework is.** The 6.8 default wallpaper ships only 1440x2960, 5120x2880 and 7680x2160. On a Framework 13 (3:2) it loses 15.6 % of the image width, on Framework 16/12 (16:10) 10 %; on 21:9 it loses 25 % of the height. Native 3:2 and 16:10 masters are a visible quality win for Bezel. (breeze/wallpapers/Next; computed with the algorithm above) [source][tested]
6. **Recommended render matrix: 12 sizes per variant** (2256x1504, 2880x1920, 3840x2400, 5120x2880, 7680x4320, 5120x2160, 7680x2160, 2400x1800, 2160x3840, 1920x2880, 1600x2560, 2880x2880). Framework panels get pixel-exact files, every standard screen gets an uncropped one, and the worst loss for any ratio between 9:16 and 32:9 is 21.6 %. See section 6.
7. **The whole pipeline is 8-bit and undithered.** Images end as 8-bit textures; QtSvg draws gradients without dithering (a dark 20-level ramp across 3840 px produced 45 colours in bands up to 162 px wide). Either design with flat fields and steep ramps, or pre-dither the PNGs with an ordered pattern (0.6 MB at 4K) rather than random noise (3.3-4.8 MB at 4K). Lossy JPEG/AVIF erase the dither. [tested]
8. **SVG inside a wallpaper package is rendered natively at any resolution** in 6.8 (QSvgRenderer at screen-cover size, then centre crop), and flat art renders in 10-90 ms even at 8K. But one SVG is one fixed composition (no recomposition per aspect ratio), and QtSvg has hard limits: no `clipPath`, no `mix-blend-mode`, no CSS variables, no nested `<svg>`, percentage lengths are not resolved, root `preserveAspectRatio` is ignored, and any filter region above 2^23 pixels makes the element disappear. (plasma-workspace/wallpapers/image/plugin/transientimage.cpp:242-291) [source][tested]
9. **A bare SVG file chosen as wallpaper is not resolution independent**: outside a package it is rasterised at its intrinsic size whenever that is smaller than the screen and then stretched by the GPU. (transientimage.cpp:201-230, 293-303) [source]
10. **Dark or light is decided by the Plasma Style palette**, threshold `qGray(window colour) < 192`, not by the colour scheme name. A Plasma Style that ships its own `colors` file pins the result. Bezel Light's window background must be at least gray level 192. (mediaproxy.cpp:230-237; libplasma/src/plasma/private/theme_p.cpp:377-395) [source]
11. **Fill mode** is `FillMode` (int, default 2 = "Scaled and cropped") in each desktop containment's `[Wallpaper][org.kde.image][General]` group of `plasma-org.kde.plasma.desktop-appletsrc`. "Tiled" is gone from the 6.8 UI and tile values render as stretch. (imagepackage/contents/config/main.xml:35-38; imagepackage/contents/ui/config.qml:153-174; transientimage.cpp:535-541) [source]
12. **Lock and login screens can reuse the same package.** The lock screen loads any `Plasma/Wallpaper` plugin and, when unconfigured, falls through to the Global Theme's default wallpaper automatically. Plasma Login Manager does the same from `/etc/plasmalogin.conf` but needs system-readable files; SDDM themes take one image path. (kscreenlocker/greeter/greeterapp.cpp:196-197, 334-357; plasma-login-manager/src/frontend/wallpaper/wallpaperapp.cpp:38-39, 99-101) [source]
13. **A procedural QML wallpaper plugin is possible but cannot be the default path.** The default plugin is hard-coded to `org.kde.image`; a Global Theme can select another plugin only from its layout script, i.e. only when the user resets the desktop layout. Treat it as an optional second phase. (libplasma/src/plasma/private/containment_p.cpp:28; plasma-workspace/lookandfeel/org.kde.breeze/contents/layouts/org.kde.plasma.desktop-layout.js) [source]
14. **Day/night is built in since Plasma 6.5**: any package with non-animated `images` and `images_dark` can crossfade at sunrise/sunset (`Image=...#day-night`, metadata `X-KDE-CrossFade`). Automatic Global Theme switching applies appearance settings only, so the wallpaper follows through the dark/light variant. (plasma-workspace/wallpapers/image/plugin/daynightwallpaper.cpp:153-232; plasma-workspace/kcms/lookandfeel/kded/lookandfeelautoswitcher.cpp:135-138) [source]
15. **Removing one Bezel Global Theme with "remove dependencies" deletes the shared user-local wallpaper** named in its `defaults`. System-wide installs are unaffected. (klookandfeelmanager.cpp:621-632; plasma-workspace/kcms/lookandfeel/kcm.cpp:381-382) [source]
16. **Build pipeline**: render every size from parametric SVG sources with QtSvg (PySide6, offscreen) into a 16-bit image, dither to 8-bit, write PNG, recompress with oxipng; cross-check with resvg. KDE's own tooling is `inkscape --shell` batches plus svgo with render-diff verification. Never run svgo/scour with default settings over Plasma Style SVGs. (breeze/cursors/src/build.sh:13-59; breeze-icons optimize-svg.sh) [source][tested]

## 1. Wallpaper package format in Plasma 6.8

### 1.1 Layout

```
Bezel/                         directory name = the name used in "Image=Bezel"
├── metadata.json
└── contents/
    ├── images/                required; at least one readable image
    │   ├── 2880x1920.png      base name must be WIDTHxHEIGHT
    │   └── ...
    ├── images_dark/           optional; same naming
    │   └── ...
    └── screenshot.png         optional; not used by the 6.8 chooser
```

| Element | Rule | Evidence |
|---|---|---|
| Package type | KPackage structure `Wallpaper/Images` | plasma-workspace/shell/packageplugins/wallpaperimages/plasma-packagestructure-wallpaperimages.json [source] |
| `contents/images/` | required directory | wallpaperpackage.cpp:25, 43 [source] |
| `contents/images_dark/` | optional directory; presence of at least one image adds the `dark-light` selector | wallpaperpackage.cpp:26, 44; packagefinder.cpp:98-108 [source] |
| `contents/screenshot.png` | declared file; the 6.8 chooser builds previews from the real images instead (light/dark shown as a diagonal split) | wallpaperpackage.cpp:45; plugin/model/packagelistmodel.cpp:54; plugin/provider/wallpaperpreviewimageprovider.cpp:16-34, 81-102 [source] |
| File naming | `resSize()` parses `<int>x<int>` from the base name (text before the first dot); files that do not parse are skipped when choosing | packagefinder.cpp:39-48, 201-206 [source] |
| Validity | package needs `metadata.json` (or legacy `metadata.desktop`) and at least one image whose suffix Qt can read | packagefinder.cpp:86-94, 131 [source] |
| Single file as wallpaper | a plain image file is also accepted (`Provider::Type::Image`); no dark variant, no size choice | mediaproxy.cpp:323-340; wallpaperpackage.cpp:75-81 [source] |

### 1.2 metadata.json

Keys the image plugin actually reads in 6.8:

| Key | Type | Effect | Evidence |
|---|---|---|---|
| `KPlugin.Id` | string | package identity; keep equal to the directory name | breeze/wallpapers/Next/metadata.json (`"Id": "Next"`) [source] |
| `KPlugin.Name` (+ `Name[xx]`) | string | title shown in the chooser ("Next" is displayed as "Hanabi") | plugin/model/packagelistmodel.cpp:50 [source] |
| `KPlugin.Authors[0].Name` | string | author line in the chooser | packagelistmodel.cpp:60-61 [source] |
| `KPlugin.License` | SPDX string | informational; KDE requires CC-BY-SA-4.0 for its own | community.kde.org/Design/Wallpapers/Wallpaper_design_guidelines [docs] |
| `X-KDE-PlasmaImageWallpaper-AccentColor` | string, or object `{"Light": "...", "Dark": "..."}` | accent colour used when the user enables "Accent colour from wallpaper"; overrides the colour extracted from the image | mediaproxy.cpp:239-285; develop-kde-org/content/docs/plasma/wallpapers/_index.md:13-59 [source][docs] |
| `X-KDE-CrossFade` | bool, default true | in day-night mode, crossfade during sunrise/sunset (false = hard switch) | plugin/daynightwallpaper.cpp:157-158, 192-198 [source] |

Minimal file modelled on the shipped default:

```json
{
    "KPlugin": {
        "Authors": [ { "Name": "Bezel contributors" } ],
        "Id": "Bezel",
        "License": "CC-BY-SA-4.0",
        "Name": "Bezel"
    },
    "X-KDE-PlasmaImageWallpaper-AccentColor": { "Light": "#......", "Dark": "#......" }
}
```

### 1.3 Accepted formats

The effective filter is "whatever `QImageReader` reports at run time", not a fixed list: `suffixes()` collects the glob patterns of `QImageReader::supportedMimeTypes()` (plugin/finder/suffixcheck.cpp:20-38) [source]. The package structure's own MIME list (avif, bmp, gif, heif, jpeg, jpg, png, svg, tiff, webp; wallpaperpackage.cpp:28-39) and the plugin's drop MIME list (imagepackage/metadata.json) are advisory.

| Format | Provided by | Guaranteed on a Plasma 6.8 system | Path taken by the 6.8 plugin | Verdict for Bezel |
|---|---|---|---|---|
| PNG | Qt core | yes | static (`TransientImage`), scaled decode | **use** |
| JPEG | Qt core | yes | static | only for photographic previews |
| SVG / SVGZ | Qt SVG (`qsvg` image plugin; Plasma links Qt::Svg) | yes | vector path when inside a package (section 3) | experimental alternative |
| WebP | qtimageformats | almost always | **animated path** (handler reports animation support) | avoid |
| AVIF | kimageformats, only if built with libavif >= 1 | distro dependent | **animated path** | avoid |
| JPEG XL | kimageformats, option `KIMAGEFORMATS_JXL` ON, needs libjxl >= 0.9.4 | distro dependent | **animated path** | avoid |
| HEIF/HEIC | kimageformats, option `KIMAGEFORMATS_HEIF` **OFF** by default | rarely | static | avoid |
| GIF | Qt core | yes | animated path | not applicable |

Evidence: kimageformats/CMakeLists.txt:56, 64, 78-82; kimageformats avif.cpp:1138 and jxl.cpp:1707 (`option == Animation`), heif.cpp:781 (no animation); Qt 6.11 qtimageformats `qwebphandler.cpp:348-353`; Qt 6.11 `qpnghandler.cpp:1076-1084` and `qjpeghandler.cpp:1139-1153` (no animation option) [source]. The classification code is `QImageReader(&dummyBuffer, suffix).supportsOption(QImageIOHandler::Animation)` in mediaproxy.cpp:302-311: it looks only at the suffix, so a still AVIF is treated like an animation, drawn by `AnimatedImage` without scaled decoding (imagepackage/contents/ui/mediacomponent/AnimatedImageComponent.qml:28-41), and excluded from day-night mode (packagefinder.cpp:67-75) [source]. Community reports of AVIF wallpapers failing or leaking memory on 6.3 exist (discuss.kde.org/t/31306; bugs.kde.org 502953, closed as duplicate) [community].

### 1.4 Install paths and tools

| Scope | Path | Evidence |
|---|---|---|
| System | `<prefix>/share/wallpapers/<Name>/` (`KDE_INSTALL_WALLPAPERDIR`) | breeze/wallpapers/CMakeLists.txt:1 [source] |
| User | `~/.local/share/wallpapers/<Name>/` | plugin/model/imageproxymodel.cpp:54; packagelistmodel.cpp:73 [source] |
| Extra user files | listed in `plasmarc` `[Wallpapers] usersWallpapers=` | imageproxymodel.cpp:49-50 [source] |
| Store downloads | `TargetDir=wallpapers`, `Uncompress=subdir-archive`, then `plasma-apply-wallpaperimage %f` | plasma-workspace/wallpapers/image/wallpaper.knsrc [source] |

All `wallpapers/` directories under every XDG data directory are scanned recursively for packages and loose images (packagefinder.cpp:113-176; imageproxymodel.cpp:54) [source]. Copying the directory is sufficient; `kpackagetool6 --type Wallpaper/Images --install <dir>` does the same through KPackage [unverified: command not run here].

### 1.5 How the 6.8 default wallpaper is packaged

`breeze/wallpapers/Next` (display name "Hanabi", author Krystian Zajdel, CC-BY-SA-4.0) [source]:

| File | Pixels | Aspect | Bytes | Encoding |
|---|---|---|---|---|
| images/1440x2960.png | 1440x2960 | 0.486 (phone) | 2,588,902 | PNG 8-bit RGB, non-interlaced |
| images/5120x2880.png | 5120x2880 | 16:9 | 8,131,085 | same |
| images/7680x2160.png | 7680x2160 | 32:9 | 8,835,507 | same |
| images_dark/1440x2960.png | | | 2,634,108 | same |
| images_dark/5120x2880.png | | | 8,128,905 | same |
| images_dark/7680x2160.png | | | 8,797,575 | same |

Total 39.1 MB. Each PNG contains only `IHDR`, one `IDAT` and `IEND`: no `sRGB`, `gAMA`, `iCCP`, `pHYs` or text chunks (chunk walk of the files) [tested]. There is no `screenshot.png` and no accent-colour key. The same three-size scheme is used by the recent former defaults in plasma-workspace-wallpapers (Coast, Orionids, Sub-Arctic, Waterfall); older wallpapers ship twelve JPEG sizes from 640x480 to 2560x1600; nothing upstream ships SVG, AVIF, WebP or JXL (repository tree of plasma/plasma-workspace-wallpapers, branch Plasma/6.8, via the GitLab API) [source]. This matches KDE's written guideline: PNG; three sizes 5120x2880 (desktop), 7680x2160 (ultrawide), 1440x2960 (mobile); light and dark version of each; keep the top third, at least the top-left quadrant, calm for desktop icons; no text or logos (community.kde.org/Design/Wallpapers/Wallpaper_design_guidelines) [docs].

## 2. How the image plugin picks and draws a file

### 2.1 The choice

`WallpaperPackage::findPreferredImageInPackage(package, targetSize)` (packagefinder.cpp:178-229) runs `findBestMatch` once over `images` and once over `images_dark` and stores the winners as `preferred` and `preferredDark`. The score is `distance()` (packagefinder.cpp:25-34) [source]:

```
distance(file, screen) = |file.w/file.h - screen.w/screen.h| * 25000
                       + (file.w >= screen.w ? file.w - screen.w : 2 * (screen.w - file.w))
```

- Lowest distance wins; on a tie the first directory entry wins (strict `<`, packagefinder.cpp:210).
- Only the width enters the size term. Height matters through the aspect ratio alone.
- 0.1 of aspect-ratio difference costs 2500 points, the same as a file 2500 px wider than needed or 1250 px too narrow. Being too small is penalised twice as hard as being too large.
- An empty target falls back to 1920x1080 (packagefinder.cpp:186-188).
- The target is the wallpaper item's size in physical pixels: `Qt.size(root.width * Screen.devicePixelRatio, root.height * Screen.devicePixelRatio)` (imagepackage/contents/ui/main.qml:81), so a 2256x1504 panel at 150 % scale still asks for about 2256x1504 [source].
- The choice is re-run when the size changes (mediaproxy.cpp:114-131) and when the dark/light state flips (mediaproxy.cpp:189-219) [source].

### 2.2 The drawing (new in the 6.x series: `TransientImage`)

Static images are no longer drawn by QML `Image`. A C++ item `TransientImage` loads on a worker thread, uploads a texture and then drops the `QImage` to save memory (plugin/transientimage.h:90-95; transientimage.cpp:322-327, 470-478) [source].

For a raster file (transientimage.cpp:293-303) it calls `QImageReader::setScaledSize(preferredSourceSize(originalSize))`:

| Fill mode | Decode size | Then on the GPU |
|---|---|---|
| Scaled and cropped (2) | if the file is smaller than the screen in either dimension: original size; otherwise scaled down to cover the screen | centre crop to the item (transientimage.cpp:214-219, 515-523) |
| Scaled, keep proportions (1) | original if smaller, otherwise scaled to fit | centred, bars filled with colour or blur (221-226, 525-533) |
| Scaled (0) | exactly the screen size, aspect ignored | stretched (211-212, 535-541) |
| Centered (6) | original | 1 image pixel = 1 device pixel, centred, cropped if larger (205-209, 496-513) |

Consequences: downscaling happens on the CPU with Qt's smooth scaler (for PNG, `QImageReader` falls back to `QImage::scaled(..., Qt::SmoothTransformation)`: qtbase 6.11 src/gui/image/qimagereader.cpp:1206-1207) and the texture is only screen-sized; upscaling is left to linear texture filtering and looks soft [source]. So masters should be at least as large as the largest target of their family.

### 2.3 Fill mode: values, default, storage

| UI label (6.8) | `FillMode` | Qt enum | Notes |
|---|---|---|---|
| Scaled and cropped | 2 | PreserveAspectCrop | **default** (main.xml:35-38) |
| Scaled | 0 | Stretch | distorts |
| Scaled, keep proportions | 1 | PreserveAspectFit | background: `Blur` (bool) or `Color` |
| Centered | 6 | Pad | background as above |
| (Tiled) | 3, 4, 5 | Tile* | not offered in 6.8 (config.qml:157-174); rendered like Stretch (transientimage.cpp:535-541) |

Storage: `~/.config/plasma-org.kde.plasma.desktop-appletsrc`, group `[Containments][<id>][Wallpaper][org.kde.image][General]`, keys `Image`, `FillMode`, `Color`, `Blur`, `DynamicMode`; the plugin itself is the containment key `wallpaperplugin` (plasma-workspace/shell/shellcorona.cpp:1956; libplasma/src/plasma/containment.cpp:232; develop-kde-org/content/docs/plasma/scripting/api.md:44-52) [source][docs]. It is per screen and per activity. `plasma-apply-wallpaperimage --fill-mode stretch|preserveAspectFit|preserveAspectCrop|pad <path>` writes it for all desktops (plasma-workspace/wallpapers/image/plasma-apply-wallpaperimage.cpp:42-47, 84-101) [source].

### 2.4 Worked examples

Computed with a line-for-line reimplementation of `distance()`; "crop" is the share of the source image lost by the default fill mode [tested].

Stock Breeze set (1440x2960, 5120x2880, 7680x2160):

| Screen | File chosen | Distance | Scale | Lost |
|---|---|---|---|---|
| 2256x1504 (Framework 13) | 5120x2880 | 9808 | 0.52x | 15.6 % of width |
| 2880x1920 (Framework 13 2.8K) | 5120x2880 | 9184 | 0.67x | 15.6 % of width |
| 2560x1600 (Framework 16) | 5120x2880 | 7004 | 0.56x | 10.0 % of width |
| 1920x1200 (Framework 12) | 5120x2880 | 7644 | 0.42x | 10.0 % of width |
| 1920x1080 | 5120x2880 | 3200 | 0.38x | none |
| 3440x1440 | 5120x2880 | 16958 | 0.67x | 25.6 % of height |
| 5120x1440 | 7680x2160 | 2560 | 0.67x | none |
| 3840x2160 | 5120x2880 | 1280 | 0.75x | none |
| 1080x1920 portrait | 1440x2960 | 2260 | 0.75x | 13.5 % of height |
| 1504x2256 portrait | 1440x2960 | 4633 | 1.04x (upscaled) | 27.0 % of height |
| 1024x768 | 5120x2880 | 15207 | 0.27x | 25.0 % of width |
| 1280x1024 | 5120x2880 | 17034 | 0.36x | 29.7 % of width |
| 7680x4320 | 5120x2880 | 5120 | 1.50x (upscaled, soft) | none |
| 1920x1920 | 1440x2960 | 13798 | 1.33x (upscaled) | 51.4 % of height |

Proposed Bezel set (section 6; the square master does not change any other row):

| Screen | File chosen | Distance | Scale | Lost |
|---|---|---|---|---|
| 2256x1504 | 2256x1504 | 0 | 1.00x | none |
| 2880x1920 | 2880x1920 | 0 | 1.00x | none |
| 2560x1600 | 3840x2400 | 1280 | 0.67x | none |
| 1920x1200 | 3840x2400 | 1920 | 0.50x | none |
| 1920x1080 | 5120x2880 | 3200 | 0.38x | none |
| 2560x1440 | 5120x2880 | 2560 | 0.50x | none |
| 3440x1440 | 5120x2160 | 2143 | 0.67x | 0.8 % of height |
| 3840x1600 | 5120x2160 | 2021 | 0.75x | 1.2 % of height |
| 5120x1440 | 7680x2160 | 2560 | 0.67x | none |
| 3840x2160 | 5120x2880 | 1280 | 0.75x | none |
| 7680x4320 | 7680x4320 | 0 | 1.00x | none |
| 1080x1920 portrait | 2160x3840 | 1080 | 0.50x | none |
| 1504x2256 portrait | 1920x2880 | 416 | 0.78x | none |
| 1200x1920 portrait (Framework 12 as tablet) | 1600x2560 | 400 | 0.75x | none |
| 1024x768 | 2400x1800 | 1376 | 0.43x | none |
| 1280x1024 (5:4) | 2400x1800 | 3203 | 0.57x | 6.2 % of width |
| 1366x768 | 5120x2880 | 3776 | 0.27x | none |
| 3000x2000 (3:2) | 2880x1920 | 240 | 1.04x (slight upscale) | none |
| 2400x1080 (20:9) | 5120x2160 | 6424 | 0.50x | 6.2 % of width |
| 1720x1440 (odd) | 2400x1800 | 4152 | 0.80x | 10.4 % of width |
| 1080x2340 (phone) | 2160x3840 | 3604 | 0.61x | 17.9 % of width |
| 1920x1920 (square) | 2880x2880 (without it: 1920x2880, 33.3 % of height lost) | 960 | 0.67x | none |

## 3. Vector (SVG) wallpapers

### 3.1 What the stock plugin does with SVG

- **SVG inside a package** (`contents/images/3840x2160.svg`): the background type becomes `VectorImage` (mediaproxy.cpp:307-308), the source becomes `image://package/get?dir=...&darkMode=...` (mediaproxy.cpp:426-440), and `TransientImage` handles that URL itself in `loadPackage()`: it creates a `QSvgRenderer`, allocates an ARGB32 image of `renderer.defaultSize().scaled(requestedSize, Qt::KeepAspectRatioByExpanding)` and renders the document into it (transientimage.cpp:242-278) [source]. The result is rasterised at exactly the pixel size needed to cover the screen, for every resolution, then centre-cropped. Upstream tests this case, including dark variants (plugin/autotests/testdata/svg-dark-light) [source]. `.svg` and `.svgz` are both accepted (transientimage.cpp:268).
- **A single SVG file** selected as wallpaper goes through `loadSimpleImage()` (transientimage.cpp:293-303): `QImageReader` reports the SVG's intrinsic size, and for the default fill mode `preferredSourceSize()` returns that intrinsic size whenever it is smaller than the screen in either dimension (transientimage.cpp:214-219). A 1920x1080 SVG on a 4K screen is therefore rasterised at 1920x1080 and magnified [source]. Workaround if a single file must be used: give it a huge intrinsic size (for example `width="15360" height="8640"`), which is then rendered scaled down to cover.
- The file name still drives selection. Several SVGs with different names can coexist (`2880x1920.svg`, `5120x2880.svg`, `2160x3840.svg`): the plugin picks by name and renders the pick natively. This is the only way to get a different composition per aspect ratio from the stock plugin.
- Do not put a `.png` and an `.svg` with the same size name in one directory: equal distances are resolved by directory order.

### 3.2 Aspect ratio behaviour [tested, Qt 6.12.1]

| Question | Result |
|---|---|
| Is content outside the `viewBox` revealed on wider or taller screens? | No. Exactly the viewBox is rendered and then cropped; a full-bleed rectangle from -4000 to +8000 left no trace outside the viewBox. |
| Does root `preserveAspectRatio` (`slice`, `meet`, `none`) matter? | No. All four variants rendered identically: the viewBox is stretched to the target rectangle (QSvgRenderer's default `Qt::IgnoreAspectRatio`). In QtSvg 6.11 the attribute is parsed only for symbol-like elements (qsvghandler.cpp:2676-2818) [source]. |
| What if `width`/`height` and `viewBox` have different aspect ratios? | The picture is distorted, because Plasma sizes the image from `width`/`height` and QtSvg stretches the viewBox into it. Keep them proportional or omit `width`/`height` (a viewBox-only file reported default size 3840x2160 correctly). |
| Nested `<svg>` with its own `preserveAspectRatio`? | Skipped with the warning "SVG Document must not contain nested svg elements in Svg Tiny 1.2". |

So a single SVG cannot recompose itself: every screen sees a centre crop of one composition, exactly like a bitmap, only sharper.

### 3.3 QtSvg feature limits that matter for artwork

Qt 6.11 (the minimum for Plasma 6.8, plasma-workspace/CMakeLists.txt:11) goes beyond SVG Tiny 1.2 unless the `Tiny12FeaturesOnly` option is set: it accepts `filter`, `mask`, `marker`, `symbol`, `pattern` (qtsvg 6.11 src/svg/qsvghandler.cpp:3374-3400) and the filter primitives feGaussianBlur, feOffset, feMerge, feColorMatrix, feComposite, feFlood, feBlend; it explicitly rejects feTurbulence, feDropShadow, feComponentTransfer, feMorphology, feDisplacementMap, feConvolveMatrix, feImage, feTile and the lighting filters (qsvghandler.cpp:3453-3490) [source].

| Feature | Status | Evidence |
|---|---|---|
| Solid fills, strokes, rounded rects, paths, opacity, group opacity | work | [tested] |
| Linear and radial gradients | work, **no dithering**: #16161a to #2a2a32 over 3840 px gave 45 distinct colours, flat runs up to 162 px, identical rows | [tested] |
| `pattern` fills | work | [tested] |
| `mask` | works, costs an offscreen buffer (53 ms at 4K, 231 ms at 8K for one full-screen mask) | [tested] |
| `clipPath` / `clip-path` | **not supported**: the clipped rectangle was drawn unclipped; no handler exists in the source | [tested][source] |
| `mix-blend-mode` | **ignored** | [tested] |
| `comp-op` (Qt/SVG Tiny extension) | works as a style property (`style="comp-op:multiply"`), not as a bare attribute; feBlend also works | [tested] |
| feGaussianBlur | works but is slow (0.3-0.7 s for 4-8 megapixel regions) and **the element is not drawn at all** when the filter region exceeds 2^23 = 8,388,608 pixels (2896x2896 drawn, 2900x2900 gone; warning "The requested filter buffer is too big, ignoring"). Raising `QT_IMAGEIO_MAXALLOC` lifts it, which a theme cannot do for the user. A full-screen glow therefore disappears on 5K, 5K2K and 8K screens | [tested]; qtsvg qsvgfilter.cpp:346-347 [source] |
| Percentage lengths on shapes (`width="100%"`) | **not resolved**: treated as 100 user units | [tested] |
| CSS `<style>` with class and id selectors | works | [tested] |
| CSS custom properties (`var(--x)`) | not supported (painted black) | [tested] |
| `vector-effect="non-scaling-stroke"` | works (4 px instead of 7 px at 2x) | [tested] |
| Text | rendered with whatever fonts the user has; convert text to paths | [tested: rendered; font dependence is inherent] |
| Noise or grain | no feTurbulence; would need an embedded bitmap in a `pattern` | [source] |

### 3.4 Cost [tested, relative]

| Content (3840x2160 document) | 2256x1504 | 3840x2160 | 5120x2880 | 7680x4320 |
|---|---|---|---|---|
| 20 flat rounded rectangles | 8 ms | 13 ms | 24 ms | 54 ms |
| full-screen linear gradient | 8 ms | 12 ms | 26 ms | 45 ms |
| 24 gradient-filled rounded rects with opacity | 17 ms | 29 ms | 49 ms | 86 ms |
| the same inside a group with opacity | 25 ms | 61 ms | 92 ms | 194 ms |

Rendering happens once per load or resize on a worker thread, and the `QImage` is released after upload. What stays is one texture of cover size: 13.6 MB for 2256x1504, 22 MB for 2880x1920, 33 MB for 3840x2160, 133 MB for 7680x4320 (4 bytes per pixel; the same as for a bitmap wallpaper). Because the wallpaper item blocks the splash screen until it is loaded (main.qml:53), a flat SVG is actually quicker at login than decoding an 8 MB PNG.

### 3.5 Authoring rules if Bezel ships SVG wallpapers

1. Put them in a package; never hand users a loose SVG as "the wallpaper".
2. One file per aspect-ratio family, named `WIDTHxHEIGHT.svg`, each composed for that ratio. Use the same families as the bitmap matrix.
3. Root element: `viewBox` with the family's ratio; either no `width`/`height` or values with the identical ratio. No `preserveAspectRatio` tricks.
4. Absolute user units everywhere; no percentages, no nested `<svg>`, no `clipPath` (pre-clip the geometry with a path boolean operation, or use `mask` sparingly), no `mix-blend-mode`, no filters, no text elements, no CSS variables.
5. Gradients only as short, steep ramps (several levels per 10 px) or accept banding; there is no way to dither inside QtSvg.
6. Fill the whole viewBox with an opaque background rectangle in absolute units (otherwise the plugin's backing colour shows through).
7. Validate every file by rendering it with QtSvg and with a second renderer and comparing (section 8).

## 4. The alternative: a procedural QML wallpaper plugin

### 4.1 What it is

A wallpaper *plugin* (as opposed to a wallpaper *image package*) is a KPackage of type `Plasma/Wallpaper`: QML that plasmashell instantiates behind the desktop. "Image", "Slideshow" and "Plain Color" are themselves such plugins.

```
org.bezel.wallpaper/                 (id is a placeholder; must match KPlugin.Id)
├── metadata.json                    "KPackageStructure": "Plasma/Wallpaper", "X-KDE-ParentApp": "org.kde.plasmashell"
└── contents/
    ├── ui/main.qml                  required; root item must be WallpaperItem
    ├── ui/config.qml                optional settings page; properties named cfg_<Key>
    ├── config/main.xml              optional KConfigXT schema, group "General"
    └── images/, data/, code/        optional payload
```

| Fact | Evidence |
|---|---|
| Structure: `mainscript` = `ui/main.qml` (required), default root `plasma/wallpapers/`, optional `config`, `ui`, `images`, `theme`, `data`, `code` | libplasma/src/plasma/packagestructure/qmlWallpaper/wallpaper.cpp:17-52 [source] |
| Install paths: `/usr/share/plasma/wallpapers/<id>/`, `~/.local/share/plasma/wallpapers/<id>/` | same file; plasma-workspace/wallpapers/CMakeLists.txt:16; develop-kde-org/content/docs/plasma/scripting/api.md:152-165 [source][docs] |
| Root type `WallpaperItem` (import `org.kde.plasma.plasmoid`) with properties `pluginName`, `configuration`, `contextualActions`, `loading`, `accentColor` | libplasma/src/plasmaquick/plasmoid/wallpaperitem.h:41-70 [source] |
| Loader passes `configuration` and `pluginName` as initial properties; settings come from `contents/config/main.xml` | libplasma/src/plasmaquick/plasmoid/wallpaperitem.cpp:114-184 [source] |
| Smallest real example (one `Rectangle` bound to `configuration.Color`, sets `accentColor`) | plasma-workspace/wallpapers/color/contents/ui/main.qml [source] |
| Store category `Plasma Wallpaper Plugin6`, installed as a KPackage, flagged `ContentWarning=Executables` | plasma-workspace/components/shellprivate/wallpaperplugin.knsrc [source] |
| Settings are stored per desktop in `[Containments][N][Wallpaper][<plugin id>][General]` | plasma-workspace/shell/shellcorona.cpp:1956 [source] |

### 4.2 What it could do that images cannot

- Draw the design from primitives (`Rectangle`, Qt Quick Shapes, `Canvas`, `ShaderEffect`) laid out against the real item size, so composition is exact for any aspect ratio: motifs anchored to the centre or a corner, sized relative to the short edge, with no cropping at all.
- Bind colours to the live palette (`Kirigami.Theme.backgroundColor`, `highlightColor`), so accent colour and light/dark follow instantly and continuously rather than in two fixed variants [unverified: standard Kirigami bindings, not exercised here].
- Dither gradients in a fragment shader, removing banding entirely.
- Report its own accent colour through `WallpaperItem.accentColor` (as the colour plugin does).
- React to time of day. The stock day/night scheduler type (`DayNightWallpaper`) lives in the private QML module `org.kde.plasma.wallpapers.image`; a third-party plugin would have to compute its own schedule or depend on that private import [source: plugin/daynightwallpaper.h is not public API].
- Memory: no screen-sized texture is needed for shapes or shaders (a `Canvas` or `layer.enabled` brings it back).

### 4.3 What it costs

| Issue | Detail |
|---|---|
| Cannot be the theme default | The default plugin is the constant `"org.kde.image"` (libplasma/src/plasma/private/containment_p.cpp:28). The Global Theme `defaults` file has only `[Wallpaper] Image=`, consumed by the image plugin (plasma-workspace/wallpapers/defaultwallpaper.cpp:21-23). The only theme-side hook is the layout script, which may set `desktop.wallpaperPlugin` and write plugin config exactly as Breeze's script sets `org.kde.image` (plasma-workspace/lookandfeel/org.kde.breeze/contents/layouts/org.kde.plasma.desktop-layout.js; develop-kde-org/content/docs/plasma/scripting/api.md:107-118) and runs only when the layout is applied [source][docs]. Otherwise an installer script must call `setWallpaper` or `evaluateScript` over D-Bus (shellcorona.cpp:1933-1993). |
| Separate install unit | A Global Theme package cannot carry a wallpaper plugin inside itself; it is a second package in another directory. |
| Discoverability | It appears under "Wallpaper type", not in the image grid; users looking for "the Bezel wallpaper" among images will not find it. |
| Executable content | QML runs inside plasmashell. A bug can crash or slow the shell; the store labels such packages as executables. An image cannot do that. |
| API drift | The plugin API changed between Plasma 5 and 6 (root item, imports). Every Plasma release needs a retest; images need none. |
| Shaders | `ShaderEffect` in Qt 6 needs precompiled `.qsb` files, so the build needs Qt Shader Tools [unverified]. |
| Lock screen | Works in principle: the greeter loads any `Plasma/Wallpaper` package named by `kscreenlockerrc` `[Greeter] WallpaperPlugin` and gives it `configuration` and `pluginName` (kscreenlocker/greeter/greeterapp.cpp:196-197, 238-264, 334-357) [source]. Nothing sets that key automatically; it must be written by an installer, and a plugin that misbehaves there degrades the lock screen. |
| Login screen | Plasma Login Manager also loads `Plasma/Wallpaper` plugins (plasma-login-manager/src/frontend/wallpaper/wallpaperapp.cpp:38-39) but runs as a system user, so the plugin must be installed system-wide and configured in `/etc/plasmalogin.conf` with root rights. SDDM themes cannot use it at all. |
| Power | A static scene costs nothing after the first frame: Qt Quick renders only when the scene changes. Any continuous animation keeps the GPU and compositor awake behind every window; the stock plugin goes as far as pausing animated images whenever a window is maximised (imagepackage/contents/ui/mediacomponent/AnimatedImageComponent.qml:23-41). A Bezel plugin must be event-driven (palette change, a timer every few minutes), never frame-driven. |
| Other desktops, screenshots, previews | Still need bitmaps, so the raster pipeline is required anyway. |

### 4.4 Assessment

For the stated goal ("pick Bezel Dark and everything applies") static images win: they are the only thing the Global Theme mechanism understands natively, they are inert data, and with the matrix in section 6 they are already pixel-exact on Framework panels and well composed elsewhere. The plugin is the better *technical* answer to "any resolution" and to live accent tracking, but it adds a second package, an installer step, executable code in the shell and per-release maintenance. Recommendation: ship images first; keep the artwork parametric (section 8) so the same geometry can later be ported to a plugin as an opt-in "Bezel Live" extra.

## 5. Light/dark variants and dynamic wallpapers

### 5.1 How `images_dark` is chosen

```
useDark = fragment contains "dark"
       || (isDarkColorScheme(Plasma::Theme palette) && !fragment contains "light")
```
(mediaproxy.cpp:371-372, 434-435) [source]

- `isDarkColorScheme()` is `qGray(palette.window().color()) < 192` (mediaproxy.cpp:230-237). The palette is that of `Plasma::Theme`, i.e. the **Plasma Style**: if the style ships a `colors` file the palette comes from it, otherwise from the application colour scheme (libplasma/src/plasma/private/theme_p.cpp:377-395, 165-180). The UI text says the same: "Based on whether the Plasma style is light or dark" (config.qml:206-207) [source].
- Practical meaning: Breeze Twilight (light colour scheme, `plasmarc [Theme] name=breeze-dark`) shows the dark wallpaper (plasma-workspace/lookandfeel/org.kde.breezetwilight/contents/defaults) [source]. If Bezel's Plasma Style follows the colour scheme (no `colors` file), the wallpaper follows the colour scheme; if Bezel ships separate light and dark styles with fixed colours, the wallpaper follows the style.
- The switch is live: `Plasma::Theme::themeChanged` triggers a reload with a crossfade (mediaproxy.cpp:57, 189-219; imagepackage/contents/ui/ImageStackView.qml:152-170) [source].
- A dark file is looked up independently of the light one; if `images_dark` lacks a good match for a size, the best dark file is still used (packagefinder.cpp:219-228). Keep both directories identical in their list of sizes.

### 5.2 User override: `DynamicMode` and URL fragments

| UI choice ("Switch dynamic wallpapers") | `DynamicMode` | Fragment written to `Image` | Behaviour |
|---|---|---|---|
| Based on whether the Plasma style is light or dark | 0 (Automatic) | none | as 5.1 |
| Based on the day-night cycle | 1 (DayNight) | `#day-night` | light by day, dark by night, crossfade during the transition |
| Always use dark variant | 2 (AlwaysDark) | `#dark` | pinned |
| Always use light variant | 3 (AlwaysLight) | `#light` | pinned |

Evidence: plugin/utils/dynamicmode.h:15-20; plugin/imagebackend.cpp:490-507; config.qml:201-218; main.xml:17-30 [source]. Note: the tooltip in main.xml:66-70 lists 2 as "light" and 3 as "dark", contradicting the enum; the enum is what the code uses. The fragment on `Image`, not the integer, is what actually selects the picture (main.xml:61-65).

`#day-night` is offered only when both directories contain still images (packagefinder.cpp:67-75, 104-106). The scheduler takes sunrise/sunset from KNightTime (`KDarkLightScheduleProvider`), distinguishes Night, Sunrise, Day, Sunset, blends with the transition's progress and refreshes once a minute while blending (daynightwallpaper.cpp:108-112, 187-232). Times are configured in the `kcm_nighttime` module (config.qml:228-233; plasma-workspace/kcms/nighttime). The feature arrived with Plasma 6.5 (blogs.kde.org/2025/05/24/this-week-in-plasma-time-of-day-wallpapers/) [source][community].

### 5.3 Interaction with automatic Global Theme switching

`kdeglobals [KDE] AutomaticLookAndFeel=true` with `DefaultLightLookAndFeel` / `DefaultDarkLookAndFeel` makes a kded module apply the light or dark Global Theme at the day/night boundary, optionally waiting for idle (plasma-workspace/kcms/lookandfeel/lookandfeelsettings.kcfg:7-30). It applies `KLookAndFeelManager::AppearanceSettings` only (lookandfeelautoswitcher.cpp:135-138): colours, style, icons, Plasma Style, cursors, decoration; no layout [source]. Since nothing in that path sets a wallpaper, the wallpaper changes solely because the Plasma Style palette flips and the image plugin swaps to `images_dark`. With one shared `Bezel` package in Automatic mode this works without any extra logic. If the user instead picks "day-night cycle" for the wallpaper, the two schedules come from the same KNightTime source but the theme switch may be delayed by the idle rule, so the wallpaper can lead the theme by a few minutes.

### 5.4 What stock Plasma 6.8 offers, and third parties

| Plugin | Ships with | Dynamic behaviour |
|---|---|---|
| Image (`org.kde.image`) | plasma-workspace | light/dark, day-night crossfade, animated GIF/WebP/AVIF |
| Slideshow (`org.kde.slideshow`) | plasma-workspace (same QML as Image) | timed rotation, default 900 s (main.xml:47-50) |
| Plain Color (`org.kde.color`) | plasma-workspace | none |
| Picture of the Day, Haenau, Hunyango | kdeplasma-addons | online daily image; generative patterns [unverified: repository not inspected] |

Third party: "Dynamic Wallpaper" (zzag/plasma5-wallpapers-dynamic; master targets Plasma 6 from v5.0.0; wallpapers are multi-frame AVIF files with sun-position metadata built by a companion tool), video wallpaper plugins (for example "Smart Video Wallpaper Reborn"), and various store plugins of mixed maintenance; forum threads note that many older plugins do not work on Plasma 6 (github.com/zzag/plasma5-wallpapers-dynamic; discuss.kde.org/t/11324; discuss.kde.org/t/18288) [community]. None of these is needed for Bezel: the stock two-variant mechanism covers light/dark and day/night.

## 6. Render matrix proposal

### 6.1 Sizes

One master per aspect-ratio family, sized so that no common screen of the family is upscaled; Framework's own panels get exact files. Identical list in `images/` and `images_dark/`.

| # | File | Megapixels | Family | Serves (examples) | Why |
|---|---|---|---|---|---|
| 1 | 2256x1504 | 3.4 | 3:2 | Framework 13 (2256x1504), 2160x1440 | pixel-exact on the most common Framework panel |
| 2 | 2880x1920 | 5.5 | 3:2 | Framework 13 2.8K, 3000x2000 | pixel-exact |
| 3 | 3840x2400 | 9.2 | 16:10 | Framework 16 (2560x1600), Framework 12 (1920x1200), 2880x1800, 1280x800 | integer-friendly downscales (0.667x, 0.5x) |
| 4 | 5120x2880 | 14.7 | 16:9 | 1366x768 to 5K | same as KDE's standard desktop size |
| 5 | 7680x4320 | 33.2 | 16:9 | 6K and 8K | optional; only chosen at 6K and above |
| 6 | 5120x2160 | 11.1 | 21:9 (2.37) | 2560x1080, 3440x1440, 3840x1600, 5120x2160 | |
| 7 | 7680x2160 | 16.6 | 32:9 | 3840x1080, 5120x1440, 7680x2160 | same as KDE's ultrawide size |
| 8 | 2400x1800 | 4.3 | 4:3 | 1024x768 to 2048x1536; 5:4 with 6 % crop | |
| 9 | 2160x3840 | 8.3 | 9:16 | rotated FHD/QHD/4K monitors | |
| 10 | 1920x2880 | 5.5 | 2:3 | Framework 13 rotated | |
| 11 | 1600x2560 | 4.1 | 10:16 | Framework 16 rotated, Framework 12 in tablet portrait | |
| 12 | 2880x2880 | 8.3 | 1:1 | square and near-square panels (for example 2560x2880) | caps the worst crop between 2:3 and 4:3 (see 6.2) |

Total 124 megapixels per variant (116 without the square master). Hardware facts (panel sizes and modes) are owned by 02-framework-hardware-targets.md; adjust rows 1-3, 10 and 11 if that file lists other native modes.

A leaner eight-file set (drop 1, 5, 11 and 12) still gives correct families for everything except near-square screens; Framework 13's base panel then receives a 0.78x downscale of file 2 and 16:10 portrait a 6 % crop (computed in section 2.4's method) [tested].

Rule to remember when changing the list: the selector sees only names. For a screen of width w and ratio r, a candidate of width W and ratio R scores `25000*|R - r| + (W >= w ? W - w : 2*(w - W))`. A new size can steal screens from a neighbour family if it is much closer in width; re-run the table after every change.

### 6.2 Safe-area composition rule

Worst-case loss found by sweeping every aspect ratio from 0.40 to 4.00 at short edges of 1080, 1440 and 2160 px through the selector [tested]:

| Region of screen aspect ratios | Worst loss | Where it occurs |
|---|---|---|
| 4:3 to 16:9 (the 4:3, 3:2, 16:10 and 16:9 masters against each other) | 5.6-6.7 % | for example 1528x1080, 1847x1080 |
| between 16:9 and 21:9 | 14.1 % | ratio 2.07, for example 2981x1440 |
| between 21:9 and 32:9 | 21.3 % | ratio 3.01, for example 4334x1440 |
| wider than 32:9 | 11 % at 4:1 | |
| between 1:1 and 4:3, square master shipped | 13.0-14.5 % | for example 1670x1440 |
| between 2:3 and 1:1, square master shipped | 20.2-21.6 % | for example 1440x1694 |
| between 2:3 and 4:3, square master **not** shipped | up to 33.6 % | square screens |
| between 10:16 and 9:16 | 6.4 % | |
| taller than 9:16 | 17.9 % at 9:19.5, 28.9 % at 2:5 | phones |

With the square master the worst case anywhere between 9:16 and 32:9 is 21.6 %; without it, near-square screens lose a third of the image. That makes file 12 worth its 8 megapixels.

Rules for every master:

1. **Focal box**: keep the motif and anything that must not be cut inside the central 75 % x 75 % of the canvas (12.5 % margin per side). That survives a 25 % loss on either axis, which covers every case in the table between 9:16 and 32:9 when the square master is shipped.
2. **Bleed**: background structure must run past all four edges; no frame, vignette or border that a crop would cut unevenly.
3. **Calm zones**: keep the top third, and at the very least the top-left quadrant, low-contrast for desktop icons (KDE guideline) and the bottom 8 % calm for the panel.
4. **Motif size** is defined relative to the short edge (for example 28-36 % of it), so it looks the same size on every family.
5. **Universal master**: consumers that take exactly one image (SDDM theme background, other desktops, the Global Theme preview) should get the 16:10 master, the best compromise for Framework hardware: 6.25 % of the width is cropped on 3:2, 10 % of the height on 16:9, nothing on 16:10. If a single file must survive both 32:9 and 9:16, the motif has to sit in the central 31.6 % x 50 % of a 16:9 canvas (37.5 % x 42.2 % of a 3:2 canvas, 56 % x 28 % of a square): 32:9 keeps only half the height of 16:9, 9:16 keeps only 31.6 % of its width. That box is the hard lower bound; the multi-master set exists so that normal designs need not be that cramped.

### 6.3 Format and file-size budget

Measured on synthetic 8-bit images (dark diagonal gradient #16161a to #2a2a32; zlib level 9, before oxipng) [tested]:

| Content | PNG at 3840x2160 | PNG at 7680x4320 | Lossless WebP 4K | JPEG q95 4:4:4 4K |
|---|---|---|---|---|
| flat shapes on a flat field | 0.03 MB | 0.11 MB | under 0.01 MB | 0.25 MB |
| gradient, plain rounding (bands) | 0.09 MB | 0.25 MB | 0.02 MB | 0.25 MB |
| gradient + 8x8 Bayer ordered dither | 0.61 MB | 1.88 MB | 0.44 MB | 0.31 MB, dither destroyed |
| gradient + 64x64 tiled random threshold | 1.28 MB | 4.41 MB | 0.92 MB | 0.46 MB, dither destroyed |
| gradient + white noise, same on all channels | 3.33 MB | 13.05 MB | 2.08 MB | 0.46 MB, dither mostly destroyed |
| gradient + white noise per channel | 4.80 MB | 18.92 MB | 3.22 MB | 0.42 MB |

"Destroyed": after a JPEG round trip the share of pixels differing from their left neighbour fell from 0.50 to 0.04 (Bayer, q95 4:4:4) and to 0.00 at q90 4:2:0, so the bands return. Lossy 8-bit AVIF behaves the same way (0.02-0.05 MB files) [tested for size; band return inferred].

Budget for the full matrix, both variants (248 megapixels with the square master):

| Design style | Estimate |
|---|---|
| flat fields, hard edges, steep ramps only | about 1 MB |
| full-frame smooth gradients, undithered (will band) | about 2 MB |
| full-frame smooth gradients, Bayer-dithered | about 16 MB (12 MB without the 8K file) |
| film grain / white-noise dither | 90 MB or more: not acceptable |

Target: under 16 MB installed, hard ceiling 20 MB (the stock default is 39 MB for three sizes). If a design needs full-frame dithered gradients and the budget is tight, drop the 8K file first.

Decisions:

- **PNG, 8-bit RGB (colour type 2), no alpha, non-interlaced, no ancillary chunks.** This is byte-for-byte the profile of KDE's own default (section 1.5) and the only lossless format on the static path.
- **Bit depth**: nothing downstream is deeper than 8 bits per channel. SVG is rasterised into `Format_ARGB32_Premultiplied` (transientimage.cpp:271) and bitmaps are uploaded with `createTextureFromImage` with no high-depth request (transientimage.cpp:476) [source]. A 10- or 16-bit source would be truncated without dithering [unverified: the texture format chosen by Qt Quick for 16-bit images was not tested]. A 16-bit PNG at 7680x4320 would also need 265 MB decoded, above Qt's default 256 MB image allocation limit (limit value read from Qt 6.12.1) [tested for the limit]. So: dither to 8 bits in the build, ship 8 bits.
- **Dither**: ordered (Bayer 8x8 or a tiled blue-noise threshold map), amplitude one quantisation step, identical across channels. It is invisible at this amplitude and compresses 5-8 times better than random noise.
- **Colour space**: author in sRGB and ship untagged. Qt's PNG reader only records `iCCP`/`sRGB`/`gAMA` as the image's colour space (qtbase 6.11 qpnghandler.cpp:434-489, 584-585) and the wallpaper code never converts, so tags have no effect in Plasma while viewers that honour them could show a different picture [source]. On wide-gamut or HDR outputs the compositor treats untagged SDR surfaces as sRGB [unverified: KWin colour management behaviour not examined here]; there is no way for an image wallpaper to address a wider gamut through this plugin.
- **JPEG** only for `fullscreenpreview.jpg` and store screenshots. **AVIF/JXL/WebP**: not for shipping (section 1.3).

## 7. Where else the wallpaper appears

| Surface | Mechanism | File / key | Bezel action |
|---|---|---|---|
| Desktop (each screen x activity) | containment config | `plasma-org.kde.plasma.desktop-appletsrc` `[Containments][N][Wallpaper][org.kde.image][General] Image=` | set explicitly once (7.2) |
| Theme default | Global Theme `contents/defaults` | `[Wallpaper]` `Image=Bezel`; resolved as `wallpapers/Bezel` under the XDG data dirs, user dir first (defaultwallpaper.cpp:21-32). Fallbacks: Plasma Style `[Wallpaper] defaultWallpaperTheme` (libplasma theme_p.cpp:298-316), then `Next` (defaultwallpaper.cpp:34-46) | declare in both Bezel Global Themes |
| Lock screen | `kscreenlockerrc` | `[Greeter] WallpaperPlugin=org.kde.image` (default; kscreenlocker/settings/kscreenlockersettings.kcfg:41-47), plugin settings in `[Greeter][Wallpaper][org.kde.image][General]` (greeterapp.cpp:334-337). Empty `Image` resolves to the Global Theme default through the same code as the desktop (mediaproxy.cpp:69-76, 165-187) | nothing needed if the user never customised it; otherwise write `Image` |
| Login: Plasma Login Manager | `/etc/plasmalogin.conf`, distro defaults `/usr/lib/plasmalogin/defaults.conf` | `[Greeter] WallpaperPluginId=org.kde.image`, settings in `[Greeter][Wallpaper][<id>][General]` (plasma-login-manager/src/frontend/settings/plasmaloginsettingsbase.kcfg; settings/CMakeLists.txt:1-4; wallpaperapp.cpp:99-101). Its settings module copies chosen wallpapers into the greeter user's home via a root helper (kcm/auth/plasmaloginauthhelper.cpp:329-410) | needs root; leave to the user or an opt-in installer step |
| Login: SDDM | theme `theme.conf.user` | `[General] background=<file>` written by the SDDM settings module (sddm-kcm/src/sddmkcm.cpp:125-128); one file for all screens | ship the 16:10 universal master if an SDDM theme is provided |
| Splash | QML inside the Global Theme, `contents/splash/Splash.qml` with its own `images/` | Breeze uses a black `Rectangle` and SVG logos, no wallpaper (plasma-workspace/lookandfeel/org.kde.breeze/contents/splash/Splash.qml:12, 32-54) | draw from palette colours and vector marks; do not load the wallpaper |
| Global Theme previews | `contents/previews/` | `preview.png` 600x337, `fullscreenpreview.jpg` 1920x1080, optional `lockscreen.png` 600x337 and `splash.png` 300x169 (sizes of the Breeze files) | generate from the 16:9 master plus a UI mock-up |
| Wallpaper chooser thumbnail | generated from the real images by KIO previews | none | nothing |
| Accent colour | `kdeglobals [General] accentColorFromWallpaper` (shellcorona.cpp:1820-1822) plus the package's `X-KDE-PlasmaImageWallpaper-AccentColor` | metadata.json | set `Light`/`Dark` values so the optional feature yields the Bezel accent |

### 7.1 Does applying a Global Theme change the wallpaper everywhere?

No, not by itself [source]:

- `KLookAndFeelManager::packageContents()` sets the `Wallpaper` content flag when `defaults` has `[Wallpaper] Image` (klookandfeelmanager.cpp:88), but no code path in the library or the settings module applies it; a case-insensitive search for "wallpaper" in plasma-workspace/kcms/lookandfeel and libklookandfeel finds only that line and the uninstall block.
- With "Desktop and window layout" ticked, plasmashell's `loadLookAndFeelDefaultLayout` deletes the whole desktop configuration and re-runs the theme's layout script (klookandfeelmanager.cpp:410-419; shellcorona.cpp:678-700, 1081-1120). The fresh desktops have an empty `Image` and therefore show the theme default, on every screen of the current configuration. Panels and widgets are lost in the process.
- Without it, a desktop whose `Image` is empty (the user never chose a wallpaper) resolves the default only when the wallpaper item is created: `MediaProxy::setSource("")` calls `useSingleImageDefaults()` once and nothing watches `LookAndFeelPackage` afterwards (mediaproxy.cpp:69-76; no config watcher in the plugin). Such desktops pick up Bezel's wallpaper at the next plasmashell start. Desktops with an explicit `Image` never change.
- Activities: containments exist per screen and activity; new ones start empty and so inherit the theme default.
- First login of a new user with Bezel as the system default Global Theme: desktops are created by the layout script with empty `Image`, so the Bezel wallpaper appears with no extra step.

### 7.2 Making it seamless

- Explicit and immediate: `plasma-apply-wallpaperimage <path to the Bezel package directory>` builds a script that sets `org.kde.image` and `Image=file://<path>` on every object returned by `desktops()` (plasma-apply-wallpaperimage.cpp:84-101), which is every desktop containment of every screen and activity currently known to the shell (plasma-workspace/shell/scripting/scriptengine_v1.cpp:459-477) [source]. Passing the package directory, not a single file, keeps size selection and the dark variant working.
- Theme-following alternative: write an empty `Image` through `evaluateScript`. A change from a non-empty value to empty makes the running item load the current theme default at once; desktops already empty are not refreshed until restart (mediaproxy.cpp:67-76) [source; behaviour to be confirmed in the lab].
- Lock screen: `kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image <path>` only if the user had customised it [unverified: command form from memory; the group path is from source].
- Uninstall hazard: removing a Global Theme in System Settings with its dependencies removes `~/.local/share/wallpapers/<Image>` (klookandfeelmanager.cpp:621-632; kcm.cpp:381-382). With two Bezel themes sharing one user-local wallpaper, removing one breaks the other (it then falls back to the Plasma Style default or `Next`). Mitigations: install system-wide, or document it, or give each theme its own wallpaper directory (doubling disk use and defeating automatic light/dark). See 04-global-theme-internals.md and 06-distribution-install-versioning.md.

## 8. Headless asset tooling for CI

### 8.1 Tools

Command-line flags marked [unverified] are quoted from memory; confirm with `--help` inside the pinned build image before relying on them.

| Tool | Role in a Bezel pipeline | Notes |
|---|---|---|
| **QtSvg via PySide6** (`QSvgRenderer`, `QT_QPA_PLATFORM=offscreen`) | primary rasteriser for wallpapers and for validating Plasma Style SVGs | Same renderer Plasma uses, so "renders here" means "renders there". Ran headless after installing the runtime libraries libEGL, libGL, libxkbcommon, fontconfig and libdbus [tested]. Rendering into `QImage.Format_RGBA64_Premultiplied` gives about 10 bits of gradient precision (1021 distinct values across a ramp that yields 45 colours in 8-bit), which is what makes correct dithering possible [tested]. For 8K work raise `QT_IMAGEIO_MAXALLOC` in the build environment if masks are used [tested that the variable lifts QtSvg's buffer limit]. |
| **resvg** | independent second renderer for a diff check; fallback rasteriser | Static binary, no system dependencies, deterministic, far wider SVG coverage than QtSvg (clip paths, blend modes, all filters). 8-bit output, no dithering. Typical call: `resvg --width W --height H in.svg out.png` [unverified]. A visible difference between resvg and QtSvg output is the signal that the source uses something QtSvg lacks. |
| **Inkscape** (1.x command line) | authoring; text-to-path; occasional export | `inkscape in.svg --export-type=png --export-filename=out.png --export-width=W --export-area-page`, `--export-text-to-path`, `--export-plain-svg`; batch through `--shell` with actions [unverified flags]. KDE's cursor build drives it exactly that way: `export-width:…; export-height:…; export-filename:…; export-do;` fed to `inkscape --shell` for 11 scales (breeze/cursors/src/build.sh:13, 52-59) [source]. Slow to start and version-sensitive: keep it out of the per-commit path. |
| **rsvg-convert** (librsvg) | alternative rasteriser | `rsvg-convert -w W -h H -o out.png in.svg` [unverified]; no advantage over resvg here. |
| **ImageMagick** | comparisons (`compare -metric`), montage of preview sheets, format conversion | Present on most CI images (ImageMagick 6 `convert`/`identify` were available here [tested]). Adds date/time text chunks to PNGs unless told not to (`-define png:exclude-chunks=date,time` [unverified]); always post-process with a stripper. |
| **oxipng** | lossless PNG recompression and chunk stripping | `oxipng -o max --strip all file.png` [unverified]; deterministic; zopfli mode is much slower for a few percent. |
| **pngquant** | lossy palette quantisation | Not for wallpapers: 256 colours plus error diffusion on smooth ramps defeats the controlled dither. Acceptable for small store thumbnails only. |
| **avifenc / cjxl** | AVIF / JPEG XL encoders | Not needed: those formats are not shipped (section 1.3). |
| **svgo** (v4) / **scour** | SVG minification | Safe for wallpaper SVGs after a render diff; dangerous for Plasma Style SVGs (8.3). |
| **gzip** | `.svg` to `.svgz` | `gzip -9 -n` (no name, no timestamp) for reproducible output; KDE gzips theme SVGs at build time (libplasma/src/desktoptheme/CMakeLists.txt:2, 62-80) and its helper uses `gzip -n` (ksvg/src/tools/currentColorFillFix.sh) [source]. |

### 8.2 Determinism checklist

- Pin every tool by version inside one container image referenced by digest; record versions in the build log.
- No random numbers: the dither threshold map is a fixed array checked into the repository.
- No text in artwork (font independence); convert to paths at authoring time.
- PNG: write only `IHDR`/`IDAT`/`IEND`; strip everything else; verify in CI by walking the chunks.
- `gzip -n`; sorted file lists; `SOURCE_DATE_EPOCH` for any archive step; fixed locale (`LC_ALL=C.UTF-8`).
- Rebuild twice in CI and compare checksums.

### 8.3 Minifiers versus Plasma SVGs

Plasma Style SVGs are addressed by element id and recoloured through one specific stylesheet (section 9). Anything that renames, merges or drops those breaks the theme without an error message.

| Optimisation | Why it breaks Plasma SVGs |
|---|---|
| id cleanup / shortening (svgo `cleanupIds`; scour `--enable-id-stripping`, `--shorten-ids`) | element ids such as `center`, `topleft`, `hint-*` and `<prefix>-*` are looked up by name |
| removal of hidden or "useless" elements (svgo `removeHiddenElems`, `removeEmptyContainers`, `removeUselessDefs`) | hint elements are often invisible or empty rectangles |
| group collapsing and path merging (svgo `collapseGroups`, `mergePaths`; scour group collapsing) | an id may sit on the group that is collapsed; merged paths lose their ids |
| style inlining or minification (svgo `inlineStyles`, `minifyStyles`, `convertStyleToAttrs`; scour style-to-attribute conversion) | the `<style id="current-color-scheme">` element and `class="ColorScheme-*"` attributes must survive literally |
| removing `viewBox` or dimensions | changes intrinsic size and scaling |

Plugin and option names are [unverified] (from memory); in svgo v4 `removeViewBox` and `removeTitle` are no longer in the default preset (svgo.dev/docs/migrations/migration-from-v3-to-v4) [community]. KDE's own icon script runs svgo with `convertStyleToAttrs` and `convertPathData` disabled and keeps a result only if a before/after rasterisation differs little (`compare -metric MAE`), which is the right pattern even though that script uses obsolete command syntax (frameworks/breeze-icons `optimize-svg.sh`) [source]. Recommendation: do not minify Plasma Style SVGs at all; gzip them. For wallpaper and artwork SVGs minification is optional and must pass a render diff.

### 8.4 Suggested layout: one parametric source to all sizes, light and dark

```
assets/
  tokens.json                 colours per variant (shared with the colour-scheme generator), geometry constants
  wallpaper/
    motif.svg                 authored by hand, QtSvg-safe subset (section 3.5), ids for each layer
    matrix.json               the 12 sizes: file name, family, focal box, anchor rules
    compose.py                tokens + motif + matrix -> build/svg/<variant>/<WxH>.svg (absolute units, no percentages)
tools/
  render.py                   QtSvg offscreen -> 16-bit image -> ordered dither -> 8-bit RGB PNG
  check.py                    QtSvg-vs-resvg diff; chunk check; size budget; selector table regression
Makefile
dist/wallpapers/Bezel/
  metadata.json
  contents/images/<WxH>.png  contents/images_dark/<WxH>.png
```

```make
SIZES := 2256x1504 2880x1920 3840x2400 5120x2880 7680x4320 5120x2160 7680x2160 2400x1800 2160x3840 1920x2880 1600x2560 2880x2880
OUT   := dist/wallpapers/Bezel/contents
all: $(SIZES:%=$(OUT)/images/%.png) $(SIZES:%=$(OUT)/images_dark/%.png) check
build/svg/light/%.svg build/svg/dark/%.svg &: assets/tokens.json assets/wallpaper/motif.svg assets/wallpaper/matrix.json
	python3 assets/wallpaper/compose.py --size $* --out build/svg
$(OUT)/images/%.png: build/svg/light/%.svg
	QT_QPA_PLATFORM=offscreen python3 tools/render.py $< $@ && oxipng -o max --strip all $@
$(OUT)/images_dark/%.png: build/svg/dark/%.svg
	QT_QPA_PLATFORM=offscreen python3 tools/render.py $< $@ && oxipng -o max --strip all $@
check:
	python3 tools/check.py dist/wallpapers/Bezel
```

(Sketch only: nothing here has been built.) Properties worth keeping:

- **Recomposition happens in `compose.py`, not in Plasma.** Background layers are generated for the exact canvas; the motif is placed by anchor and scaled relative to the short edge; the result per size is a plain SVG that any renderer understands.
- **The same generated SVGs are the optional "vector edition"** (section 3), and the same tokens feed the splash screen, previews and any later QML plugin.
- **`check.py` encodes this document**: it fails the build if a file name is not `WxH`, if light and dark lists differ, if a PNG has ancillary chunks or alpha, if the package exceeds the size budget, if QtSvg and resvg disagree beyond a tolerance, or if the reference table of screens (section 2.4) selects an unexpected file.

KDE publishes no scripted wallpaper pipeline: its wallpapers are committed as finished PNGs at the three guideline sizes, and the documented tooling is limited to the scripts cited above plus three helpers for Plasma SVGs in ksvg/src/tools (`apply-stylesheet.sh` replaces fixed colours with `ColorScheme-*` classes, `currentColorFillFix.sh`, and the Inkscape extension `plasmarename.py`) [source].

## 9. Plasma SVG authoring rules the pipeline must preserve

Brief; 09-style-colors-decorations.md covers Plasma Style in depth.

| Rule | Detail | Evidence |
|---|---|---|
| Element ids are the API | Frame parts are found by id (`topleft`, `top`, `topright`, `left`, `center`, `right`, `bottomleft`, `bottom`, `bottomright`, optionally with a `prefix-`), plus `hint-*` elements | develop-kde-org/content/docs/plasma/theme/background-svg.md:11; theme-elements.md [docs] |
| Colour-scheme stylesheet | KSvg rewrites the text of `<style id="current-color-scheme">` at load time, but only if the file contains the literal string `current-color-scheme`; it generates `.ColorScheme-<Role>{color:<hex>;}` for every role. Shapes opt in with `class="ColorScheme-Text"` (etc.) and `fill:currentColor` | ksvg/src/ksvg/svg.cpp:111-126; ksvg/src/ksvg/private/imageset_p.cpp:491-495 [source] |
| `.svgz` | gzip-compressed SVG, read through a gzip device; looked up before `.svg` | ksvg/src/ksvg/svg.cpp:100-105; ksvg/src/ksvg/imageset.cpp:161-164 [source] |
| Same renderer limits | Plasma Style SVGs are drawn by QtSvg too: no `clipPath`, no `mix-blend-mode`, no CSS variables, no percentage lengths, filters unreliable (section 3.3) | [tested] |
| Caching | In KDE Frameworks 6.33 rendered pixmaps are cached in-process (`QPixmapCache`, keys prefixed `ksvg:`); `ImageSet::setCacheLimit()` has been a deprecated no-op since 6.21 and this code writes no cache file. The cache id includes path, element id, size, status, device pixel ratio, colour set and the file's modification time | ksvg/src/ksvg/private/imageset_p.cpp:172-205, 510-548; ksvg/src/ksvg/imageset.cpp:256-261; ksvg/src/ksvg/svg.cpp:279, 295 [source] |
| Clearing during development | Restart plasmashell, or switch the Plasma Style away and back (a theme change discards the caches: imageset_p.cpp:214-238). Files such as `~/.cache/plasma_theme_*.kcache` belong to older releases | [source]; old file names [unverified] |
| High density | Elements are rasterised at logical size x device pixel ratio, so vectors stay sharp at fractional scales; no `@2x` bitmaps are needed | ksvg/src/ksvg/svg.cpp:547, 736-751 [source] |
| Cursors | Breeze builds bitmap cursors at 11 scales (50-300 %) from SVG and also a scalable SVG set | breeze/cursors/src/build.sh:13, 72 [source] |

## Recommendations for Bezel

1. **Ship one image package named `Bezel`** with the 12-size PNG matrix in `images/` and `images_dark/`, referenced by `[Wallpaper] Image=Bezel` in the `defaults` of both Global Themes. Trade-off: about 1-16 MB depending on the art style, against the stock 39 MB; more files to render, fully automated.
2. **Feed these constraints into the art direction** (see 01-framework-brand-and-design.md): flat colour fields, hard geometric edges, steep ramps instead of large soft gradients; motif inside the central 75 % box, sized by the short edge; top third calm; no text, no Framework logo or wordmark (KDE guideline and trademark prudence). If the design does need broad gradients, they are dithered in the build with an ordered pattern.
3. **Add an explicit wallpaper step to the "apply Bezel" helper**: `plasma-apply-wallpaperimage <package dir>`, offered as an opt-out choice so a personal wallpaper is not silently replaced. Without it, applying the Global Theme alone leaves existing wallpapers untouched in 6.8. Trade-off: one more moving part, but it is a stock KDE tool.
4. **Let the wallpaper follow the theme automatically**: keep Bezel's Plasma Style colour-scheme-following (or make sure the light theme's style is light and the dark theme's style is dark), and keep the light scheme's window colour at gray level 192 or above. Then manual switching, automatic day/night Global Theme switching and the user's own "day-night cycle" option all work with no Bezel code.
5. **Set `X-KDE-PlasmaImageWallpaper-AccentColor`** with `Light` and `Dark` values so "Accent colour from wallpaper" yields the Bezel accent rather than an extracted colour.
6. **Build from parametric sources with QtSvg as the rasteriser** (section 8.4), resvg as the cross-check, oxipng as the final step, and a CI check script that encodes the rules of this document. Trade-off: a small amount of build code, in exchange for exact reproducibility and freedom to add sizes later.
7. **Treat SVG-in-package as an experiment, not the default.** It is attractive in 6.8 (native sharpness everywhere, kilobytes instead of megabytes, faster login) and the generated per-family SVGs come for free from recommendation 6. It is held back by the lack of dithering, the narrow feature subset, dependence on each user's Qt version, and the fact that no upstream wallpaper uses it. Decide after the lab tests below; if adopted, ship it as a second package rather than replacing the PNG one.
8. **Defer the procedural QML wallpaper** to a later optional extra ("Bezel Live"); it cannot be selected by the Global Theme's defaults and adds executable code to the shell.
9. **Lock and login**: rely on the lock screen's fall-through to the theme default; provide an opt-in, root-requiring step for the login screen (Plasma Login Manager configuration or SDDM background) using the 16:10 universal master; draw the splash from tokens rather than from the wallpaper.
10. **Mind the uninstall path**: prefer a system-wide location for distribution packages; for user-local installs document that removing one Bezel theme "with dependencies" also removes the shared wallpaper, or have the helper reinstall it.

## Open questions and things to test

| # | Question | How to settle it (see 10-lab-notes.md) |
|---|---|---|
| 1 | Does applying a Global Theme without the layout really leave the wallpaper unchanged, and do desktops with an empty `Image` switch only after plasmashell restarts? | In a 6.8.4 session: apply a test theme with `[Wallpaper] Image=` pointing at a second package, once with an explicit wallpaper set and once with a pristine profile; observe before and after re-login. |
| 2 | Does writing an empty `Image` through `evaluateScript` make the running desktop adopt the theme default immediately? | Script it and watch; this decides between the "explicit" and "theme-following" helper designs. |
| 3 | Is a 2256x1504 PNG shown 1:1 on a Framework 13 at 150 % and 175 % scale, or resampled because the logical size rounds (2256 x 1504.5)? Is `Screen.devicePixelRatio` fractional in plasmashell? | Screenshot a one-pixel checker pattern wallpaper at each scale and compare pixels. |
| 4 | SVG package in the real shell: sharpness at fractional scales, lock screen, chooser thumbnail (needs an SVG thumbnailer), memory, behaviour on Qt 6.11.x versus 6.12.x. | Install a test package with three SVG sizes; compare screenshots with resvg output. |
| 5 | Is the QtSvg filter cut-off (2^23 pixels) the same on distribution Qt builds? | Run the 2896/2900 square blur test with the distro's PySide6 or a small C++ program. |
| 6 | Are 8-bit bands in a dark gradient actually visible on Framework panels, and does KWin or the display pipeline add any dithering? Do 10-bit sources survive texture upload? | Show undithered, Bayer-dithered and 16-bit PNG versions side by side on real hardware; inspect the texture format with a debug build if needed. |
| 7 | How does an sRGB wallpaper look with HDR or a wide-gamut colour profile enabled in KWin? | Toggle HDR and an ICC profile on a capable display; compare to SDR. |
| 8 | Exact behaviour of `kpackagetool6 --type Wallpaper/Images --install` and of the store's `subdir-archive` unpacking for a package with `images_dark`. | Install from an archive both ways; check the resulting directory and that `Image=Bezel` resolves. See 06-distribution-install-versioning.md. |
| 9 | Is "remove dependencies" pre-selected when deleting a Global Theme in System Settings, and does it delete a wallpaper shared by another installed theme? | Install two test themes sharing one user-local wallpaper; remove one. |
| 10 | Which distributions ship Plasma Login Manager by default in 6.8, and does its settings module accept a user-local package? | Check distribution packaging; try the module. See 05-beyond-theming-configuration.md. |
| 11 | Day-night mode with PNG sets: memory and smoothness while two screen-sized textures blend; does it behave when the theme is also auto-switching? | Enable both on a laptop; watch plasmashell memory across a simulated sunset (custom times in the night-time settings). |
| 12 | Do new activities and hot-plugged screens get the theme default wallpaper or the previous desktop's? | Create an activity and plug a monitor after applying Bezel. |
| 13 | Final list of Framework native panel modes (including any 2026 models) to confirm the exact-size files. | Take from 02-framework-hardware-targets.md and re-run the selector table. |
