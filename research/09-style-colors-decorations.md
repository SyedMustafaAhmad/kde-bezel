# Bezel authoring specifications: colour scheme, Plasma Style, window decoration, application style

Verified against: Plasma 6.8 (source branch Plasma/6.8; KDE Frameworks master, 6.33 level) · Researched: 2027-01-01

Paths such as `breeze/colors/BreezeDark.colors:12` are relative to the local KDE source checkout (SRC). Evidence tags: [source] read in current source; [docs] official documentation; [tested] executed here; [community] third party; [unverified] memory or a single weak source.

> DRAFT IN PROGRESS: sections 1 and 4 are complete; the others are being filled in.

## Key takeaways for Bezel

(written last; see Recommendations)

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
| `[Colors:Header][Inactive]` | The same surfaces in inactive windows | Nested KConfig group; only Header ships one in Breeze. If absent, the active Header colours are used (kcolorscheme.cpp:345-352 [source]) |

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
7. `[Colors:Header][Inactive]` is rewritten from `[Colors:Window]` unless tinting is on (lines 247-266, comment cites bug 516396). Consequence: a hand-tuned inactive Header group in the scheme file does not survive application; the inactive title bar always gets the Window colours.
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

(being written)

## 3. Does Bezel need its own Plasma Style?

(being written)

## 4. Window decorations

(being written)

## 5. Application style

(being written)

## 6. Icons and cursors

(being written)

## 7. KDE HIG and Breeze design metrics

(being written)

## Recommendations for Bezel

(being written)

## Open questions and things to test

(being written)

## Bezel authoring checklist

(being written)
