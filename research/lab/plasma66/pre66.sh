#!/bin/bash
# PRE script for session66.sh: copy the f66 fixtures into the fresh HOME, then run the optional snippet in $F66_PRE
mkdir -p "$XDG_DATA_HOME"; cp -r /lab/f66/. "$XDG_DATA_HOME/"
[ -n "${F66_PRE:-}" ] && eval "$F66_PRE"; exit 0
