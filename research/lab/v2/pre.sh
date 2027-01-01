#!/bin/bash
# PRE script for session.sh: install the v2 fixtures into the fresh HOME; then run the optional shell snippet in $V2_PRE.
. /repo/v2/lib.sh
export XDG_CONFIG_DIRS=$XDG_CONFIG_HOME/kdedefaults:/etc/xdg
install_fix "${V2_INSTALL:-cp}"
[ -n "${V2_PRE:-}" ] && eval "$V2_PRE"
exit 0
