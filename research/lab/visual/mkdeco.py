#!/usr/bin/env python3
"""mkdeco.py FIXTURE_HOME - crude TEST material: Aurorae v2 SVG decoration "VisDeco" (12 px corners, 2 px outline, colour-scheme classes),
Union style "vistest" (the shipped Breeze CSS with --corner-radius changed to 12px) and a Global Theme with a splash."""
import json, os, re, shutil, sys
import stylegen as s
home = sys.argv[1]; share = home + "/.local/share"
d = f"{share}/aurorae/themes/VisDeco"; os.makedirs(d, exist_ok=True); m = 20      # m = padding for the drawn shadow
open(d + "/metadata.desktop", "w").write("[Desktop Entry]\nName=VisDeco test\nX-KDE-PluginInfo-Name=VisDeco\nX-KDE-PluginInfo-Version=0.0.1\nX-KDE-PluginInfo-License=CC0-1.0\n")
open(d + "/VisDecorc", "w").write("[General]\nActiveTextColor=255,255,255,255\nInactiveTextColor=150,150,150,255\nTitleAlignment=Left\n\n[Layout]\nBorderLeft=4\nBorderRight=4\nBorderBottom=4\nTitleEdgeTop=6\nTitleEdgeBottom=6\nTitleEdgeLeft=10\nTitleEdgeRight=10\nTitleHeight=22\nButtonWidth=18\nButtonHeight=18\nButtonSpacing=8\n")
def deco(line, lo): return lambda p, x: s.frame(p, x, 30, 12, 2, fill="Background", fo=1, line=line, lo=lo)
s_ = deco("Highlight", 1)("decoration-", 30) + deco("Text", .4)("decoration-inactive-", 130) + s.frame("decoration-maximized-", 230, 30, 1, 0, fo=1)
open(d + "/decoration.svg", "w").write(s.svg(s_))
def button(glyph): return s.svg("".join(f'<g id="{st}-center"><rect x="{i*30}" y="0" width="18" height="18" rx="4" class="ColorScheme-{c}" style="fill:currentColor;fill-opacity:{o}"/><path d="{glyph(i*30)}" class="ColorScheme-Text" style="stroke:currentColor;fill:none;stroke-width:2"/></g>' for i, (st, c, o) in enumerate((("active", "Text", .12), ("hover", "Highlight", .8), ("pressed", "Highlight", 1), ("inactive", "Text", .05)))), 120, 18)
for n, g in (("close", lambda x: f"M {x+5},5 l 8,8 m 0,-8 l -8,8"), ("maximize", lambda x: f"M {x+5},5 h 8 v 8 h -8 z"), ("restore", lambda x: f"M {x+5},9 h 8"), ("minimize", lambda x: f"M {x+5},12 h 8")): open(f"{d}/{n}.svg", "w").write(button(g))
u = f"{share}/union/styles/vistest"; shutil.copytree("/usr/share/union/styles/breeze", u, dirs_exist_ok=True)
j = json.load(open(u + "/metadata.json")); j["name"] = "VisTest (Union)"; json.dump(j, open(u + "/metadata.json", "w"))
v = open(u + "/contents/css/variables.css").read(); open(u + "/contents/css/variables.css", "w").write(v.replace("--corner-radius: 5px", "--corner-radius: 12px"))
l = f"{share}/plasma/look-and-feel/org.example.vistest.splash"; os.makedirs(l + "/contents/splash", exist_ok=True)
json.dump({"KPackageStructure": "Plasma/LookAndFeel", "KPlugin": {"Id": "org.example.vistest.splash", "Name": "VisTest Splash", "License": "CC0-1.0"}}, open(l + "/metadata.json", "w"))
open(l + "/contents/defaults", "w").write("[kdeglobals][General]\nColorScheme=BreezeDark\n\n[ksplashrc][KSplash]\nTheme=org.example.vistest.splash\n")
open(l + "/contents/splash/Splash.qml", "w").write('import QtQuick\nRectangle {\n    color: "#203040"; property int stage\n    Text { anchors.centerIn: parent; color: "white"; font.pixelSize: 40; text: "TEST SPLASH stage " + parent.stage + "  " + parent.width + "x" + parent.height }\n    Rectangle { anchors { left: parent.left; bottom: parent.bottom } height: 12; width: parent.width * parent.stage / 6; color: "orange" }\n}\n')
