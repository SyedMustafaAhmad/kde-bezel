#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Checks that need no Plasma. Exit status 1 and a list of problems if anything is wrong."""
import configparser
import json
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "build"))
from palette import ACCENTS, VARIANTS, VERSION, contrast, palette, qgray  # noqa: E402

SHARE, problems = ROOT / "dist/share", []


def need(ok, text):
    if not ok:
        problems.append(text)


def ini(path):
    c = configparser.RawConfigParser(strict=False, delimiters=("=",))
    c.optionxform = str
    c.read_string(re.sub(r"^\[(.*)\]$", lambda m: "[" + m[1].replace("][", "/") + "]", path.read_text(), flags=re.M))
    return c


for m in SHARE.rglob("metadata.json"):
    k = json.loads(m.read_text())["KPlugin"]
    need(k["Id"] == m.parent.name, f"{m}: Id differs from its folder")
    need(k["Version"] == VERSION, f"{m}: version is not {VERSION}")

for v in VARIANTS:
    t = v.capitalize()
    pkg = SHARE / f"plasma/look-and-feel/bezel.{v}"
    need(json.loads((pkg / "metadata.json").read_text()).get("KPackageStructure") == "Plasma/LookAndFeel", f"{pkg}: would not be listed")
    d = ini(pkg / "contents/defaults")
    need((SHARE / f"color-schemes/{d['kdeglobals/General']['ColorScheme']}.colors").exists(), "colour scheme missing")
    need((SHARE / f"plasma/desktoptheme/{d['plasmarc/Theme']['name']}/plasmarc").exists(), "Plasma Style missing")
    need("Wallpaper" not in d, "the wallpaper must not be named in defaults (see CLAUDE.md)")
    for f in ("preview.png", "fullscreenpreview.jpg", "splash.png"):
        need((pkg / "contents/previews" / f).exists(), f"{pkg.name}: {f} missing")
    need((qgray(palette(v)["window"]) < 192) == (v == "dark"), f"{v}: Plasma would take it for the other variant")

    style = SHARE / f"plasma/desktoptheme/bezel-{v}"
    for f in style.rglob("*.svg"):
        rel, text = f.relative_to(style).as_posix(), f.read_text()
        ids = {e.get("id") for e in ET.fromstring(text).iter()}
        need('id="current-color-scheme"' in text, f"{rel}: would not follow the colour scheme")
        if rel.endswith("background.svg") or rel.endswith("tooltip.svg"):
            need(rel.startswith("solid/") or (style / "solid" / rel).exists(), f"{rel}: no solid/ twin")
            need({"topleft", "top", "topright", "left", "center", "right", "bottomleft", "bottom", "bottomright"} <= ids, f"{rel}: frame incomplete")

    sizes = {x: sorted(p.name for p in (SHARE / f"wallpapers/Bezel/contents/{x}").iterdir()) for x in ("images", "images_dark")}
    need(sizes["images"] == sizes["images_dark"], "light and dark wallpapers differ in sizes")

    for a in ACCENTS:
        c = ini(ROOT / f"dist/accents/{a}/color-schemes/Bezel{t}.colors")
        rgb = lambda s: "#" + "".join(f"{int(x):02x}" for x in s.split(","))
        for g in (s for s in c.sections() if s.startswith("Colors:")):
            need(len(c[g]) == 12, f"{t} {a} [{g}]: {len(c[g])} keys instead of 12")
            for k, s in c[g].items():
                if k.startswith("Foreground"):
                    r = contrast(rgb(s), rgb(c[g]["BackgroundNormal"]))
                    need(r >= 4.5, f"{t} {a} [{g}] {k}: contrast {r:.2f}")
        kate = json.loads((ROOT / f"dist/accents/{a}/org.kde.syntax-highlighting/themes/bezel-{v}.theme").read_text())
        need(kate["editor-colors"]["BackgroundColor"] == rgb(c["Colors:View"]["BackgroundNormal"]), f"{t} {a}: Kate would not pick its theme")

need("Framework" not in (SHARE / "plasma/look-and-feel/bezel.dark/metadata.json").parent.name, "no Framework in ids")
r = subprocess.run([sys.executable, str(ROOT / "build/build.py"), "--check"], capture_output=True, text=True)
need(r.returncode == 0, r.stderr.strip())
for s in ("bin/bezel", "install.sh"):
    need(subprocess.run(["sh", "-n", str(ROOT / s)]).returncode == 0, f"{s}: syntax error")

print("\n".join(problems) if problems else "lint: everything is in order")
sys.exit(bool(problems))
