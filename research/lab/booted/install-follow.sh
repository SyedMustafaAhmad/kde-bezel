#!/bin/bash
# install-follow.sh - (as the user) install the prototype follower and the fixtures. TUNED=1 uses the unit settings recommended in the report.
set -eu
D=$HOME/.local/share/bootedtest; U=$HOME/.config/systemd/user; mkdir -p "$D" "$U"
/repo/booted/mkfix.sh "$HOME/.local/share"
install -m 755 /repo/booted/follow-sync.sh "$D/sync"; install -m 644 /repo/v2/ledger.sh "$D/ledger.sh"
cat > "$U/bootedtest-follow.path" <<'X'
[Unit]
Description=Test follower: watch the active Global Theme
PartOf=graphical-session.target
[Path]
PathChanged=%E/kdedefaults/package
[Install]
WantedBy=plasma-workspace.target
X
cat > "$U/bootedtest-follow.service" <<'X'
[Unit]
Description=Test follower: match the extras to the active Global Theme
After=plasma-plasmashell.service
PartOf=graphical-session.target
[Service]
Type=oneshot
ExecStart=%h/.local/share/bootedtest/sync
[Install]
WantedBy=plasma-workspace.target
X
[ "${TUNED:-0}" = 1 ] && sed -i 's/^Description=.*/&\nStartLimitIntervalSec=0/' "$U/bootedtest-follow.service" "$U/bootedtest-follow.path"
systemctl --user daemon-reload
systemctl --user enable --now bootedtest-follow.path
systemctl --user enable bootedtest-follow.service
