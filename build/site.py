#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Builds docs/index.html (GitHub Pages) from src/site.html, the tokens and the artwork."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import artwork
from build import wallpaper_shades
from palette import ACCENTS, ROOT, VARIANTS, VERSION, palette


def art(variant):
    svg = artwork.wallpaper("3840x2400", variant, "orange", bare=True)
    for i, shade in enumerate(wallpaper_shades("orange"), 1):
        svg = svg.replace(shade, f"var(--a{i})")
    return svg.replace("<svg ", f'<svg class="art {variant}-only" role="img" aria-label="Exploded drawing of a laptop with a coloured screen bezel on top" ', 1)


page = (ROOT / "src/site.html").read_text()
data = {a: {"s": wallpaper_shades(a), **{v: palette(v, a)["accentText"] for v in VARIANTS}} for a in ACCENTS}
page = page.replace("@DARK_ART@", art("dark")).replace("@LIGHT_ART@", art("light"))
page = page.replace("@MARK@", artwork.mark("currentColor", "var(--a1)", 28)).replace("@VERSION@", VERSION).replace("@ACCENTS@", json.dumps(data))
page = page.replace("@SWATCHES@", "".join(
    f'<button class="sw" data-a="{a}" style="--c:{d["s"][0]}" aria-pressed="{str(a == "orange").lower()}"><i></i>{a.capitalize()}</button>' for a, d in data.items()))
(ROOT / "docs/index.html").write_text(page)
(ROOT / "docs/.nojekyll").write_text("")
print(f"docs/index.html: {len(page) // 1024} KB")
