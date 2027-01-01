#!/bin/bash
# e7.sh - (user, in the session) System Settings page by command, notification by busctl, a failing service.
O=/lab/e7; mkdir -p $O; U=~/.config/systemd/user; ST=~/.local/state/bootedtest
shot() { spectacle -b -n -f -o $O/$1.png >/dev/null 2>&1; sleep 2; ls -la $O/$1.png | cut -c20-; }
note() { busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications Notify susssasa\{sv\}i "$@"; }
echo "== 1. systemsettings kcm_lookandfeel, not running before"; systemsettings kcm_lookandfeel >/dev/null 2>&1 & sleep 7; shot settings-first
echo "== 2. while it is open on another page"; timeout 5 systemsettings kcm_colors >/dev/null 2>&1; sleep 4; shot settings-colors; timeout 5 systemsettings kcm_lookandfeel >/dev/null 2>&1; echo "second call returned $?"; sleep 4; shot settings-second; echo "processes: $(pgrep -xc systemsettings)"; pkill -x systemsettings; sleep 1
echo "== 3. notification with busctl alone"; note "Booted Test" 0 preferences-desktop-theme-global "Test theme is installed" "Pick it in System Settings, Global Theme." 2 open "Open System Settings" 1 desktop-entry s systemsettings 15000; sleep 2; shot notification
echo "== 4. action button: who waits for the click?"; type notify-send kdialog gdbus 2>&1 | head -3; busctl --help | grep -E '^ +wait'
( timeout 12 busctl --user wait /org/freedesktop/Notifications org.freedesktop.Notifications ActionInvoked; echo "busctl wait exit $?" ) & sleep 1
id=$(note "Booted Test" 0 preferences-desktop-theme-global "With action" "x" 2 open "Open" 0 15000 | cut -d' ' -f2); busctl --user introspect org.freedesktop.Notifications /org/freedesktop/Notifications | grep -E 'method' | cut -c1-90
busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.kde.NotificationManager InvokeAction us $id open; wait %2 2>/dev/null; sleep 1
echo "== 5. failing sync"; cp ~/.local/share/bootedtest/sync /tmp/sync.ok; printf '#!/bin/sh\necho "sync: broken on purpose" >&2\nexit 3\n' > ~/.local/share/bootedtest/sync
plasma-apply-lookandfeel -a org.example.booted.dark >/dev/null 2>&1; sleep 3; systemctl --user show bootedtest-follow.path bootedtest-follow.service -p Id,ActiveState,Result | paste -sd' '; systemctl --user --failed --no-pager --plain | head -4; shot service-failed-nothing-visible
echo "-- repaired, next theme change:"; cp /tmp/sync.ok ~/.local/share/bootedtest/sync; plasma-apply-lookandfeel -a org.example.booted.light >/dev/null 2>&1; sleep 3; systemctl --user show bootedtest-follow.path bootedtest-follow.service -p Id,ActiveState,Result | paste -sd' '; grep -c ^Anim ~/.config/kdeglobals
echo "-- with OnFailure= sending a notification:"
printf '[Unit]\nDescription=Test follower: report a failure\n[Service]\nType=oneshot\nExecStart=busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications Notify susssasa{sv}i "Booted Test" 0 dialog-warning "Test extras could not be applied" "The theme itself works. Run: systemctl --user status bootedtest-follow.service" 0 0 0\n' > $U/bootedtest-failed.service
sed -i 's/^After=.*/&\nOnFailure=bootedtest-failed.service/' $U/bootedtest-follow.service; systemctl --user daemon-reload
printf '#!/bin/sh\nexit 3\n' > ~/.local/share/bootedtest/sync; plasma-apply-lookandfeel -a org.example.booted.dark >/dev/null 2>&1; sleep 3; systemctl --user show bootedtest-failed.service -p Result,ExecMainStatus | paste -sd' '; shot failure-notification; cp /tmp/sync.ok ~/.local/share/bootedtest/sync
