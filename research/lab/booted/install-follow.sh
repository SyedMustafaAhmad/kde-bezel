#!/bin/bash
# install-follow.sh - (as the user) install the prototype follower and the fixtures. TUNED=1 RECHECK=1 gives the units recommended in the report.
set -eu
D=$HOME/.local/share/bootedtest; U=$HOME/.config/systemd/user; mkdir -p "$D" "$U"
/repo/booted/mkfix.sh "$HOME/.local/share"
install -m 755 /repo/booted/follow-sync.sh "$D/sync"; install -m 644 /repo/v2/ledger.sh "$D/ledger.sh"
L=; T=; R=
[ "${TUNED:-0}" = 1 ] && L='StartLimitIntervalSec=0' T='TimeoutStartSec=60'          # default: 5 starts per 10 s, then both units stay dead
[ "${RECHECK:-0}" = 1 ] && R=$'OnSuccess=bootedtest-recheck.service\nOnFailure=bootedtest-failed.service'   # a change in the last ms of a run is otherwise lost
cat > "$U/bootedtest-follow.path" <<X
[Unit]
Description=Test follower: watch the active Global Theme
PartOf=graphical-session.target
$L
[Path]
PathChanged=%E/kdedefaults/package
[Install]
WantedBy=plasma-workspace.target
X
cat > "$U/bootedtest-follow.service" <<X
[Unit]
Description=Test follower: match the extras to the active Global Theme
After=plasma-plasmashell.service
PartOf=graphical-session.target
$R
$L
[Service]
Type=oneshot
$T
ExecStart=%h/.local/share/bootedtest/sync
[Install]
WantedBy=plasma-workspace.target
X
if [ "${RECHECK:-0}" = 1 ]; then
cat > "$U/bootedtest-recheck.service" <<X
[Unit]
Description=Test follower: look once more after a run
$L
[Service]
Type=oneshot
$T
Environment=TAG=chk
ExecStart=%h/.local/share/bootedtest/sync
X
cat > "$U/bootedtest-failed.service" <<'X'
[Unit]
Description=Test follower: report a failure
[Service]
Type=oneshot
ExecStart=busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications Notify susssasa{sv}i "Booted Test" 0 dialog-warning "Test extras could not be applied" "The theme itself works. Run: systemctl --user status bootedtest-follow.service" 0 0 0
X
fi
systemctl --user daemon-reload
systemctl --user enable --now bootedtest-follow.path
systemctl --user enable bootedtest-follow.service
