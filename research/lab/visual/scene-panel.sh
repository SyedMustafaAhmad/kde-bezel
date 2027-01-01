#!/bin/bash
# scene-panel.sh - restyles the existing stock panel in several ways (never deletes it)
. /repo/visual/lib.sh
L() { awk "BEGIN{print int(($1)/$RIG_SCALE)}"; }; P() { awk "BEGIN{print int(($1)*$RIG_SCALE)}"; }
W=$(L $RIG_W); H=$(L $RIG_H)
panel() { ps_eval "for (const p of panels()) { $1 }"; sleep 3; }
v() { shot p-$1; magick "$OUT/p-$1.png" -crop "$(P 420)x$(P 70)+0+$((RIG_H-$(P 70)))" +repage "$OUT/crop-$1.png"; echo "$1: $(ps_eval 'for (const p of panels()) print(p.height+" floating="+p.floating+" len="+p.length+" mode="+p.lengthMode)')" >> "$OUT/panel.txt"; }
settle 7; app dolphin dolphin --new-window /; app konsole konsole; sleep 7; win_place dolphin $((W*8/100)) $((H*6/100)) $((W*55/100)) $((H*72/100)); win_activate dolphin; sleep 1
v 1-stock46
panel "p.height=40"; v 2-h40; panel "p.height=44"; v 3-h44
panel "p.height=44; p.floating=true; p.lengthMode='fit'; p.alignment='center'; p.opacity='translucent'"; v 4-fit-centre
panel "p.lengthMode='custom'; p.minimumLength=Math.min(1600,screenGeometry(0).width*0.8); p.maximumLength=p.minimumLength"; v 5-custom-80
panel "p.lengthMode='fill'; p.floating=false; p.opacity='opaque'"; v 6-docked-opaque
qdbus6 org.kde.KWin /Scripting >/dev/null; kwin_js "for (const w of workspace.windowList()) if (String(w.resourceClass).includes('dolphin')) w.setMaximize(true,true);"; panel "p.floating=true; p.opacity='adaptive'; p.height=44"; v 7-maximised-adaptive
