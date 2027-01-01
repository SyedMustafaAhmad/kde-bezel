# Bezel authoring specifications: colour scheme, Plasma Style, window decoration, application style

Verified against: Plasma 6.8 (source branch Plasma/6.8; KDE Frameworks master, 6.33 level) · Researched: 2027-01-01

Paths such as `breeze/colors/BreezeDark.colors:12` are relative to the local KDE source checkout (SRC). Evidence tags: [source] read in current source; [docs] official documentation; [tested] executed here; [community] third party; [unverified] memory or a single weak source.

## Key takeaways for Bezel

- A colour scheme alone re-colours almost the whole desktop in 6.8: Qt/KDE applications, the Plasma shell (the stock Breeze Plasma Style has no `colors` file and paints everything through stylesheet classes), title bars (KWin reads `[Colors:Header]`), GTK (colour export) and symbolic icons plus accent-coloured folders. The two `.colors` files are Bezel's most important artefacts. [source]
- Shape is not in the colour scheme. Corner radius, outline, shadow, opacity and floating gap of panels, popups and tooltips exist only in Plasma Style SVGs; widget and window radii (5 px) are compiled into Breeze and cannot be changed by configuration. [source]
- A minimal Plasma Style is an upstream-supported pattern: any missing file is taken from the `default` (Breeze) style, file by file. Bezel can ship four backgrounds and inherit the other forty or so files. Each overridden background must also be shipped as its `solid/` twin, or opaque panels and popups fall back to Breeze shapes. [source]
- A custom Plasma Style must contain a `plasmarc` with `[AdaptiveTransparency] enabled=true`, otherwise panels are locked to the Translucent opacity mode. [source]
- Leave the `colors` file out of the Plasma Style: then one style serves light and dark and follows the user's accent. [source]
- Several statements in the official Plasma Style docs are outdated for 6.8: `FallbackTheme` does not redirect SVG lookup (the fallback is hard-coded to `default`), `hint-apply-color-scheme` no longer exists, `opaque/` and `icons/` are never loaded, there is no on-disk SVG cache so bumping the metadata version is not needed, and only `defaultWallpaperTheme` is read from `[Wallpaper]`. [source]
- Accent colour is applied when a scheme is copied into kdeglobals: the accent replaces `ForegroundActive`, `ForegroundLink`, `DecorationFocus`, `DecorationHover` in every set and the Selection background becomes 70 % accent over the View background. `TintFactor` and `TitlebarIsAccentColored` in a scheme act only once the user has picked a custom accent. [source]
- In 6.8 the inactive title bar colours are always the Window colours: on apply, `[Colors:Header][Inactive]` is rewritten from `[Colors:Window]` regardless of what the scheme file contains. [source]
- KWin uses `[Colors:Header]` for title bars whenever the group exists; `[WM]` is only a legacy fallback there but is still read by the Breeze widget style and by the GTK export, so keep both identical. [source]
- `plasma-apply-colorscheme` does nothing if the named scheme is already current; an updated scheme file is re-applied automatically at the next login through a stored file hash. Combining a scheme name with `--accent-color` applies only the accent. [source]
- The stock Breeze decoration is the right base for Bezel's title bar. `breezerc` offers button size, title alignment, shadow size/strength/colour, outline on/off, rounded bottom corners and a circled close button; colours come from the scheme. A Global Theme can set the decoration plugin, button layout and title font, but it cannot write `breezerc`, and its `BorderSize` is ignored while `BorderSizeAuto` is at its default. Those extras need the automated install step. [source]
- Aurorae SVG themes are handled in 6.8 by a new native plugin, `org.kde.kwin.aurorae.v2` (theme value `__aurorae__svg__<Name>`). It reads fewer keys than the docs list, uses fixed title text colours (no colour scheme, no accent), gets 4-6 px borders by default, and sets no rounded corners or outline on the window. Not suitable as Bezel's default. [source]
- Klassy and Darkly are compiled plugins tied to KDecoration/Qt versions and cannot be delivered by a theme archive; Kvantum is an extra package with its own palette. All three conflict with "select the theme and everything applies". [community]
- Union is real in 6.8 (released with Plasma since 6.7): one CSS style definition drives both a Qt Quick style and a QtWidgets style, third-party styles install per user under `union/styles/`, and radii and paddings are plain CSS variables. It is hidden and labelled "In Development", so Bezel should track it rather than depend on it. [source]
- An inheriting icon theme must set `FollowsColorScheme=true` itself, or the Breeze icons it inherits stop being recoloured. Breeze icons plus the Bezel accent already give a coherent set without drawing icons. [source]
- Stock Breeze misses WCAG AA in several pairs (white text on the selection blue is 2.5:1; light-scheme link, inactive, warning and success text are below 4.5:1). Bezel can and should do better; a small script can check every pair. [tested]
- Reference metrics: grid unit 18 px, spacing 4/6/8 px, radius 5 px (widgets, windows) and 6 px (Plasma surfaces), 1 px outlines mixed at `frameContrast` 0.2, durations 50/100/200/400 ms times the global factor, Noto Sans 10 pt / 8 pt and Hack 10 pt. [source]

## 1. Colour scheme (`.colors`) specification

### 1.1 File location, naming, identity

| Item | Value | Evidence |
|---|---|---|
| System path | `/usr/share/color-schemes/<Id>.colors` | breeze/colors/CMakeLists.txt:1 [source] |
| User path | `~/.local/share/color-schemes/<Id>.colors` | looked up as `color-schemes/%1.colors` under `GenericDataLocation`, plasma-workspace/kcms/colors/plasma-apply-colorscheme.cpp:98 [source] |
| Scheme id | File base name without `.colors`; stored in `kdeglobals [General] ColorScheme` (default `BreezeLight`) | plasma-workspace/kcms/colors/colorssettings.kcfg:8 [source] |
| Display name | `[General] Name=` (translatable as `Name[xx]=`) | breeze/colors/BreezeDark.colors [source] |
| Format | KConfig INI, UTF-8. Colours are `R,G,B` decimal; `R,G,B,A`, `#rrggbb` and SVG colour names also parse | kconfig/src/gui/kconfiggroupgui.cpp:36-63 [source] |

Recommended ids: `BezelDark.colors` and `BezelLight.colors` (no spaces: the id is passed on command lines and written into config).

### 1.2 The colour sets

Eight colour groups exist. Each holds the same twelve keys (section 1.3).

| Group | Used for (where it shows) | Notes |
|---|---|---|
| `[Colors:Window]` | Window and dialog backgrounds, sidebars, labels; default colour group of Plasma panels, popups and widgets | `QPalette::Window/WindowText`; shade roles (Light, Mid, Dark, Shadow) are derived from its background using `[KDE] contrast` (kcolorscheme/src/kcolorscheme.cpp:679-683 [source]) |
| `[Colors:View]` | Content areas: lists, trees, text editors, text fields, Dolphin's file view | `QPalette::Base/Text/AlternateBase/Link/LinkVisited/PlaceholderText` (kcolorscheme.cpp:667-687 [source]) |
| `[Colors:Button]` | Push buttons, combo boxes, tool buttons, Plasma buttons | `QPalette::Button/ButtonText` |
| `[Colors:Selection]` | Selected items, selected text, progress bar fill, checked controls; also becomes `QPalette::Accent` | `QPalette::Highlight/HighlightedText/Accent` (kcolorscheme.cpp:673-677 [source]). In inactive windows it is replaced by Window colours tinted 40 % with the selection background when `ChangeSelectionColor` is on (kcolorscheme.cpp:306-318, 375-379 [source]) |
| `[Colors:Tooltip]` | Tooltips in applications and in Plasma (`widgets/tooltip` is painted with this set) | Active state is used for all states (kcolorscheme.cpp:659 [source]) |
| `[Colors:Complementary]` | Deliberately "inverted" surfaces: lock screen, logout screen, full-screen overlays, OSD-like areas; normally dark in both light and dark schemes | No `QPalette` role; consumed through `KColorScheme::Complementary` / `Kirigami.Theme.Complementary` |
| `[Colors:Header]` | Title bars (KWin reads this first), the tools area (menu bar + tool bar) in Breeze, Kirigami page headers, GTK header bars, `widgets/plasmoidheading` | Missing keys default to the scheme's own `[Colors:Window]` values (kcolorscheme.cpp:330-334 [source]) |
| `[Colors:Header][Inactive]` | The same surfaces in inactive windows | Nested KConfig group; only Header ships one in Breeze. If absent, the active Header colours are used (kcolorscheme.cpp:345-352 [source]). The group must exist, but on apply its values are replaced by the Window colours (section 1.5, item 7) |

### 1.3 The twelve keys of every colour set

| Key | Meaning | Typical use on screen | Default when missing (Breeze Light values, kcolorscheme.cpp:122-219 [source]) |
|---|---|---|---|
| `BackgroundNormal` | Base fill of the set | Surface colour | per set (for example View 255,255,255; Window 239,240,241) |
| `BackgroundAlternate` | Second fill | Alternating list rows; for Button it is the accent-tinted "default button" fill; for Selection the unfocused selection | per set |
| `ForegroundNormal` | Main text and symbolic icons | Body text, monochrome icons (`.ColorScheme-Text`) | 35,38,41 |
| `ForegroundInactive` | Secondary text | Placeholder text, captions, disabled-looking labels (Plasma `DisabledTextColor`) | 112,125,138 |
| `ForegroundActive` | "Active/attention" text | Hovered links, active task text; overwritten by the accent | 61,174,233 |
| `ForegroundLink` | Links | Hyperlinks; overwritten by the accent (auto-adjusted for contrast) | 41,128,185 |
| `ForegroundVisited` | Visited links | | 155,89,182 |
| `ForegroundNegative` | Error / destructive | Error text, close-button hover, "remove" actions | 218,68,83 |
| `ForegroundNeutral` | Warning | Warning text and inline messages | 246,116,0 |
| `ForegroundPositive` | Success | Success text and inline messages | 39,174,96 |
| `DecorationFocus` | Focus ring / focused outline | Keyboard focus frames, focused field borders; overwritten by the accent | 61,174,233 |
| `DecorationHover` | Hover outline | Hovered control borders; overwritten by the accent | 147,206,233 |

Derived backgrounds are never stored: `ActiveBackground`, `LinkBackground`, `VisitedBackground`, `NegativeBackground`, `NeutralBackground`, `PositiveBackground` are each `tint(BackgroundNormal, matching foreground)` (kcolorscheme.cpp:393-405 [source]). They colour inline message boxes, so the Negative/Neutral/Positive foregrounds also decide those fills.

### 1.4 Non-colour groups

| Group | Key | Values | Effect | Evidence |
|---|---|---|---|---|
| `[General]` | `ColorScheme` | id, same as file name | Identity written by the editor | breeze/colors/BreezeDark.colors [source] |
| `[General]` | `Name` | text | Name shown in System Settings | same |
| `[General]` | `shadeSortColumn` | bool (Breeze: true) | Legacy: shade the sorted column in item views; only the scheme editor references it in the Plasma repos | plasma-workspace/kcms/colors/editor/scmeditoroptions.cpp [source] |
| `[General]` | `TitlebarIsAccentColored` | bool, default false (legacy alias `accentActiveTitlebar`) | When the user has a custom accent, paint the active title bar and Header in the accent | plasma-workspace/kcms/colors/colorsapplicator.cpp:152-153 [source] |
| `[General]` | `TintFactor` | real; the mere presence of the key enables tinting; default factor 0.15 | When the user has a custom accent, every non-accent colour is pulled toward the accent hue (OKLab a/b interpolation, lightness kept) | colorsapplicator.cpp:108-116, 154-155, 219-221; colorsapplicator.h:86 [source] |
| `[General]` | `accentInactiveTitlebar` | bool | Present in Breeze Classic but not read by any code in 6.8 | breeze/colors/BreezeClassic.colors; grep of plasma-workspace [source] |
| `[KDE]` | `contrast` | 0 to 10; code default 7, Breeze ships 4 | Strength of derived shades (`QPalette::Light/Mid/Dark/Shadow`): `contrastF = 0.1 × value` | kcolorscheme.cpp:513-521 [source] |
| `[KDE]` | `frameContrast` | 0.0 to 1.0, default 0.2 (API since KF 6.20) | Opacity-like mix factor for every frame line and separator: `mix(background, text, frameContrast)`. Used by Breeze widgets, the Breeze window outline, Qt Quick desktop style, Kirigami, GTK export and the `.ColorScheme-Frame` SVG class | kcolorscheme.cpp:524-534; kcolorscheme.h:409-420; breeze/kstyle/breezehelper.cpp:105,144,331; breeze/kdecoration/breezedecoration.cpp:478-480; ksvg/src/ksvg/private/imageset_p.cpp:419-420 [source] |
| `[WM]` | `activeBackground`, `activeForeground`, `inactiveBackground`, `inactiveForeground`, `activeBlend`, `inactiveBlend` | colours | Legacy title bar colours. See 1.6 for who still reads them | colorsapplicator.cpp:287-309 [source] |
| `[ColorEffects:Disabled]` | `Enable` (default true), `IntensityEffect` 0 none / 1 shade / 2 darken / 3 lighten, `IntensityAmount`, `ColorEffect` 0 none / 1 desaturate / 2 fade / 3 tint, `ColorAmount`, `Color`, `ContrastEffect` 0 none / 1 fade / 2 tint, `ContrastAmount` | Breeze: intensity 2 / 0.1, colour 0, contrast 1 / 0.65 | How disabled widgets are derived from the active colours (foreground is faded 65 % into the background) | kcolorscheme.cpp:22-53; kcolorschemehelpers_p.h:57-77 [source] |
| `[ColorEffects:Inactive]` | same keys; `Enable` default false; plus `ChangeSelectionColor` (defaults to the value of `Enable`, which in that expression defaults to true) | Breeze: `Enable=false`, `ChangeSelectionColor=true` | Derivation of colours in inactive windows. With `Enable=false` only the selection changes | kcolorscheme.cpp:37-52, 304-318 [source] |

Always ship both `ColorEffects` groups. If `[ColorEffects:Inactive]` is missing, `ChangeSelectionColor` silently becomes true and the other effects stay off; if `[ColorEffects:Disabled]` is missing the built-in defaults equal Breeze's, so the result is the same, but the scheme editor will show different values.

### 1.5 Accent colour: the exact algorithm

User state lives in `kdeglobals [General]`: `AccentColor` (absent or transparent means "from colour scheme"), `LastUsedCustomAccentColor`, `accentColorFromWallpaper` (bool) (plasma-workspace/kcms/colors/colorssettings.kcfg [source]).

Applications never read the `.colors` file. Applying a scheme copies it into `~/.config/kdeglobals`, transforming it on the way when an accent is set (`applyScheme()`, plasma-workspace/kcms/colors/colorsapplicator.cpp:125-360 [source]):

1. An accent is considered set only if `AccentColor` exists in kdeglobals and is not transparent (or one is passed explicitly) (lines 127-137).
2. In all seven colour sets, `ForegroundActive`, `ForegroundLink`, `DecorationFocus` and `DecorationHover` are replaced by the accent. The link colour is lightened or darkened if its contrast against that set's `BackgroundNormal` is below 5:1 (lines 178-218).
3. `[Colors:Selection]` `BackgroundNormal` and `BackgroundAlternate` become the accent at 70 % opacity blended over `[Colors:View] BackgroundNormal`; its `ForegroundNormal` and `ForegroundInactive` become white, or black if white would have less than 4.5:1 contrast (lines 230-238; colorsapplicator.h:45-72).
4. `[Colors:Button] BackgroundAlternate` becomes the accent at 70 % over the button background (lines 240-245).
5. If the scheme has `TintFactor`, every other colour key is tinted toward the accent (lines 219-221), and the inactive title bar and `[WM]` colours are tinted (lines 320-331).
6. If the scheme has `TitlebarIsAccentColored=true`, `[Colors:Header] BackgroundNormal` and `[WM] activeBackground` become the accent at 70 % over the window background, with black or white text; the inactive Header background becomes the tinted window background (lines 269-284, 333-337).
7. If the scheme has a `[Colors:Header][Inactive]` group, its twelve keys are written from the scheme's `[Colors:Window]` values, not from the group's own values, unless tinting is on (lines 247-266; the code comment cites bug 516396 and says the result can be edited in kdeglobals by hand). Consequence: in 6.8 the inactive title bar always gets the Window colours, whatever the scheme file says. If the group is missing altogether, nothing is written and the inactive title bar equals the active one.
8. `[WM]` is copied; missing keys fall back to the Header colours (lines 287-309). `[KDE] contrast` and `frameContrast` are copied (lines 311-318). Both `ColorEffects` groups are copied (lines 340-359).
9. The SHA-1 of the scheme file is stored as `[General] ColorSchemeHash` (lines 139-146). At every login `startplasma` re-applies the scheme if the file's hash differs (plasma-workspace/startkde/startplasma.cpp:452-467 [source]). So an updated `BezelDark.colors` is picked up at the next login without user action.

Design consequences:

- With "accent from colour scheme" (the default) nothing is rewritten: the scheme's own Selection, Focus, Hover, Link and Header colours are used verbatim. The scheme therefore defines Bezel's default accent, and must be self-consistent without any accent.
- As soon as a user picks an accent, Bezel's Selection background is no longer exactly the chosen colour: it is 70 % accent over the View background. On dark schemes accents appear darker, on light schemes paler.
- `TitlebarIsAccentColored` and `TintFactor` do nothing until the user picks a custom accent. To ship a tinted or coloured title bar by default, put the colour directly in `[Colors:Header]`.
- Accent from wallpaper: with `accentColorFromWallpaper=true`, plasmashell extracts a colour from the wallpaper and the kded module `org.kde.plasmashell.accentColor` applies it (plasma-workspace/kcms/colors/accentColorService/accentColorService.cpp:29-55 [source]). A wallpaper package can pin the colour instead of having it extracted: `"X-KDE-PlasmaImageWallpaper-AccentColor": "#rrggbb"` or `{"Light": "...", "Dark": "..."}` in its `metadata.json` (plasma-workspace/wallpapers/image/plugin/utils/mediaproxy.cpp:239-284 [source]). Bezel wallpapers should set this so that "accent from wallpaper" yields the Bezel accent rather than a random extraction.
- The System Settings presets are `#e93a9a #e93d58 #e9643a #e8cb2d #3dd425 #00d3b8 #3daee9 #b875dc #926ee4 #686b6f` (plasma-workspace/kcms/colors/ui/AccentColorUI.qml:120-129 [source]); the Bezel palette should look acceptable with each of them.

### 1.6 Who reads what

| Consumer | Source of colours | Details | Evidence |
|---|---|---|---|
| Qt/KDE applications (QtWidgets, Qt Quick, Kirigami) | `~/.config/kdeglobals` colour groups (or a per-application scheme file through `KColorSchemeManager`) | `KColorScheme::createApplicationPalette` builds the `QPalette`; the Breeze style and Kirigami read the extra sets through `KColorScheme` | kcolorscheme.cpp:654-691 [source] |
| Breeze widget style | palette plus `[WM]` (for title-bar-coloured elements) plus `[Colors:Header]` for the tools area, `frameContrast` for all outlines | `[WM]` is read from kdeglobals and from the per-application scheme | breeze/kstyle/breezehelper.cpp:98-117; breeze/kstyle/breezetoolsareamanager.cpp:201-232 [source] |
| KWin / Breeze window decoration | `[Colors:Header]` active and inactive when the Header set exists; only otherwise `[WM]` (legacy path) | Title bar = Header `BackgroundNormal`, title text and button glyphs = Header `ForegroundNormal`, close-button warning colour = Header inactive `ForegroundNegative`; window outline = mix(title bar colour, text, `frameContrast`) | kwin/src/decorations/decorationpalette.cpp:121-155; breeze/kdecoration/breezedecoration.cpp:157-181, 478-480 [source] |
| Plasma shell (panels, popups, widgets) | System colours from kdeglobals, unless the Plasma Style ships its own `colors` file | See section 2.3 | libplasma/src/plasma/private/theme_p.cpp:376-394 [source] |
| GTK 3 / GTK 4 applications | kde-gtk-config (kded module) exports about a hundred named colours to the Breeze GTK theme's `colors.css`; header bars use the Header set when present, otherwise `[WM]` | Works only with the Breeze GTK theme; libadwaita applications follow only partly | kde-gtk-config/kded/configvalueprovider.cpp:462-499 [source] |
| Icons | `.ColorScheme-Text`, `-Background`, `-Highlight`, `-HighlightedText`, `-PositiveText`, `-NeutralText`, `-NegativeText`, `-Accent` are injected into SVG icons whose `<style id="current-color-scheme">` exists, but only if the active icon theme's `index.theme` has `FollowsColorScheme=true` | Text/Background come from `QPalette::WindowText/Window`, Accent from `QPalette::Accent` (the Selection background). Accent-coloured Breeze folders follow the selection colour | kiconthemes/src/kiconcolors.cpp:14-24, 82-99, 106-131; kiconthemes/src/kiconloader.cpp:721; kiconthemes/src/kicontheme.cpp:625 [source] |

Header and `[WM]` must be kept identical. KWin uses Header, while GTK (when there is no Header set) and the Breeze style's title-bar-coloured elements use `[WM]`. Stock Breeze is slightly inconsistent here (Breeze Light: Header `222,224,226`, `[WM] activeBackground` `227,229,231`), which is invisible in practice but should not be copied.

### 1.7 Applying a scheme

| Method | What happens | Caveats | Evidence |
|---|---|---|---|
| System Settings → Colors | `applyScheme()` into kdeglobals, KWin cross-fade of 300 ms (`org.kde.KWin.BlendChanges.start`), palette-change broadcast | | plasma-workspace/kcms/colors/colors.cpp:443-475 [source] |
| `plasma-apply-colorscheme BezelDark` | Same as above | Does nothing if `BezelDark` is already current ("already set"), even when the file changed. A path argument is reduced to its base name; the file must already be installed in a `color-schemes` directory | plasma-apply-colorscheme.cpp:64-130 [source] |
| `plasma-apply-colorscheme --accent-color '#rrggbb'` (or an SVG colour name) | Sets `AccentColor`, turns off accent-from-wallpaper, re-applies the current scheme | If a scheme name is given together with `--accent-color`, only the accent is applied. There is no option to clear the accent; delete the `AccentColor` key and re-apply instead | plasma-apply-colorscheme.cpp:49-56, 64, 131-158 [source] |
| `plasma-apply-colorscheme --list-schemes` | Lists installed scheme ids and marks the current one | | plasma-apply-colorscheme.cpp:160-170 [source] |
| Global Theme | `defaults` file key `[kdeglobals][General] ColorScheme=BezelDark` (or a `colors` file inside the package); applied with `applyScheme()`; keeps the user's accent | Covered in 04-global-theme-internals.md | plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:83, 210-229 [source] |
| Next login | Re-applied automatically if the installed file changed | | startplasma.cpp:452-467 [source] |

### 1.8 Annotated example (Breeze Dark, abridged)

```ini
[ColorEffects:Disabled]      ; disabled widgets: darken 10 %, fade text 65 % into background
Color=56,56,56
ColorAmount=0
ColorEffect=0
ContrastAmount=0.65
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[ColorEffects:Inactive]      ; inactive windows: no global effect, but selection is muted
ChangeSelectionColor=true
Color=112,111,110
ColorAmount=0.025
ColorEffect=2
ContrastAmount=0.1
ContrastEffect=2
Enable=false
IntensityAmount=0
IntensityEffect=0

[Colors:Window]              ; window chrome, sidebars, Plasma panel and popups
BackgroundNormal=32,35,38
BackgroundAlternate=41,44,48
ForegroundNormal=252,252,252
ForegroundInactive=161,169,177
ForegroundActive=61,174,233  ; accent-controlled
ForegroundLink=29,153,243    ; accent-controlled
ForegroundVisited=155,89,182
ForegroundNegative=218,68,83
ForegroundNeutral=246,116,0
ForegroundPositive=39,174,96
DecorationFocus=61,174,233   ; accent-controlled
DecorationHover=61,174,233   ; accent-controlled

[Colors:View]                ; content areas are darker than chrome in Breeze Dark
BackgroundNormal=20,22,24
BackgroundAlternate=29,31,34
; ...same ten foreground/decoration keys...

[Colors:Button]
BackgroundNormal=41,44,48
BackgroundAlternate=30,87,116   ; accent-tinted fill; rewritten when an accent is set

[Colors:Selection]
BackgroundNormal=61,174,233     ; the scheme's built-in accent
BackgroundAlternate=30,87,116
ForegroundNormal=252,252,252    ; text on selection
ForegroundInactive=161,169,177

[Colors:Tooltip]
BackgroundNormal=41,44,48
ForegroundNormal=252,252,252

[Colors:Complementary]       ; lock/logout screens; dark in both Breeze variants
BackgroundNormal=32,35,38
ForegroundNormal=252,252,252

[Colors:Header]              ; active title bar and tools area
BackgroundNormal=41,44,48
BackgroundAlternate=32,35,38

[Colors:Header][Inactive]    ; inactive title bar (equal to Window colours)
BackgroundNormal=32,35,38
BackgroundAlternate=41,44,48

[General]
ColorScheme=BreezeDark
Name=Breeze Dark
shadeSortColumn=true

[KDE]
contrast=4                   ; frameContrast omitted: default 0.2

[WM]
activeBackground=39,44,49
activeBlend=252,252,252
activeForeground=252,252,252
inactiveBackground=32,36,40
inactiveBlend=161,169,177
inactiveForeground=161,169,177
```

Source: breeze/colors/BreezeDark.colors [source]. Breeze Light uses the same structure with a light Window (`239,240,241`), white View, and a dark Complementary set (`42,46,50`). Breeze Classic additionally sets `accentActiveTitlebar=true` and has no Header group (breeze/colors/BreezeClassic.colors:106-109 [source]).

### 1.9 Accessibility and contrast

Targets (WCAG 2.x): 4.5:1 for body text, 3:1 for large text, icons, focus indicators and control boundaries. Plasma's own accent code uses 4.5:1 to choose black or white text and 5:1 as the threshold for readable links (colorsapplicator.h:56-64; colorsapplicator.cpp:205-207 [source]).

Measured baseline of the stock schemes (WCAG contrast ratio against each set's `BackgroundNormal`; computed from the files in breeze/colors) [tested]:

| Pair | Breeze Light | Breeze Dark | Comment |
|---|---|---|---|
| View Normal text | 15.2 | 17.7 | |
| Window Normal text | 13.3 | 15.4 | |
| Button Normal text | 14.8 | 13.7 | |
| Header Normal text (active / inactive) | 11.5 / 13.3 | 13.7 / 15.4 | |
| Inactive text on View / Window | 4.2 / 3.7 | 7.6 / 6.6 | Light fails 4.5:1 |
| Link on View / Window | 4.3 / 3.8 | 6.0 / 5.2 | Light fails 4.5:1 |
| Negative on View / Window | 4.3 / 3.7 | 4.3 / 3.7 | fails 4.5:1 in both |
| Neutral on Window | 2.5 | 5.6 | Light fails 3:1 |
| Positive on Window | 2.5 | 5.5 | Light fails 3:1 |
| Focus colour vs Window (non-text, 3:1) | 2.2 | 6.3 | Light fails 3:1 |
| Selection text on Selection background | 2.5 | 2.4 | white on `#3daee9` fails in both |
| Selection background vs View background | 2.5 | 7.3 | |
| Frame line (mix 0.2) vs Window background | 1.5 | 1.9 | separators are deliberately subtle |

Stock Breeze therefore misses AA in several places; Bezel can do better by (a) choosing an accent with luminance low enough for white text (or shipping dark text on a light accent), (b) darkening the light-scheme Negative/Neutral/Positive/Link/Inactive foregrounds, and (c) raising `frameContrast` slightly if outlines carry meaning.

Pairs to check for every Bezel scheme (each foreground against the `BackgroundNormal` and the `BackgroundAlternate` of the same set):

1. `ForegroundNormal` in all eight groups: at least 7:1 preferred, 4.5:1 minimum.
2. `ForegroundInactive`, `ForegroundLink`, `ForegroundVisited`, `ForegroundActive`, `ForegroundNegative`, `ForegroundNeutral`, `ForegroundPositive` in View, Window, Button, Header, Tooltip, Complementary: 4.5:1.
3. Selection `ForegroundNormal` against Selection `BackgroundNormal`: 4.5:1; Selection `BackgroundNormal` against View and Window backgrounds: 3:1.
4. `DecorationFocus` against View, Window and Button backgrounds: 3:1.
5. Header (and `[WM]`) foreground against background, active and inactive: 4.5:1; active versus inactive title bar should be distinguishable without relying on hue.
6. Disabled text (after `ColorEffects:Disabled`): no formal requirement, but keep it above about 2.5:1 so it stays legible.
7. Repeat items 2 to 4 with each System Settings accent preset applied (section 1.5), because the accent replaces Active, Link, Focus, Hover and Selection.
8. Tinted message backgrounds (Negative/Neutral/Positive backgrounds are derived): check Normal text on them.

How to test: the colour scheme editor (`kcolorschemeeditor`, opened from System Settings → Colors → Edit) previews all sets; `kcolorschemeeditor` and the Colors page can be used together with KWin's colour-blindness correction effect and the Zoom/Magnifier effects; a script that parses the `.colors` file and computes the ratios above should be part of Bezel's checks (a 60-line Python prototype produced the table above). KDE's HIG guidance on colour is summarised in section 7.

### 1.10 Validation tips

- The file must contain all eight colour groups with all twelve keys each. Missing keys silently fall back to Breeze Light values (kcolorscheme.cpp:122-219 [source]), which produces light text fields inside a dark scheme.
- Include `[Colors:Header]` and `[Colors:Header][Inactive]`. Without a Header group KWin falls back to `[WM]`, then to Window colours, and Breeze stops colouring the tools area (kwin/src/decorations/decorationpalette.cpp:121-155 [source]).
- Keep `[WM]` equal to the Header colours (section 1.6).
- `[General] ColorScheme` must equal the file base name.
- Do not include `AccentColor` in the scheme file; it is a user setting in kdeglobals.
- After editing an installed scheme, `plasma-apply-colorscheme` refuses to re-apply the current scheme. Switch to another scheme and back, or log out and in.
- Check the result in kdeglobals after applying: `kreadconfig6 --file kdeglobals --group Colors:Header --key BackgroundNormal`.
- Test with: no accent, each preset accent, accent from wallpaper; a QtWidgets application (Dolphin, Kate), a Kirigami application (System Settings, Discover), a GTK 3 and a GTK 4/libadwaita application, Plasma popups, the lock screen (Complementary), tooltips, an inline message of each kind, a disabled form.

## 2. Plasma Style specification

A Plasma Style (internally "desktop theme", class `Plasma::Theme`, rendered by KSvg) is a folder of SVG files that paint the shell: panels, popups, tooltips, desktop widgets and the Plasma-specific controls. It does not affect applications.

### 2.1 Location, identity, selection

| Item | Value | Evidence |
|---|---|---|
| System path | `/usr/share/plasma/desktoptheme/<id>/` | libplasma/src/desktoptheme/breeze/CMakeLists.txt:8-12 [source] |
| User path | `~/.local/share/plasma/desktoptheme/<id>/` | libplasma/src/plasma/private/theme_p.cpp:32-34, 45-46 [source] |
| Active style | `~/.config/plasmarc [Theme] name=<id>`; default `default` (Breeze). Changes are picked up live through a config watcher | theme_p.cpp:120-124, 133-150, 196-202 [source] |
| Listed in System Settings → Plasma Style | every folder under `plasma/desktoptheme` that has `metadata.json` (or legacy `metadata.desktop`) | plasma-workspace/kcms/desktoptheme/themesmodel.cpp:154-169 [source] |
| Command line | `plasma-apply-desktoptheme <id>` | plasma-workspace/kcms/desktoptheme/plasma-apply-desktoptheme.cpp [source] |
| Global Theme | `defaults` key `[plasmarc][Theme] name=<id>` | plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:86, 248-255 [source] |

Stock styles in 6.8: `default` (Breeze: all SVGs, no `colors` file, so it follows the system colours) and `breeze-light` / `breeze-dark`, which contain only `colors`, `metadata.json` and `plasmarc` and inherit every SVG from `default` (libplasma/src/desktoptheme/*/CMakeLists.txt [source]). Oxygen is no longer installed. The two colour-only styles are the upstream proof that a style may ship no SVG at all.

### 2.2 Directory layout as actually used by 6.8

```
bezel/
  metadata.json                 required
  plasmarc                      strongly recommended (see 2.4)
  colors                        optional; omit it to follow the system colour scheme (see 2.5)
  widgets/<name>.svg|.svgz      controls, panel, tooltip, desktop-widget background
  dialogs/background.svg|.svgz  popup windows
  translucent/widgets/...       looked up first while KWin's blur effect is active
  translucent/dialogs/...
  solid/widgets/...             fully opaque variants, requested explicitly by path
  solid/dialogs/...
  opaque/...                    legacy: still in the package definition, never requested in 6.8
  icons/...                     legacy: shipped by Breeze, not loaded by the shell in 6.8
```

Evidence: selectors are only `translucent` or none (theme_p.cpp:153-162 [source]); `solid/` is requested literally by panels, popups, menus and tooltips (plasma-desktop/desktoppackage/contents/views/Panel.qml:172,180; libplasma/src/plasmaquick/dialog.cpp:228-236; libplasma/src/plasmaquick/plasmawindow.cpp:203-207; libplasma/src/declarativeimports/plasmacomponents3/Menu.qml:114, ToolTip.qml:105, ComboBox.qml:283 [source]); `opaque/` appears only in libplasma/src/plasma/packagestructure/plasma_theme_packagestructure.cpp:47-57 and a search of libplasma, ksvg, plasma-workspace and plasma-desktop finds no loader of `icons/...` paths [source].

A file may be `.svg` or gzip-compressed `.svgz`; within one style `.svgz` is tried first (ksvg/src/ksvg/imageset.cpp:161-167 [source]).

### 2.3 `metadata.json`

```json
{
    "KPlugin": {
        "Authors": [ { "Name": "Bezel contributors", "Email": "..." } ],
        "Category": "",
        "Description": "Plasma Style for Bezel",
        "EnabledByDefault": true,
        "Id": "bezel",
        "License": "...",
        "Name": "Bezel",
        "Version": "1.0.0",
        "Website": "https://..."
    },
    "X-Plasma-API": "5.0"
}
```

`Id` must equal the folder name [docs] (develop-kde-org/content/docs/plasma/theme/theme-details.md). `X-Plasma-API` matters: if its major number is below 5, every colour group except Window is remapped to Button (theme_p.cpp:208-213, 427-441 [source]). The legacy `metadata.desktop` still loads but logs a warning (theme_p.cpp:54-61 [source]).

### 2.4 `plasmarc` inside the style: what is really read

| Group | Key | If absent | Effect in 6.8 | Evidence |
|---|---|---|---|---|
| `[AdaptiveTransparency]` | `enabled` | false | Must be `true`, otherwise every panel is forced to the Translucent opacity mode and the user's Adaptive/Opaque choice is ignored | theme_p.cpp:333-343; plasma-workspace/shell/panelview.cpp:477-482 [source] |
| `[BlurBehindEffect]` | `enabled` | true | Blur behind panels, popups and tooltips, limited to the SVG's mask | theme_p.cpp:344-354; dialog.cpp:239-240; panelview.cpp:1394 [source] |
| `[ContrastEffect]` | `enabled`, `contrast`, `intensity`, `saturation` | disabled | KWin background-contrast effect behind the same surfaces | theme_p.cpp:318-331; dialog.cpp:242-247 [source] |
| `[Wallpaper]` | `defaultWallpaperTheme` | `default` | Default wallpaper package name for new desktops | theme_p.cpp:298-316; plasma-workspace/wallpapers/defaultwallpaper.cpp:37 [source] |
| `[Wallpaper]` | `defaultFileSuffix`, `defaultWidth`, `defaultHeight` | | Present in stock files and in the docs, read by nothing in libplasma or plasma-workspace 6.8 | grep [source] |
| `[Settings]` | `FallbackTheme` | none | Read, but only used to chain the default-wallpaper lookup. It does not change where SVGs are searched (see 2.8) | theme_p.cpp:406-424 [source] |

Stock Breeze ships exactly `[Wallpaper] defaultWallpaperTheme=Next ...` and `[AdaptiveTransparency] enabled=true` (libplasma/src/desktoptheme/breeze/plasmarc [source]). Minimal Bezel `plasmarc`: `[AdaptiveTransparency] enabled=true`, plus `[Wallpaper] defaultWallpaperTheme=<Bezel wallpaper id>` if wanted.

### 2.5 The `colors` file, and why to leave it out

With a `colors` file (same format as a `.colors` scheme; the docs advise leaving out the two `ColorEffects` groups), all stylesheet classes and `Plasma::Theme` colours come from that file, for every colour set (theme_p.cpp:376-394; ksvg/src/ksvg/private/imageset_p.cpp:606-622 [source]). Without it, they come from the system colour scheme in kdeglobals and are refreshed on every palette change (theme_p.cpp:164-182; imageset_p.cpp:211-226 [source]).

| | No `colors` file (recommended) | With `colors` file |
|---|---|---|
| Light/dark | One style serves Bezel Dark and Bezel Light | One style folder per variant (as `breeze-light`, `breeze-dark`) |
| User accent colour | Followed (Highlight, Focus, Hover classes) | Ignored: colours are fixed by the file |
| Shell and application colours | Always consistent | Can differ on purpose (a dark panel over a light desktop, the "Breeze Twilight" pattern) |
| Maintenance | Colours live in one place, the colour scheme | Colours duplicated in each style |

Bezel should omit `colors` unless a deliberately contrasting panel is a design goal. In that case add a second, colour-only style (for example `bezel-contrast`) that contains just `colors`, `metadata.json` and `plasmarc`, exactly like `breeze-dark`.

### 2.6 SVG inventory

Image paths referenced by libplasma, plasma-workspace, plasma-desktop and KWin 6.8 (collected by searching the sources for `imagePath` strings), with the frames and elements present in stock Breeze (extracted from libplasma/src/desktoptheme/breeze) [source]. "Frame" means a nine-slice set `topleft top topright left center right bottomleft bottom bottomright`, optionally prefixed.

Tier 1: these define the look of the shell.

| File | Paints | Frames and elements in Breeze | Notes |
|---|---|---|---|
| `widgets/panel-background` | Every panel | Frame without prefix; `hint-*-margin`, `hint-*-inset`; `thick-center` + `thick-hint-*-margin`; `mask-` frame; `shadow-` frame + `shadow-hint-*-margin`; `hint-tile-center`. Optional and absent in Breeze: `north-`, `south-`, `west-`, `east-` frames, `floating-` frame | Also needed as `solid/widgets/panel-background` (opaque mode). Fill uses `.ColorScheme-Background` at opacity 0.85 plus a 1 px edge of the same colour at extra opacity 0.5; corner elements are 6×6 px; `solid/` has no edge line |
| `dialogs/background` | Every `PlasmaCore.Dialog` and `PlasmaQuick.PlasmaWindow`: applet popups, Kickoff, KRunner and similar shell popups | Same structure as the panel, without `thick-` | Also `solid/dialogs/background` |
| `widgets/tooltip` | Tooltips; and as `solid/widgets/tooltip` the background of Plasma menus and combo-box popups | Same structure | Painted with the Tooltip colour set |
| `widgets/background` | Widgets placed on the desktop | Frame, `shadow-` frame, hints, `hint-stretch-borders`; classes Background and Frame | `widgets/translucentbackground` is the variant for widgets that request a translucent background |

Tier 2: Plasma controls and indicators (override only for a distinct look).

| File | Paints | Frames and elements in Breeze |
|---|---|---|
| `widgets/tasks` | Task manager items | Frames `normal`, `hover`, `focus`, `attention`, `minimized`, `progress`, each also with `north-`, `west-`, `east-` variants; `group-expander-{top,right,bottom,left}` |
| `widgets/viewitem` | Hover/selection highlight in lists, grids, folder view | Frames `normal`, `hover`, `selected`, `selected+hover`; `hint-tile-center` |
| `widgets/button` | Plasma buttons and tool buttons | Frames `normal`, `hover`, `focus`, `pressed`, `toolbutton-hover`, `toolbutton-focus`, `toolbutton-pressed`, `shadow`, `mask-normal`; each with margin hints; `normal-hint-compose-over-border`, `pressed-hint-compose-over-border` |
| `widgets/plasmoidheading` | Header and footer bands inside popups | Frames `header`, `footer`; margin hints; `hint-stretch-borders` |
| `widgets/line` | Separators | `horizontal-line`, `vertical-line` (class Frame) |
| `widgets/tabbar` | Tab highlight; also the panel's widget-selection highlight | Frames `north-active-tab`, `south-active-tab`, `east-active-tab`, `west-active-tab` (code falls back to `active-tab`) |
| `widgets/listitem` | List delegates | Frames `normal`, `pressed`, `hover`, `section`; `separator` |
| `widgets/lineedit` | Text fields | Frames `base`, `hover`, `focus`, `focusframe`; `hint-focus-over-base` |
| `widgets/scrollbar` | Scroll bars | Frames `slider`, `mouseover-slider`, `background-vertical`, `background-horizontal`; `hint-scrollbar-size` |
| `widgets/slider` | Sliders | Frames `groove`, `groove-highlight`; `horizontal-slider-handle`/`-hover`/`-focus`/`-shadow`, vertical equivalents, `hint-handle-size` |
| `widgets/switch` | Switches | Three-piece `active-{left,center,right}`, `inactive-...`; `handle`, `handle-hover`, `handle-focus`, `handle-pressed`, `handle-shadow`, `hint-bar-size`, `hint-stretch-borders` |
| `widgets/checkmarks`, `widgets/radiobutton`, `widgets/actionbutton` | Check and radio indicators, round buttons | `checkbox`, `radiobutton`; `normal`, `hover`, `focus`, `checked`, `symbol`, `shadow`, `hint-size`; size-specific ids such as `22-22-normal` |
| `widgets/bar_meter_horizontal` | Progress bars | Frames `bar-inactive`, `bar-active`; `hint-bar-size` |
| `widgets/menubaritem` | Global-menu items in a panel | Frames `normal`, `hover`, `pressed` |
| `widgets/frame`, `widgets/toolbar` | Generic frames, tool bars | Frames `plain`, `raised`, `sunken`; unprefixed frame |
| `widgets/pager` | Pager desktops | Frames `normal`, `hover`, `active` |
| `widgets/arrows`, `widgets/busywidget`, `widgets/margins-highlight`, `widgets/containment-controls`, `widgets/glowbar`, `widgets/action-overlays`, `widgets/configuration-icons` | Expander arrows, busy spinner, panel edit-mode margins, panel resize rulers, screen-edge glow, folder-view overlays, applet handles | simple named elements (`up-arrow`, `busywidget`, `hint-rotation-angle`, `hint-glow-radius`, ...) |
| `widgets/clock`, `widgets/analog_meter`, `widgets/monitor`, `widgets/branding`, `widgets/plot-background`, `widgets/calendar`, `widgets/notes`, `widgets/media-delegate`, `widgets/picker`, `widgets/dragger`, `widgets/scrollwidget`, `widgets/bar_meter_vertical` | Analog clock and other single-purpose artwork | see the element reference [docs] develop-kde-org/content/docs/plasma/theme/theme-elements.md |

The SDK's machine-readable list of themable files is plasma-sdk/themeexplorer/src/themeDescription.json (37 entries) [source].

### 2.7 Element naming rules (read from KSvg)

| Rule | Detail | Evidence |
|---|---|---|
| Nine-slice frame | ids `topleft`, `top`, `topright`, `left`, `center`, `right`, `bottomleft`, `bottom`, `bottomright`; with a prefix they become `<prefix>-<position>`. A prefix is accepted only if `<prefix>-center` exists | ksvg/src/ksvg/framesvg.cpp:119, 141-147; ksvg/src/ksvg/private/framesvg_helpers.h:22-38 [source] |
| Edge prefixes | Items with a location use `north`, `south`, `west`, `east` when the file has them, otherwise the unprefixed frame. The panel requests `[<edge>, ""]` | framesvg.cpp:96-108, 150-160; Panel.qml:239-262 [source] |
| Margins | Content margin of a side = size of `<prefix>-hint-<side>-margin` if present, else the border element's size | framesvg.cpp:947-1030 [source] |
| Insets | `<prefix>-hint-<side>-inset`: how far the visible frame is inset from the item edge (used so shadows or outlines can extend outside) | framesvg.cpp:963-1030 [source] |
| `hint-stretch-borders` | Borders are stretched instead of tiled (also accepted with a prefix) | framesvg.cpp:1035-1043 [source] |
| `hint-tile-center` | Centre is tiled instead of stretched | framesvg.cpp:1033, 1041 [source] |
| `hint-no-border-padding` | Content may extend under the borders | framesvg.cpp:1034, 1042 [source] |
| `<prefix>-hint-compose-over-border` | Centre drawn under the whole frame and clipped with the `mask-` frame, which must exist | framesvg.cpp:1037 [source] |
| `mask-<prefix>` frame | Black shape used as the window mask, as the blur/contrast region and as the input region. Without it the painted frame itself is used | framesvg.cpp:476-500; dialog.cpp:238-251 [source] |
| `shadow-` elements | `shadow-top`, `shadow-topright`, `shadow-right`, `shadow-bottomright`, `shadow-bottom`, `shadow-bottomleft`, `shadow-left`, `shadow-topleft` are handed to KWin as shadow tiles; `shadow-hint-<side>-margin` gives the shadow extent. Read from the same file as the background (`dialogs/background` for popups, `widgets/panel-background` for panels) | libplasma/src/plasmaquick/dialogshadows.cpp:136-143, 218-245; plasma-workspace/shell/panelshadows.cpp:155-162, 242-260 [source] |
| `<prefix>-overlay` | Optional watermark with `hint-overlay-pos-right`, `hint-overlay-pos-bottom`, `hint-overlay-stretch`, `hint-overlay-tile-horizontal`, `hint-overlay-tile-vertical` | framesvg.cpp:562-626 [source] |
| Size-specific elements | An id of the form `<w>-<h>-<name>` (for example `22-22-busywidget`) is preferred when that pixel size is requested | ksvg/src/ksvg/svg.cpp:146-160 [source] |
| `thick-` (panel only) | `thick-center` plus `thick-hint-<side>-margin` give the panel's inner padding; the panel uses `min(thick margin + smallSpacing, (thickness - 22)/2)` | Panel.qml:30-36, 60-63 [source] |
| `floating-` (panel only) | Optional frame; if present its margins are the gap between a floating panel and the screen edge, otherwise the gap is 8 px | Panel.qml:27, 38-41, 55-58 [source] |

Removed or dead, although still in the official docs: `hint-apply-color-scheme` (not in KSvg any more), `hint-overlay-random-pos`, `hint-overlay-tile`, the `hint-<side>-shadow` size hints [source: no occurrence in ksvg/src].

Authoring constraints [docs] (develop-kde-org/content/docs/plasma/theme/background-svg.md, theme-svg.md): document units must be px with scale 1; corners and borders are drawn at native size and only `center` scales, so keep all element coordinates and sizes on integers; position on the canvas is irrelevant, only ids and sizes matter; in Inkscape set both the id and the label; turn off stroke scaling.

### 2.8 Fallback: shipping only some files

For a themed path such as `widgets/button`, KSvg looks in this order (ksvg/src/ksvg/imageset.cpp:152-185; ksvg/src/ksvg/private/imageset_p.cpp:140-169 [source]):

1. `<style>/translucent/widgets/button.svgz` (only while the blur effect is active), then `<style>/widgets/button.svgz`;
2. the same two with `.svg`;
3. the same search in the `default` style (Breeze).

The fallback list is hard-coded to `default` (imageset_p.cpp:624 [source]); `[Settings] FallbackTheme` does not feed it. Fallback is per file, not per element: a file that exists in the style must be complete.

Consequence for a minimal style: `solid/...` is a different path. If Bezel ships `dialogs/background.svg` but not `solid/dialogs/background.svg`, opaque popups and opaque panels fall back to Breeze's shape and margins, which shows as a change of radius and padding whenever a panel turns opaque. KDE bugs 511695 and 515370 describe exactly this symptom with third-party styles [community] (https://bugs.kde.org/show_bug.cgi?id=511695, https://bugs.kde.org/show_bug.cgi?id=515370). Rule: for every background Bezel overrides, ship the plain file and its `solid/` twin. A `translucent/` twin is needed only if the look under blur should differ; Breeze's own twins are identical in opacity (0.85 in both, 1.0 in `solid/`).

### 2.9 Recolouring with the stylesheet

When an SVG contains the text `current-color-scheme`, KSvg replaces the content of `<style id="current-color-scheme">` with generated rules of the form `.ColorScheme-<Name>{color:#rrggbb;}` before rendering (ksvg/src/ksvg/svg.cpp:108-141; imageset_p.cpp:426-508 [source]). An element follows a colour when it has `class="ColorScheme-<Name>"` and `fill:currentColor` and/or `stroke:currentColor`. This is the only recolouring mechanism in 6.8.

Available classes (48) (imageset_p.cpp:266-423, 438-489 [source]):

- Relative to the item's colour set: `Text`, `Background`, `Highlight`, `HighlightedText`, `PositiveText`, `NeutralText`, `NegativeText`, `Frame`. `Frame` is `mix(Background, Text, frameContrast)`.
- Absolute, for each of `Button`, `View`, `Tooltip`, `Complementary`, `Header`: `<Set>Text`, `<Set>Background`, `<Set>Hover`, `<Set>Focus`, `<Set>HighlightedText`, `<Set>PositiveText`, `<Set>NeutralText`, `<Set>NegativeText`.

`Highlight` is the Selection background, so it follows the accent; `ButtonFocus`/`ViewFocus` and the `Hover` classes follow the accent too. Items in Selected status get the selection colours for Text/Background; Inactive status maps Text to `ForegroundInactive` (imageset_p.cpp:266-283 [source]).

Minimal pattern (as in Breeze's `widgets/panel-background.svg`):

```xml
<svg xmlns="http://www.w3.org/2000/svg" width="157" height="64">
  <defs>
    <style id="current-color-scheme" type="text/css">
      .ColorScheme-Background { color:#eff0f1; }   <!-- placeholder, replaced at load -->
      .ColorScheme-Frame { color:#c6c8c9; }
    </style>
  </defs>
  <rect id="center" class="ColorScheme-Background" style="fill:currentColor;opacity:0.85" width="32" height="32" x="6" y="16"/>
  <path id="topleft" class="ColorScheme-Background" style="fill:currentColor;opacity:0.85" d="M 0,16 h 6 v -6 c -4,0 -6,2 -6,6 z"/>
  <!-- ...the other seven positions, hints, mask-* and shadow-* elements... -->
</svg>
```

Opacity, gradients and shadows are authored in the SVG; only flat colours come from the scheme. One SVG therefore serves light and dark. Helper scripts: ksvg/src/tools/apply-stylesheet.sh (replaces Breeze palette colours by classes) and ksvg/src/tools/currentColorFillFix.sh (repairs Inkscape output) [source].

### 2.10 Panel opacity, floating panels, blur

- Opacity mode per panel: Adaptive (0, default), Opaque (1), Translucent (2) (plasma-workspace/shell/panelview.h:155-159; panelview.cpp:139-142, 860 [source]). The panel cross-fades `solid/widgets/panel-background` over `widgets/panel-background` with `panelOpacity`; Adaptive becomes opaque while a window touches the panel (Panel.qml:141-214 [source]). This needs `[AdaptiveTransparency] enabled=true` in the style (2.4).
- Floating is the default for new panels (`defaultFloating()` returns true, panelview.cpp:134-137 [source]); the animation lasts `Kirigami.Units.longDuration` (Panel.qml:137 [source]). A floating panel de-floats while a window touches it.
- The translucency itself is the alpha authored in the SVG; blur and contrast are KWin effects applied inside the `mask-` region (panelview.cpp:1378-1398 [source]). If the blur effect is off, the plain (non-`translucent/`) files are used and the surfaces are simply see-through.
- Panel configuration (thickness, floating, opacity, position) is per-panel user configuration, not part of the Plasma Style. A Global Theme's layout script can set it when it creates the panel: the scripting `Panel` object exposes `location`, `height`, `alignment`, `offset`, `lengthMode`, `length`, `minimumLength`, `maximumLength`, `hiding`, `floating`, `floatingApplets` and `opacity` (`adaptive`, `opaque`, `translucent`) (plasma-workspace/shell/scripting/panel.h:30-47; plasma-workspace/shell/scripting/panel.cpp:386-409 [source]). See 04-global-theme-internals.md and 05-beyond-theming-configuration.md.

### 2.11 High-density and fractional scaling

SVGs are rendered per device pixel ratio (the cache key contains the scale factor, ksvg/src/ksvg/private/svg_p.h:50-61; svg.cpp:279, 295 [source]), so a style needs no per-scale assets. Element sizes are logical pixels. Practical rules: keep every element on whole logical pixels; avoid hairlines thinner than 1 px (at 125 % and 175 % they land between device pixels and blur); do not rely on exact 1 px gaps between slices; test at 100, 125, 150, 175 and 200 %, which covers the Framework panels described in 02-framework-hardware-targets.md.

### 2.12 Caching, and reloading while developing

KSvg at this level has no on-disk cache: rendered pixmaps go to the in-memory `QPixmapCache` under `ksvg:` keys and element rectangles to an in-process table (imageset_p.cpp:172-209, 510-572; svg_p.h:124-153 [source]); the old cache-limit and metadata APIs are deprecated since 6.21 (imageset.cpp:236-263 [source]). The file modification time is part of the cache key and a changed file makes the renderer reload when the path is next resolved (svg.cpp:362-381 [source]). The statement in the official docs that the `Version` in `metadata.json` must be bumped "so Plasma can properly refresh its cache" describes the former disk cache and is not needed for correctness in 6.8; deleting `~/.cache/plasma*` files is likewise obsolete.

To see edits: switch style away and back (`plasma-apply-desktoptheme default && plasma-apply-desktoptheme bezel`), or restart the shell (`systemctl --user restart plasma-plasmashell.service`, or `plasmashell --replace`). A colour scheme change also discards all pixmaps (imageset_p.cpp:211-226 [source]).

### 2.13 Tools

| Tool | Where | Use |
|---|---|---|
| `plasmathemeexplorer -t <id>` | plasma-sdk (themeexplorer) | Shows every themable file of a style, marks which come from the fallback, previews elements [source: plasma-sdk/themeexplorer/src/main.cpp:40] |
| `plasmoidviewer` | plasma-sdk | Run a widget in isolation against the current style |
| Inkscape extension "Plasma" (`plasmarename.inx/.py`) | ksvg/src/tools/inkscape extensions | Names the nine frame pieces or four hints of a selection, with a prefix |
| `apply-stylesheet.sh`, `currentColorFillFix.sh` | ksvg/src/tools | Convert fixed colours to stylesheet classes; fix Inkscape's `currentColor` output |
| `kcolorschemeeditor` | plasma-workspace | Edit and preview colour schemes |

### 2.14 What changed during Plasma 6 that breaks or degrades older styles

| Change | Effect on an old style | Evidence |
|---|---|---|
| `metadata.json` + `plasmarc` replace `metadata.desktop` | Old file still loads with a warning; effect settings are read from it only when no `plasmarc` exists | theme_p.cpp:30-41, 54-61 [source] |
| Adaptive panel opacity needs `[AdaptiveTransparency] enabled=true` | Styles without it lose the Opaque and Adaptive panel modes | panelview.cpp:477-482 [source] |
| `solid/` variants are requested for opaque panels, opaque popups, menus | A style without them shows Breeze shapes in those states | 2.8 [source] |
| Floating panels, `floating-` frame, `thick-` margin hints | Styles without them get an 8 px gap and Breeze-independent default paddings; styles with odd margins get wrong panel padding (bug 497503 was closed as intended behaviour: the style defines panel padding) | Panel.qml:27-63 [source]; https://bugs.kde.org/show_bug.cgi?id=497503 [community] |
| Shell icons come from the icon theme | `icons/` in a style no longer overrides tray or launcher icons | 2.2 [source] |
| Only `default` is a fallback | `FallbackTheme` no longer lets a style build on another third-party style | imageset_p.cpp:624 [source] |
| New stylesheet classes (`Header*`, `Tooltip*`, `Frame`) and removal of `hint-apply-color-scheme` | Old styles that relied on the colourising hint stay in their authored colours; outlines do not follow `frameContrast` | 2.9 [source] |
| `X-Plasma-API` below 5 | Non-Window colour groups collapse to Button | theme_p.cpp:208-213 [source] |
| No disk cache | Old "clear the cache" instructions are moot | 2.12 [source] |

## 3. Does Bezel need its own Plasma Style?

| Visual property | (a) stock Breeze style + Bezel colour scheme | (b) minimal override style | (c) full custom style |
|---|---|---|---|
| Colours of panel, popups, tooltips, text, separators, highlights, task indicators | Yes, from the colour scheme through the stylesheet classes | Yes | Yes |
| Follows the user's accent | Yes | Yes (no `colors` file) | Yes (no `colors` file) |
| Separator/outline strength | Yes, `frameContrast` | Yes | Yes |
| Corner radius of panels, popups, tooltips, desktop widgets (about 6 px in Breeze) | No | Yes | Yes |
| Presence, thickness and colour role of an outline around panel and popups | No (Breeze only draws a 1 px edge in the background colour at higher opacity; there is no contrasting outline) | Yes | Yes |
| Shadow size, offset and darkness of panels and popups | No | Yes (`shadow-` elements) | Yes |
| Opacity of panel and popups (0.85 in Breeze), blur and contrast switches | No | Yes (SVG alpha, `plasmarc`) | Yes |
| Floating-panel gap (8 px) and floating look | Only floating on/off per panel | Yes (`floating-` frame) | Yes |
| Inner panel padding | No | Yes (`thick-` hints, margin hints) | Yes |
| Shape of task indicators, list highlights, buttons, switches, sliders inside Plasma popups | Colours only | Optional, one file each (`tasks`, `viewitem`, `button`, ...) | Yes |
| Analog clock and other artwork | No | Optional | Yes |
| Files to author and maintain | 0 | 8 to 12 SVG | about 45 SVG |
| Breakage risk on Plasma updates | None | Low: missing optional elements degrade to defaults; overridden files must be re-checked when Breeze adds elements | High |

Conclusion: the colour scheme alone already makes the shell look like Bezel in colour, and that is the zero-maintenance baseline (a). Everything that is shape (radius, outline, shadow, opacity, floating gap) exists only in SVG, so a design with its own geometry needs (b). (b) is an upstream-supported pattern (per-file fallback, 2.8) and is the recommended route: one `bezel` style without a `colors` file containing `widgets/panel-background`, `dialogs/background`, `widgets/tooltip`, `widgets/background` and their `solid/` twins, plus `metadata.json` and `plasmarc`. Add `widgets/tasks` and `widgets/viewitem` only if the design calls for a signature indicator or highlight shape. (c) buys nothing that (b) cannot add file by file.

If Bezel's geometry ends up equal to Breeze's (6 px, no outline), ship no Plasma Style at all and let the Global Theme select `default`.


## 4. Window decorations

Plasma 6.8 uses KDecoration3 (API break from KDecoration2 happened in Plasma 6.3 [community] https://planet.kde.org/xavers-blog-2024-10-28-psa-kdecoration-api-break-in-plasma-6-3). The config group kept its old name.

### 4.1 KWin-level settings: `~/.config/kwinrc [org.kde.kdecoration2]`

| Key | Default | Values and effect | Evidence |
|---|---|---|---|
| `library` | `org.kde.breeze` | Decoration plugin id (plugin namespace `org.kde.kdecoration3`). `org.kde.breeze`; `org.kde.kwin.aurorae.v2` for SVG Aurorae themes; `org.kde.kwin.aurorae` for QML decorations (Plastik); third-party ids. If the plugin cannot be loaded KWin falls back to Breeze, then to Aurorae | kwin/src/decorations/decorationbridge.cpp:38-41, 68-71, 113-126 [source] |
| `theme` | plugin default | For Aurorae SVG themes `__aurorae__svg__<FolderName>`; KWin rewrites an old `library=org.kde.kwin.aurorae` with such a theme to the v2 plugin at start | decorationbridge.cpp:43-56, 78-81; aurorae/v2/decorationthemeprovider.cpp:40-44 [source] |
| `NoPlugin` | false | true disables server-side decorations | decorationbridge.cpp:73-76, 108-112 [source] |
| `ButtonsOnLeft` | `MSE` | Letters: `M` window menu (application icon), `N` application menu, `S` on all desktops, `H` context help, `I` minimise, `A` maximise, `X` close, `F` keep above, `B` keep below, `E` exclude from capture, `_` spacer. No shade letter is mapped in 6.8 | kwin/src/decorations/settings.cpp:65-82, 138-150; kwin/src/kcms/decoration/kwindecorationsettings.kcfg [source] |
| `ButtonsOnRight` | `HIAX` | same letters | same |
| `BorderSizeAuto` | true | When true, KWin uses the plugin's recommended border size (Breeze declares `None`; a plugin that declares nothing gets `Normal`) and ignores `BorderSize` | settings.cpp:164-170; breeze/kdecoration/breeze.json [source] |
| `BorderSize` | `Normal` | `None`, `NoSides`, `Tiny`, `Normal`, `Large`, `VeryLarge`, `Huge`, `VeryHuge`, `Oversized`; only effective with `BorderSizeAuto=false` | settings.cpp:119-134, 166 [source] |
| `CloseOnDoubleClickOnMenu` | false | | settings.cpp:152 [source] |
| `ShowToolTips` | true | | decorationbridge.cpp:83-86 [source] |
| `AlwaysShowExcludeFromCapture` | false | | settings.cpp:158 [source] |

The title font is not in kwinrc: it is the platform "title font", `kdeglobals [WM] activeFont` (default Noto Sans 10 pt) (settings.cpp:175; plasma-integration/qt6/src/platformtheme/kfontsettingsdata.cpp:51 [source]).

Command line: `kwin-applywindowdecoration <theme>` (installed in libexec; accepts a theme name or the path of an Aurorae theme folder, `--list-themes`), wrapped by the `plasma-apply-aurorae` script (kwin/src/kcms/decoration/kwin-applywindowdecoration.cpp:34-36, 58-66; aurorae/plasma-apply-aurorae.cmake [source]). After writing keys by hand, KWin must be told to reload (`org.kde.KWin /KWin reconfigure` over D-Bus) [unverified: exact `qdbus` binary name varies by distribution].

### 4.2 Stock Breeze decoration: everything configurable in `~/.config/breezerc`

Enum values are stored by name (kconfig/src/core/kcoreconfigskeleton.cpp:645 [source]), for example `ButtonSize=ButtonLarge`. All keys below are the complete schema (breeze/kdecoration/breezesettingsdata.kcfg [source]).

| Group | Key | Type, default | Effect | Evidence for use |
|---|---|---|---|---|
| `[Common]` | `ShadowSize` | enum `ShadowNone`, `ShadowSmall`, `ShadowMedium`, `ShadowLarge` (default), `ShadowVeryLarge` | Two stacked box shadows: Small y+4, radii 16 and 8; Medium y+8, 32/16; Large y+12, 48/24; VeryLarge y+16, 64/32 | breeze/kdecoration/breezedecoration.cpp:81-92, 813-834 [source] |
| `[Common]` | `ShadowStrength` | int 25 to 255, default 255 | Shadow opacity multiplier | breezedecoration.cpp:832 [source] |
| `[Common]` | `ShadowColor` | colour, default 0,0,0 | Shadow tint | breezedecoration.cpp:833-834 [source] |
| `[Common]` | `OutlineEnabled` | bool, default true | 1 px window outline, colour `mix(title bar colour, text, frameContrast)`, drawn by the compositor | breezedecoration.cpp:475-496 [source] |
| `[Common]` | `RoundedCorners` | bool, default true | Round the bottom window corners when there are no borders | breezedecoration.cpp:453-473 [source] |
| `[Common]` | `OutlineCloseButton` | bool, default false | Draw the close button with a filled circle | breeze/kdecoration/breezebutton.cpp:315, 359, 381 [source] |
| `[Windeco]` | `TitleAlignment` | enum `AlignLeft`, `AlignCenter`, `AlignCenterFullWidth` (default), `AlignRight` | Title text position | breezedecoration.cpp:749-780 [source] |
| `[Windeco]` | `ButtonSize` | enum `ButtonTiny`, `ButtonSmall`, `ButtonDefault` (default), `ButtonLarge`, `ButtonVeryLarge` | Button edge = gridUnit × 1, 1.5, 2, 2.5, 3.5; also drives the title bar height | breezedecoration.cpp:705-722 [source] |
| `[Windeco]` | `DrawBorderOnMaximizedWindows` | bool, default false | Keep borders when maximised | breeze/kdecoration/breezedecoration.h:165-198 [source] |
| `[Windeco]` | `DrawBackgroundGradient` | bool, default false | Gradient on the active title bar | breezedecoration.cpp:648 [source] |
| `[Windeco]` | `BorderSize` | enum `BorderNone` ... `BorderOversized` | Used only by per-window exceptions whose `Mask` has bit 16 | breezedecoration.cpp:308-337; breeze/kdecoration/breeze.h:57-60 [source] |
| `[Windeco]` | `HideTitleBar`, `ExceptionType`, `ExceptionPattern`, `Enabled`, `Mask` | | Fields of exceptions (below) | breeze/kdecoration/breezeexceptionlist.cpp [source] |

Per-window exceptions are groups `[Windeco Exception 0]`, `[Windeco Exception 1]`, ... with `Enabled` (bool), `ExceptionType` (`ExceptionWindowClassName` or `ExceptionWindowTitle`), `ExceptionPattern` (regular expression), `HideTitleBar` (bool), `Mask` (16 to override the border size) and `BorderSize` (breezeexceptionlist.cpp:13-81 [source]).

Fixed in code, not configurable: corner radius = 2.5 × smallSpacing, which is 5 px with the default font (breeze/kdecoration/breeze.h:24-29; breezedecoration.cpp:870-876 [source]); button glyphs; the layout metrics below; title bar active/inactive colour switch is instant, the shadow fades over 100 ms × `AnimationDurationFactor` (breezedecoration.cpp:383-389 [source]).

Geometry formulas (kdecoration/src/decorationsettings.cpp:19-30; breezedecoration.cpp:398-417, 300-360; breeze.h:32-35 [source]):

- gridUnit = height of "M" in the title font, rounded up to an even number; smallSpacing = max(2, gridUnit / 4); largeSpacing = gridUnit.
- Title bar height = max(font height, button size) + 4 × smallSpacing. Side margin and button spacing = 2 × smallSpacing.
- Border widths (when borders are enabled): Tiny 1 ×, Normal 2 ×, Large 3 ×, VeryLarge 4 ×, Huge 5 ×, VeryHuge 6 ×, Oversized 10 × smallSpacing.

New in 6.8: decorations can declare `"styles": ["shadow", "titled"]`; Breeze does, so KWin can ask it for a shadow-and-outline-only decoration around client-side-decorated or undecorated windows through the window rule "Window manager draws titlebar, frame, and shadows" (breeze/kdecoration/breeze.json; breezedecoration.cpp:302-304 [source]; https://planet.kde.org/vlad-zahorodnii-2026-07-16-server-side-drop-shadows/ [community]). Only decorations that opt in get this, which is one more argument for staying on Breeze.

### 4.3 What the colour scheme controls on a Breeze title bar

| Element | Source in the scheme | Evidence |
|---|---|---|
| Active title bar fill | `[Colors:Header] BackgroundNormal` | kwin/src/decorations/decorationpalette.cpp:86-94, 127-130 [source] |
| Active title text and button glyphs | `[Colors:Header] ForegroundNormal` | decorationpalette.cpp:95-101 [source] |
| Inactive title bar and text | Header inactive colours, which after applying are the Window colours (1.5, item 7) | decorationpalette.cpp:128-129 [source] |
| Close button hover | Header inactive `ForegroundNegative` | decorationpalette.cpp:102-103; breeze/kdecoration/breezebutton.cpp:343 [source] |
| Outline | mix of the frame colour and text by `[KDE] frameContrast` | breezedecoration.cpp:478-480 [source] |
| Accent-coloured title bar | `[General] TitlebarIsAccentColored=true`, effective only when the user has a custom accent | 1.5 [source] |
| Tools area below the title bar (menu bar, tool bar) | Header colours, so title bar and tool bar read as one surface | breeze/kstyle/breezetoolsareamanager.cpp:201-232 [source] |

### 4.4 Aurorae in 6.8

Aurorae lives in its own repository (`plasma/aurorae`) and builds two plugins: `org.kde.kwin.aurorae` (v1, the QML engine, now for QML decorations such as Plastik) and `org.kde.kwin.aurorae.v2`, a native C++/KSvg implementation dated 2025 that handles the SVG themes (aurorae/v1/CMakeLists.txt; aurorae/v2/CMakeLists.txt; aurorae/v2/decoration.cpp [source]).

Theme folder: `~/.local/share/aurorae/themes/<Name>/` or `/usr/share/aurorae/themes/<Name>/` (aurorae/v2/decorationthemeprovider.cpp:23-44 [source]).

| File | Required | Content |
|---|---|---|
| `metadata.desktop` | yes (folder is skipped without it) | `[Desktop Entry] Name=...` plus the usual `X-KDE-PluginInfo-*` keys; still the legacy desktop format |
| `<Name>rc` | yes in practice | KConfig file, groups `[General]` and `[Layout]` |
| `decoration.svg` or `.svgz` | yes | Frames: `decoration` (required), optional `decoration-inactive`, `decoration-maximized`, `decoration-maximized-inactive`, `innerborder`, `innerborder-inactive`, and `mask` (blur region) |
| `close`, `minimize`, `maximize`, `restore`, `alldesktops`, `keepabove`, `keepbelow`, `shade`, `help`, `menu`, `appmenu` `.svg/.svgz` | optional each | One frame per state: `active` (required), `hover`, `pressed`, `deactivated`, `inactive`, `hover-inactive`, `pressed-inactive`, `deactivated-inactive` |

Evidence: aurorae/v2/decorationtheme.cpp:39-56; aurorae/v2/decoration.cpp:73-115; aurorae/v2/decorationbutton.cpp:60-115 [source].

Keys actually read by v2 (aurorae/v2/decorationtheme.cpp:58-132 [source]):

| Group | Keys (default) |
|---|---|
| `[General]` | `ActiveTextColor` (black), `InactiveTextColor` (black), `TitleAlignment` Left/Center/Right (Left), `TitleVerticalAlignment` Top/Center/Bottom (Center), `Animation` ms (0), `DecorationPosition` 0 top, 1 left, 2 right, 3 bottom (0), `ButtonGroupHover` (false) |
| `[Layout]` | `BorderLeft` (5), `BorderRight` (5), `BorderBottom` (5), `BorderTop` (0), `TitleEdgeTop/Bottom/Left/Right` (5), `TitleEdgeTopMaximized/BottomMaximized/LeftMaximized/RightMaximized` (0), `TitleBorderLeft/Right` (5), `TitleHeight` (20), `ButtonWidth` (20), `ButtonWidthMinimize`, `ButtonWidthMaximizeRestore`, `ButtonWidthClose`, `ButtonWidthAlldesktops`, `ButtonWidthKeepabove`, `ButtonWidthKeepbelow`, `ButtonWidthShade`, `ButtonWidthHelp`, `ButtonWidthMenu` (each = `ButtonWidth`), `ButtonWidthAppMenu` (= menu width), `ButtonHeight` (20), `ButtonSpacing` (5), `ButtonMarginTop` (0), `ButtonMarginTopMaximized` (0), `ExplicitButtonSpacer` (10), `PaddingLeft/Right/Top/Bottom` (0; non-zero padding is where the SVG carries its own shadow) |

Documented at https://develop.kde.org/docs/plasma/aurorae/ but not read by v2: `UseTextShadow`, `ActiveTextShadowColor`, `InactiveTextShadowColor`, `TextShadowOffsetX/Y`, `HaloActive`, `HaloInactive`, `LeftButtons`, `RightButtons`, `Shadow` (compare develop-kde-org/content/docs/plasma/aurorae/index.md:125-142 with decorationtheme.cpp [source]).

User setting: `~/.config/auroraerc [<Name>] ButtonSize` 0 to 6, scale factor 1 + (n - 1) × 0.2 (aurorae/v2/decoration.cpp:363-368; aurorae/config/auroraeconfig.cpp:48-70 [source]).

Selecting: `kwinrc [org.kde.kdecoration2] library=org.kde.kwin.aurorae.v2`, `theme=__aurorae__svg__<Name>`; or `kwin-applywindowdecoration __aurorae__svg__<Name>`; a Global Theme can set both keys (4.6).

Limitations that matter for Bezel:

- The title text colours are fixed values in the rc file; nothing is read from the colour scheme or the accent (decoration.cpp:584 [source]). Light and dark need two themes, and a user's colour or accent change leaves the title bar behind.
- With KWin's default `BorderSizeAuto=true`, a plugin without a recommended size gets `Normal`, and v2 then clamps side and bottom borders to 4-6 px (decorationtheme.cpp:152-205; kwin/src/decorations/settings.cpp:166-170; aurorae/v2/aurorae.json [source]). A borderless look therefore requires the user to change "Window border size", which a Global Theme cannot do reliably (4.6).
- v2 never sets a border radius or outline on the window (no `setBorderRadius`/`setBorderOutline` call in aurorae/v2 [source]), so window contents keep square bottom corners and there is no compositor-drawn outline; it also does not declare the `shadow` style, so it cannot serve the new shadow-only mode.
- Scaling: SVGs are rendered at the window's scale, but layout values are rounded to whole logical pixels and FrameSvg is pinned to 1× below 100 % (aurorae/v2/util.h; decorationtheme.cpp:93-131 [source]).
- Shadows are bitmap-like regions baked into the SVG padding; no per-user shadow settings.
- Historical complaints about Aurorae (blurry at fractional scales, slow resizing) refer to the QML engine (v1) [unverified for v2; needs a lab check].

### 4.5 Compiled third-party decorations and styles (Klassy, Darkly)

Klassy (fork of Breeze decoration and style) and Darkly (fork of Lightly) are C++ plugins. They must be built against the installed KDecoration/Qt/KF versions or come from a distribution package, AUR or similar; they cannot be delivered by a theme archive or the KDE Store "Get New" dialog. The KDecoration2 to 3 break in Plasma 6.3 made older builds disappear from the settings list until rebuilt [community] (https://discuss.kde.org/t/klassy-missed-in-systemsettings-window-decoration/29925). Klassy's latest announced release at the time of research was 6.7.1 (August 2026, "for Plasma 6.6.1+"); no 6.8-labelled release was found [community] (https://discuss.kde.org/t/klassy-theming-utility-v-6-7-1-released/49532). They are unavailable to users of image-based distributions without layering packages. Depending on them contradicts "super easy to install". If a Global Theme names a missing plugin KWin silently falls back to Breeze (decorationbridge.cpp:113-126 [source]), so an optional "use Klassy if present" profile would be safe but is not recommended as the default.

### 4.6 What a Global Theme can and cannot set for decorations

| Setting | Global Theme | Evidence |
|---|---|---|
| Decoration plugin and theme (`library`, `theme`, `NoPlugin`) | Yes, `defaults`: `[kwinrc][org.kde.kdecoration2]` | plasma-workspace/libklookandfeel/klookandfeelmanager.cpp:92, 141-155, 501-508 [source] |
| Button layout (`ButtonsOnLeft`, `ButtonsOnRight`) | Yes, from the package file registered as `layoutdefaults` (`contents/layouts/defaults` according to 04-global-theme-internals.md and 10-lab-notes.md); it belongs to the "desktop and window layout" part and is applied only with the layout option | klookandfeelmanager.cpp:74-78, 157-165, 426-428 [source] |
| Border size | Only nominally: `BorderSize` is written but `BorderSizeAuto` is never touched, and with its default `true` KWin ignores `BorderSize` | klookandfeelmanager.cpp:93, 167-174, 531-535; kwin/src/decorations/settings.cpp:164-170 [source] |
| Title bar font | Yes, `[kdeglobals][WM] activeFont` (with the other fonts) | klookandfeelmanager.cpp:94-96, 510-529 [source] |
| Title bar colours | Yes, through the colour scheme | section 4.3 |
| Anything in `breezerc` (button size, title alignment, shadow size/strength/colour, outline, close-button circle) or `auroraerc` | No: the look-and-feel manager never writes these files | search of plasma-workspace/libklookandfeel [source] |

The keys a Global Theme does set are written as defaults under `~/.config/kdedefaults/` rather than into the user's own files (10-lab-notes.md [tested]), so an explicit user choice still wins.

So a Bezel title bar that differs from Breeze defaults in button size, alignment or shadow needs the automated step described in 05-beyond-theming-configuration.md and 06-distribution-install-versioning.md (a few `kwriteconfig6 --file breezerc ...` calls followed by a KWin reconfigure), or must accept Breeze's defaults.

### 4.7 Recommended approach for the Bezel title bar

Use the stock Breeze decoration. Give it its identity through: Header colours in the two colour schemes (active bar slightly distinct from the window, inactive bar equal to the window, as the apply code enforces anyway); an explicit `frameContrast`; button layout from the Global Theme; optionally `breezerc` tweaks applied by the installer (`ButtonSize`, `TitleAlignment`, `ShadowSize`, `ShadowStrength`, `OutlineCloseButton`). This keeps correct fractional scaling, the compositor outline and rounded corners, accent and colour-scheme following, the 6.8 shadow-only mode, and needs no compiled code. The cost is that radius, button glyphs and title bar height rules remain Breeze's. Aurorae is the only no-compile way to get custom button artwork, at the price of the limitations in 4.4; it could be offered later as an optional extra, never as the default.

## 5. Application style

### 5.1 Selection

`kdeglobals [KDE] widgetStyle` (default `Breeze`) selects the QtWidgets style; a Global Theme can set it (klookandfeelmanager.cpp:84, 186-203 [source]). Qt Quick Controls follow automatically: `org.kde.desktop` for QApplication-based programs (it paints through the QtWidgets style, qqc2-desktop-style/plugin/kquickstyleitem.cpp), `org.kde.breeze` (pure QML, qqc2-breeze-style) for QGuiApplication-only programs, and `org.kde.union` when `widgetStyle` is `union` (plasma-integration/qt6/src/platformtheme/kdeplatformtheme.cpp:368-397 [source]).

### 5.2 Breeze widget style: configuration in `~/.config/breezerc`

| Group | Key | Default | Effect |
|---|---|---|---|
| `[Style]` | `AnimationsEnabled` | true | Widget state animations |
| `[Style]` | `AnimationsDuration` | 100 (ms) | Duration of those animations |
| `[Style]` | `AnimationSteps` | 10 | |
| `[Style]` | `StackedWidgetTransitionsEnabled` | false | |
| `[Style]` | `ProgressBarAnimated` | true | |
| `[Style]` | `ProgressBarBusyStepDuration` | 800 | |
| `[Style]` | `ScrollBarAddLineButtons`, `ScrollBarSubLineButtons` | 0, 0 | Arrow buttons on scroll bars (0, 1 or 2) |
| `[Style]` | `MnemonicsMode` | `MN_AUTO` | `MN_NEVER`, `MN_AUTO`, `MN_ALWAYS` |
| `[Style]` | `ToolBarDrawItemSeparator` | true | |
| `[Style]` | `ViewDrawFocusIndicator` | true | |
| `[Style]` | `SliderDrawTickMarks` | true | |
| `[Style]` | `ViewDrawTreeBranchLines` | true | |
| `[Style]` | `ViewInvertSortIndicator` | true | |
| `[Style]` | `TabBarDrawCenteredTabs` | false | |
| `[Style]` | `DockWidgetDrawFrame`, `SidePanelDrawFrame` | false, false | Frames around docks and side panels |
| `[Style]` | `MenuItemDrawStrongFocus` | true | |
| `[Style]` | `WindowDragMode` | `WD_MINIMAL` | `WD_NONE`, `WD_MINIMAL`, `WD_FULL`: drag windows from empty areas |
| `[Style]` | `WindowDragWhiteList`, `WindowDragBlackList` | empty | |
| `[Style]` | `SplitterProxyEnabled`, `SplitterProxyWidth` | true, 12 | |
| `[Style]` | `MenuOpacity` | 100 | Menu opacity in percent; below 100 menus are translucent with blur |
| `[Style]` | `WidgetExplorerEnabled`, `DrawWidgetRects` | false, false | Debugging aids |
| `[Common]` | `ShadowSize`, `ShadowStrength`, `ShadowColor`, `OutlineCloseButton` | as in 4.2 | Same group as the decoration reads; used for the style's own shadows (menus, tooltips, MDI windows) |

Source: breeze/kstyle/breeze.kcfg [source]. That is the whole configurable surface: behaviour toggles, animation timing, menu opacity, shadows. No key changes corner radius, control sizes or spacing; those are compile-time constants (breeze/kstyle/breezemetrics.h: `Frame_FrameRadius = 5`, `Button_MarginWidth = 6`, `CheckBox_Size = 20`, ... [source]).

### 5.3 What the colour scheme changes in applications

All fills, text, selection, focus and hover colours; the tools area (Header set); every outline and separator through `frameContrast` (breeze/kstyle/breezehelper.cpp:105, 144, 250, 331 [source]); link and status colours; inline message tints; disabled and inactive rendering (`ColorEffects`). Colour plus `frameContrast` plus `MenuOpacity` is the full extent of "distinct application look without compiled code" on QtWidgets and on Qt Quick applications that use `org.kde.desktop`.

### 5.4 Kvantum

Kvantum is a third-party SVG-driven QtWidgets style (https://github.com/tsujan/Kvantum). A theme is a folder with `<Name>.svg` and `<Name>.kvconfig`, selected through `widgetStyle=kvantum` plus Kvantum's own config [unverified: details from memory]. It would add free control over widget shapes, radii, gradients and translucent windows. Costs: it is an extra package that no mainstream KDE distribution installs by default, so "select the Global Theme and everything applies" fails on a fresh system; Kvantum themes carry their own palette, so colour scheme and accent following is partial; Qt Quick applications are styled only through the `org.kde.desktop` bridge and pure-QML ones not at all; GTK applications are unaffected, increasing the mismatch; window blur with translucent Kvantum themes has a history of per-application failures on Plasma 6 Wayland [community] (https://discuss.kde.org/t/alpha-transparent-theme-has-no-blur-theme-issue-or-plasma-6-issue/13872, https://bugs.kde.org/show_bug.cgi?id=513511). Not recommended for Bezel's default.

### 5.5 Union: status in 6.8

Union is real and shipped: it has `Plasma/6.7` and `Plasma/6.8` branches and tags up to v6.8.4 (https://invent.kde.org/plasma/union, checked through the GitLab API on 2027-01-01 [source]). What exists on the 6.8 branch:

| Part | State | Evidence |
|---|---|---|
| Input | CSS style definitions (Rust CSS parser) and a Plasma-SVG input | union/src/input/css, union/src/input/plasmasvg [source] |
| Outputs | Qt Quick Controls style `org.kde.union`; a QtWidgets `QStyle` plugin with key `Union`; Kirigami integration | union/src/output/qtquick, qtwidgets, kirigami; union/src/output/qtwidgets/Union.json [source] |
| Styles shipped | `breeze`, `breeze-mobile`, `breeze-rtl`, written in CSS with variables such as `--corner-radius: 5px`, `--small-spacing: 4px`, `--grid-unit: 18px` and colours bound to KColorScheme | union/src/input/css/styles/breeze/contents/css/variables.css [source] |
| Style format | Folder `<id>/metadata.json` (`input-type: css`, `input-version: 1`, name, version, ...) + `contents/css/style.css` (+ `contents/images/`), installed under `union/styles/` in the data directories (`~/.local/share/union/styles/<id>`); archive format `.unionstyle`; tool `union-styletool create/install/update/package/list/inspect` | union/doc/working-with-styles.qdoc; union/src/PlatformPlugin.cpp:25-35; union/src/input/css/styles/breeze/metadata.json [source] |
| Selection | `kdeglobals [KDE] widgetStyle=Union` activates both outputs; the style id comes from `kdeglobals [KDE] unionStyle` (default `breeze`), overridable with `UNION_STYLE_NAME` | union/src/platform/plasma/PlasmaPlatformPlugin.cpp:27-31; union/src/StyleRegistry.cpp:144; kdeplatformtheme.cpp:390-394 [source] |
| Visibility | The widget style is registered as "Union (In Development)" with `Hidden=true`, so it is not offered in System Settings | Plasma/6.8 branch, src/output/qtwidgets/union.themerc [source] |
| QtWidgets limits | Falls back to `QCommonStyle` for unknown elements; documented limits for alignment and item views | union/doc/qtwidgets/index.qdoc [source] |

So one CSS definition can already drive Qt Quick and QtWidgets, including radii, paddings and borders, and a third-party style can be installed per user without compiling. But in 6.8 it is hidden, labelled in development, and not the default anywhere. For Bezel: do not depend on it for the first release; track it, and plan an optional `bezel` Union style (a copy of the Breeze CSS with changed variables) as the route to custom widget geometry once Union becomes selectable by default.

### 5.6 GTK applications

Colours reach GTK 3/4 only through the Breeze GTK theme and the kded module that writes its `colors.css` (kde-gtk-config/kded/configvalueprovider.cpp [source]); shapes are breeze-gtk's. libadwaita applications keep their own shapes and follow colours only partly [unverified]. Bezel should leave the GTK theme on Breeze so the colour export keeps working. See 03-plasma-theming-layers.md.

## 6. Icons and cursors

### 6.1 Icons without drawing thousands of files

- Recolouring: with `FollowsColorScheme=true` in the active theme's `index.theme`, every SVG icon containing `<style id="current-color-scheme">` gets `.ColorScheme-Text`, `-Background`, `-Highlight`, `-HighlightedText`, `-PositiveText`, `-NeutralText`, `-NegativeText` and `-Accent` from the palette (kiconthemes/src/kiconcolors.cpp:14-24, 106-131; kiconthemes/src/kiconloader.cpp:684-721 [source]). Monochrome Breeze icons therefore already take Bezel's text colour.
- Accent-following folders: `.ColorScheme-Accent` is `QPalette::Accent`, which is the Selection background (kiconcolors.cpp:90; kcolorscheme/src/kcolorscheme.cpp:677 [source]). Breeze's folder icons use that class [unverified: breeze-icons is not in the local checkout], so folders take Bezel's accent (and any user accent) with no artwork from Bezel.
- A small inheriting theme: `~/.local/share/icons/Bezel/index.theme` with `[Icon Theme] Name=Bezel`, `Inherits=breeze` (and a `Bezel-Dark` inheriting `breeze-dark` for programs that do not recolour), `FollowsColorScheme=true`, `Directories=...` and one group per directory (`Size`, `Type`, `Context`, optional `MinSize`, `MaxSize`, `Scale`). The flag is read from the top-level theme only (kiconthemes/src/kicontheme.cpp:625; kiconloader.cpp:721 [source]): if Bezel's `index.theme` omits it, the inherited Breeze icons stop following the colour scheme. Override only what gives identity: the launcher icon (`start-here-kde` and its symbolic variant), perhaps a handful of places/devices icons.
- Selected by `kdeglobals [Icons] Theme`, which a Global Theme can set (klookandfeelmanager.cpp:85, 231-246 [source]).
- HIG sizes to respect if any icon is drawn: monochrome 16 and 22 px (2 and 3 px margins), colourful 32 (categories, preferences), 48 (applications), 64 (MIME types, places, devices) [docs] (develop-kde-org/content/hig/icons/monochrome/_index.md:10-46; icons/colorful/_index.md:26-52).

Recommendation: ship no icon theme in the first release (Breeze icons plus the Bezel accent already read as a set); add the tiny inheriting theme only for a Bezel launcher mark.

### 6.2 Cursors

A cursor theme is a folder in an icons directory with `index.theme` (`[Icon Theme] Name=`, `Comment=`, optional `Inherits=`) and two renderings (breeze/cursors/svg-cursor-format.md; breeze/cursors/README.md [source]):

- `cursors_scalable/<name>/` with one or more SVG Tiny 1.2 files and `metadata.json` (list of frames: `filename`, `nominal_size`, `hotspot_x`, `hotspot_y`, `delay` for animations); aliases are symlinks. KWin loads these directly and renders any size crisply (kwin/src/utils/cursortheme.cpp:246 [source]).
- `cursors/` with classic XCursor files for everything else (XWayland, toolkits that load cursors themselves).

Tooling: Breeze's sources are one SVG per cursor with an invisible `hotspot` rectangle; `breeze/cursors/src/build.sh` renders PNGs with Inkscape at 50 to 300 % of a 32 px canvas (nominal size 24) and packs them with `xcursorgen`; `kcursorgen --svg-theme-to-xcursor --svg-dir ... --xcursor-dir ... --sizes ... --scales ...` converts a `cursors_scalable` tree into XCursor files using only QtSvg and xcursorgen (breeze/cursors/src/kcursorgen/README.md [source]). A full theme has roughly 115 names including aliases. A custom cursor is a large, separate art project; Bezel should select Breeze (dark) or Breeze Light cursors through the Global Theme (`[kcminputrc][Mouse] cursorTheme`, klookandfeelmanager.cpp:88 [source]) and revisit later.

## 7. KDE HIG and Breeze design metrics to align with

| Metric | Value in 6.8 | Evidence |
|---|---|---|
| Grid unit | Derived from the font height; 18 px with the default font | develop-kde-org/content/hig/layout_and_nav.md:66 [docs]; union variables.css [source] |
| Spacing units | small 4 px, medium 6 px, large 8 px (Union's Breeze also has a 2 px "minimal") | union/src/input/css/styles/breeze/contents/css/variables.css [source]; HIG layout_and_nav.md:56-66 [docs] |
| HIG spacing rules | related items: smallSpacing; groups: largeSpacing; toolbar items: mediumSpacing; window/page edge padding: largeSpacing; fixed sizes in multiples of gridUnit | layout_and_nav.md:56-66 [docs] |
| Corner radius, application widgets | 5 px (`Frame_FrameRadius`), check boxes 4 px | breeze/kstyle/breezemetrics.h [source] |
| Corner radius, windows | 5 px (2.5 × smallSpacing of 2) | breeze/kdecoration/breeze.h:24-29 [source] |
| Corner radius, Plasma panels/popups/tooltips | 6 px corner pieces | libplasma/src/desktoptheme/breeze/widgets/panel-background.svg [source] |
| Outline | 1 px, `mix(background, text, frameContrast)`, frameContrast 0.2 | kcolorscheme.cpp:524-534; breezemetrics.h (`PenWidth::Frame`) [source] |
| Widget metrics (Breeze) | button margin 6 and min width 80; check box 20; slider groove 6 and handle 20; scroll bar extent 21 with 8 px slider; progress bar 6; tab min height 30; menu item margin 4; tool bar item margin 6; tooltip frame 3; layout margins 10 (top level) and 6 (child), spacing 6 | breezemetrics.h [source] |
| Standard icon sizes | 16 (small), 22 (small-medium), 32 (medium), 48 (large); Kirigami also defines 64 and 128 [unverified: Kirigami is not in the local checkout] | union variables.css [source] |
| Default panel thickness | `2 * ceil(gridUnit * 2.5 / 2)`: 46 px at gridUnit 18 | plasma-desktop/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js [source] |
| Floating panel gap | 8 px unless the style defines a `floating-` frame | Panel.qml:55-58 [source] |
| Animation durations | long 200 ms; short 100; very short 50; very long 400; all multiplied by `kdeglobals [KDE] AnimationDurationFactor` (0 disables). Breeze widget animations 100 ms. Colour-scheme cross-fade 300 ms | qqc2-desktop-style/kirigami-plasmadesktop-integration/plasmadesktopunits.cpp:20-54; libplasma/src/declarativeimports/kirigamiplasmastyle/units.cpp:37-50; breeze.kcfg; colors.cpp:446-451 [source] |
| Fonts | General, toolbar, menu, window title, taskbar: Noto Sans 10 pt; small: Noto Sans 8 pt; fixed: Hack 10 pt | plasma-integration/qt6/src/platformtheme/kfontsettingsdata.cpp:44-54 [source] |
| Window shadow (default Large) | two layers, black: radius 48 at 0.8 and radius 24 at 0.2, offset y 12; scaled by `ShadowStrength/255` | breezedecoration.cpp:81-92 [source] |
| Plasma popup/panel shadow | soft black gradient about 10 px deep, authored in the SVG (`shadow-hint-*-margin` 10) | panel-background.svg [source] |

HIG statements that constrain a theme [docs]: use colour sparingly and never as the only carrier of meaning (develop-kde-org/content/hig/status_changes.md:36-51); overlaid popups need a contrasting outline, especially in dark schemes (displaying_content.md:63); everything must adapt when the colour scheme changes and when animations are globally disabled (accessibility.md:23-36); use the standard units, durations and icon sizes (simple_by_default.md:70-80).

## Recommendations for Bezel

1. Colour schemes are the core deliverable. Ship `BezelDark.colors` and `BezelLight.colors` with all eight groups and twelve keys, both `ColorEffects` groups, `[KDE] contrast` and an explicit `frameContrast`, and `[WM]` equal to Header. Encode the Bezel accent in Selection, `DecorationFocus`, `DecorationHover`, `ForegroundActive` and `ForegroundLink`. Meet 4.5:1 for all text pairs, including text on the selection colour, which stock Breeze does not. Trade-off: a darker or more saturated accent than Breeze's.
2. Decide the title bar through Header colours. Do not set `TintFactor`; leave `TitlebarIsAccentColored` unset (users who want it can use Breeze Classic-style behaviour by editing the scheme). Design the inactive title bar as "same as window", because that is what 6.8 produces.
3. Plasma Style: one style `bezel`, no `colors` file, minimal override set (`widgets/panel-background`, `dialogs/background`, `widgets/tooltip`, `widgets/background`, each with its `solid/` twin), `plasmarc` with `[AdaptiveTransparency] enabled=true`. Author with stylesheet classes only. Trade-off: eight small SVGs to keep in step with Breeze, in exchange for Bezel's own radius, outline, shadow and opacity. If the design keeps Breeze geometry, ship none.
4. Window decoration: stock Breeze, configured by colour scheme plus Global Theme (plugin, button layout, title font) plus an installer step for `breezerc`. No Aurorae, no compiled decoration in the default path.
5. Application style: Breeze (`widgetStyle=Breeze`). No Kvantum. Keep a `bezel` Union style on the roadmap as an opt-in experiment.
6. Icons and cursors: Breeze icons (accent folders come for free) and Breeze cursors at first; an optional tiny inheriting icon theme for a launcher mark, with `FollowsColorScheme=true`.
7. Wallpapers should declare `X-KDE-PlasmaImageWallpaper-AccentColor` (light and dark) so "accent from wallpaper" lands on the Bezel accent (see 07-wallpapers-and-assets.md).
8. Build a check script into the repository: parse both `.colors` files, verify completeness and the contrast pairs of 1.9; verify every overridden SVG has its `solid/` twin, the `current-color-scheme` style element, a complete nine-slice set and integer geometry.
9. Align metrics with Breeze where Bezel does not deliberately differ: 4/6/8 px spacing, 18 px grid, 1 px outlines driven by `frameContrast`, radii close to 5 px for anything that sits next to Breeze widgets (a much larger popup radius next to 5 px windows and buttons looks inconsistent; if a larger radius is wanted, keep it to the shell surfaces and test it against application windows).

## Open questions and things to test

| Question | How to settle |
|---|---|
| Does the installed 6.8.4 really overwrite `[Colors:Header][Inactive]` with Window colours on apply? | Apply a scheme with a loud inactive Header colour; read kdeglobals and look at an inactive window (10-lab-notes.md) |
| Does `plasma-apply-colorscheme` skip re-applying the current scheme after the file changed, and does login re-apply it through the hash? | Edit the installed file, run the tool, inspect kdeglobals; log out and in |
| Does an in-place SVG edit show without restarting plasmashell? | Edit an installed style file, then switch style away and back |
| Behaviour of a style that ships only the four backgrounds: any surface still showing Breeze shapes (menus use `solid/widgets/tooltip`; notifications; OSD; KRunner; lock screen)? | Install the minimal style and walk through each surface in Opaque, Adaptive and Translucent panel modes |
| `floating-` frame and `thick-` hints: exact effect on gap and padding at different panel heights | Vary the hints in a test style |
| Blur mask versus rounded corners at 125, 150, 175 % | Screenshots at each scale on a Framework 13 and 16 panel configuration |
| Actual gridUnit, title bar height and default panel height with the default font on Framework displays | Measure on the lab install |
| Does Global Theme `BorderSize` have any effect with `BorderSizeAuto` at its default? | Apply a test Global Theme and read kwinrc |
| Does Aurorae v2 apply stylesheet recolouring to `decoration.svg` and button SVGs (it uses KSvg), which would soften the fixed-colour limitation for the frame though not for the title text? | Test theme with `ColorScheme-*` classes |
| Is Union installed by default on the target distributions, and how stable is `widgetStyle=Union` on 6.8.4? | Check packages; run System Settings and Dolphin with `QT_QUICK_CONTROLS_STYLE=org.kde.union` and with the hidden widget style |
| Kirigami `cornerRadius` and `iconSizes` values; breeze-icons `index.theme` flags and folder-icon classes | Read kirigami and breeze-icons sources (not in the local checkout) |
| GTK 4/libadwaita appearance under Bezel colours | Run a libadwaita application on the lab install |

## Bezel authoring checklist

Colour scheme (per variant: `BezelDark.colors`, `BezelLight.colors`)

- [ ] File in `color-schemes/`; `[General] ColorScheme` equals the file base name; `Name` set.
- [ ] Groups present: `[Colors:View]`, `[Colors:Window]`, `[Colors:Button]`, `[Colors:Selection]`, `[Colors:Tooltip]`, `[Colors:Complementary]`, `[Colors:Header]`, `[Colors:Header][Inactive]`, `[ColorEffects:Disabled]`, `[ColorEffects:Inactive]`, `[General]`, `[KDE]`, `[WM]`.
- [ ] Each colour group has all twelve keys (1.3).
- [ ] `[KDE] contrast` and `frameContrast` set; `[WM]` six keys equal to the Header colours.
- [ ] No `AccentColor`, no `TintFactor` unless deliberately chosen.
- [ ] Contrast script passes (1.9), also with each preset accent.
- [ ] Applied with `plasma-apply-colorscheme`; kdeglobals inspected; visual pass over QtWidgets, Kirigami, GTK, Plasma popups, lock screen, tooltips, inline messages, disabled controls, inactive window.

Plasma Style (`plasma/desktoptheme/bezel/`)

- [ ] `metadata.json` with `KPlugin.Id` = folder name and `"X-Plasma-API": "5.0"`.
- [ ] `plasmarc` with `[AdaptiveTransparency] enabled=true` (optionally `[Wallpaper] defaultWallpaperTheme`, `[BlurBehindEffect]`, `[ContrastEffect]`).
- [ ] No `colors` file.
- [ ] For each overridden background: plain file and `solid/` twin; optional `translucent/` twin.
- [ ] Each file: complete nine-slice frame, `hint-*-margin` (and insets if the frame is inset), `mask-` frame, `shadow-` pieces with `shadow-hint-*-margin`; panel file also `thick-center` and `thick-hint-*-margin`; optional `floating-` frame.
- [ ] `<style id="current-color-scheme">` present; all fills use `class="ColorScheme-..."` with `currentColor`; no hard-coded theme colours except shadows.
- [ ] Integer coordinates and sizes; px units; no scaled strokes.
- [ ] Checked in `plasmathemeexplorer -t bezel`; tested with panel modes Adaptive/Opaque/Translucent, floating on/off, all four screen edges, blur on/off, light and dark scheme, a custom accent, scales 100 to 200 %.

Window decoration (Breeze)

- [ ] Global Theme `defaults`: `[kwinrc][org.kde.kdecoration2] library=org.kde.breeze`, `theme=Breeze`; button layout in the package's layout defaults file (`contents/layouts/defaults`) if it differs from `MSE` / `HIAX`.
- [ ] Optional installer step writes `breezerc` (`[Windeco] ButtonSize`, `TitleAlignment`; `[Common] ShadowSize`, `ShadowStrength`, `ShadowColor`, `OutlineCloseButton`) and triggers a KWin reconfigure; an uninstall step restores the previous values.
- [ ] Title bar checked active and inactive, maximised, tiled, with and without borders, at fractional scales, with a custom accent.

Application style

- [ ] Global Theme `defaults`: `[kdeglobals][KDE] widgetStyle=Breeze`.
- [ ] Optional `breezerc [Style]` tweaks documented and reversible.
- [ ] GTK theme left on Breeze.

Icons and cursors (only if shipped)

- [ ] `index.theme` with `Inherits=breeze` (or `breeze-dark`), `FollowsColorScheme=true`, directory groups; SVG icons carry the stylesheet element.
- [ ] Cursor theme has both `cursors_scalable/` (with `metadata.json` per cursor) and `cursors/`.
