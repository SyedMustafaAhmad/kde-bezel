#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Builds everything Bezel installs into dist/, from src/ and the tokens.

    python3 build/build.py            write dist/
    python3 build/build.py --check    fail if dist/ is out of date (used by CI)

dist/share/            what goes to ~/.local/share
dist/accents/NAME/     the files that differ for that bezel colour; copied over dist/share
                       (wallpapers are not repeated: `bezel accent` swaps their three accent tones)
"""
import filecmp
import json
import shutil
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import artwork
import colors
import style
from palette import ACCENTS, DEFAULT_ACCENT, ROOT, TOKENS, VARIANTS, VERSION, mix, palette

URL = "https://github.com/SyedMustafaAhmad/kde-bezel"
AUTHOR = [{"Name": "Bezel contributors"}]
LICENSE_ART, LICENSE = "CC-BY-SA-4.0", "GPL-3.0-or-later"
IDS = TOKENS["ids"]
NOTE = "Unofficial; designed for Framework computers, not affiliated with Framework."


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def meta(ident, name, desc, licence=LICENSE, **extra):
    return json.dumps({"KPlugin": {"Authors": AUTHOR, "Category": "", "Description": desc, "Id": ident, "License": licence,
                                   "Name": name, "Version": VERSION, "Website": URL}, **extra}, indent=4, ensure_ascii=False) + "\n"


def defaults(variant):
    """Exactly the keys stock Breeze sets, so that choosing Breeze again overwrites every one of them.

    The wallpaper is declared by the Plasma Style instead of here: when a Global Theme is deleted in System
    Settings, Plasma deletes the wallpaper this file names, and the other variant would lose it."""
    title = colors.TITLE[variant]
    return f"""[kdeglobals][KDE]
widgetStyle=Breeze

[kdeglobals][General]
ColorScheme=Bezel{title}

[kdeglobals][Icons]
Theme={'breeze-dark' if variant == 'dark' else 'breeze'}

[plasmarc][Theme]
name=bezel-{variant}

[kcminputrc][Mouse]
cursorTheme=breeze_cursors

[kwinrc][org.kde.kdecoration2]
library=org.kde.breeze
theme=Breeze

[ksplashrc][KSplash]
Theme={IDS[variant]}
"""


def wallpaper_shades(accent):
    """The three accent tones in the wallpaper; `bezel accent` swaps them in place."""
    a = TOKENS["accents"][accent]
    return a, mix(a, "#000000", .24), mix(a, "#000000", .42)


def themed(share, accent, wallpapers=True):
    """Files that carry the accent colour."""
    for v in VARIANTS:
        p, title = palette(v, accent), colors.TITLE[v]
        write(share / f"color-schemes/Bezel{title}.colors", colors.colour_scheme(p))
        write(share / f"org.kde.syntax-highlighting/themes/bezel-{v}.theme", colors.kate(p))
        q = (ROOT / "src/look-and-feel/Splash.qml").read_text()
        q = q.replace("@TEXT@", p["text"]).replace("@ACCENT@", p["accent"]).replace("@GROUND@", "#17171a" if v == "dark" else "#e4e7eb")
        write(share / f"plasma/look-and-feel/{IDS[v]}/contents/splash/Splash.qml", q)
        for size in artwork.SIZES if wallpapers else ():
            write(share / f"wallpapers/Bezel/contents/{'images_dark' if v == 'dark' else 'images'}/{size}.svg", artwork.wallpaper(size, v, accent))
    write(share / "wallpapers/Bezel/metadata.json", meta("Bezel", "Bezel", "An exploded laptop and the part you swap", LICENSE_ART, **{
        "X-KDE-PlasmaImageWallpaper-AccentColor": {"Light": palette("light", accent)["accent"], "Dark": palette("dark", accent)["accent"]}}))
    write(share / "icons/hicolor/scalable/apps/bezel-launcher.svg", artwork.mark("#8d8d96", palette("dark", accent)["accent"], 48))


def build(out):
    share = out / "share"
    panel = (ROOT / "src/look-and-feel/panel.js").read_text()
    for v in VARIANTS:
        pkg, title = share / f"plasma/look-and-feel/{IDS[v]}", colors.TITLE[v]
        write(pkg / "metadata.json", meta(IDS[v], f"Bezel {title}", f"Graphite and one swappable bezel colour. {NOTE}" if v == "dark"
              else f"Silver and one swappable bezel colour. {NOTE}", KPackageStructure="Plasma/LookAndFeel"))
        write(pkg / "contents/defaults", defaults(v))
        write(pkg / "contents/layouts/org.kde.plasma.desktop-layout.js", panel + """
bezelPanel();
var all = desktopsForActivity(currentActivity());
for (var i = 0; i < all.length; i++) {
    all[i].wallpaperPlugin = "org.kde.image";
}
""")
        for f in (ROOT / "assets/previews" / v).glob("*"):
            (pkg / "contents/previews").mkdir(parents=True, exist_ok=True)
            shutil.copyfile(f, pkg / "contents/previews" / f.name)
        ps = share / f"plasma/desktoptheme/bezel-{v}"
        write(ps / "metadata.json", meta(f"bezel-{v}", f"Bezel {title}", f"Framed panels and popups that follow the colour scheme. {NOTE}", **{"X-Plasma-API": "5.0"}))
        write(ps / "plasmarc", "[AdaptiveTransparency]\nenabled=true\n\n[Wallpaper]\ndefaultWallpaperTheme=Bezel\n")
        for name, draw in style.files(v).items():
            write(ps / name, draw())
        p = palette(v)
        write(share / f"konsole/Bezel{title}.colorscheme", colors.konsole(p))
        write(share / f"konsole/Bezel {title}.profile", colors.konsole_profile(p))
    write(share / "bezel/panel.js", panel)
    themed(share, DEFAULT_ACCENT)
    for a in ACCENTS:
        themed(out / "accents" / a, a, wallpapers=False)
    write(out / "share/bezel/VERSION", VERSION + "\n")
    write(out / "share/bezel/accents", "".join(" ".join((a, *wallpaper_shades(a))) + "\n" for a in ACCENTS))


def same(a, b):
    c = filecmp.dircmp(a, b)
    if c.left_only or c.right_only:
        return False
    _, bad, err = filecmp.cmpfiles(a, b, c.common_files, shallow=False)
    return not bad and not err and all(same(Path(a) / d, Path(b) / d) for d in c.common_dirs)


if __name__ == "__main__":
    dist = ROOT / "dist"
    if "--check" in sys.argv:
        with tempfile.TemporaryDirectory() as t:
            build(Path(t))
            if not same(t, dist):
                sys.exit("dist/ is out of date: run python3 build/build.py and commit the result")
        print("dist/ is up to date")
    else:
        shutil.rmtree(dist, ignore_errors=True)
        build(dist)
        print(f"built {sum(1 for f in dist.rglob('*') if f.is_file())} files, {sum(f.stat().st_size for f in dist.rglob('*') if f.is_file()) / 1e6:.1f} MB")
