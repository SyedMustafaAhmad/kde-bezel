# Plan review: Fit to what the owner asked for, scope, and distinctiveness

The plan is safe, honest and maintainable, but at its defaults it delivers Breeze in new colours with a wallpaper, a splash and a faster animation setting. The parts that would make it read as its own thing and as made for Framework hardware (panel layout, a mark on screen, bezel-colour presets, lock and login continuity) are opt-in, deferred or under-specified. The owner first sees real pixels at milestone 2 and a complete desktop at milestone 6, after signing off a paper brief. Three promises do not hold as specified: uninstall to the exact starting state, accent presets that meet the plan's own contrast bar in both variants, and a 'safe panel look' that changes anything visible (checked in the 6.8 source and the lab read-back). The owner's learning questions are answered only for 'theme or full rice'. None of this needs a different architecture: it needs a look spike first, four or five cheap identity levers moved into version 1, and tighter acceptance criteria. Section 11 holds ten decisions, not eleven.

## 1. (blocker) Section 4.1 (lines 91 to 100), section 2 table, milestones 3 and 6

With the defaults as written, a user gets stock Breeze in new colours, four re-shaped shell backgrounds, a wallpaper, a splash shown for a few seconds and a changed animation factor. Every application control, the window frame and its buttons, every icon including the launcher logo, the cursor, the panel arrangement, the controls inside shell popups, the lock, logout and login screens, fonts and sounds stay as in stock Plasma. Once a user swaps the wallpaper, what is left is Breeze Dark with an orange accent. That is the 'just the colour' end of the owner's own question, and nothing on screen says Framework after the splash. The plan never lists what changes and what does not, so the owner cannot judge this before signing off.

Evidence: 09 section 3: with the four planned backgrounds, the shape of 'task indicators, list highlights, buttons, switches, sliders inside Plasma popups' is 'colours only'. 09 recommendation 9: shell radii should stay close to Breeze's 5 px, and 'if the design keeps Breeze geometry, ship none'. 09 section 4.2: window corner radius and button glyphs are fixed in code. 08 recommendation 1 names five sources of distinctiveness for this architecture (palette, wallpaper, layout, Breeze tuning keys, typography); the plan makes layout opt-in and last and drops typography. The vendors cited in 4.1 also ship a launcher-icon overlay and a default layout template (08 B.7 TUXEDO, S.1 Kubuntu, B.10). Source check: the launcher has its own 'icon' setting (plasma-desktop/applets/kickoff/main.xml:8-11), and the active Global Theme's plasmoidsetupscripts are run for new widgets (plasma-workspace/shell/shellcorona.cpp:1716-1723; listed as source-only in 10 section 3.8, so it needs a rig test).

Change: Add to section 2 a table 'what you will see change / what stays stock Plasma' (both lists are in the extra field). Move the cheap identity levers into version 1 in this order: signature panel layout offered at install (finding 3); the Bezel mark on the launcher (one SVG, set through the plasmoidsetupscripts hook for new launchers and the launcher's own icon setting for existing ones, no icon theme needed); bezel-colour accent presets (finding 5); three more Plasma Style files (widgets/tasks, widgets/viewitem, widgets/plasmoidheading) for a signature task indicator and list highlight; lock-screen wallpaper (finding 7). Add a distinctiveness gate to milestones 0 and 7: a screenshot with a neutral wallpaper, next to Breeze Dark, at thumbnail size, must be told apart by someone who knows Plasma.

## 2. (major) Milestones 0 and 1 (section 9), Tier 2 (section 8, line 355), risk row 1 (section 10)

The owner signs off palette, panel concept, wallpaper concept and the mark on a one-page brief; milestone 1 then builds tokens, generators, installer and CI with placeholder colours. The first look at real pixels is milestone 2 and the first complete desktop is milestone 6. Nothing visual has been verified, and design rules the plan calls hard constraints are inferences. The plan's own risk table says not to finalise shapes on paper. Tier 2 is also tied to the owner's laptop, although the limit was the research machine's kernel.

Evidence: 10 section 8: 'anything visual in a real session' is untested. The no-hairline rule rests on source reading in 02 takeaway 4, while 06 section 2 (6.3 row) says 1 px strokes in SVG 'behave better from 6.3', 09 section 2.11 only rules out lines thinner than 1 px, and Breeze's own panel background uses a 1 px edge (09 section 2.6). 10 section 3.7: copying a directory equals a package install, and a colour scheme is one text file, so a look can be tried with no tooling. 02 recommendation 13 and 10 takeaway 17: Framework modes and scales can be emulated on any machine or virtual machine that has a render node.

Change: Insert a 'look spike' before milestone 1: hand-written BezelDark and BezelLight colour files, one draft wallpaper render, a draft mark on the launcher and a 20-line layout script, applied in a throwaway user account on the owner's laptop. Produce two or three directions as screenshots (for example calm and rounded against sharper and Prism-leaning; bottom panel against top bar plus dock), test 1 px and 2 px outlines at the owner's scale, and sign off milestone 0 on those. Say in section 8 that Tier 2 can also run in a virtual machine with a virtual GPU, so the owner is not the only bench.

## 3. (major) Section 2 row C, 4.3 ('offers the layout'), 4.7, section 5 step 8 ('mentions'), milestone 6, risk table

Opt-in is right for a destructive step, but as planned the owner's 'placement of the panels' wish reaches almost nobody. (a) 4.3 says the installer offers the layout; section 5 says it only mentions it. (b) It is the last build milestone although it is the largest visible lever and the previews depend on it. (c) How 'bezel layout apply' applies is not stated; the Global Theme route also deletes desktop widgets, widget settings, system-tray configuration and per-desktop wallpapers. (d) Pinned applications are not carried over. (e) No snapshot is taken at install, so a user who ticks 'Desktop and window layout' in System Settings, the route section 2 advertises, has nothing to restore; that route does not exist at all while 'Switch to Dark Mode at Night' is on. (f) README screenshots will show a layout most users do not have; the risk table covers only the accent cause of 'does not look like the screenshots'.

Evidence: 04 section 3.4 (what a layout reset deletes) and 3.1 (no apply dialog in night-switch mode, bug 520655). 04 sections 4.5 and 6.1 and 08 B.10: a per-user Plasma/LayoutTemplate under ~/.local/share/plasma/layout-templates is loaded with loadTemplate() and 'also appears under Add Panel'. 05 section 5.2 rule 7: scripting adds panels without removing others. 05 recommendation 3: label screenshots. The plan never mentions layout templates.

Change: Ship the panel as a per-user layout template. Make 'bezel layout apply' a panels-only swap through shell scripting (snapshot, read the pinned applications of the existing task manager, remove panels, load the template, write the pins back), never the full reset. Take a layout snapshot at install time in every case. Offer the layout in the installer as one clear question with the restore command shown, and let the owner decide its default (finding 13). Prototype it in the look spike and move the real work before the Plasma Style milestone. State under every README image which install choices produce it.

## 4. (major) Section 4.7 line 221, section 4.4 row 'Look of the panels', section 2 ('a safe one that restyles the panels')

The safe panel restyle sets floating on, adaptive opacity and a thickness of 40. On stock Plasma 6.8 the first two are already the defaults, so the whole effect is a panel 6 pixels thinner; the plan's 'default 44' is also wrong. On the Laptop 12 this shrinks the main touch target. On a customised desktop it overrides deliberate choices, for example a user who turned floating off. The non-destructive half of the plan's answer to 'panel placement' is close to empty.

Evidence: plasma-workspace/shell/panelview.cpp:134-142: defaultFloating() returns true and defaultOpacityMode() returns Adaptive. 10 section 4.1 (line 308), stock panel read back in the rig: 'height=46 ... floating=true ... opacity=adaptive'. 02 section 6.2: 40 px is 8.2 mm at 150 % ('adequate at 150 %, marginal at 125 %'); 46 px is 9.4 mm; 02 recommends at least 44 for a Laptop 12 flavour.

Change: Redefine the safe panel look so it carries identity: the Bezel mark on the existing launcher, and whatever alignment, length and margins the chosen panel concept needs. Change floating and opacity only when the user's values are still the defaults. Make thickness device-aware (keep 44 to 46 on touch devices, 40 elsewhere). Correct 44 to 46.

## 5. (major) Section 4.6 ('Accent: the swappable bezel'), 4.3 'bezel accent', section 6 contrast check, decision 5

Accent presets are the cheapest Framework-specific feature and the core of the concept, yet they are half-deferred and the mechanism does not hold together. (a) Plasma's accent setting stores one colour for both variants, but no single colour can reach the plan's own 4.5:1 on both a white and a graphite background, and Framework's orange and lavender do not even reach 3:1 on white. Section 3 admits this for orange, then routes every other accent through the single-value setting. (b) The tested command-line route leaves no stored accent, so the Colours page does not show it and the next light/dark switch, which re-applies the scheme, drops it. (c) Splash and wallpaper are generated with token colours baked in, so they stay orange after 'bezel accent lavender'. (d) 'Names taken from Framework's bezel colours' leans on product names where the brand research advises plain colour words.

Evidence: Computed with the WCAG formula: against #191919 and #FFFFFF a colour needs a luminance of at least 0.219 and at most 0.183 to reach 4.5:1 on both, which is impossible; #FF7447 is 2.68:1 and #BDA7F0 is 2.11:1 on white. plasma-workspace/kcms/colors/colorsapplicator.cpp:125-240: one AccentColor replaces ForegroundActive, DecorationFocus and DecorationHover in every colour set. 10 section 7.1: after 'plasma-apply-colorscheme --accent-color' no key containing 'accent' exists in ~/.config; 'a one-off tint, not a setting'. 04 takeaway 10: each switch re-applies the whole appearance set. Plan section 6: tokens are 'generated into ... the splash and the wallpaper'. 01 section 6.3: name variants with generic colour words.

Change: Put presets in version 1 as pairs of values (one for dark, one for light) generated from the tokens. Choose the mechanism by a rig test: either swap the two installed colour files for pre-generated per-accent versions and re-apply (survives every switch natively and leaves System Settings' accent as the user's own override), or have the tool write the variant's value to AccentColor on each switch. Let the splash read the accent from the live palette. Either make 'no accent colour in the wallpaper' a composition rule or render the wallpaper per preset. Name presets Orange, Lavender, Sage, Pink, Gray, Green, Red. Ask 'which bezel colour?' once in the installer.

## 6. (major) Section 3 ('Uninstalling returns the desktop to how it was'), section 5 install step 3 and Uninstall, milestone 1 done-criterion

The 'exact starting state' promise cannot be met with what the installer records. Applying a Global Theme deletes the user's own values for colour scheme, icon theme, Plasma Style, cursor, decoration and splash. The installer records only the previous Global Theme, wallpaper and accent, and the change ledger covers only the script's own single-key writes. A user who ran Breeze Dark with a different icon theme or their own colour scheme gets plain Breeze Dark back. This audience customises, and the plan calls clean uninstall its real differentiator.

Evidence: 04 section 2.1: 'Applying a theme discards the user's own value for every key the theme provides ... No undo, no backup'. 10 section 3.3 (test T20): user-level ColorScheme, icon theme, widgetStyle, decoration theme, cursorTheme, Plasma Style name and splash keys are 'removed' after apply.

Change: Before the first apply, save the user-layer values of every key a Global Theme may reset, plus the contents of ~/.config/kdedefaults, and restore them after switching back to the previous theme. Add a Tier 1 test whose starting state has per-item overrides. Until that passes, word the promise as 'returns to your previous Global Theme and undoes every extra'.

## 7. (major) Section 4.4 extras table, 4.8 ('follows Bezel for free', 'out of scope for version 1'), decision 8, section 12

The package stops at the desktop. The lock screen shows Bezel's wallpaper only if it was never configured, and the extras table has no lock-screen entry although the research asked for one twice. The login screen, the first thing seen at every boot, is left out and unscheduled, while the research's own architecture had it as one optional administrator step. For 'a full package' a custom login theme can wait; silence cannot.

Evidence: 03 recommendation 9 and 05 section 7 (Tier 1 table): detect and replace an explicitly set lock-screen wallpaper in kscreenlockerrc. 08 B.7 and B.8: TUXEDO presets a lock-screen wallpaper in /etc/skel and Nobara ships /etc/xdg/kscreenlockerrc. 03 D7 and recommendation 10, 07 recommendation 9, 06 R5: 'background plus settings sync' as the single optional privileged step, the same on SDDM and Plasma Login Manager. 03 C1.2: fresh Fedora KDE installs since 44 use Plasma Login Manager; after 'Apply Plasma Settings' the greeter shows the user's colours, the wallpaper chosen on that page is copied for it, and a Plasma Style installed only in the home directory is not visible to it. 01 section 7: boot and login continuity is a recurring community wish.

Change: Add 'lock-screen wallpaper' to extras (on, under the same opt-out as the desktop wallpaper, recorded). In version 1 give the login screen a README section with the two clicks (choose the Bezel wallpaper on the Login Screen page, press 'Apply Plasma Settings', enter the administrator password), say exactly what results, and have 'bezel doctor' print the hint. Schedule the scripted step ('bezel login', one privileged call, skipped on image-based systems) for 1.1 instead of leaving it undated.

## 8. (major) Section 3, section 4.8 composition rules, milestone 0

The plan carries Framework's principles and the orange, but not the visual vocabulary the research collected, and it states no signature idea. The hardware rule 'no hairlines, build on fills' silently overrules the brand research's 'thin outlines around surfaces' and 'visible structure', which is the motif the project is named after. As written, 'recognisably for Framework hardware' rests on one colour and a name.

Evidence: 01 'Design vocabulary': the frame, one accent at a time, exploded and layered views, module grid, translucency with structure visible, dot matrix, machined neutrals; principle 6 'visible structure: thin outlines and clear layering over heavy shadows and blur'; 'open territory' the community has not used (Expansion Card silhouettes, Desktop tile grids, Input Module strips, LED-matrix dots, fastener motifs). 01 'Things to avoid': a straight Prism clone, and any near-copy of the gear ('a six-lobed gear with a round hole is the logo in all but name'). None of this is in the plan; 4.8 gives only technical composition rules.

Change: Add half a page, 'Design vocabulary', to section 3: the motif table, the open territory and the avoid list. Require the milestone 0 brief to name one signature idea that survives a wallpaper change (for example the frame drawn as a ring of at least 2 logical pixels around popups and the panel, with the accent used on the frame only) and test it in the look spike. Add acceptance criteria for the mark: original, unlike the gear, checked against existing icon sets.

## 9. (major) Sections 4.3, 4.4 and 5 (install steps 6 to 8), headline command (line 262)

'Super easy' is undercut by the number of questions and by loose ends. Counting 4.3 and 4.4 the installer can ask five things (extras, panel look, accent, follow mode, layout); section 5 lists two and a mention. The headline pipes the script into a shell, so the terminal is not the script's input and flags need the 'bash -s --' form; the plan does not say how prompts are read. Answers are not stored, so follow mode, which runs unattended, cannot 'ask' about the accent or remember that the user kept their own wallpaper. The headline fetches from the main branch, not from a release.

Evidence: Plan line 148 ('asks first', 'offers the layout'), lines 177 and 180 ('Asks'), lines 274 to 276. 06 R3: bootstrap 'from a tagged release' with a checksum, and 'non-interactive by default with safe defaults'. 05 recommendation 5: 'each item gets its own on/off switch in a small config file'.

Change: At most two questions: 'Apply Bezel now? [Y/n]' (theme, pairing, wallpapers, extras and follow mode together) and the layout offer, with the bezel colour as an optional third. Everything finer goes through 'bezel' afterwards. Read prompts from the terminal device and fall back to defaults when there is none. Store every choice in a small preferences file that follow mode replays. Pin the headline to the latest release. Acceptance test: new Fedora KDE account, one pasted command, at most two key presses, finished in under a minute, both themes listed in System Settings.

## 10. (major) Header line 3, section 7, compatibility table wording ('Bezel 1.x: Plasma 6.6 to 6.8')

'Plasma 6.6 to 6.8' will be out of date on release day. Plasma 6.9 ships in under eight weeks and no artwork exists yet, so 1.0 will not come first; 6.7 and 6.8 stop receiving fixes by mid-March. The distributions that lead Framework's own polls are rolling and Fedora follows the current release, so most of the audience will be on 6.9 at launch.

Evidence: verification/C-external-facts.md section 1: 6.9 Beta 1 on 2027-01-19, 6.9.0 on 2027-02-23, last 6.7 on 2027-01-19, last 6.8 on 2027-03-16; 'after 2027-03-16 the only maintained series are 6.9 and the 6.6 LTS'. 01 takeaway 15: CachyOS 119 and Arch 103 of 888 votes. 06 section 3: Fedora 44 and 45 are both on 6.8.4. 06 section 2.1: 6.9 adds system colours for Adwaita applications (which changes the README honesty table), a new Task Switching page and rearrangeable tray icons.

Change: State the target as 'Plasma 6.6 (long-term support) and the current release; 6.9 at launch', with 6.7 and 6.8 as best effort. Put the 6.9 beta image into the rig in milestone 1. Add one sentence of support policy: the long-term-support release plus the latest, for the life of Bezel 1.x.

## 11. (major) Section 3 hardware constraints, 4.7, section 8 Tier 2, milestones 3 and 6, section 12 ('touch-friendly layout variant', 'per-model defaults')

The Laptop 12 is the one Framework that ships Plasma from the factory, yet its only treatment is one checklist line; a touch variant and per-model defaults are deferred, and the single planned panel change makes its touch target smaller. No milestone has a touch criterion (enlarged controls and tray icons in touch mode, the on-screen keyboard covering the lower part of a 1280x800 screen, title-bar button size). For the Framework Desktop, layout behaviour with two or more screens is untested and has no criterion, and its most used system does not start from Breeze.

Evidence: 01 takeaway 1 and section 5.2: the Laptop 12 is pre-loaded with Fedora KDE, has the highest Linux share, and 'touch, pen and tablet mode are therefore first-class use cases'. 02 section 6.1: the Plasma Style 'must look right with enlarged controls, and its panel must tolerate larger tray icons'. 02 section 6.2 and recommendation 10: at least 44 px and larger title-bar buttons for a Laptop 12 flavour. 10 section 8: multi-monitor layout reset untested. 01 takeaway 15: Bazzite is first on the Desktop. 08 B.10: reading the model from /sys/class/dmi without root has a Valve precedent.

Change: In version 1, read the model only to choose two values on the Laptop 12 (panel thickness, Breeze title-bar button size), with a '--touch' flag for everyone else; never to refuse. Add to milestone 3: correct in forced touch mode at 1280x800. Add to milestone 6: correct with two screens and after unplugging one. Recruit one Laptop 12, one Laptop 16 and one Desktop owner in a beta (finding 15).

## 12. (major) Sections 2, 3 and 7, 'Where to look things up', line 6

The owner asked to understand Framework and how Plasma theming and versioning work. Section 2 answers 'theme or full rice' well. The rest is one sentence on Framework, three lines on versions and a pointer to files of 65 to 130 kB. A non-specialist meets more than a dozen undefined terms (Global Theme, Plasma Style, KWin, Aurorae, Kvantum, Union, libadwaita, kdedefaults, systemd user unit, tokens and more) and finds no single place that says, for each thing on screen, who draws it and whether it can be changed. The term 'long-term support' never appears although it is the reason for the 6.6 floor. Line 6 points to a 'Corrections' section that research/README.md does not have; that file still says research is in progress.

Evidence: 01 holds the product lineup, the KDE Patron and Fedora KDE facts, the Prism story and the do and do-not list; none is summarised in the plan. 03 section A holds the layer table. verification/C-external-facts.md item 1a confirms 6.6 is the long-term-support series until about February 2029.

Change: Add a two-page primer before section 2: 'Framework in brief' (mission, the five product lines, its relationship with KDE, what an unofficial project may use); 'How Plasma is themed' (one table: what you see, which layer draws it, whether Bezel changes it now, later, or only with compiled code or administrator rights); 'How Plasma versions work' (what 6.8.4 means, three feature releases a year, the long-term-support series, what an update can break and what Bezel does about it); and a glossary. Fix the README pointer and status line.

## 13. (major) Section 11

There are ten decisions; the heading promises a recommendation for each and decision 6 has none. Decisions 1 and 2 are written for a specialist, with no options and no consequences: decision 1 does not say that 'tied to where the project lives' puts the owner's account name permanently into an id on every user's disk. Decisions 5 and 6 cannot be made on paper. Decisions 8 and 9 do not block milestone 0 or 1. The decisions that matter most for the result are missing.

Evidence: 02 recommendation 3 recommends a 40 px floating bottom panel; 02 section 4.5 and open question 10: a non-floating top bar is the risky case on the rounded-corner 2.8K panel. 06 section 11.2 recommends 'bezel-kde' for repository and packages while the plan's URL uses 'kde-bezel'. 06 section 11.3: the name 'Bezel' was checked only on the KDE Store and the AUR.

Change: Give each decision the same form: plain question, two or three options, what each means for users and for upkeep, recommendation. Recommend the floating bottom panel for decision 6 and say why. Offer a neutral project namespace for decision 1. Add these decisions: visual direction, chosen from rendered options; whether the installer offers the layout and with what default; who makes the artwork and under what terms; repository and package name plus a wider name check; which devices and systems the owner can test on; whether packages are maintained at 1.0; where to announce and whether to tell Framework first.

## 14. (major) Section 4.4 row 'Animation speed' (default on), 4.3 safety rules, the splash

Plasma's only reduced-motion switch is the animation factor at zero. The animation extra is on by default and writes a Bezel value, which would switch animations back on for people who turned them off, for as long as Bezel is installed; the ledger undoes it only on uninstall. The same applies to anyone who chose a slower speed or larger title-bar buttons. The plan checks contrast but has no other accessibility rule.

Evidence: 05 section 2.1 (line 294): AnimationDurationFactor=0 is 'Instant', 'there is no separate reduced-motion switch', and the value is reported to Qt and GTK applications as reduced motion. 09 section 7: KDE's guidelines require everything to adapt 'when animations are globally disabled'.

Change: Add a safety rule: a feel extra is written only when the current value is Plasma's default; otherwise it is skipped and reported ('kept your setting'). Never change a factor of zero. The splash shows a still frame when the factor is zero. Add a short accessibility section: contrast per variant and per accent, focus indicator at 3:1, reduced motion, status colours never told apart by hue alone.

## 15. (minor) Milestones 7 and 8, section 4.3 command list

Version 1.0 includes AUR and Fedora packages, verification on four systems, and a command with nine sub-commands including a self-updater, repair and migrations, for one maintainer, with no estimates, no cut line and no beta. System packages also need a per-user first-run path the plan does not describe, because pairing, extras and follow mode are per-user.

Evidence: 06 R6 calls packages the 'second wave': 'each channel is a maintenance obligation; do not start one that will not be kept current', and 'ship the same script in the package as an apply-only command'. 08 S.5: installer scripts are a continuous burden ('catppuccin: 6 installer-related entries in 2026 alone'). 02 recommendation 13: a check on a real Laptop 16 by a volunteer is worth asking for before release.

Change: Make 1.0 script and release archive only; move packages after 1.0, on demand. Make 'bezel update' re-run the installer instead of carrying its own download logic. Add a must, should, could table so cuts are decided in advance. Add a public 0.9 beta before milestone 7, announced to Framework owners, to find testers for the models the owner does not have. Add a per-Plasma-release upkeep checklist with a time budget.

## 16. (minor) Section 9

Order: milestone 1 builds tokens and generators before the palette's structure is known (two variants times several accents, terminal colours, status colours), so the token format is likely to be redone in milestone 2. Milestone 3 draws the panel background before the panel concept is built in milestone 6, although a top bar, a dock and a bottom panel need different frames. The riskiest promise, follow mode, is first exercised in milestone 5 though it needs no artwork. Criteria: 'reviewed on real hardware' names no reviewer, configuration or pass mark; no criterion checks the owner's own sentence end to end; none checks that the install command is visible without scrolling; the previews that section 4.2 requires have no milestone before 7.

Evidence: 09 section 2.6: panel-background has optional north, south, east, west and floating frames and thick margins that depend on panel position. Plan line 140: each package must ship previews or System Settings shows Breeze's. 06 section 8.2: 'the install command is visible without scrolling on a laptop screen'.

Change: Do milestone 1 with hand-written files and placeholder previews and introduce generators in milestone 2. Prototype the layout before the Plasma Style. Test follow mode right after milestone 1. Add criteria: the recorded end-to-end run from finding 9; the README top fits a 1280x800 screen; each visual milestone names its reference configurations and who signs off.

## 17. (minor) Sections 5 and 6, milestone 7

Missing for a public project: a contribution guide; an issue form (device, display scale, Plasma version, output of 'bezel doctor --report'); a code of conduct; a security contact and signed release tags for a project whose headline is a piped installer; a credits and provenance file for every asset; a stance on translations (theme names and descriptions are translatable; script output and README are not addressed); the full non-affiliation and trademark sentence in the README, the store text and each package description; and an announcement plan.

Evidence: 01 section 6.3: disclaimer wording and 'keep provenance records for every asset'. 01 recommendation 9 and section 5.4: announce in a new topic in the Framework community's Linux category because both request threads are closed, tell Framework, and follow their preferences. 04 section 8 and 09 section 1.1: Name[xx] and Description[xx] are supported. 06 R8: signed tags and checksums. /home/user/kde-bezel/README.md still has 'Contributing: TODO'.

Change: Add a 'Project' section listing these files and decisions and make them part of milestone 7's criteria. Decide 'English only at 1.0, metadata structured so translations can be added'.

## 18. (minor) Decision 9, section 12

The only documented demand from Framework owners for a Plasma theme is for the look in the Laptop 13 Pro launch photos. The plan defers a 'Prism-like variant' to after 1.0 without saying that a faithful one is impossible on the Breeze engine (square corners on every control, 1 px strokes, monospace everywhere), so the later promise may disappoint, and the launch has nothing to say to that audience.

Evidence: 01 section 5.4: two forum threads (1,280 and 474 views) asked for that look on KDE and got no Plasma answer. 08 recommendation 7: offer a Prism-inspired accent or palette preset with attribution 'because the community has explicitly asked'. 09 sections 4.2 and 7: window and widget radii are fixed in Breeze's code.

Change: In version 1 ship the lavender preset and say in the README what it is and is not. Rename the later item to what is achievable: a sharp-cornered shell style with the lavender preset and an optional monospace font, credited to Prism's authors. Address that audience in the announcement.

## 19. (minor) Lines 40, 129 to 133, 221, 262, section 1

Small errors that will confuse a reader or a later editor. 'Two of the owner's specific questions' introduces three. 'Bezel Light differs in two lines only', although the splash line names the dark package, so either three lines differ or the light theme shows the dark splash; that should be a stated choice. 'Plasma's default 44' against the rig's 46. The headline URL uses 'kde-bezel' where 06 recommends 'bezel-kde'. Section 1 says nothing is written outside the home directory while milestone 7 ships system packages.

Evidence: Plan lines 40 to 44, 129 to 133, 221 and 262; 10 line 308; 06 section 11.2.

Change: Correct each, and state the splash choice for the light theme explicitly.

## Keep

- The three-mechanism split in section 2 (native Global Theme, recorded extras, consented layout) and the honest answers on latency and animation speed.
- Breeze application style, Breeze window decoration and Breeze GTK as the engine, with no Kvantum, Aurorae or compiled code in version 1. Sharp rendering at Framework's fractional scales and the maintenance record in 08 S.5 both depend on it.
- No Framework logo, wordmark or look-alike; 'Framework' in no theme name or package id; 'designed for Framework computers' in descriptions; an original mark.
- Each Global Theme sets exactly Breeze's own key set (no fonts, border size, title-bar button order or task switcher), so choosing Breeze again overwrites every one of them.
- User-level only: no root, no network after the download, one recorded key per write, undo only where the value is still Bezel's, dry run, same result when run twice, refusal to run as root.
- The never-touched list in section 4.4 (display scale, fonts, refresh rate, colour profile, touchpad, power, shortcuts and the rest).
- One Plasma Style without its own colours, one wallpaper package with light and dark image sets, and the light/dark pairing written at install, so switching stays native; wallpapers pixel-exact for 3:2 and 16:10 from one vector source with a centre-safe composition.
- The layout never replaces panels without explicit consent and a snapshot; the README table of what follows Bezel fully, partly or not at all; Plasma 6.6 as the floor.

## Notes

WHAT WILL LOOK OR FEEL DIFFERENT FROM STOCK PLASMA UNDER THE PLAN AS WRITTEN (default install, extras accepted, layout not taken)
1. All colours in Qt and KDE applications, the Plasma shell, title bars and GTK 3 and 4 applications; selection, focus and links in the accent; folder icons tinted by the accent.
2. Background shape of panels, popups, tooltips and desktop widgets (radius, outline, shadow, opacity), within roughly Breeze's own geometry.
3. Desktop wallpaper; the lock-screen wallpaper only if the lock screen was never configured.
4. Splash at login.
5. Animation speed; Breeze window shadow, outline, title-bar button size and title alignment.
6. Panel thickness, 46 to 40 pixels, if the user accepts 'panel look'.
7. Kate and KWrite colours; Konsole only on opt-in.
8. The dark/light toggle stays inside the Bezel pair.

WHAT WILL NOT
1. Shape of every application control (buttons, check boxes, sliders, tabs, menus, scroll bars): Breeze.
2. Window frame: Breeze title bar, button glyphs and 5 px corners.
3. Icons and cursor: Breeze. The launcher button keeps the Plasma or distribution logo.
4. Panel arrangement and widgets, unless the opt-in layout is taken.
5. Controls inside shell popups (task indicators, list highlights, buttons, switches, sliders, popup headers): Breeze artwork, recoloured.
6. Lock-screen layout, logout screen, on-screen displays, notifications, KRunner, the Alt+Tab switcher: Breeze, recoloured.
7. Login screen and boot splash: untouched.
8. Fonts and sounds.
9. libadwaita applications (light/dark and accent only), Flatpak GTK applications, browsers, Electron applications.
10. The terminal, unless opted in.
Verdict: recognisable mainly by the wallpaper and orange on graphite; not yet recognisably its own thing, and recognisably 'for Framework' only through one colour and the name.

LEVERS RANKED BY IMPACT PER UNIT OF MAINTENANCE (all user-level, no root, data only)
1. Signature panel layout, offered in the installer after an automatic snapshot, applied to panels only, pinned applications carried over. It changes the silhouette of the desktop, uses stock widgets, and costs about one fix a year (08 S.5).
2. Bezel mark on the launcher button. One SVG, always on screen; it answers the gear printed on the Super key without using it.
3. Bezel-colour accent presets with a light and a dark value each, asked once at install; splash and wallpaper follow. This is the project's concept and costs a table of values.
4. Three more Plasma Style files: task indicator, list highlight, popup header. Visible in every panel and popup; 09 puts the whole set at 8 to 12 SVGs.
5. Lock-screen wallpaper in extras, plus the two-click login-screen path documented; the scripted administrator step in 1.1.
6. A stronger non-destructive 'panel look' for people who keep their panels (mark, alignment, margins), replacing the thickness change.
7. Splash with an original animated mark that honours reduced motion (already in version 1; give it an acceptance criterion).
8. Konsole light and dark profiles offered in the main install question when the user is still on Konsole's default profile.
9. After 1.0, as an optional stronger tier: a sharp-cornered shell style with the lavender preset and an optional monospace font (the closest honest answer to the Prism requests); a Union style once upstream drops 'in development'.
Not worth it: custom cursors (about 115 names, least noticed), a sound theme, a custom Alt+Tab switcher (private QML interfaces), Aurorae or Kvantum, forked lock or logout screens.

ANSWERS TO THE THREE SCOPE QUESTIONS
- Login screen out of version 1: acceptable for a custom login theme; not acceptable to leave the login screen unmentioned and undated. Version 1 should document the two-click path and say what it gives; 1.1 should script it as one optional administrator step.
- Layout opt-in: compatible with the owner's words only if the installer actually offers it (one question, snapshot first, one-command restore). As written it is a separate command most users will never run, while the screenshots will show it.
- Accent variants named after bezel colours: yes, in version 1, under plain colour words, with a light and a dark value each.

THE FIVE CHANGES MOST LIKELY TO DELIGHT THE OWNER
1. Before any tooling, spend two or three days putting two or three real candidate looks on the owner's own laptop (throwaway user account) and decide from screenshots, not from a paper brief.
2. Make the layout and the Bezel launcher mark part of the normal install offer, safely (snapshot, panels only, pinned applications kept), and show in the README exactly what the default install produces.
3. Make 'swap the bezel' real in version 1: the installer asks for the bezel colour, each preset has light and dark values, and wallpaper and splash follow.
4. Close the continuity and trust gaps: lock-screen wallpaper in extras, the login-screen path documented now and scripted in 1.1, and an uninstall that restores the user's individually chosen icons, colours, cursor and decoration, not only the previous Global Theme.
5. Add a two-page plain-language primer (Framework in brief, how Plasma theming and version numbers work, the 'what changes and what cannot' table, a glossary), rewrite the decisions with options and consequences, and state the target as Plasma 6.6 long-term support plus the current release (6.9 at launch).

FILES READ
/home/user/kde-bezel/research/PLAN.md; /home/user/kde-bezel/research/01 to 10 (takeaways, recommendations and the sections cited); /home/user/kde-bezel/research/verification/C-external-facts.md (A and B were still empty); KDE source under /tmp/claude-0/s/451550809136/scratchpad/src (panelview.cpp, shellcorona.cpp, colorsapplicator.cpp, kickoff main.xml, the default panel template, tabbox).
