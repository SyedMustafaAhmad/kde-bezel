#!/bin/bash
# build-tools.sh - compile the two helpers inside the rig into /lab/bin. Needs: gcc wayland plasma-wayland-protocols.
set -e
P=/usr/share/plasma-wayland-protocols/fake-input.xml; T=$(mktemp -d); mkdir -p /lab/bin
gcc -shared -fPIC -O2 -Wall -o /lab/bin/fake-udmabuf.so /repo/visual/fake-udmabuf.c -ldl
wayland-scanner client-header $P $T/fake-input-client-protocol.h; wayland-scanner private-code $P $T/fi.c
gcc -O2 -Wall -I$T -o /lab/bin/fakeinput /repo/visual/fakeinput.c $T/fi.c -lwayland-client -lm
ls /lab/bin
