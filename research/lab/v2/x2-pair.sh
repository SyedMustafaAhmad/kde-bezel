#!/bin/bash
# Run 2 (offscreen part): what plasma-apply-lookandfeel writes to the light/dark bookkeeping keys, and --keep-auto.
#   rig.sh dbus-run-session -- /repo/v2/x2-pair.sh
. /repo/v2/lib.sh
D=org.example.bezelv2.dark; L=org.example.bezelv2.light
kk() { kwriteconfig6 --file kdeglobals --group KDE --key "$@"; }
fresh x2; install_fix
plasma-apply-lookandfeel --list 2>/dev/null | tr '\n' ' '; echo
lk "fresh profile"
q plasma-apply-lookandfeel -a $D;                   lk "-a dark"
q plasma-apply-lookandfeel -a $L;                   lk "-a light"
q plasma-apply-lookandfeel -a org.kde.breezedark.desktop; lk "-a org.kde.breezedark.desktop"
q plasma-apply-lookandfeel -a org.kde.breeze.desktop;     lk "-a org.kde.breeze.desktop (built-in default)"
echo "== --keep-auto"
kk AutomaticLookAndFeel --type bool true;           lk "AutomaticLookAndFeel=true written by hand"
q plasma-apply-lookandfeel -a $D;                   lk "-a dark (no flag)"
kk AutomaticLookAndFeel --type bool true
q plasma-apply-lookandfeel -a $L --keep-auto;       lk "-a light --keep-auto"
q plasma-apply-lookandfeel --keep-auto -a $D;       lk "--keep-auto -a dark (flag first)"
q plasma-apply-lookandfeel -k -a $L;                lk "-k -a light (short flag)"
echo "== registering the pair by hand"
kk DefaultLightLookAndFeel $L; kk DefaultDarkLookAndFeel $D; lk "both Default keys written"
q plasma-apply-lookandfeel -a $D --keep-auto;       lk "-a dark --keep-auto afterwards"
q plasma-apply-lookandfeel -a $L;                   lk "-a light (no flag) afterwards"
echo "== what the cascade reports for the defaults (kreadconfig6, no user value)"
kk DefaultLightLookAndFeel --delete ''; kk DefaultDarkLookAndFeel --delete ''
echo "  DefaultLightLookAndFeel -> '$(kreadconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel)'  DefaultDarkLookAndFeel -> '$(kreadconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel)'  (empty: the defaults org.kde.breeze.desktop / org.kde.breezedark.desktop live in the kcfg, not in any file)"
grep -rn 'LookAndFeel' /etc/xdg 2>/dev/null | head -3
