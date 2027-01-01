#!/bin/bash
# Run 5 (live part): which change notifications does a re-apply send, and how stale kdedefaults keys can be removed.
. /repo/v2/lib.sh
D=org.example.bezelv2.dark; L=org.example.bezelv2.light
sleep 6
mon() { dbus-monitor --session "type='signal',interface='org.kde.kconfig.notify'" "type='signal',interface='org.kde.KWin',member='reloadConfig'" "type='signal',interface='org.kde.KGlobalSettings'" > "$HOME/n.log" 2>&1 & M=$!; sleep 1; }
rep() { sleep "${1:-5}"; kill $M 2>/dev/null; python3 - "$HOME/n.log" <<'P'
import re, sys
txt = open(sys.argv[1], errors="replace").read()
for blk in re.split(r'\nsignal ', txt)[1:]:
    head = blk.splitlines()[0]
    path = re.search(r'path=(\S+);', head).group(1); member = re.search(r'member=(\S+)', head).group(1)
    strs = re.findall(r'string "([^"]*)"', blk); arr = re.findall(r'array of bytes "([^"]*)"', blk)
    ints = re.findall(r'int32 (\d+)', blk)
    print("    %-18s %-14s %s %s %s" % (path, member, ",".join(strs), ",".join(arr), ("args=" + ",".join(ints)) if ints and member != "ConfigChanged" else ""))
P
}
q plasma-apply-lookandfeel -a $D > /dev/null; sleep 5
echo "== signals for: re-apply of the SAME theme, nothing changed on disk"
mon; q plasma-apply-lookandfeel -a $D --keep-auto > /dev/null; rep 5
echo "== signals for: apply of the OTHER theme (dark -> light)"
mon; q plasma-apply-lookandfeel -a $L --keep-auto > /dev/null; rep 5
echo "== Plasma Style: same name, file changed on disk, re-apply (is plasmarc notified?)"
echo '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect id="center" width="10" height="10" fill="#ff7800"/></svg>' > "$XDG_DATA_HOME/plasma/desktoptheme/bezelv2/widgets/panel-background.svg"
mon; q plasma-apply-lookandfeel -a $L --keep-auto > /dev/null; rep 5
echo "  plasma style caches: $(ls "$XDG_CACHE_HOME" 2>/dev/null | grep -i -E 'ksvg|plasma' | tr '\n' ' ')"
echo "== removing a stale key from a kdedefaults file by absolute path"
kwriteconfig6 --file "$XDG_CONFIG_HOME/kdedefaults/kwinrc" --group org.kde.kdecoration2 --key BorderSize Large
echo "  before: kdedefaults/kwinrc BorderSize='$(ini "$XDG_CONFIG_HOME/kdedefaults/kwinrc" org.kde.kdecoration2 BorderSize)' effective='$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize)'"
kwriteconfig6 --file "$XDG_CONFIG_HOME/kdedefaults/kwinrc" --group org.kde.kdecoration2 --key BorderSize --delete ''; echo "  kwriteconfig6 --file /abs/kdedefaults/kwinrc … --delete: exit $?"
echo "  after: lines in kdedefaults/kwinrc: $(grep -c BorderSize "$XDG_CONFIG_HOME/kdedefaults/kwinrc")  effective='$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize)'  other keys kept: $(grep -c -E '^(library|theme)=' "$XDG_CONFIG_HOME/kdedefaults/kwinrc")"
