# Lab notes: hands-on tests against a real Plasma userland

Verified against: Plasma 6.8.4 (KDE Frameworks 6.33.0, Qt 6.12.1; Arch Linux packages) · Researched: 2027-01-01

> Status: IN PROGRESS. This file is saved incrementally; sections marked TODO are not done yet.

## Key takeaways for Bezel

- TODO (filled in as experiments complete)

## Rig

- Host: Ubuntu 24.04 virtual machine, root, no GPU (`/dev/dri` absent), no KVM, 4 cores, 15 GiB RAM.
- Approach A (Arch Linux bootstrap chroot) is being attempted first.
- Bootstrap image: `archlinux-bootstrap-x86_64.tar.zst` from https://geo.mirror.pkgbuild.com/iso/latest/ (2027.01.01 snapshot),
  sha256 `6f1a49a4032e737ef5b48e7b111a12046d5599f8069844b8caf4cbf573985297` as published in `sha256sums.txt` there.

## Raw findings so far (interim save; will be folded into the sections above)

Rig: Arch Linux bootstrap chroot (2027.01.01 snapshot) entered through `research/lab/rig/rig.sh` (throwaway mount + PID namespaces).
Installed and confirmed by `pacman -Q`: plasma-workspace 6.8.4-1, plasma-desktop 6.8.4-2, kwin 6.8.4-3, libplasma 6.8.4-1, breeze 6.8.4-1,
aurorae 6.8.4-1, plasma-login-manager 6.8.4-1, KDE Frameworks 6.33.0 (kpackage, kconfig, kcolorscheme, ksvg), Qt 6.12.1, sddm 0.21.0-7.

E2 [tested, Plasma 6.8.4, no shell running, QT_QPA_PLATFORM=offscreen, private bus]:
- `kpackagetool6 -t Plasma/LookAndFeel -i DIR`, `-i FILE.tar.gz` and a plain `cp -r` into `~/.local/share/plasma/look-and-feel/ID/`
  produce byte-identical trees and identical apply results. No registration/index file is written anywhere.
- `plasma-apply-lookandfeel -a ID` writes ONLY a fixed whitelist of keys, and writes them to `~/.config/kdedefaults/*` (not to the user files):
  kdedefaults/kdeglobals [General] ColorScheme, font, fixed, smallestReadableFont, toolBarFont, menuFont; [Icons] Theme; [KDE] widgetStyle; [WM] activeFont
  kdedefaults/kcminputrc [Mouse] cursorTheme
  kdedefaults/plasmarc [Theme] name
  kdedefaults/ksplashrc [KSplash] Theme, Engine (Engine is forced to KSplashQML; the value in the package is ignored)
  kdedefaults/kwinrc [TabBox] LayoutName (from [kwinrc][WindowSwitcher] LayoutName); [org.kde.kdecoration2] library, theme, NoPlugin, BorderSize
  kdedefaults/package = the theme id
  ~/.config/kdeglobals: the whole bundled colour scheme (contents/colors) is copied in ([Colors:*], [ColorEffects:*], [WM], [General] ColorSchemeHash, [KDE] contrast/frameContrast), plus [KDE] LookAndFeelPackage=ID
- Adding `--resetLayout` additionally writes kdedefaults/kwinrc [Windows] Placement and BorderlessMaximizedWindows, and [org.kde.kdecoration2] ButtonsOnLeft/ButtonsOnRight
  (the last three are read from contents/layouts/defaults, not from contents/defaults).
- IGNORED (never written anywhere): [kdeglobals][KDE] AnimationDurationFactor, SingleClick; [kdeglobals][General] AccentColor, TerminalApplication;
  [kcminputrc][Mouse] cursorSize; [kwinrc][Plugins] *; [kwinrc][Effect-overview] *; [kscreenlockerrc] *; ksplashrc Engine.
- Missing components: exit code 0 and no message. Only widgetStyle (checked with QStyleFactory) and the colour scheme (file lookup) are validated and skipped when missing;
  icon theme, cursor theme, Plasma Style, decoration plugin/theme, window switcher and splash names are written blindly even if they do not exist.
- Reversibility: re-applying org.kde.breeze.desktop (with or without --resetLayout) resets colours, icons, cursor, widget style, Plasma Style, splash and decoration plugin,
  but LEAVES BEHIND in kdedefaults every key Breeze's own defaults file does not mention: all six fonts, [TabBox] LayoutName, [Windows] Placement, BorderlessMaximizedWindows,
  [org.kde.kdecoration2] BorderSize, ButtonsOnLeft, ButtonsOnRight.

## E1. Installed layouts

TODO

## E2. Global Theme apply semantics (CORE)

TODO

## E3. Headless session and layout scripting

TODO

## E4. Wallpapers

TODO

## E5. Packaging details

TODO

## E6. Small checks

TODO

## How to rebuild this rig

TODO

## How this rig could become Bezel's automated test and screenshot harness

TODO

## Recommendations for Bezel

TODO

## Open questions and things to test

TODO
