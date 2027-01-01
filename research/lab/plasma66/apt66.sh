#!/bin/bash
# apt66.sh ARGS... - run apt-get inside the Plasma 6.6 rig as root (source env.sh semantics built in)
. "$(dirname "$(readlink -f "$0")")/env.sh"
exec "$RIG" --root /usr/bin/env PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin DEBIAN_FRONTEND=noninteractive apt-get "$@"
