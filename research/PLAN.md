# Bezel: implementation plan

Status: **built**, version 0.9.0, 2027-01-01. Target: KDE Plasma 6.6 (long-term support) and the current release.

This is the design as it was planned. The next section lists where the built theme differs and why; where the two disagree,
**the "As built" section and the code are right**. How to maintain it: `../CLAUDE.md`.

## As built: what changed from the plan below

The plan was reviewed from three angles (`verification/review-*.md`) and tested on real Plasma sessions. That changed:

| Plan said | Built | Why |
|---|---|---|
| One shared Plasma Style `bezel`, wallpaper named in the Global Theme | `bezel-dark` and `bezel-light`; the wallpaper is named in the style's `plasmarc` and, on running desktops and the lock screen, explicitly by `bezel` | Deleting one theme in System Settings deletes what its `defaults` names, which would break the other. A running shell also caches the theme name, so a default alone shows up only after login |
| PNG wallpapers in many sizes | 8 compositions as SVG, rendered by Plasma at screen size | Sharp at every resolution, small, and the accent can be swapped in place |
| Accents through Plasma's accent setting | Pre-built colour files per accent, copied in | Plasma stores one accent for both variants; no single orange is readable on white and on graphite |
| Installer applies the theme and asks questions | It asks nothing, changes nothing visible and opens the Global Theme page; picking the theme triggers the rest | A piped script cannot ask; and "install, then pick it" is what the owner described |
| Extras applied on every switch | Applied once when Bezel is picked, only where the user has set nothing; never re-asserted | Otherwise each dusk and dawn would overwrite later choices |
| Uninstall restores theme, wallpaper, accent | It restores every key Plasma deletes when a theme is applied, hand-edited colours included | Plasma removes the user's own icon, cursor, style and colour choices on every apply |
| Embedded copy of the colours in each theme | Not shipped | Two copies can drift, and login uses the installed file anyway |
| Four Plasma Style backgrounds | Those plus task buttons, list highlight and popup headers | The review found the original too close to plain Breeze |
| Panel look on existing panels | Only the launcher icon, and only if it is a stock icon | Floating and opacity are already the defaults; resizing other people's panels is not "safe" |
| `contents/defaults` sets the splash of the dark theme in both | Each theme has its own splash | Light and dark start-up screens differ |

Decisions taken for the owner, to be changed if wanted: ids `bezel.dark` and `bezel.light` (permanent once people use
them); GPL-3.0-or-later for code and theme files, CC-BY-SA-4.0 for the artwork; seven accents; panel opt-in; no fonts; no
login screen theme. Open: a look at real Framework panels; distribution packages; the KDE Store.

---

## 1. The short version

Bezel is an unofficial KDE Plasma theme designed for Framework computers. It ships as three things:

1. **Two Global Themes, "Bezel Dark" and "Bezel Light"**, which show up in System Settings like any other theme.
2. **The parts those themes point to**: two colour schemes, one Plasma Style, one wallpaper package, a splash screen, and terminal and editor colours.
3. **One small command, `bezel`**, which installs the parts, applies the settings a Global Theme cannot carry, and undoes all of it on request.

It contains no compiled code, needs no administrator rights, and writes nothing outside the home directory.

---

## 2. Theme or full overhaul? What Plasma actually allows

This was the central research question, and the answer shapes everything else.

**A Plasma 6 Global Theme is a fixed list of appearance settings plus one optional layout script. It is not a container for arbitrary settings.** This was tested on Plasma 6.8.4 (`10-lab-notes.md` section 3) and read in the source (`04-global-theme-internals.md` section 2). A theme that lists animation speed, effect settings or cursor size in its settings file has those lines silently ignored.

So a "full package" cannot be a Global Theme alone. Bezel uses three mechanisms and gives each only the job it does reliably:

| | Mechanism | What it carries | What triggers it | How it is undone |
|---|---|---|---|---|
| **A** | The Global Theme (native Plasma) | Colours, Plasma Style (panel and popup look), icon variant, cursor, window decoration choice, splash screen, the default wallpaper for desktops that have none chosen | Picking Bezel Dark or Bezel Light in System Settings; the dark-mode quick toggle; the day/night schedule | Picking any other Global Theme |
| **B** | Extras (the `bezel` command) | Animation speed and style, window decoration details, the look of existing panels (floating, height, opacity), the desktop wallpaper, the light/dark pairing, the accent colour, Konsole and Kate colours | The installer; afterwards, automatically whenever a Bezel theme is selected (section 4.5) | `bezel extras off`; automatically when a non-Bezel theme is selected; `bezel uninstall`. Every change is recorded first |
| **C** | Layout (opt-in only) | Bezel's own panel arrangement and widgets | `bezel layout apply`, or ticking "Desktop and window layout" when applying the theme | `bezel layout restore`, from a snapshot taken beforehand |

Mechanism C is opt-in because applying a layout in Plasma deletes every existing panel and widget with no backup and no undo (`04` section 3). Plasma itself leaves that box unticked by default.

Two of the owner's specific questions:

- **Animation speed**: yes. It is one setting, it changes live, and it is reversible. It belongs to mechanism B.
- **Latency**: Plasma 6.8 has no latency setting. The old Plasma 5 option is gone and the compositor page was removed in 6.4 (`05` section 2). The honest promise is "quicker, calmer animations", not "lower latency". Refresh rate and adaptive sync are per-display hardware choices that a theme must not touch.
- **Panel placement**: yes, in two forms: a safe one that restyles the panels the user already has (B), and a full Bezel layout (C).

---

## 3. Design principles

Framework states its priorities as "1. Making products great. 2. Making products repairable and upgradeable. 3. Making products open." (`01` section 1). Each maps onto a rule for Bezel.

| Framework principle | Rule for Bezel |
|---|---|
| Great first | Ship fewer parts and polish them. An unthemed part is better than a badly themed one. |
| Repairable, standard tools ("you'll need a screwdriver") | Use Plasma's standard mechanisms. Where Plasma needs an extra step, make it one honest, readable command instead of a hack. |
| Nothing glued shut | Every change is reversible. Uninstalling returns the desktop to how it was. |
| Modular | Parts are separable and useful alone: the colour scheme works without the rest, and so does the wallpaper. |
| Open | Open licences, editable sources for all artwork, a build anyone can reproduce. |
| Neutral chassis, one swappable coloured bezel | Neutral graphite and silver surfaces plus one accent colour. The accent is swappable through Plasma's own accent setting. |
| (Bezel is unofficial) | No Framework logo, wordmark or look-alike anywhere. "Framework" never appears in a theme name or package id. The description says "designed for Framework computers". |

Design constraints that come from the hardware (`02`):

- Fractional scaling is the normal case on Framework panels (about 150 to 200 %). One-pixel hairlines do not survive it. Build on fills, spacing and radii; where a line is unavoidable use at least 2 logical pixels.
- The smallest realistic canvas is 1280x800 logical pixels (Laptop 12 at 150 %). Touch matters: Laptop 12 ships with Fedora KDE from the factory.
- Everything must stay legible with blur switched off.
- Orange `#FF7447` is the only colour value traceable to Framework staff. It fails contrast on white (2.68:1), so the light variant needs a darker derived orange, and text on an orange fill should be black (`01` Design vocabulary).
- Author colours in sRGB. Laptop 16 owners see over-saturated colour until they pick a colour profile; that is a README note, not something Bezel sets.

---

## 4. Architecture

### 4.1 Components

| Component | Name or id | Installed to (under `~/.local/share/`) | In version 1 |
|---|---|---|---|
| Global Theme, dark | `NAMESPACE.bezel.dark` ("Bezel Dark") | `plasma/look-and-feel/NAMESPACE.bezel.dark/` | Yes |
| Global Theme, light | `NAMESPACE.bezel.light` ("Bezel Light") | `plasma/look-and-feel/NAMESPACE.bezel.light/` | Yes |
| Colour schemes | `BezelDark.colors`, `BezelLight.colors` | `color-schemes/` | Yes |
| Plasma Style | `bezel` | `plasma/desktoptheme/bezel/` | Yes |
| Wallpaper package | `Bezel` (with light and dark images) | `wallpapers/Bezel/` | Yes |
| Splash screen | inside each Global Theme | (part of the theme package) | Yes |
| Konsole colours | `BezelDark.colorscheme`, `BezelLight.colorscheme` | `konsole/` | Yes |
| Kate and KWrite colours | `bezel-dark.theme`, `bezel-light.theme` | `org.kde.syntax-highlighting/themes/` | Yes |
| Panel layout | same script in both Global Themes | (part of the theme package) | Yes, opt-in |
| The `bezel` command | `bezel` | `~/.local/bin/bezel`, support files in `bezel/`, records in `~/.local/state/bezel/` | Yes |

`NAMESPACE` is a decision for the owner (section 11). Package ids are permanent: renaming one later orphans every installed copy.

**Kept from stock Plasma on purpose:** the Breeze application style, the Breeze window decoration, Breeze icons, Breeze cursors and the Breeze GTK theme. This is the "Breeze engine, Bezel data" approach that every low-maintenance vendor desktop uses (Valve, TUXEDO, Kubuntu, CachyOS; `08` section B). The reasons:

- The shape of application widgets can only be changed by compiled code or by the Kvantum engine. Both break "easy install", need administrator rights or extra packages, and break on Plasma updates.
- SVG window decorations (Aurorae) ignore the colour scheme and accent, get unwanted borders by default, and have a history of blur at fractional scales (`09` section 4).
- GTK applications only follow the colour scheme while the GTK theme is Breeze (`03` section C).
- Breeze folder icons already follow the accent colour.

Bezel's identity therefore comes from colour, the shape of shell surfaces (panel, popups, tooltips), the wallpaper, the splash and the "feel" settings.

**Not in version 1:** custom window decoration, Kvantum, compiled styles, login screen theme, boot splash, custom icons or cursors, bundled fonts, a Union style, a procedural wallpaper plugin. See section 12.

### 4.2 What each Global Theme sets

Exactly the same settings as stock Breeze sets, so that switching back to Breeze overwrites every one of them. (Settings a theme writes that the next theme does not mention stay behind; tested in `10` section 3.)

```ini
[kdeglobals][KDE]
widgetStyle=Breeze

[kdeglobals][General]
ColorScheme=BezelDark

[kdeglobals][Icons]
Theme=breeze-dark

[plasmarc][Theme]
name=bezel

[Wallpaper]
Image=Bezel

[kcminputrc][Mouse]
cursorTheme=breeze_cursors

[kwinrc][org.kde.kdecoration2]
library=org.kde.breeze
theme=Breeze

[ksplashrc][KSplash]
Theme=NAMESPACE.bezel.dark
```

Bezel Light differs in two lines only: `ColorScheme=BezelLight` and `Theme=breeze`. Keeping the two files otherwise identical means the dusk switch changes colour and nothing else.

Rules:

- No fonts, no border size, no title-bar button layout, no task-switcher key in this file. Each of those would override a personal choice on every apply and stay behind after leaving Bezel.
- Each package also embeds a copy of its colour scheme as `contents/colors`, so the theme still has the right colours and is still recognised as dark or light if someone installs the package without the separate scheme file.
- `metadata.json` must contain `"KPackageStructure": "Plasma/LookAndFeel"` (without it the theme installs but is never listed), an `Id` equal to the directory name, and a `Version` that rises on every release (without a higher version, store updates silently do nothing).
- Every package ships `contents/previews/preview.png` and `fullscreenpreview.jpg`; otherwise System Settings shows Breeze's preview.

### 4.3 The `bezel` command

One POSIX shell script. It uses only tools that come with Plasma (`kwriteconfig6`, `kreadconfig6`, `plasma-apply-lookandfeel`, `plasma-apply-wallpaperimage`, `kpackagetool6`) and a D-Bus command-line tool.

| Command | What it does |
|---|---|
| `bezel install` | Copies all parts into place, registers the light/dark pair, applies the variant that matches the current mode, applies extras (asks first), offers the layout (default no). This is what the one-line installer runs. |
| `bezel apply dark` / `light` | Applies that Global Theme. |
| `bezel extras on` / `off` / `status` | Applies or reverts the extras in section 4.4. |
| `bezel accent NAME` | Swaps the accent colour: `orange`, `lavender`, further named colours, any `#rrggbb`, or `reset`. |
| `bezel layout apply` / `restore` | Snapshots the current panels, then applies Bezel's layout; or restores the snapshot. |
| `bezel follow on` / `off` | Turns "extras follow the selected Global Theme" on or off (section 4.5). |
| `bezel doctor` | Checks Plasma version, session type, that every part is present and every reference resolves, which theme is active, and what is recorded as changed. Prints how to fix what it finds. |
| `bezel update` | Installs the newest release over the old one and re-applies the active theme. |
| `bezel uninstall` | Reverts everything and removes every file, including itself. |

Safety rules for the script:

- It refuses to run as root.
- It never copies, replaces or text-edits a settings file. Every change is one `kwriteconfig6` call on one key.
- Before each change it records the file, group, key, the previous value (or "was not set") and the value it writes. Undo restores the previous value only if the current value is still the one Bezel wrote, so later changes by the user are never clobbered.
- It checks for keys locked by an administrator and skips them with a message.
- `--dry-run` prints everything it would do and changes nothing.
- Running it twice gives the same result as running it once.
- With no graphical Plasma session (SSH, a different desktop) it still installs the files, skips what needs a session, and says how to finish.

### 4.4 Extras: the "feel"

Values are decided in the design phase; the table fixes the mechanism. All are recorded and reversible.

| Extra | Setting | Takes effect | Default in the installer |
|---|---|---|---|
| Animation speed | `kdeglobals` `[KDE] AnimationDurationFactor` | Live | On |
| Window decoration details (shadow size and strength, outline, button size, title alignment) | `breezerc` `[Common]` and `[Windeco]` | After a KWin reload, which the script requests | On |
| Menu and widget-style details | `breezerc` `[Style]` | After a Breeze reload signal | On, if the design uses any |
| Look of the panels the user already has (floating, thickness, opacity mode) | Plasma shell scripting, on existing panels | Live | Asks |
| Desktop wallpaper | `plasma-apply-wallpaperimage` with the Bezel package | Live | On, with an opt-out; the previous wallpaper is recorded |
| Light/dark pairing | `kdeglobals` `[KDE] DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel` | See section 4.6 | On |
| Accent normalisation | see section 4.6 | Live | Asks, only if the user had a custom accent |
| Konsole | colour schemes are installed; switching Konsole's profile is separate | Next Konsole window | Off (opt-in) |
| Kate and KWrite | nothing to apply: they pick the matching theme themselves | Automatic | n/a |
| Animation style (which open/close effect) | `kwinrc` `[Plugins]` | Live on 6.6 and later | Unchanged unless the design calls for it |
| Blur strength | `kwinrc` `[Effect-blur]` | After an effect reload | Unchanged |

**Never touched, by any part of Bezel:** display scale, font choice and font DPI, refresh rate, adaptive sync, colour profile, touchpad and gestures, power settings, keyboard shortcuts, focus behaviour, single or double click, hot corners, virtual desktops, Night Light, lock timing, the login screen, the boot splash. Framework's own Linux guides do not change Plasma's appearance, and Bezel must not fight what they do set (`02` section 7).

### 4.5 Making System Settings the only thing a user needs

The owner's goal: install, pick "Bezel Dark" in System Settings, and everything applies.

Natively that delivers mechanism A only. To close the gap, `bezel follow on` installs a small per-user watcher. Plasma rewrites the file `~/.config/kdedefaults/package` with the theme's id every time a Global Theme is applied. The watcher reacts to that file:

- the new theme is one of Bezel's: apply the extras;
- the new theme is anything else: revert the extras and clear any Bezel leftovers.

The result is that picking Bezel Dark gives the whole look, and picking Breeze is a complete, clean exit. Nothing runs in between; it is a file watch, not a background program. This is the pattern Nobara ships for its own theme (`08` section B).

It is implemented as a systemd user unit, is visible (`systemctl --user status bezel-follow.path`), is removed by the uninstaller, and is skipped with a message on systems without systemd.

Status: the mechanism is confirmed from source; its reliability is being tested in the rig (`verification/A-rig-experiments.md`, item 3). If it proves unreliable it stays off by default and the README says to run `bezel extras on` after picking the theme.

### 4.6 Light and dark, and the accent

**Pairing.** Since Plasma 6.5 the day/night switch uses two stored theme names, which default to Breeze and Breeze Dark. A theme cannot declare its own counterpart. Unless those two names are changed, a user on Bezel Dark who toggles dark mode off lands on Breeze, not Bezel Light. The installer therefore writes both names. Whether automatic switching is on stays the user's choice.

Every switch path (the quick toggle, the schedule, login) applies appearance only, so switching never touches panels.

**One Plasma Style and one wallpaper package for both variants.** The Plasma Style has no colours file of its own, so it follows the active colour scheme and the accent. The wallpaper package holds light images and dark images; Plasma picks by the same lightness rule. Both themes then switch together with no extra logic.

That lightness rule is a hard design constraint: Plasma calls a scheme dark when the grey level of its window background is below 192. Bezel Light's window background must sit clearly above it and Bezel Dark's clearly below, or GTK apps, the wallpaper variant and terminal profiles flip the wrong way.

**Accent: the swappable bezel.** Bezel's orange is built into both colour schemes. Other accents use Plasma's own accent-colour setting, so `bezel accent lavender` and System Settings > Colors > Accent colour are the same thing, and Breeze folder icons follow along for free.

One trap: if the user already had a custom accent before installing, Plasma keeps it and it overrides Bezel's orange. The installer detects that and asks which to keep. The wallpaper declares its accent in its metadata so that "accent from wallpaper" also yields the Bezel accent.

### 4.7 Panels and layout

Two offers, clearly separated.

**Panel look (safe, part of extras).** Restyles the panels the user already has: floating on, a thickness of 40 logical pixels, adaptive opacity. Nothing is added or removed. Previous values are recorded and restored by `bezel extras off`. (40 is a whole number of device pixels at every common Framework scale factor; Plasma's default 44 is not at 160 %.)

**Bezel layout (opt-in, destructive by nature).** One layout script, identical in both themes, built from Plasma's own default-panel code so it sizes itself from the screen:

- stock widgets only, so nothing can be missing;
- sizes computed from Plasma's grid unit and the screen geometry, checked at 1280x800, 1504x1003, 1440x960, ultrawide and portrait;
- a cap on panel length on ultrawide screens;
- battery and touch-related widgets only where the hardware has them.

`bezel layout apply` first saves the current panels (a copy of the two layout files plus Plasma's own layout dump), then applies. `bezel layout restore` puts them back. The README warns plainly that ticking "Desktop and window layout" in System Settings replaces existing panels without a backup.

The layout's actual design (one bottom panel, or a top bar plus a dock, and which widgets) is a design-phase decision.

### 4.8 Wallpapers that fit any screen

How Plasma chooses: among the files in a wallpaper package it picks the one with the nearest aspect ratio, then the nearest width, and penalises files narrower than the screen. It then scales to cover and crops the centre. File names must be `WIDTHxHEIGHT.png`.

The plan:

- **One package named `Bezel`**, PNG, with an `images/` set and an identical `images_dark/` set. Both Global Themes name it as their default wallpaper.
- **A size matrix** that is pixel-exact on Framework panels (2256x1504, 2880x1920, 1920x1200, 2560x1600) and covers 16:9, 21:9, 32:9, 4:3 and portrait by the nearest-ratio rule, with no upscaling on any common screen. The exact list is being settled by running Plasma's real selection code (`verification/A-rig-experiments.md`, item 6); the two research files proposed six and twelve sizes.
- **Rules the selection code forces:** never ship a small file beside a large one of the same ratio (a tie can pick the small one); keep the light and dark sets identical in sizes.
- **All sizes rendered from one vector source** by a script, so a new size is one line.
- **Composition rules for the artwork:** the focal motif stays inside the central 75 % of width and height so it survives every crop from 32:9 to 9:16; the top third stays calm for desktop icons; no text; no logos; flat fields and hard edges, which compress to almost nothing (about 1 MB for the whole matrix) and cannot band. Any broad gradient is dithered in the build because the pipeline is 8-bit.
- **PNG only.** AVIF, JPEG XL and WebP are treated as animations by Plasma's wallpaper code and take a slower path.

Why not a single SVG: Plasma does rasterise an SVG inside a wallpaper package at native screen size, but one SVG is one fixed composition that can only be centre-cropped, and Qt's SVG renderer lacks clipping paths, blend modes and dithering. It stays an experiment (section 12).

Consistency elsewhere: the lock screen shows the theme's default wallpaper when the user has not chosen one, so it follows Bezel for free. The login screen is out of scope for version 1.

One known hazard: if a user deletes one Bezel theme from System Settings and chooses to remove its dependencies, Plasma also deletes the shared colour-scheme file, Plasma Style and wallpaper that the other Bezel theme needs. `bezel doctor` detects and repairs this, and the README says to use `bezel uninstall` instead.

---

## 5. The experience: install, update, uninstall

### Install

The top of the README, before anything else, is one preview image and one command:

```bash
curl -fsSL https://raw.githubusercontent.com/OWNER/kde-bezel/main/install.sh | bash
```

Directly below it, collapsed: the inspect-first form (download, read, run), `git clone` plus `./install.sh`, and release archives with checksums for people who will not run a script. Whether the pipe-to-shell form is the headline is a decision for the owner (section 11).

What the installer does, in order:

1. Checks: not root, Plasma version, session type. Anything unsupported is explained, not guessed around.
2. Copies every part into `~/.local/share/`. No network access after the download.
3. Records the currently active Global Theme, wallpaper and accent, so uninstall can return to them.
4. Registers Bezel Light and Bezel Dark as the light/dark pair.
5. Applies the variant matching the current mode (`plasma-apply-lookandfeel`, appearance only).
6. Asks "Apply Bezel's extras (animation speed, panel look, wallpaper)?" and applies them.
7. Asks "Keep extras in step with the theme you pick in System Settings?" and turns on follow mode.
8. Mentions the optional layout and prints the uninstall command.

Every question has a flag (`--yes`, `--no-extras`, `--no-wallpaper`, `--no-follow`, `--dark`, `--light`) so the install can run unattended.

Afterwards "Bezel Dark" and "Bezel Light" are in System Settings > Colors & Themes > Global Theme, and the parts are listed individually under Colors, Plasma Style and Wallpaper.

### Update

`bezel update` fetches the newest release, replaces the files, re-applies the active theme (Plasma only refreshes a theme's stored settings when it is applied again), and re-applies enabled extras. Changes between versions that need a one-off adjustment are handled by numbered run-once steps inside the script.

### Uninstall

`bezel uninstall`, in this order: revert extras; restore the recorded wallpaper and panel look; switch back to the Global Theme that was active before Bezel; remove any Bezel values left in Plasma's per-user defaults layer; delete the files; remove follow mode; delete itself. None of the community themes studied restore settings on uninstall, and two of the most popular have no uninstall at all (`08` Synthesis). Doing this properly is a real differentiator.

### What the README must be honest about

A short table of what follows Bezel fully (Qt and KDE applications, the Plasma shell, title bars, GTK 3 and 4 applications through Breeze's colour export), what follows only light/dark and accent (libadwaita applications), and what is not themed (login screen, boot splash, browsers, Flatpak GTK applications without an optional override). The README skeleton is in `06` section 8.

---

## 6. Repository layout and build

```
kde-bezel/
  README.md  LICENSE  CHANGELOG.md  VERSION
  install.sh              the one-line entry point: fetches a release, verifies it, runs bezel install
  bin/bezel               the command
  tokens/                 the single source of truth: palette (dark, light, accents), radii, spacing
  src/
    colors/               templates for the two colour schemes
    plasma-style/         SVG sources for the Plasma Style
    look-and-feel/        templates for the two Global Themes, the layout script, the splash
    wallpapers/           the vector master and the size matrix
    konsole/  kate/       templates
  build/                  generators, wallpaper renderer, lint and contrast checks
  dist/                   generated, ready-to-install output (committed, so a clone installs without build tools)
  tests/                  the test rig, adapted from research/lab
  packaging/              AUR, Fedora, Nix recipes (later)
  research/               this folder
```

- **Design tokens drive everything.** Each colour is defined once in `tokens/` and generated into the colour schemes, the Konsole schemes, the Kate themes, the splash and the wallpaper. Light, dark and accent variants can then never drift apart, and a later Union style can be generated from the same source.
- **Generated output is committed** and CI fails if it is stale. A `git clone` must be installable on a machine with no build tools.
- **Checks that run on every change:** each `metadata.json` is valid and carries the current version; every name referenced in a theme's settings exists in the repository; both colour schemes are complete; contrast is at least 4.5:1 for every text pair, including with each accent preset; every overridden Plasma Style background has its `solid/` twin and the recolouring stylesheet; the wallpaper matrix still selects the expected file for a list of screens.
- The empty folders from the first scaffold (`color-schemes/`, `plasma/`, `aurorae/`, `wallpapers/`) are replaced by this layout. `aurorae/` is dropped.

Plasma Style specifics the build must respect (`09` section 2): ship only the files that differ from Breeze (panel background, dialog background, tooltip, widget background) and inherit the rest; ship a `solid/` twin of each; include a `plasmarc` that enables adaptive transparency; recolour through the colour-scheme stylesheet classes so one file serves light and dark; integer coordinates; never minify these SVGs, only gzip them.

---

## 7. Compatibility and versioning

**Plasma's own versioning.** Three feature releases a year (February, June, October), each followed by bug-fix releases. Plasma 6.8 is current; 6.9 is due in February 2027. Theme formats have been stable across Plasma 6; what changed was behaviour around them (`06` section 2).

**Minimum supported: Plasma 6.6.** It is the version on the long-lived distributions (Kubuntu 26.04 LTS, openSUSE Leap 16.1), it has the light/dark pairing (since 6.5) and live effect switching (since 6.6), and the settings Bezel's extras use are the same from 6.6 to 6.8. Debian 13 (6.3) and SteamOS (6.4) fall outside. Plasma 5 is out of scope.

**Session.** Wayland. Plasma 6.8 has no X11 session at all; on 6.6 and 6.7 an X11 session is best-effort.

**Reference platform.** Fedora KDE on Framework hardware: it is what Framework officially supports for Plasma and what ships pre-loaded on Laptop 12. Also tested: an Arch-type system, Kubuntu 26.04, and an image-based system (Bazzite or Kinoite), where the whole user-level install works because it never touches `/usr`.

**Bezel's own versions.** Semantic versioning, one `VERSION` file that every `metadata.json` carries, a changelog, a tag and a release archive with checksums per version, and a compatibility table in the README ("Bezel 1.x: Plasma 6.6 to 6.8").

**Each Plasma release:** run the rig against the beta (6.9 Beta 1 is due 2027-01-19), re-check the overridden Plasma Style files against Breeze, and watch Union.

---

## 8. Testing

**Tier 1: automated, no graphics hardware needed.** The research lab already built a disposable Plasma 6.8.4 system and ran all of this in it (`10-lab-notes.md` section 10, scripts in `lab/`):

- package lint and the install, upgrade, remove cycle in a fresh home directory;
- applying each theme and comparing the resulting settings against a known-good file, which catches a setting that stopped being honoured after a Plasma update;
- running the layout script in a headless session at Framework resolutions and scale factors and reading the panels back;
- the wallpaper selection check;
- installer idempotency, and uninstall returning to the starting snapshot;
- screenshots of the System Settings pages, which catch a missing preview or a "scheme not installed" warning.

A second image with Plasma 6.6 covers the minimum version.

**Tier 2: visual, needs a real compositor.** The research machine could not draw a full desktop (no graphics device), so nothing visual has been verified yet: decorations, blur, the floating panel, the splash, wallpaper crops, fractional-scale sharpness. This needs a real Plasma session. The practical bench is the owner's Framework laptop:

- a checklist at the reference configurations: 2880x1920 at 200 %, 2256x1504 at 160 %, 1920x1200 at 150 % in touch mode, 2560x1600 at 150 %, and one external monitor at 100 %;
- a screenshot script (`spectacle`) that produces the README images and the theme previews;
- `bezel doctor --report` to collect version and settings information for bug reports.

Whether hosted CI can do Tier 2 is being checked (`verification/C-external-facts.md`, item 5).

---

## 9. Milestones

Each milestone ends with something installable and a short list of things that must be true.

| | Milestone | Delivers | Done when |
|---|---|---|---|
| 0 | Decisions and design brief | Answers to section 11; a one-page visual brief (palette direction, panel concept, wallpaper concept, the Bezel mark) | The owner has signed off the brief |
| 1 | Walking skeleton | Repository layout; tokens and generators; two Global Themes that install, list and apply using placeholder colours; `bezel install`, `apply`, `uninstall`; Tier 1 rig in CI | A fresh user can install, pick Bezel Dark in System Settings, and uninstall back to the exact starting state |
| 2 | Colour system | Final palette; both colour schemes; accent presets; Konsole and Kate colours from the same tokens; contrast checks | All checks pass; dark/light detection correct; reviewed on real hardware |
| 3 | Shell shape | The Plasma Style (panel, popups, tooltips, widget backgrounds and their solid twins) | Correct in all three panel opacity modes, with blur off, at 100 to 200 % |
| 4 | Wallpaper and splash | Vector master, render pipeline, size matrix, light and dark sets; the splash screen; the Bezel mark | Selection check passes; crops reviewed on 3:2, 16:10, 16:9, ultrawide, portrait |
| 5 | Extras and follow mode | The recorded-change machinery; all extras; light/dark pairing; accent command; panel look; `doctor` | Every extra reverts exactly; follow mode behaves across System Settings, the quick toggle and the schedule |
| 6 | Layout | The layout script, snapshot and restore | Correct at every reference configuration; restore is exact |
| 7 | Release 1.0 | README with screenshots, previews, changelog, release archives; AUR and Fedora packages; announcement | Clean install verified on Fedora KDE, Kubuntu 26.04, an Arch-type system and an image-based system |
| 8 | KDE Store (after 1.0) | Store listings for the data-only parts | Installs from "Get New Global Themes" without a half-install |

Milestones 2, 3 and 4 are the creative work (colour, vector art) and can overlap. Milestone 1 comes first so that every later piece lands in something that already installs, applies and uninstalls.

---

## 10. Risks

| Risk | Effect | Mitigation |
|---|---|---|
| Nothing visual has been verified yet | Design choices that look wrong on a real panel | Tier 2 on the owner's laptop from milestone 2 on; do not finalise shapes on paper |
| A Plasma update changes which settings a Global Theme applies | A part silently stops applying | The known-good settings comparison in Tier 1; run against each beta |
| Overridden Plasma Style files fall behind Breeze | A new shell element renders wrongly | Override only four backgrounds; re-check each release |
| Follow mode misfires | Extras applied or reverted at the wrong moment | Rig test before enabling by default; it only ever applies or reverts recorded, reversible changes |
| A user deletes one Bezel theme in System Settings | Shared files vanish, the other variant breaks | `bezel doctor` repairs; README points to `bezel uninstall` |
| An existing custom accent hides Bezel's orange | "It does not look like the screenshots" | Installer detects and asks |
| Pipe-to-shell install is distrusted | Fewer installs, or bad press | Inspect-first form, checksums, a short readable script, distribution packages |
| Framework objects to the project | Rename or takedown | No logo, no name in ids, clear disclaimer; staff have said "designed for Framework Laptop" wording is fine (`01` section 6) |
| Store dependency installs fail midway | Half-installed theme | Store listing comes last and does not rely on dependencies for anything required |
| Orange accent clashes with warning colours | Ambiguous status colours | Palette rule: semantic colours must stay distinguishable from the accent |
| Union replaces Breeze as the default style | Bezel's "keep Breeze" assumption ages | Tokens in one place so a Union style can be generated; re-evaluate each release |

---

## 11. Decisions for the owner

These block milestone 0 or 1. A recommendation is given for each.

1. **Package namespace** for the two Global Theme ids. Ids are permanent. Recommended: a reverse-domain form tied to where the project lives, ending in `.bezel.dark` and `.bezel.light`.
2. **Licence.** Recommended: GPL-3.0-or-later for the packages and scripts, CC-BY-SA-4.0 for standalone artwork, CC0 for trivial configuration. Decide before any Breeze file is adapted, because Breeze's licences carry over to adaptations.
3. **Headline install command.** The one-line pipe-to-shell form is the easiest; the two-step inspect-first form is the most trustworthy. Recommended: lead with the one-liner, with the other forms directly beneath.
4. **Are extras and follow mode on by default?** Recommended: the installer asks, with "yes" as the default answer, since "pick the theme and everything applies" is the stated goal. The layout always stays opt-in.
5. **Default accent and the named alternatives.** Recommended: orange by default, lavender as the second, further names taken from Framework's bezel colours once values are chosen by eye.
6. **The panel concept** for the optional layout: one floating bottom panel, or a top bar plus a dock.
7. **Fonts.** Recommended: keep the distribution's default font; offer nothing in version 1.
8. **Login screen.** Recommended: out of version 1; document Plasma's own "apply Plasma settings" button for the login screen.
9. **A "Prism-like" variant** (the lavender, sharp-cornered look from Framework's 13 Pro photos, which forum users asked for on KDE). Recommended: after 1.0, with credit to its author.
10. **Minimum Plasma version.** Recommended: 6.6.

---

## 12. Later, not now

- Login screen: a background and settings sync for SDDM and for Plasma Login Manager, as one optional administrator step.
- A small icon theme that inherits Breeze and adds the Bezel mark as a launcher icon.
- Distribution packages beyond AUR and Fedora; a NixOS module snippet.
- A Union style generated from the tokens, once Union stops being labelled "in development".
- A vector (SVG) wallpaper variant, and a procedural wallpaper that follows the accent colour live.
- A touch-friendly layout variant for Laptop 12.
- Per-model defaults chosen by reading the hardware model, never used to refuse installation.
- Boot splash: leave alone. The stock one keeps the firmware logo, which already suits the hardware.

---

## Where to look things up

| Question | File |
|---|---|
| What Framework stands for, brand colours, what may be used | `01-framework-brand-and-design.md` |
| Every Framework display, scaling, touch, colour gamut | `02-framework-hardware-targets.md` |
| Every themable layer of Plasma and how they interact | `03-plasma-theming-layers.md` |
| Exactly what a Global Theme can set; layout scripting | `04-global-theme-internals.md` |
| Every non-theme setting, its key, and how to change and undo it | `05-beyond-theming-configuration.md` |
| Plasma versions, distributions, install methods, the KDE Store, licences | `06-distribution-install-versioning.md` |
| Wallpaper format, selection rules, render pipeline | `07-wallpapers-and-assets.md` |
| How other themes and vendor desktops do it | `08-prior-art.md` |
| File formats for colour schemes, Plasma Style, decorations | `09-style-colors-decorations.md` |
| What was actually tested, and the reusable test rig | `10-lab-notes.md`, `lab/` |
| Second-pass checks | `verification/` |
