# Framework: brand, principles and design language (for the Bezel theme)

Verified against: Plasma 6.8.4 · Researched: 2027-01-01

Scope: what Framework Computer Inc stands for, what its products and marketing look like, what the community has already made, and what an unofficial theme may and may not borrow. Display specifications are in `02-framework-hardware-targets.md`; wallpaper engineering is in `07-wallpapers-and-assets.md`; teardown of other themes is in `08-prior-art.md`.

Evidence tags: [source] read in a repository or file; [docs] official Framework or KDE documentation or announcement; [tested] measured here; [community] forum, press, blog or other third party; [unverified] memory or a single weak source.

Access note: frame.work refuses automated clients, and that was respected. Framework's own words below come from (a) the community forum, where Framework staff mirror every blog post in full, (b) knowledgebase.frame.work, (c) the FrameworkComputer GitHub organisation, and (d) search-engine result text for frame.work pages. Anything that could only be seen on frame.work itself (exact CSS, the wallpaper files, the logo artwork) is marked as not directly verified.

## Key takeaways for Bezel

1. **Framework now ships KDE Plasma itself.** The second-generation Framework Laptop 12 (Intel Core Series 3, announced 2026-08-18, first batch October 2026) is sold pre-built with "Fedora 44 KDE Plasma Desktop pre-loaded", and KDE e.V.'s president called it "the first Framework device to ship with KDE and Plasma software". Fedora KDE is the one non-default desktop Framework officially supports ("we officially support the KDE Plasma desktop environment as we actively test against it"). Fedora KDE on Framework hardware is therefore Bezel's reference platform. [docs]
2. **Framework is a KDE Patron since 2026-03-27.** Founder quote: "KDE is extremely popular in the Framework community". A Plasma theme for Framework hardware has an obvious audience and no official counterpart. [docs]
3. **There is no official Framework Plasma theme, and people asked for one.** The desktop shown in the Laptop 13 Pro launch photos is `gnome-prism`, a GNOME-only theme (MIT) written by a Framework employee as a personal project. Two forum threads asked how to get that look on KDE; neither produced a KDE answer. The only Framework items on the KDE Store are a 2021 splash screen, a 2024 wallpaper that uses the gear logo (id 2149021, 4 downloads) and a 2026 fan, power and battery control applet. [community][tested]
4. **Stated naming rule from Framework staff:** "please do not use Framework as the 'product name' but using is as an identifier ( such as "Framework compatible" or "designed for Framework Laptop") should be fine." The name "Bezel" with a descriptor such as "an unofficial Plasma theme designed for Framework computers" fits that rule exactly. [community, staff statement]
5. **The logo is a registered trademark and should not ship in Bezel.** The founder's only on-record permission is narrow: "personal use or non-commercial sharing with friends". A theme published on the KDE Store is public distribution, not sharing with friends. Use an original mark. Framework's CC BY 4.0 hardware licences explicitly exclude trademark rights. [community][source]
6. **No public brand guideline, media kit or trademark policy was found.** Absence of a published policy is legal uncertainty, not permission. The practical evidence is five years of tolerated fan art that uses the gear logo (splash screens, Plymouth themes, wallpapers, 3D models), none of it endorsed. [community]
7. **"Bezel" is a native Framework word.** The display bezel is the magnetically attached, user-swappable coloured frame around the screen ("easily replaced in under 5 seconds"). The strongest concept available to the theme is therefore: neutral chassis (window and panel surfaces) plus one swappable accent (the bezel colour). This maps directly onto Plasma's colour scheme plus accent colour mechanism. [community]
8. **Colour vocabulary is small and consistent:** near-black, aluminium silver, graphite, white, and one accent at a time: Framework orange first, lavender second. The only hex value that traces to Framework staff is the orange bezel: `#FF7447`. The employee-made Prism theme uses the same orange plus lavender `#BDA7F0`, black `#000000` and surface `#191919`. Everything else is approximate. [community][source]
9. **Orange is used sparingly by Framework.** The website is reported as a black canvas, white text, and orange only on primary actions. Bezel should treat orange as a signal colour (focus, selection, primary action), never as a surface colour. [community, third-party capture]
10. **Framework's own priority order is "1. Making products great. 2. Making products repairable and upgradeable. 3. Making products open."** For a theme: polish and usability first, reversibility and modularity second, openness third. A theme that is ideologically pure but rough would contradict the brand it references. [docs]
11. **Framework's signature trade-off is "you'll need a screwdriver":** standard tools rather than tool-less magic, in exchange for a competitive product. Theme equivalent: use Plasma's standard mechanisms (Global Theme, colour scheme, KPackage, documented config keys) and be honest where one extra documented step is needed, instead of fragile hacks that pretend to be seamless.
12. **Recurring community motifs:** the gear, exploded views and schematics, photographs or vector drawings of "what is behind the screen", dark backgrounds, light/dark pairs, 3:2 aspect ratio. These are the visual expectations of the audience; Bezel can meet them with original artwork (exploded geometry, fastener and module grids, translucent layers) without the logo. [community]
13. **Official wallpapers exist since 2026-04-23 (frame.work/wallpapers) but carry no visible licence.** Do not bundle them. Framework staff pointed users to those wallpapers as the closest thing to official colour values for the Laptop 12 colourways. [community]
14. **Typography:** the website is reported to use Graphik (Commercial Type, proprietary). Do not bundle or imitate it by name. Open choices: keep the distribution's default UI font, or offer Inter (OFL) as an optional extra; DM Mono (OFL) is what Prism uses for its monospace-everywhere look. [community][source]
15. **Target users run many distributions, and rolling ones lead.** In Framework's own 2026 forum polls (888 votes over five products, closed 2027-01-01) CachyOS (119 votes), Fedora Workstation (105), Arch (103), Fedora KDE Plasma (93), NixOS (83) and Ubuntu (80) lead; Bazzite is first on the Framework Desktop. Bezel's installer and instructions must not assume one package manager, must work on image-based systems (Bazzite, Aurora, Bluefin-family) and on NixOS-style read-only layouts as far as a per-user install allows, and must track current Plasma because CachyOS and Arch users are on the newest release. [tested: poll data read from the forum JSON]
16. **Precedent to avoid:** the existing KDE splash screen shipped with a squashed logo on non-16:9 screens, describes its animation as "'stolen' from the frame.work forum", and declares an Apache licence over a GPL-2+ QML file. Bezel should be clean on aspect ratio, provenance and licensing from day one. [source]

## 1. Mission and principles

### 1.1 In Framework's own words

| Principle | Quote | Source | Tag |
|---|---|---|---|
| Mission | "Framework's mission is to end the disposability of consumer electronics." | Founding manifesto (2019), republished in "Five years of Framework", 2025-01-09, https://community.frame.work/raw/63010 | [docs] |
| Diagnosis | Products "are designed as disposable: sealed boxes that can't be easily or inexpensively repaired and can't be upgraded at all." | same | [docs] |
| Durable goods | "Consumer electronics can and should instead be made as durable goods like bicycles and automobiles are, with the expectation of long usage lifetimes and designed-in serviceability." | same | [docs] |
| Mindset | Success "is tied to a mindset shift in consumers from electronics being disposable and immutable to being durable and mutable." | same | [docs] |
| Priority order | "1. Making products great. 2. Making products repairable and upgradeable. 3. Making products open." and "utility, usability, and consumer desire taking precedence over repairability and openness" | same | [docs] |
| Pragmatic modularity | "We're taking a different trade-off: that you'll need a screwdriver. By constraining repairs to use easily found, standard tools rather than being toolless, we can design products to still have competitive form factors." | same | [docs] |
| Sensible boundaries | "we will constrain that to sensible boundaries ... ensuring high wear and high obsolescence parts are separated and easy to access. We'll also split modules off where standard physical interfaces exists." | same | [docs] |
| Only what you need | "We can offer users products containing only the parts they need." | same | [docs] |
| Open specifications | "Great products ... that we release with open specifications to foster ecosystems around." | same | [docs] |
| Ownership | "it's still a Framework Laptop, meaning it's repairable, upgradeable, customizable, and entirely yours to do what you want with." | Next Gen event post, 2026-04-21, https://community.frame.work/raw/81954 | [docs] |
| Rights | "refined, robust, and high performance, that still respect your rights through repairability, upgradeability, and the power to choose the software you want to run on them." | same | [docs] |
| Listening | "Each one of the updates is in response to the asks you've made of us over the years." | same | [docs] |
| Respect | "We're here to remake consumer electronics to respect people and the planet. Unlike most products, ours are open for you to repair, customize, upgrade, and own at the deepest level." | About page, as quoted in search-result text for frame.work/about | [docs, via search text] |
| Slogan seen on site | "Fix Consumer Electronics" (page title fragment); "Consumer electronics is broken." | search-result text for frame.work/about | [docs, via search text] |
| Hardware openness | "External 3D CAD of the system and main modules to enable development of 3D-printed replacement parts, skins, cases, and other accessories. We're excited to see what you do with it!" | https://raw.githubusercontent.com/FrameworkComputer/Framework-Laptop-13/main/README.md | [source] |
| Remix licence | "Since these are open source, you are free to modify, remix, and redistribute them however you'd like to." (about the printable mainboard cases) | same | [source] |
| Expansion Cards | "lets you choose exactly the ports you want and which side you want them on ... We're releasing CAD to make it easy for you to develop your own Expansion Cards." | https://raw.githubusercontent.com/FrameworkComputer/ExpansionCards/main/README.md | [source] |
| Linux | "we've designed for excellent support from the start. That means component selection for Linux compatibility, support for firmware updates through LVFS, and contributing patches upstream where needed." | Laptop 13 Pro post, https://community.frame.work/raw/81951 | [docs] |
| Sustainability in materials | Translucent Smoke Gray bezel resin "is actually 98% post-consumer-recycled material" | Laptop 16 post, https://community.frame.work/raw/81952 | [docs] |

What Framework actually publishes as open material (checked 2027-01-01) [source]:

| Repository (github.com/FrameworkComputer/...) | Content | Licence |
|---|---|---|
| ExpansionCards | Reference designs and CAD for Expansion Cards | CC BY 4.0 |
| Framework-Laptop-13 | Mainboard, battery, display, webcam, touchpad documentation; external CAD for Laptop 13 "Classic" and Laptop 13 Pro | CC BY 4.0 |
| Framework-Laptop-16, InputModules | Mainboard docs, Input Module mechanical and electrical spec (three module widths: 283.16 mm, 67.85 mm, 33.825 mm) | CC BY 4.0 |
| Framework-Laptop-12 | Mainboard, input cover, display docs | CC BY 4.0 |
| Framework-Desktop | Mini-ITX mainboard docs, CAD for handles, top covers and front tiles | CC BY 4.0 |
| EmbeddedController | EC firmware (Chromium EC derived) | BSD 3-Clause |
| inputmodule-rs | LED Matrix and other module firmware and tools | MIT |
| qmk_firmware | Keyboard firmware | GPL-2.0 |
| framework-system | System utility library and tool | BSD 3-Clause |
| linux-docs | Linux guides | GPL-3.0 |

The CC BY 4.0 legal code in those repositories states: "Patent and trademark rights are not licensed under this Public License." (ExpansionCards LICENSE, section 2(b)(2)). Open CAD does not make the name or logo free to use. [source]

### 1.2 What the principles imply for a desktop theme

| Framework principle | Hardware expression | Theme equivalent for Bezel |
|---|---|---|
| Great first, then repairable, then open | Competitive laptop before ideology | Visual polish and legibility come before the number of things themed. Anything that cannot be themed well is left at the Breeze default rather than themed badly. |
| Modular, with standard interfaces | Expansion Cards, Input Modules, swappable bezel, mainboard as a module | The package is built from separately installable, separately selectable parts (colour schemes, Plasma Style, window decoration, wallpapers, splash, SDDM or login theme, layout). The Global Theme is the assembly, not a monolith. A user can keep only the colours, or only the wallpapers. |
| "You'll need a screwdriver" | Captive Torx screws, screwdriver in the box, no glue | Use Plasma's own mechanisms and say plainly when a second step is needed (for example the login screen, which needs privileges). Ship the "screwdriver": one documented command or script, readable, no obfuscation. |
| Nothing sealed; repair | Every part replaceable, guides for every repair | Every change the theme makes is reversible. Uninstall restores the previous state; the installer records what it changed. No edits outside documented config files. |
| Upgradeable across generations | New mainboards fit old chassis; 13 Pro parts retrofit into the 13 | Version compatibility is a feature: state the supported Plasma range, keep older releases installable, never break a user's setup on update. See `06-distribution-install-versioning.md`. |
| Only the parts you need | DIY Edition, bring your own memory, storage, OS, charger | Opt-in extras (fonts, cursor, icon tweaks, layout changes, animation speed). The default install should not force a panel layout or font on people who only wanted colours. |
| Ownership, "entirely yours" | Unlocked firmware choices, software choice | Respect existing user settings. Ask before overwriting panel layouts. Provide accent variants and make user accent override work. |
| Open specifications | CAD and pinouts on GitHub under CC BY | Sources (SVG masters, palette file, build script) are in the repository under clear licences; the palette is documented as tokens so others can port it. |
| Transparent, plain communication | Long, detailed blog posts that explain trade-offs and delays | README starts with install instructions, states what is changed, what is not, and known limits. No "magic". Honest screenshots. |
| Visible structure | Translucent bezels and keyboards, exploded-view marketing, QR codes on parts | Visible but quiet structure in the UI: thin outlines, clear separators, honest geometry; artwork based on exploded and layered views. |
| Sustainability, longevity | Recycled aluminium and plastics, long parts availability | Low-distraction, battery-friendly defaults: a true dark variant, no heavy blur or animated wallpaper by default, assets sized sensibly. |
| Listening to users | Products shaped by surveys and forum asks | The two forum threads asking for the 13 Pro look on KDE are the brief; publish where Framework users are (forum, KDE Store). |

## 2. Visual identity

### 2.1 Logo

- **The mark** is a gear with a circular centre hole: six broad, rounded teeth separated by six shallow concave notches, so the outline reads as a softened hexagon rather than a classic cog. Notches sit at 12 and 6 o'clock and at the four diagonals; teeth sit at 3 and 9 o'clock and at the four other positions. Described from the community splash-screen rendering of the logo (preview image inside https://codeload.github.com/NL-TCH/Frame.Work_SplashScreen-KDE/tar.gz/refs/heads/main, `FrameWorkx100/contents/previews/splash.png`). [tested: viewed and measured]
- Measured on that rendering: overall width to height about 1.05 to 1; hole diameter about 0.60 of the overall width. These are measurements of a fan-made raster, not of official artwork. [tested]
- A forum member who vectorised the logo observed: "It is symmetrical along the horizontal and vertical axes, but not along the 'teeth' of the framework gear. The circle is a perfect circle". So the mark has two mirror axes and is not exactly six-fold rotationally symmetric. https://community.frame.work/raw/6626 (post 27) [community]
- The same gear appears on the keyboard as the "Framework button" (F12 on Laptop 13 and 16), which opens the Framework website; "The teeth of the gear are rotated like the Framework logo." https://community.frame.work/raw/53738 [community]
- **The wordmark** is the word "framework" set in a sans-serif next to or under the gear. Case, weight and typeface were not verified from official artwork; one third-party brand write-up says the wordmark typeface is undocumented. [unverified]
- Official vector artwork exists on the website (a forum user located `logo-....svg` in the site's assets in 2021: https://community.frame.work/raw/2360, post 7) but no public logo download page or usage guideline was found.
- A third-party brand blog describes the mark as "interlocking right-angle forms making a square"; this contradicts every rendering seen here and that page should not be relied on. https://madegooddesigns.com/framework-brand-guidelines/ [community, unreliable]

### 2.2 Brand colours

No official palette is published (two independent third-party write-ups say the same, and the forum answer to "what is the hex code" was an ad-hoc staff reply). The table lists every value found and how it was obtained.

| Role | Value | How obtained | Confidence |
|---|---|---|---|
| Framework orange (orange bezel, Laptop 16) | `#FF7447` | Stated by Framework staff member "Destroya" on the official Discord, relayed by the asker: "the colour is ff7447". https://community.frame.work/raw/67218 (post 6, 2025-04-25) | [community] relayed staff statement; best available |
| Orange, as used in a Framework employee's theme | `#FF7447` | `gnome-prism` README "Highlight: `#FF7447` (orange)"; 14 occurrences in its theme CSS | [source] |
| Orange, website call-to-action | `#F66331` | Third-party automated capture of frame.work ("action" token). https://withfudge.com/share/frame.work-design | [community] single source; may be a sampling artefact or a genuinely different web orange |
| Website canvas | `#000000` | same capture | [community] |
| Website surface / elevated surface | `#1F1F1F`, `#2A2422` (warm dark) | same capture | [community] |
| Website text | `#FFFFFF`, secondary `#F2F2F2` | same capture | [community] |
| Lavender (Prism accent and stroke) | `#BDA7F0` | `gnome-prism` README and CSS (78 occurrences) | [source]; a theme token, not a hardware measurement |
| Lavender (hardware) | no hex; "Polymaker's Periwinkle PLA filament is close to our Lavender" | Founder reply, https://community.frame.work/raw/62456 | [community, staff] |
| Lavender (guess) | `#B7A6E0` | Third-party blog, self-described approximation | [unverified] |
| Prism surface | `#191919` | `gnome-prism` README | [source] |
| "Framework Black", "Graphite", "Aluminum" | `#1A1A1D`, `#3A3A40`, `#B8BCC2` | Third-party blog, self-described approximations | [unverified] |
| Laptop 12 colourways (Bubblegum, Sage, Lavender, Gray, Black) | no hex published | Staff-adjacent advice: "The closet you are gonna get (to an 'official' answer) is to take the hex code from the wallpaper." https://community.frame.work/raw/82432 | [community] |

Notes:
- A physical plastic has no single hex value; a forum reply makes that point and suggests RAL or Pantone matching instead (https://community.frame.work/raw/67218, post 2). Treat `#FF7447` as the intended screen representation of the orange.
- One third-party write-up claims "orange is not a verified Framework brand colour" and that the identity is black on white. The hardware (orange bezel since 2021, orange spacers, orange Expansion Cards), the staff-supplied hex and the reported orange call-to-action buttons all contradict the first half. The second half is fair: the base is monochrome. [community]
- Community reading of the orange: "Orange, is exciting and attention-grabbing, but also unorthodox"; another member: "if Right to Repair had a color ... I'd vote for transparent". https://community.frame.work/raw/43623 [community]

### 2.3 Typography

| Use | Typeface | Licence | Evidence |
|---|---|---|---|
| Website (all roles) | Graphik, weights 400/500/600; display sizes 96/60/48/36 px at weight 600; body 16 px at 400 with 24 to 28 px leading; no italics | Proprietary (Commercial Type) | Third-party capture of 7 pages, https://withfudge.com/share/frame.work-design [community]; not verified against the site's CSS |
| Prism desktop theme | "Noto Sans Mono", "DM Mono", monospace for the whole UI; the installer downloads DM Mono | DM Mono and Noto Sans Mono are SIL OFL | `themes/gnome-prism/gtk-4.0/gtk.css` lines 60, 69, 241, 292, 322 and README [source] |
| Keyboard legends | Not identified | n/a | [unverified]; a forum member only discusses the Korean legends' typeface |
| Packaging | Not identified | n/a | [unverified] |

Open alternatives to a Graphik-like neutral grotesque, all SIL OFL: Inter (closest in role and the most widely packaged), Hanken Grotesk, Instrument Sans, Public Sans. None is metrically identical to Graphik. Plasma's default (Noto Sans) is already in the same neutral family. Recommendation is in the last sections.

### 2.4 Website interface look (reported, not directly inspected)

From the third-party capture at https://withfudge.com/share/frame.work-design [community]:
- Dark-first: black canvas, white type, product photography dominates; light values appear mainly as text.
- Orange is "the only saturated color in the interface", on primary buttons and highlights; text on orange is black.
- Corner radius most used: 12 px. Common spacing values: 80, 32, 40, 132, 16 px. Generous vertical section padding (5 to 6 rem).
- Single type family; hierarchy by size and weight only; emphasis inside headlines by switching colour to orange.
- Imagery seen on captured pages: "Exploded laptop parts layout showing keyboard, memory modules, and components", "pixel-art envelope illustration" on the newsletter block, "transparent laptop displaying code editor".
- The wallpapers page title in search results includes "Wallpapers pixel icon": pixel-art spot illustrations are part of the current web style. [docs, via search text]

### 2.5 Photography, illustration and tone of voice

- **Photography:** hero product shots on dark or flat coloured grounds; fanned-out colourway line-ups ("Hero-Closed-Colorways", "Bubblegum-hero" image names in the Laptop 12 post); open-chassis and teardown shots (the Framework-Desktop repository's lead image is "Framework-Desktop-Teardown-2025"; the Laptop 13 repository leads with "mainboard_spread"). [docs][source]
- **Illustration on the official wallpapers page** (search-result text for frame.work/wallpapers): a pop-art Tux on a pink ground, "Let's Go Repair It!", "Ctrl + Alt + Create" with goggles, a black wallpaper with the Chinese characters for "Framework" in a Memphis-style pattern, and a black "(it's yours)" wallpaper that forum users singled out. Playful, poster-like, slogan-driven; not corporate gradients. [docs, via search text][community]
- **Event demo:** the touch demo shown at the 2026 launch was the open-source WebGL Fluid Simulation, confirmed by staff. https://community.frame.work/raw/82082 [community, staff]
- **Tone of voice:** first person plural, direct, technical, candid about trade-offs and supply problems (for example "we faced major cost increases recently from our suppliers"), heavy on "you asked, we did", light humour ("officially creating a dedicated space for official Framework wallpapers... officially!"). Product naming is literal: Framework Laptop 12, 13, 13 Pro, 16, Framework Desktop. [docs]
- **Packaging:** recyclable paper packaging with line art on the box; a 2021 forum post suggests "the art that appears on the box could also be a nice wallpaper" (https://community.frame.work/raw/3533, post 6). Details of the box art were not verified. [community][unverified]

### 2.6 The "Prism" look from the Laptop 13 Pro launch

Because the launch imagery for the flagship used it, Prism is what many users now picture as "the Framework desktop". Facts from the repository (https://codeload.github.com/zachfeldman/gnome-prism/tar.gz/refs/heads/main) [source]:

| Aspect | Prism |
|---|---|
| Nature | GNOME theme (GTK 3/4 CSS, GNOME Shell CSS, icon theme, Dash to Panel configuration); MIT licence; "personal side-project" of a Framework employee, not a Framework product |
| Tokens | Background `#000000`; accent/stroke `#BDA7F0`; highlight `#FF7447`; surface `#191919` |
| Geometry | Square corners (`border-radius: 0` throughout), 1 px lavender strokes around every control, panel and window |
| Type | Monospace everywhere |
| Icons | Monoline glyph icons in the accent colour for 100+ apps, including Framework's own tools ("Factory Reset Tools, Firmware Updater") |
| Layout | Bottom taskbar built with Dash to Panel; filled lavender launcher tile |
| Install | Clone plus `./scripts/install.sh`; logout required; the script also themes Firefox, Vivaldi, VS Code, Ghostty, Tilix, Mixxx |
| Naming | "All public-facing names use `gnome-prism`"; the Framework name does not appear in the product name |
| Credits | Design by Gaurav Singh, design input by Ross Jernigan, implementation by Zach Feldman, Fedora work by Sam Fleming |
| Ports | `leverarchfile/prism-port` for tiling window manager setups; no Plasma port is listed |
| Fragility it documents | Pins a Dash to Panel version and makes the extension directory read-only because extension updates silently broke the styling |

Reading: Prism is a retro-terminal, high-contrast aesthetic (a forum reply called it "KDE with some high contrast theme"). It is one employee's taste, not Framework's hardware language, and it is a different thing from the website's look (rounded 12 px, Graphik, orange-only accent). Bezel should know it, may offer something that satisfies the people who asked for it, but should not be a clone: see recommendations.

## 3. Hardware colour and material vocabulary

| Name | Approximate colour | Where used | Source |
|---|---|---|---|
| Silver aluminium | Light neutral silver, roughly `#B8BCC2` to `#C8CACD` [unverified] | Laptop 13 chassis ("aluminum (silver color)"); Laptop 16 ("thin, robust magnesium and aluminum 16\" chassis", "silvery/brushed metal look"); Laptop 13 Pro Silver option | https://community.frame.work/raw/75162, /raw/81279, /raw/81954 [community][docs] |
| Graphite | Dark neutral grey anodising, roughly `#3A3A40` [unverified] | Laptop 13 Pro: "our new Graphite anodization color"; reviews call the 13 Pro a "blacked-out scheme" | https://community.frame.work/raw/81951 [docs]; press via search text [community] |
| Black (default bezel, keyboard) | Matte black plastic | Default bezel on all laptops ("The pre-built models all come with the black bezel"); default keyboard | https://community.frame.work/raw/81279 [community] |
| Orange | `#FF7447` (staff-relayed) | Laptop 13 and 16 bezels, Laptop 16 spacers, Expansion Cards | https://community.frame.work/raw/67218 [community] |
| Lavender | Pale purple; near Polymaker "Periwinkle"; Prism uses `#BDA7F0` | Laptop 13 and 16 bezels, Laptop 16 spacers, Expansion Cards, Laptop 12 colourway, Desktop tiles ("very pale") | https://community.frame.work/raw/62456 [community, staff]; search text [community] |
| Gray | Mid neutral grey | Laptop 13 bezel, Laptop 16 spacer, Laptop 12 colourway | search-result text for frame.work/products/bezel and /16-spacer [docs, via search text] |
| Green, Red | Saturated solid colours | Laptop 13 bezels; USB-C Expansion Cards ("green, lavender, orange, and red") | search-result text; Tom's Hardware via search text [community] |
| Translucent Orange, Translucent Purple, Translucent Green, Translucent Black | Tinted clear plastics | Laptop 13 bezels (limited runs; restock threads 2023 to 2025) | search-result text for frame.work/products/bezel; forum topic titles 37591, 48142, 72661 [docs, via search text][community] |
| Translucent Smoke Gray | Smoked clear plastic, 98% post-consumer recycled resin | Laptop 16 bezel, announced 2026-04-21 "after years of testing different translucent plastic materials" | https://community.frame.work/raw/81952 [docs] |
| Clear / transparent keyboard | Clear keycaps over visible structure | Laptop 13 ("transparent or black"); RGB clear keyboard on Laptop 16 | https://community.frame.work/raw/75162; marketplace listing text in forum topic 83333 [community] |
| Two-tone keyboards | "two awesome looking colorway options in addition to black" | Laptop 13 Pro | https://community.frame.work/raw/81951 [docs]; exact colours not verified |
| Bubblegum, Sage, Lavender, Gray, Black | Saturated pastel pink, muted green, pale purple, grey, black; colour runs "throughout the entire shell" | Laptop 12 colourways ("five bold colorways, each with an optional color-matched stylus"); "shock-absorbing TPU over rigid PC/ABS plastic" | https://community.frame.work/raw/65009, /raw/84179, /raw/81279 [docs][community] |
| Desktop tiles | 21 small square tiles on the front panel, "color-customizable", open-sourced for 3D printing; community double and triple tiles exist | Framework Desktop front panel | https://community.frame.work/raw/65008 [docs]; official tile colour list not verified |
| Desktop side panels | Black or translucent | Framework Desktop | same [docs] |
| RGB | User-set colour | Desktop fan option, Laptop 16 RGB keyboards and macropad | same; InputModules README [docs][source] |
| LED Matrix | White LEDs in a fine dot grid on black: "a 9x34 (306) LED matrix"; displays 9x34 px black-and-white or greyscale images | Laptop 16 LED Matrix Input Module | https://raw.githubusercontent.com/FrameworkComputer/inputmodule-rs/main/ledmatrix/README.md line 3 [source]; LED colour (white) from memory [unverified] |
| Aluminium lattice | Perforated aluminium strip | Laptop 16 One Piece Keyboard top row ("seamless too with an aluminum lattice part") | https://community.frame.work/raw/81952 [docs] |
| Power button light | White LED around the fingerprint power button | Laptops | [unverified], from memory |
| Keyboard legends | White legends on black; gear glyph on F12 ("Framework button"); Windows logo on the Super key of standard layouts, "Super" legend on Linux layouts; blank black and blank clear keyboards sold | Laptop 13 and 16 | https://community.frame.work/raw/53738 and search text for topic 7113 [community]; a claim that newer Laptop 13 keyboards carry the Framework logo on Super is second-hand [unverified] |

Structural vocabulary (shapes rather than colours), all from Framework's own descriptions [docs][source]:
- The **bezel**: a thin frame around the display, magnetically attached, swapped in seconds, the main place the user chooses a colour.
- **Expansion Cards**: identical rounded rectangular modules in a row of slots, two or three per side.
- **Input Modules** (Laptop 16): a strip divided into keyboard-width, numpad-width and half-width units; spacers fill gaps.
- **Tiles** (Desktop): a 3 by 7 grid of small squares.
- **Fasteners**: captive screws and the included screwdriver.
- **Layers**: exploded views, translucent covers showing the structure beneath.

## 4. Product lineup at the end of 2026

Names and one-line descriptions only; display details are in `02-framework-hardware-targets.md`.

| Product | Status at 2027-01-01 | One line | Source |
|---|---|---|---|
| Framework Laptop 12 | Second generation shipping (Intel Core Series 3; announced 2026-08-18, batch 1 October 2026); first generation was 13th Gen Intel Core (2025) | "our colorful, little, durable 12.2\" convertible laptop", touchscreen with stylus, five colourways; pre-built option with Fedora 44 KDE Plasma Desktop | https://community.frame.work/raw/84179, /raw/65009 [docs] |
| Framework Laptop 13 (called "non-Pro" by staff, "Classic" in the CAD repository) | On sale; Ryzen AI 300 Series and Intel Core Ultra Series 1 versions listed by Fedora Ready | The original thin 13.5-inch modular notebook, seven-plus generations since 2021 | https://community.frame.work/raw/83707; Framework-Laptop-13 README; Fedora Ready list [docs][source] |
| Framework Laptop 13 Pro | Announced 2026-04-21; Intel Core Ultra Series 3 and AMD Ryzen AI 300 versions | "a complete ground up redesign": full CNC aluminium chassis in Graphite or Silver, haptic touchpad, touch display, 74 Wh battery; "MacBook Pro for Linux users"; first Ubuntu Certified Framework system, Ubuntu pre-loaded option; parts retrofit into the Laptop 13 | https://community.frame.work/raw/81951, /raw/81954 [docs] |
| Framework Laptop 16 | On sale; Ryzen AI 300 Series generation plus 2026 updates | 16-inch "portable workstation platform" with hot-swappable Input Modules and Expansion Bay graphics; 2026 adds one-piece haptic touchpad, one-piece keyboard, Translucent Smoke Gray bezel, Ryzen 5 option | https://community.frame.work/raw/81952 [docs] |
| Framework Desktop | On sale since 2025; 192 GB configuration teased in 2026 | Small Mini-ITX desktop with 21 front tiles, two front Expansion Card slots, optional handle and translucent side panel | https://community.frame.work/raw/65008, /raw/83707; Framework-Desktop README [docs][source] |
| Framework Wireless Touchpad Keyboard | Previewed 2026-04-21; no release news found by 2026-09 | Compact keyboard with integrated touchpad for living-room and Desktop use; ZMK firmware | https://community.frame.work/raw/81954 [docs] |
| OCuLink Dev Kit | Previewed 2026-04-21 | High-throughput external GPU path for Laptop 16 | same [docs] |
| Mainboards, Expansion Cards, Marketplace parts | Ongoing | Every module sold separately; mainboards run as standalone computers | READMEs [source] |
| Framework Laptop Chromebook Edition | Historic (2022) | ChromeOS version of the Laptop 13 | forum topic 22864 [community] |

Uncertainties: one search summary mentions "AMD Ryzen AI 400 mainboards" for the 13 and 16 at the April 2026 event; this was not confirmed in Framework's own post. The publication date of the press-review post (topic 83707) is shown as 2026-07-27 in search and 2026-10-13 on the post; shipping start of the 13 Pro is therefore "mid to late 2026". No new product family beyond the above was found for the fourth quarter of 2026. [unverified]

## 5. Framework, Linux and KDE

### 5.1 Support policy

From https://knowledgebase.frame.work/en_us/officially-supported-vs-compatible-linux-distributions-ByVPFgyTs.md (last updated 2026-07-08) [docs]:
- "We officially support Ubuntu and Fedora."
- "official support applies to the default, stock installation of these distributions. If you modify your installation with custom kernels or alternate desktop environments, our support team may ask you to test your hardware using a live USB of a stock configuration".
- "An exception to this is Fedora, where we officially support the KDE Plasma desktop environment as we actively test against it. While Kubuntu is technically considered untested, its Ubuntu base should closely reflect the officially supported Ubuntu experience."
- Community-supported distributions get best-effort triage; per-platform lists live on frame.work/linux.

| Distribution | Framework status | Default desktop | Evidence |
|---|---|---|---|
| Fedora Workstation | Officially supported | GNOME | Knowledge base [docs] |
| Fedora KDE Plasma Desktop | Officially supported (named exception); pre-loaded on Laptop 12 (Core Series 3) as Fedora 44; OEM image released for that model 2026-11-19; "it's standard Fedora KDE not Kinoite" | **Plasma** | Knowledge base; https://community.frame.work/raw/84179 (posts 1 and 29); https://community.frame.work/raw/86307 [docs] |
| Ubuntu | Officially supported; pre-loaded on Laptop 13 Pro, which is "our first ever Ubuntu Certified system" | GNOME | https://community.frame.work/raw/81951 [docs] |
| Kubuntu | "technically considered untested" | Plasma | Knowledge base [docs] |
| Bazzite | Described as officially supported in some Framework pages (since 2025) and as community-supported in others; the knowledge-base article (2026-07-08) names only Ubuntu and Fedora as officially supported, so treat Bazzite as community-supported until frame.work/linux is read | Plasma on the standard desktop images [unverified] | Conflicting search-result text for the knowledge base and frame.work/linux [community] |
| Arch Linux, Linux Mint, NixOS, Bluefin | Community supported (per-model lists) | none / Cinnamon / choice / GNOME | search-result text; Debian mailing-list summary [community] |
| Others in Framework's 2026 survey | Listed as options: Aurora, CachyOS, KDE Linux, KDE Neon, Debian, openSUSE, EndeavourOS, Garuda, Manjaro, Nobara, PikaOS, Ultramarine, and more | several are Plasma-first | https://community.frame.work/raw/82462 [community, staff poll] |

Framework's 2026 distribution polls (staff-run, one per product, closed 2027-01-01; forum JSON for topics 82457, 82459, 82460, 82461, 82462) [tested]:

| Product | Voters | Top answers (votes) |
|---|---|---|
| Laptop 13 | 227 | Fedora Workstation 33, Arch 29, CachyOS 28, Ubuntu 25, NixOS 20, Fedora KDE Plasma 17, Debian 15, Linux Mint 12 |
| Laptop 13 Pro | 271 | CachyOS 45, NixOS 36, Fedora KDE Plasma 35, Arch 35, Fedora Workstation 30, Ubuntu 12, Debian 10, Linux Mint 10 |
| Laptop 16 | 178 | CachyOS 26, Fedora KDE Plasma 25, Ubuntu 22, Arch 22, Fedora Workstation 15, Debian 10, Linux Mint 8, NixOS 7, Bazzite 5 |
| Laptop 12 | 109 | Fedora Workstation 18, Fedora KDE Plasma 12, Arch 12, NixOS 10, CachyOS 8, Debian 8, Ubuntu 7, Bluefin 7 |
| Desktop | 103 | Bazzite 16, Ubuntu 14, CachyOS 12, NixOS 10, Fedora Workstation 9, Debian 9, Arch 5, Fedora KDE Plasma 4 |

Reading, with caution (self-selected forum voters, small samples, the poll asks for distribution not desktop): Fedora KDE Plasma alone is about 10% (93 of 888); CachyOS, whose installer defaults to Plasma [unverified], is about 13% (119); Arch and NixOS users choose their own desktop. On the Laptop 13 Pro and Laptop 16, Fedora KDE outpolls or matches Fedora Workstation; on the Laptop 12 it is second. The Plasma audience on Framework hardware is large and skews towards rolling-release distributions, which run the newest Plasma. The Framework Desktop crowd leans to Bazzite (gaming, image-based).

Fedora Ready list (reviewed 2026-06-30) shows "Fedora supported by vendor" for Laptop 13 Pro Intel on Fedora 44 and for Laptop 13 Pro AMD, Laptop 13 and Laptop 16 on Fedora 43. https://forge.fedoraproject.org/marketing/docs/src/branch/main/modules/ready/pages/framework.adoc [docs]

Fedora 44 KDE and Fedora 45 KDE both carry Plasma 6.8.4 on 2027-01-01, with Plasma Login Manager (not SDDM) as the login manager and `qdbus-qt6` as the Qt D-Bus tool (read from the Fedora repositories; see `verification/C-external-facts.md` and `06-distribution-install-versioning.md`). It matters because the pre-loaded Laptop 12 image is the most common "factory" Plasma on Framework hardware.

### 5.2 Relationship with KDE

- KDE Patron since 2026-03-27. KDE e.V.: "Framework's commitment to repairability strongly aligns with our values". https://ev.kde.org/2026/03/27/framework-becomes-kde-patron/ [docs]
- For the Laptop 12 launch: "We've been working closely with the teams at Fedora and KDE"; KDE e.V. president: "We have put a lot of effort into making sure our software is fun to use with touch and pen input." https://community.frame.work/raw/84179 [docs]
- The Laptop 12 is also "the one that historically has the highest percentage of Linux usage" in Framework's lineup. Touch, pen and tablet mode are therefore first-class use cases for a Framework Plasma theme. [docs]

### 5.3 Official Linux artwork

- **Wallpapers:** "I'm officially creating a dedicated space for official Framework wallpapers" at frame.work/wallpapers (staff, 2026-04-23, https://community.frame.work/raw/82082). Organised by product (Laptop 13 Pro, Laptop 12, Desktop sections seen in search text). Resolutions, formats and licence terms could not be read. [community, staff][docs, via search text]
- **Themes:** none official. The Prism theme is a staff member's personal GNOME project.
- **Pre-loaded systems:** no evidence was found that the Fedora KDE or Ubuntu pre-loads carry Framework-specific theming beyond what the distributions ship. [unverified]

### 5.4 The two forum threads

Thread "Framework 13 Pro Cool Theme" (https://community.frame.work/raw/82025, opened 2026-04-22, auto-closed 2026-10-24; 1,280 views):
- Opening post asks what the desktop in the product photos is: "I can't really tell what desktop environment and distro this would be. Any help replicating this would be appreciated, it's absolutely dope!"
- First reply: "Looks like KDE with some high contrast theme, and custom icons."
- Follow-up: "the product page showcases a KDE theme. Will Framework be releasing this theme?"
- Resolution: "it really is a GNOME theme with Dash-to-Dock in spite of the Plasma logo on the menu button on some screenshots".

Thread "13 Pro KDE Plasma theme?" (https://community.frame.work/raw/82042, opened 2026-04-22, auto-closed 2026-10-21; 474 views):
- "Can anyone ID the KDE theme used in the 13 Pro announcement?"
- Answer relayed from the author: "As a personal side-project, I coded this up as a GNOME theme ... and have been using it as my daily driver for a few weeks now. Contributions and feedback welcome" with the `gnome-prism` link.
- The asker's reply is "Thanks!"; nobody posts a Plasma equivalent.

What people asked for, in short: (1) the look from the launch photos, (2) on KDE, (3) easy to replicate, (4) ideally released by Framework. What exists: the GNOME theme, a tiling-WM palette port, official wallpapers. What does not exist: any Plasma implementation. Both threads are closed, so a new topic would be needed to announce Bezel.

Related asks elsewhere: "Any way we could get those dope animated videos/desktop wallpapers to use on our frameworks?" (Next Gen thread, post 5); repeated requests for the black "(it's yours)" wallpaper (https://community.frame.work/raw/3533, post 181); a user wanting the Laptop 12's olive-green as the desktop accent colour (https://community.frame.work/raw/82432). The last one is the "accent equals hardware colour" idea arriving unprompted from a user.

## 6. Legal and trademark

This section reports what sources say. It is not legal advice.

### 6.1 Stated facts

| Item | Finding | Source | Tag |
|---|---|---|---|
| Word mark | FRAMEWORK is a registered US trademark of Framework Computer Inc: serial 88984187, registration 7422347, registered 2024-06-18, classes 9, 35 and 42 | Trademark aggregator listings surfaced by search (gleanmark, Justia owner pages); the USPTO record itself was not opened | [community] |
| Logo marks | Justia lists image marks owned by Framework Computer Inc covering laptops and related hardware | search-result text | [community] |
| Brand guidelines, media kit, trademark policy | None found through search, the forum or the knowledge base. Could not check frame.work's footer, terms of use or press page directly | n/a | absence of evidence |
| Staff statement on the name (2024-05-28) | "please do not use Framework as the 'product name' but using is as an identifier ( such as "Framework compatible" or "designed for Framework Laptop") should be fine." | https://community.frame.work/raw/51704, post 3 (Destroya, Framework staff) | [community, staff] |
| Founder statement on the logo (2021-08-08) | Asked whether members may make stickers with the logo: "If you're creating stuff for personal use or non-commercial sharing with friends, feel free to go ahead." | https://community.frame.work/raw/2360, post 10 (nrp) | [community, staff] |
| Hardware licences | CAD and documentation are CC BY 4.0; that licence excludes trademark rights | Repository LICENSE files | [source] |
| Trade dress precedent | Lenovo's lawyers prompted Framework to change a 3D-printed mainboard case design (2022); shape resemblance alone can draw a complaint even for open-source CAD | Tom's Hardware headline via search | [community]; details from memory [unverified] |

### 6.2 Precedent set by existing fan projects

| Project | What it uses | Where | Status |
|---|---|---|---|
| `framework_splashscreen` (KDE Store id 1666723; repository NL-TCH/Frame.Work_SplashScreen-KDE) | Animated gear logo; name "Framework 1.0x" | KDE Store since 2021-12, 2,142 downloads | Still listed after five years [tested: KDE Store API query 2027-01-01] |
| Plymouth themes (`~jameskupke/framework-plymouth-theme`, `Player6734/Framework-plymouth`, another by "mainrs") | Animated gear logo | sr.ht, GitHub | Linked in the forum fan-art thread, never objected to there [community] |
| Wallpaper collections (`martiandeath/Framework-Backgrounds`, `PeWieser/Frame-Work-Wallpaper`, `dev-boom/framework-fan-art`, `privatefound/my-framework-wallpapers`, `sylvesterroos/framework-shader-wallpaper`) | Logo, product renders, schematics | GitHub | Linked in forum threads running 2021 to 2026 [community] |
| 3D model of the logo (Blender/FBX) | Logo | Forum topic 51724; author wrote "I hope this is okay to share, if it's not I will deactivate the Google Drive link"; a staff member replied in the thread with a friendly comment on the renders and no objection | [community] |
| Framework-themed Fastfetch configuration | Exploded-view image from a wallpaper | Forum topic 80133 | [community] |
| T-shirts and stickers | Logo | Forum topic 2360; one member: "Since I do not want to make money on the design as it's not my logo or company" | Community norm is non-commercial [community] |
| FrameWidge (KDE Store id 2372171, Plasma 6 applet, 2026-11, 75 downloads) | Name alludes to Framework; described as "a native KDE Plasma 6 widget for Framework Laptops (13 and 16, AMD and Intel)" for fan, power-profile and battery control through the third-party `framework-control` service; "Framework" used as an identifier, not in the name | KDE Store | [tested]; relevant to `05-beyond-theming-configuration.md` as a possible optional companion, not a dependency |
| `gnome-prism` | No Framework name or logo in the product; Framework appears only as context | GitHub, MIT | Model of careful naming by an insider [source] |
| dbrand skins for Laptop 13 | Commercial third party | Forum topic 8720 | Nature of any agreement unknown [unverified] |

What this shows: Framework has tolerated, and its staff have informally encouraged, non-commercial fan art that includes the logo, inside its own forum. What it does not show: any licence. Tolerance can be withdrawn, the only explicit permissions are narrow, and a distributable theme that looks like an official Framework product is the case trademark law cares most about (confusion about source).

### 6.3 Practical do and do-not list for Bezel

Do:
- Name the product "Bezel". Describe it as "an unofficial KDE Plasma theme designed for Framework computers" (identifier use, as staff said is fine).
- Put a disclaimer in the README, the KDE Store description and each package's metadata description: "Bezel is a community project. It is not affiliated with, sponsored by or endorsed by Framework Computer Inc. Framework is a trademark of Framework Computer Inc. KDE and Plasma are trademarks of KDE e.V."
- State compatibility factually: tested on Framework Laptop 12, 13, 13 Pro, 16 and Desktop panels, works on any Plasma 6.x machine.
- Use colours freely: colours as such are not protected, and the palette values are either staff-stated or original. Name accent variants after generic colour words (Orange, Lavender, Sage, Graphite), which are also the hardware's public colour names.
- Draw original artwork: exploded and layered geometry, module grids, fasteners, translucent planes, an original Bezel mark (for example a rounded-rectangle frame).
- Use openly licensed fonts only, and only as optional components.
- Keep provenance records for every asset (author, licence, source file) and publish them.
- If reusing Prism's palette values or ideas, credit it (MIT requires the notice only when copying substantial portions of the work itself; crediting is good manners either way).
- Consider telling Framework about the project in a new forum topic before or at release; staff have been responsive and friendly to such posts.

Do not:
- Do not put "Framework" in the product name, package ids, KDE Store title or theme names ("Framework Dark" is out; "Bezel Dark" is in).
- Do not ship the gear logo or the wordmark anywhere: not in wallpapers, splash, login screen, launcher icon, Plymouth, or previews. Do not ship a near-copy (a six-lobed gear with a round hole is the logo in all but name).
- Do not bundle official wallpapers or product photos; their licence is unknown. Link to frame.work/wallpapers instead.
- Do not bundle or name-drop Graphik as a theme font.
- Do not imply endorsement ("the Framework theme", "official", Framework's logo next to Bezel's in previews).
- Do not use Framework's product renders or CAD-derived images as if CC BY covered branding; CAD-derived line art of the hardware is permitted by CC BY 4.0 with attribution, but remove or avoid the logo on it.
- Do not sell it. Every explicit permission found is for non-commercial use.

Legal uncertainty that remains: whether Framework has written terms that are stricter than the forum statements; whether a "launcher icon shaped like the keyboard's Framework key" would be seen as logo use (assume yes); how trademark law treats compatibility descriptions in each user's jurisdiction (generally permitted as descriptive use, but that is a general principle, not a Framework promise).

## 7. Existing Framework-flavoured desktop art

| Item | Date | What it is | Notes |
|---|---|---|---|
| "3:2 desktop wallpapers" forum thread (topic 3533) | 2021 to 2026, 190+ posts | Community wallpapers made for the Laptop 13's 3:2 panel | Early posts reuse the logo SVG; later posts are light and dark pairs, "exploded view" pairs, Catppuccin-coloured variants, a vector "what is behind the screen" drawing of the lid interior, a photo of "the inside of the upper shell" painted over in Inkscape |
| "16:10 Desktop Wallpapers" (topic 43181) | 2024 | Same for the Laptop 16 | |
| "Framework Fan Art" (topic 6626) | 2021 to 2024, 195 posts | Isometric laptop drawings, sticker designs, logo animations (fold-out and loop GIFs by "sniss"), pixel art, renders | The loop GIF became the KDE splash and several Plymouth themes |
| KDE splash screen (NL-TCH) | 2021-12 | `Plasma/LookAndFeel` packages at three animation speeds, each an 800x600 GIF centred on a 1920x1080 black JPEG | First version stretched the logo on 3:2 screens ("Looks like the image is getting scaled?"); README tells users to search "framework" in Get New Stuff; credits the GIF to a forum post |
| Plymouth themes | 2021 to 2024 | Boot splash with the same animation | |
| 3D logo and "gearcloud", "clay" render sets (topic 51724) | 2024 | Blender model of the logo and many colour variants for Laptop 13 and 16 resolutions | Colour sets: red, green, aqua, purple, white, pink, orange, blue |
| KDE wallpaper packaging how-to (topic 3533, post 177) | 2026-01 | A user explains `Plasma/Wallpaper` packages with `contents/images/WxH.ext` and `contents/images_dark/` so Plasma picks by screen size and by light or dark | The author withheld the packages: "definitely don't want to share these packages without proper permission, attribution and information" |
| Framework-themed Fastfetch (topic 80133) | 2026-01 | Exploded-view schematic as terminal logo | |
| Official wallpapers (frame.work/wallpapers) | 2026-04 | Poster-style illustrations and black slogan wallpapers | Users immediately cropped them to 3:2 |
| `gnome-prism` and `prism-port` | 2026 | GNOME theme; tiling-WM palette port | Section 2.6 |
| Shader wallpaper (`sylvesterroos/framework-shader-wallpaper`) | 2026-11 | Animated shader for the KDE shader wallpaper plugin | Shows Plasma users on Framework want motion, as an option |
| "Framework Desktop Wallpaper" (topic 80930) | 2026-02 | One home-made wallpaper: "I couldn't find a suitable background for my FW Desktop" | Desktop owners (16:9, 21:9 and 4K monitors) are under-served |

Recurring motifs, by rough frequency in the two big threads (keyword counts over the first two pages of each, about 135 kB of text: "logo" 84, "dark" 29, "boot" 25, "pixel" 14, "KDE" 14, "black" 13, "gear" 10, "orange" 8, "exploded" 6, "transparent" 6) [tested]:
1. The gear logo, centred, white or orange on black. By far the most common, and the one Bezel cannot use.
2. Dark or black backgrounds; light and dark pairs once desktops gained automatic switching.
3. Exploded views and schematics of the laptop.
4. "See-through" images of what sits behind the screen or lid.
5. Boot and login continuity (splash, Plymouth).
6. Colour variants matching bezel or Expansion Card colours; orange first.
7. Pixel art and isometric drawings.
8. Borrowed palettes (Catppuccin) applied to Framework imagery, which shows people want the Framework motif in their own colour scheme.

Not found in the community material, and therefore open territory: Expansion Card silhouettes as pattern, fastener or Torx motifs, Desktop tile grids, Input Module strips, LED-matrix dot patterns, translucent-plastic layering done as vector art.

## Design vocabulary for Bezel

### Motifs

| Motif | Why it belongs | Evidence | Use in Bezel |
|---|---|---|---|
| The frame (bezel) | The user-swappable coloured frame is Framework's most personal part and gives the project its name | Section 3; forum 81279 | Original Bezel mark: a rounded-rectangle frame. Thin outlines around surfaces. Accent variants named like bezels. |
| One accent at a time | Hardware is neutral with a single coloured part; the website uses one saturated colour | Sections 2.2, 2.4 | One accent colour role; never two competing accents in the base theme. |
| Exploded and layered views | Framework's own hero imagery and the community's favourite wallpaper subject | Sections 2.4, 7 | Wallpaper family built from separated planes and parts, drawn from scratch as vectors. |
| Module grid | Expansion Cards, Input Modules, Desktop tiles are all repeated units in a grid | Section 3; InputModules README | Pattern language for wallpapers, splash and lock screen; consistent unit-based spacing in any QML that Bezel ships. |
| Translucency with structure visible | Translucent bezels, clear keyboards, translucent Desktop panel | Section 3 | Restrained translucency in panel and popups where Plasma supports it, plus layered semi-transparent shapes in artwork. Must remain legible. |
| Fasteners and the screwdriver | "You'll need a screwdriver" is the design trade-off in one sentence | Section 1.1 | Small details only: a progress or busy indicator, README iconography. Not a skeuomorphic screw on every corner. |
| Dot matrix | LED Matrix module | Section 3 | Optional: dot-grid texture, clock or splash accents. |
| Machined metal neutrals | Silver aluminium, Graphite anodising | Section 3 | Light theme grounded in cool silver-grey and white; dark theme grounded in graphite and near-black. |
| Poster playfulness | Official wallpapers are slogans, pop-art and pixel art | Section 2.5 | One or two optional playful wallpapers; keep the default calm. |

### Colour roles (starting point; final values belong to `09-style-colors-decorations.md`)

| Role | Dark variant | Light variant | Basis |
|---|---|---|---|
| Deepest background | `#000000` to `#0F0F10` | n/a | Website canvas; Prism background |
| Window and view background | around `#191919` to `#1F1F1F` | white to very light cool grey | Prism surface; website surface; aluminium |
| Raised surface, header, panel | graphite, around `#2A2A2D` to `#3A3A40` | silver, around `#E4E6E9` down to `#B8BCC2` for borders | Graphite and Silver finishes (approximate) |
| Text | white / `#F2F2F2` | near-black | Website ink |
| Primary accent (selection, focus, default button) | `#FF7447` | a darker orange for contrast on white, to be derived and tested | Staff-relayed bezel orange |
| Secondary accent variant | Lavender `#BDA7F0` | a deeper lavender for light backgrounds | Prism; hardware lavender |
| Further accent variants | Sage, Bubblegum, Gray, Smoke | same | Laptop 12 colourways and bezels; values to be chosen by eye since none are published |
| Semantic colours (positive, warning, negative, link, visited) | must stay distinguishable from the orange accent | same | Design constraint: orange accent collides with the usual "neutral/warning" orange |

Contrast figures (WCAG 2 relative-luminance formula, computed here) [tested]:

| Pair | Ratio | Meaning |
|---|---|---|
| `#FF7447` on `#FFFFFF` | 2.68:1 | Fails AA for text and for 3:1 UI components; the light variant needs a darker orange for text, links and thin outlines |
| `#F66331` on `#FFFFFF` | 3.11:1 | Passes 3:1 for large text and UI components only |
| `#FF7447` on `#000000` | 7.84:1 | Passes AAA for text |
| `#FF7447` on `#191919` | 6.56:1 | Passes AA for text |
| `#BDA7F0` on `#000000` | 9.95:1 | Passes AAA |
| `#BDA7F0` on `#191919` | 8.33:1 | Passes AAA |
| `#BDA7F0` on `#FFFFFF` | 2.11:1 | Fails; light variant needs a deeper lavender |

Text on an orange or lavender fill should be black in both variants (black on `#FF7447` is 7.84:1), which is also what the website is reported to do.

### Principles

1. Neutral chassis, swappable accent.
2. Standard mechanisms, honest extra steps ("you'll need a screwdriver").
3. Everything reversible; nothing glued.
4. Parts are separable and individually useful.
5. Great before clever: unthemed is better than badly themed.
6. Visible structure: thin outlines and clear layering over heavy shadows and blur.
7. Plain words: literal names ("Bezel Dark", "Bezel Light"), README that says what happens.
8. Designed for Framework panels first (3:2, 16:10, touch and pen on the Laptop 12), correct everywhere.

### Things to avoid

- The gear logo, the wordmark, or look-alikes.
- "Framework" in names or ids.
- Official wallpapers, product photos, Graphik.
- A straight Prism clone (square, lavender-outlined, monospace everything): it is someone else's design, it is GNOME-shaped, and its high-contrast terminal look is not the hardware's language. Offer a Prism-like accent or variant only with credit and only if it can be done well.
- Orange as a surface colour, or orange everywhere.
- Fixed-aspect raster art that stretches (the 2021 splash-screen mistake).
- Sloppy provenance ("stolen from the forum") or mismatched licence declarations.
- Fragile hacks that break on update (Prism's pinned, read-only extension directory is the cautionary tale).
- Forcing fonts, panel layouts or behaviour changes on users who only picked a colour scheme.

## Recommendations for Bezel

1. **Positioning sentence:** "Bezel: an unofficial KDE Plasma theme designed for Framework computers." Use it everywhere. Trade-off: less search visibility than "Framework theme"; mitigated by using "Framework" in the description and tags, which staff have said is fine.
2. **Concept:** neutral chassis plus swappable bezel accent. Ship Bezel Dark and Bezel Light with Orange as the default accent, and make other accents (Lavender first) either additional colour schemes or a documented use of Plasma's accent colour setting. Trade-off: more variants mean more testing; start with Orange and Lavender only.
3. **Reference platform:** Fedora KDE Plasma Desktop on Framework hardware, because it is both officially supported and factory-installed on the Laptop 12. Then test on at least one Ubuntu-based Plasma (Kubuntu), one Arch-based (CachyOS or Arch), and one image-based system (Bazzite or Aurora), since image-based systems restrict system-wide installs. Trade-off: test matrix cost.
4. **Own mark, no logo.** Commission or draw a simple frame mark. Trade-off: loses the instant recognition the gear gives fan art, gains legal cleanliness and a distinct identity.
5. **Two visual registers, one default.** Default register follows the hardware and website: calm, rounded, neutral, one accent. Consider a later optional "Prism-like" register (lavender accent, sharper corners) for the people in the two forum threads, credited to the Prism designers. Trade-off: the optional register doubles Plasma Style work; defer until the default is solid.
6. **Fonts:** default to whatever UI font the distribution sets (Noto Sans on most Plasma installs). Offer Inter and a monospace (DM Mono, JetBrains Mono or the distribution default) as optional, clearly separate steps. Trade-off: less distinctive out of the box; avoids font installation problems and licensing noise.
7. **Wallpapers:** original vector masters on exploded, layered and module-grid themes, in light and dark, packaged so Plasma selects by aspect ratio (the forum already discovered the `images` / `images_dark` structure). Include at least one wallpaper composed for 3:2, one for 16:10 and one safe for ultrawide. Details in `07-wallpapers-and-assets.md`.
8. **Touch and pen:** because the Laptop 12 is the Plasma flagship, check hit-target sizes, tablet mode and on-screen keyboard appearance in both variants.
9. **Courtesy and visibility:** announce in a new topic in the Framework community's Linux category and on the KDE Store; link the two closed threads; state the disclaimer in the first lines. If Framework staff respond with preferences, follow them.
10. **Licensing hygiene:** one licence for code (for example GPL-2.0-or-later or MIT, matching any Breeze-derived files), one for artwork (for example CC BY-SA 4.0), SPDX headers, and an ASSETS or CREDITS file. Where Breeze files are adapted, keep KDE's licence and notices.

## Open questions and things to test

| Question | Why it matters | How to settle |
|---|---|---|
| Does frame.work publish terms of use, a press kit or brand rules that are stricter than the forum statements? | Determines whether the do/do-not list is sufficient | A person opens frame.work's footer links (Terms, Press, Brand) in a normal browser; or ask in the forum or by email to Framework support |
| Exact orange: `#FF7447` (staff, bezel) versus `#F66331` (third-party reading of the website) | Accent colour value | A person inspects the site's CSS in a browser and samples the official wallpapers; decide by eye on real Framework panels |
| Hex values for Lavender, Sage, Bubblegum, Gray, Graphite, Silver | Accent variants and neutrals | Sample the official wallpapers (staff-suggested method) and product photos; accept that these are approximations and name them generically |
| What typeface is the wordmark and the keyboard legend font? Is the site really Graphik? | Only to avoid accidental imitation and to choose a harmonious open font | Inspect in a browser; compare legends with a photo |
| What do the official wallpapers look like in full, at what resolutions, under what terms? | Whether to link, and how Bezel's wallpapers should differ | A person downloads them from frame.work/wallpapers and reads the page text |
| Which Plasma version is on the Fedora 44 KDE image Framework pre-loads, and on Fedora 45 today? | Minimum Plasma version Bezel must support | Check Fedora package data (see `06-distribution-install-versioning.md`) |
| Does the pre-loaded Fedora KDE image carry any Framework customisation (wallpaper, look-and-feel defaults)? | Bezel should coexist with or replace it cleanly | Inspect the OEM image or ask in forum topic 86307 |
| Is Bazzite officially or community supported in 2026? | README wording only | Read frame.work/linux in a browser |
| What share of Framework Linux users run Plasma (not just which distribution)? | Audience size | The polls do not ask; a forum poll in Bezel's announcement topic could |
| Official tile colours for the Desktop, Expansion Card colours in 2026, 13 Pro keyboard colourways, whether newer keyboards have the gear on the Super key | Completeness of the hardware vocabulary | Read the Marketplace pages in a browser |
| Would Framework object to, or welcome, the project? Could they permit limited logo use? | Could allow an optional logo pack later | Ask after a first public preview; do not assume |
| Is a rounded-rectangle "frame" mark distinctive enough and free of conflicts? | Bezel identity | Quick search of KDE Store and icon sets for similar marks before finalising |
| Contrast of orange and lavender accents against both variants, including selected-text and link colours | Accessibility and "extremely clean" goal | Compute WCAG ratios and review on a 13 Pro, a Laptop 12 and an external monitor |
