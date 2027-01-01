# Plasma 6.6 check: does the design hold on the minimum version?

Verified against: Plasma 6.6 on Ubuntu 26.04 "resolute" packages (exact versions: section F1) · Tested: 2027-01-01

Status: IN PROGRESS (rig being built). Rig: `/tmp/claude-0/s/451550809136/scratchpad/lab66/`. Scripts: `research/lab/plasma66/`.

## Verdicts

| id | question | answer | evidence |
|---|---|---|---|
| F1a | Does a Plasma 6.6 session run in a chroot here? | Yes: Plasma 6.6.7, KWin 6.6.7, Frameworks 6.24.0, Qt 6.10.2 from resolute + resolute-updates | F1 |
| F1b | Does KWin 6.6 composite without GPU and udmabuf? | **Yes, with QPainter** (6.8 cannot). Run inside Xvfb it gives real full-desktop screenshots | F1, `lab/plasma66/shots/` |

(working notes) KWin ScreenShot2 needs OpenGL (answers "cancelled" under QPainter) -> capture Xvfb -fbdir instead.
| F2-wall | Plasma Style plasmarc `defaultWallpaperTheme=NAME` without lnf [Wallpaper] | **BROKEN on 6.6 and 6.7 (falls to Next), works on 6.8.4**. Fix: symlink ~/.local/share/NAME -> wallpapers/NAME works on both | results/f2-default-6.6.txt, f2-default-6.8.txt, f2-wallpaper2.txt |
| F2-refresh | live refresh of empty Image | one evaluateScript that writes Image=something then Image="" ; reloadConfig and wallpaperPlugin toggle do not work | f2-wallpaper2.txt |

(working notes) 6.6 vs 6.8.4: fonts not applied; no ColorSchemeHash on apply; Header/Inactive kept; no --include-globals/--dump in kreadconfig6 6.24; DarkModeControl absent in 6.6 (from 6.7); extra files Trolltech.conf gtkrc gtkrc-2.0 written; real accent-from-wallpaper works live in this rig; wallpaper picks identical.
Kubuntu: system layer /usr/share/kubuntu-default-settings/kf5-settings in XDG_CONFIG_DIRS sets LookAndFeelPackage=org.kubuntu.desktop and DefaultLight/Dark pair; layout script writes Image=file:///usr/share/wallpapers/Kubuntu#day-night explicitly (light/dark variants: no fragment). curl, wget, jq, git, qdbus6, kreadconfig6, kpackagetool6 in the ISO manifest; inotify-tools not.
| F5 | stale style cache on 6.24? | no practical problem: running session shows old until Global Theme re-applied (works when file date changed); restart plasmashell or switch style away/back always refreshes even with identical dates | results/f5-*.txt |
| F3 | panel scripting | all properties work; floatingApplets assignment is a silent no-op (JS expando), property undefined -> feature test `panel.floatingApplets !== undefined`; applicationVersion gives "6.6.7"; plasmashellrc is flushed late | results/f3-scripting.txt |
