#!/bin/bash
# panels.sh - print what the shell itself reports about panels and desktops
J='panels().forEach(p=>print("panel loc="+p.location+" h="+p.height+" floating="+p.floating+" len="+p.lengthMode+" hiding="+p.hiding+" opacity="+p.opacity+" widgets="+p.widgets().map(w=>w.type.replace("org.kde.plasma.","")).join(",")+"\n")); desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper",d.wallpaperPlugin,"General"]; print("desktop screen="+d.screen+" type="+d.type+" plugin="+d.wallpaperPlugin+" Image="+d.readConfig("Image","<unset>")+"\n")}); print("gridUnit="+gridUnit)'
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$J"
