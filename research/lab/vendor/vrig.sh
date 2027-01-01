#!/bin/bash
# vrig.sh VENDOR CMD... - run CMD in the Arch/Plasma rig with VENDOR's configuration files laid over it (overlayfs).
#   VR_ROOT  base root file system (a private copy of the Arch rig); VR_TREES  directory with one tree per vendor;
#   VR_SHARE scratch directory, visible as /lab.  Everything is mounted in throwaway namespaces; the base is never written.
set -euo pipefail
W=${VR_WORK:-/tmp/claude-0/s/451550809136/scratchpad/rig-vendor}
export VR_ROOT=${VR_ROOT:-$W/root.x86_64} VR_TREES=${VR_TREES:-$W/trees} RIG_SHARE=${VR_SHARE:-$W/share} V=$1; shift
export RIG=$(cd "$(dirname "$(readlink -f "$0")")/../rig" && pwd)/rig.sh; mkdir -p "$W/ov" "$RIG_SHARE"; export OV=$W/ov
exec unshare --mount -- /bin/bash -c '
  mount --make-rprivate /; mount -t tmpfs tmpfs "$OV"; mkdir "$OV/up" "$OV/wk" "$OV/m"
  mount -t overlay overlay -o lowerdir="$VR_TREES/$V:$VR_ROOT",upperdir="$OV/up",workdir="$OV/wk" "$OV/m"
  RIG_ROOT="$OV/m" exec "$RIG" "$@"' vrig "$@"
