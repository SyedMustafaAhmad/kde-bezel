#!/bin/bash
# Take screenshots in the wlroots fallback session. usage: shot.sh TAG
TAG=$1; OUT=/lab/shots; mkdir -p "$OUT"
js() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1" 2>&1; }
for i in $(seq 1 60); do n=$(js 'print(panels().length)'); [ "${n:-0}" -ge 1 ] 2>/dev/null && break; sleep 0.5; done
sleep ${SETTLE:-8}
wlr-randr 2>&1 | head -4
grim "$OUT/$TAG-breeze.png" 2>&1; ls -la "$OUT/$TAG-breeze.png"
plasma-apply-lookandfeel -a org.example.bezeltest.dark --resetLayout > /dev/null 2>&1
sleep ${SETTLE:-8}
grim "$OUT/$TAG-bezeltest.png" 2>&1; ls -la "$OUT/$TAG-bezeltest.png"
plasma-apply-wallpaperimage "$XDG_DATA_HOME/wallpapers/BezelTestSvg" > /dev/null 2>&1; sleep 5
grim "$OUT/$TAG-bezeltest-svgwall.png" 2>&1; ls -la "$OUT/$TAG-bezeltest-svgwall.png"
js 'var ps = panels(); print(ps.map(function (p) { return p.location + ":" + p.height; }).join(" "));'
