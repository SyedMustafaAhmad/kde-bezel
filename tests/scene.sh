#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Installs Bezel in a fresh session and takes the pictures used in the README, the site and the theme previews.
#   scene.sh REPO_DIR dark|light [ACCENT] [SCENES]      (runs inside the visual rig, see tests/README.md)
. /repo/visual/lib.sh
REPO=$1 VAR=$2 ACC=${3:-orange} WHAT=${4:-"desktop windows launcher"}
W=$(awk "BEGIN{print int($RIG_W/$RIG_SCALE)}"); H=$(awk "BEGIN{print int($RIG_H/$RIG_SCALE)}")
export SHELL=/bin/bash; unset XDG_CURRENT_DESKTOP
echo 'PS1="\[\e[1;35m\]~\[\e[0m\] \[\e[1;31m\]❯\[\e[0m\] "; clear' > ~/.bashrc
mkdir -p ~/Documents ~/Downloads ~/Music ~/Pictures ~/Videos ~/Projects/{firmware,keyboard,expansion-card}; cp "$REPO/dist/share/bezel/panel.js" ~/Projects/; echo "Parts list" > ~/Projects/notes.md
settle 5
sh "$REPO/install.sh" --$VAR --accent=$ACC --no-open; ~/.local/bin/bezel layout on
settle 7
for s in $WHAT; do case $s in
desktop) shot desktop ;;
swap) ~/.local/bin/bezel accent ${SWAP:-sage}; sleep 5; shot swap ;;
breeze) plasma-apply-lookandfeel -a org.kde.breezedark.desktop >/dev/null 2>&1; ~/.local/bin/bezel sync; sleep 5; shot breeze ;;
windows)
    app dolphin dolphin --new-window ~/Projects
    app konsole konsole -e bash -c "source ~/.bashrc; printf '\n'; for c in 1 2 3 4 5 6; do printf '  \e[4%sm      \e[0m' \$c; done; printf '\n\n'; ~/.local/bin/bezel status | head -7 | sed 's/^/  /'; sleep 99"
    sleep 11
    win_place dolphin $((W*4/100)) $((H*7/100)) $((W*46/100)) $((H*47/100))
    win_place konsole $((W*55/100)) $((H*47/100)) $((W*41/100)) $((H*38/100))
    win_activate konsole; sleep 1; win_activate dolphin; fi_ move $((W*70/100)) $((H*20/100)); sleep 3; shot windows
    win_close dolphin; win_close konsole; sleep 1 ;;
editor)
    app kate kate ~/Projects/panel.js; sleep 9; win_place kate $((W*12/100)) $((H*7/100)) $((W*76/100)) $((H*76/100)); fi_ move $((W*95/100)) $((H*50/100)); sleep 2; shot editor; win_close kate; sleep 1 ;;
launcher) busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell activateLauncherMenu >/dev/null; sleep 3; shot launcher; fi_ key esc; sleep 1 ;;
popups)
    fi_ move $((W-75)) $((H-28)) click sleep 300 move $((W-500)) 300; sleep 3
    notify-send -a "Bezel" -i bezel-launcher "Bezel is on" "Kept your wallpaper. Everything is undone when you pick another theme."; sleep 2; shot popups; fi_ key esc; sleep 1 ;;
settings)
    app ss systemsettings kcm_lookandfeel; sleep 9; win_place systemsettings $((W*14/100)) $((H*8/100)) $((W*72/100)) $((H*74/100)); sleep 2; shot settings
    fi_ move $((W*14/100+560)) $((H*8/100+190)) click; sleep 2; shot apply ;;
esac; done
