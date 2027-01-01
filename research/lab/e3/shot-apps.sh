#!/bin/bash
# Application-level screenshots in the wlroots fallback session (no KWin, no plasmashell). usage: shot-apps.sh TAG
TAG=$1; OUT=/lab/shots; mkdir -p "$OUT"
plasma-apply-lookandfeel -a org.example.bezeltest.dark > "$OUT/$TAG-apply.log" 2>&1; sleep 2
kcmshell6 kcm_lookandfeel > "$OUT/$TAG-kcm.log" 2>&1 &
K=$!; sleep ${SETTLE:-10}
grim "$OUT/$TAG-kcm-lookandfeel.png"; kill $K 2>/dev/null; sleep 1
kcmshell6 kcm_colors > "$OUT/$TAG-kcm2.log" 2>&1 &
K=$!; sleep ${SETTLE:-10}
grim "$OUT/$TAG-kcm-colors.png"; kill $K 2>/dev/null; sleep 1
ls -la "$OUT" | grep "$TAG"
