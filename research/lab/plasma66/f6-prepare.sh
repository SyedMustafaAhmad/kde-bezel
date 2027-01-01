#!/bin/bash
# run once as root in the Kubuntu copy of the rig: make kwin_wayland open its window at 1920x1200.
# The real binary must keep a path ending in "kwin_wayland" (its private Qt platform plug-in checks that).
mkdir -p /opt/realkwin
[ -e /usr/bin/kwin_wayland.real ] && mv /usr/bin/kwin_wayland.real /opt/realkwin/kwin_wayland
[ -e /opt/realkwin/kwin_wayland ] || mv /usr/bin/kwin_wayland /opt/realkwin/kwin_wayland
printf '#!/bin/sh\nexec /opt/realkwin/kwin_wayland --width 1920 --height 1200 --no-lockscreen "$@"\n' > /usr/bin/kwin_wayland; chmod 755 /usr/bin/kwin_wayland
