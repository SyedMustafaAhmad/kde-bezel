# source on the host: the Kubuntu copy of the rig
export LAB66=${LAB66:-/tmp/claude-0/s/451550809136/scratchpad/lab66}
export LAB=$LAB66 RIG_ROOT=$LAB66/root-kubuntu RIG_SHARE=$LAB66/share-kubuntu
RIG=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../rig" && pwd)/rig.sh
