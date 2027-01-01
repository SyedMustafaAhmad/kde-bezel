#!/bin/bash
# e2d.sh ROUNDS - the lost-event window: change the id again near the end of a sync run. Plain units, then with OnSuccess=recheck.
D=org.example.booted.dark; B=org.kde.breeze.desktop; PKG=~/.config/kdedefaults/package; U=~/.config/systemd/user; N=${1:-80}
t() { local miss=0; for i in $(seq 1 $N); do printf %s $D > $PKG; sleep 0.$(printf %03d $((120+RANDOM%200))); printf %s $B > $PKG; sleep 1.2; grep -qs ^AnimationDurationFactor ~/.config/kdeglobals && { miss=$((miss+1)); printf %s $B > $PKG; sleep 0.8; }; done; echo "$1: wrong extras after $miss of $N rounds"; }
t "plain path + oneshot"
sed 's/^Description=.*/Description=Test follower: look once more after a run/' $U/bootedtest-follow.service | sed '/^\[Install\]/,$d' > $U/bootedtest-recheck.service
sed -i 's/^After=.*/&\nOnSuccess=bootedtest-recheck.service/' $U/bootedtest-follow.service; systemctl --user daemon-reload
t "with OnSuccess=recheck service"
systemctl --user show bootedtest-follow.path bootedtest-follow.service bootedtest-recheck.service -p Id,ActiveState,Result | paste -sd' '
