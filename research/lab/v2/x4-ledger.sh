#!/bin/bash
# Run 4: can a shell script tell whether a key is in the USER's own file, and undo cleanly?
#   rig.sh dbus-run-session -- /repo/v2/x4-ledger.sh
. /repo/v2/lib.sh
fresh x4
SYS=$HOME/sysxdg; mkdir -p "$SYS"                       # stands in for /etc/xdg
export XDG_CONFIG_DIRS=$XDG_CONFIG_HOME/kdedefaults:$SYS
C=$XDG_CONFIG_HOME
cat > "$C/kdedefaults/kwinrc" <<'F'
[org.kde.kdecoration2]
BorderSize=Normal
OnlyDefaults=fromkdedefaults
Both=fromkdedefaults
F
cat > "$SYS/kwinrc" <<'F'
[org.kde.kdecoration2]
OnlySys=fromsys

[Locked]
Key[$i]=lockedvalue

[LockedGroup][$i]
Key=lockedgroupvalue
F
cat > "$C/kwinrc" <<'F'
[org.kde.kdecoration2]
Both=fromuser
OnlyUser=fromuser
Empty=
Spacey=\s leading and trailing\s

[Greeter][Wallpaper][org.kde.image][General]
Image=file:///x.png
EmptyNested=

[PlasmaViews][Panel 2]
floating=1
F
cat > "$C/kdeglobals" <<'F'
[org.kde.kdecoration2]
OnlyGlobals=fromuserkdeglobals

[KDE]
AnimationDurationFactor=0.5
F
S=@@absent@@
r()  { kreadconfig6 --file kwinrc "$@" --default "$S"; }
ru() { XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file kwinrc "$@" --default "$S"; }
echo "kreadconfig6 options: $(kreadconfig6 --help | grep -o -E -- '--(dump-defaults|dump|include-globals|default|type)' | sort -u | tr '\n' ' ')"
echo "===== 4a. cascade read (session environment) versus user-layer read (XDG_CONFIG_DIRS=/nonexistent)"
printf '%-46s %-22s %s\n' "key (file kwinrc)" "session env" "user layer only"
for k in OnlyUser Both OnlyDefaults OnlySys Empty Spacey OnlyGlobals Nowhere BorderSize; do
  printf '%-46s %-22s %s\n' "[org.kde.kdecoration2] $k" "'$(r --group org.kde.kdecoration2 --key $k)'" "'$(ru --group org.kde.kdecoration2 --key $k)'"
done
printf '%-46s %-22s %s\n' "[Greeter][Wallpaper][org.kde.image][General] Image" "" "'$(ru --group Greeter --group Wallpaper --group org.kde.image --group General --key Image)'"
printf '%-46s %-22s %s\n' "… EmptyNested" "" "'$(ru --group Greeter --group Wallpaper --group org.kde.image --group General --key EmptyNested)'"
printf '%-46s %-22s %s\n' "… Missing" "" "'$(ru --group Greeter --group Wallpaper --group org.kde.image --group General --key Missing)'"
printf '%-46s %-22s %s\n' "[PlasmaViews][Panel 2] floating" "" "'$(ru --group PlasmaViews --group 'Panel 2' --key floating)'"
printf '%-46s %-22s %s\n' "without --default: Nowhere / Empty" "'$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key Nowhere)'" "'$(XDG_CONFIG_DIRS=/nonexistent kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key Empty)'"
printf '%-46s %-22s %s\n' "--type bool on a missing key, --default S" "" "'$(ru --group org.kde.kdecoration2 --key Nowhere --type bool)'"
printf '%-46s %-22s %s\n' "kdeglobals [KDE] AnimationDurationFactor via --file kwinrc" "'$(r --group KDE --key AnimationDurationFactor)'" "'$(kreadconfig6 --file kwinrc --include-globals --group KDE --key AnimationDurationFactor --default "$S") (with --include-globals)'"
echo "  empty XDG_CONFIG_DIRS= (falls back to /etc/xdg): '$(XDG_CONFIG_DIRS= kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key OnlyDefaults --default "$S")'"

echo; echo "===== 4b. kwriteconfig6 --delete as the undo for a key that was absent in the user file"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize Large; echo "  write BorderSize=Large (kdedefaults has Normal): exit $?"
grep -n 'BorderSize' "$C/kwinrc" | sed 's/^/    user file: /'
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize --delete ''; echo "  --delete in the session environment: exit $?"
grep -n 'BorderSize' "$C/kwinrc" | sed 's/^/    user file: /'; echo "    effective value now: '$(r --group org.kde.kdecoration2 --key BorderSize)'   (kdedefaults says Normal)"
echo "  -- the same undo with the lower layers hidden"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize Large
XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize --delete ''; echo "  XDG_CONFIG_DIRS=/nonexistent --delete: exit $?"
grep -c 'BorderSize' "$C/kwinrc" | sed 's/^/    lines mentioning BorderSize in the user file: /'; echo "    effective value now: '$(r --group org.kde.kdecoration2 --key BorderSize)'"
echo "  -- key with no lower-layer value"
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled --type bool true
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled --delete ''; echo "  --delete, no default anywhere: exit $?; lines left: $(grep -c 'blurEnabled' "$C/kwinrc"); empty [Plugins] header left: $(grep -c '^\[Plugins\]' "$C/kwinrc")"
kwriteconfig6 --file kwinrc --group Plugins --key neverExisted --delete ''; echo "  --delete of a key that never existed: exit $?"
echo "  -- writing a value equal to the lower-layer value"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key OnlyDefaults fromkdedefaults; echo "  exit $?; user file has the line: $(grep -c '^OnlyDefaults=' "$C/kwinrc")"
XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key OnlyDefaults fromkdedefaults; echo "  the same write with the lower layers hidden: exit $?; user file has the line: $(grep -c '^OnlyDefaults=' "$C/kwinrc")"
XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key OnlyDefaults --delete ''
echo "  -- a tombstone is invisible to the user-layer probe"
printf '[T]\nGone[$d]\n' >> "$C/kwinrc"; echo "    Gone[\$d] read as: '$(ru --group T --key Gone)'"

echo; echo "===== 4c. immutable keys"
im() { echo "  $1: exit $2; user file lines: $(grep -c -E "$3" "$C/kwinrc")"; }
kwriteconfig6 --file kwinrc --group Locked --key Key newvalue;            im "key [\$i] in a lower layer, write" $? '^Key=newvalue'
kwriteconfig6 --file kwinrc --group Locked --key Key --delete '';         im "key [\$i] in a lower layer, --delete" $? '^Key'
kwriteconfig6 --file kwinrc --group LockedGroup --key Key newvalue;       im "group [\$i] in a lower layer, write" $? '^Key=newvalue'
kwriteconfig6 --file kwinrc --group LockedGroup --key Other x;            im "group [\$i], other key" $? '^Other=x'
echo "    read of the locked key: '$(r --group Locked --key Key)'  user-layer probe: '$(ru --group Locked --key Key)'"
printf '[UserLocked]\nKey[$i]=v1\n' >> "$C/kwinrc"
kwriteconfig6 --file kwinrc --group UserLocked --key Key v2;              im "key [\$i] in the user's own file, write" $? '^Key(\[\$i\])?=v2'
XDG_CONFIG_DIRS=/nonexistent kwriteconfig6 --file kwinrc --group Locked --key Key bypass; im "lower-layer lock, write with lower layers hidden" $? '^Key=bypass'
echo "    effective value after that 'bypass' write: '$(r --group Locked --key Key)'"
printf '[$i]\n[A]\nK=1\n' > "$SYS/lockedrc"
kwriteconfig6 --file lockedrc --group A --key K 2;                        echo "  whole file [\$i] in a lower layer, write: exit $?; user file exists: $([ -e "$C/lockedrc" ] && echo yes || echo no)"
mkdir -p "$HOME/ro"; printf '[A]\nK=1\n' > "$C/rorc"; chmod 444 "$C/rorc"
kwriteconfig6 --file rorc --group A --key K 2;                            echo "  read-only user file (0444), write: exit $?; value: $(grep '^K=' "$C/rorc")"

echo; echo "===== 4d. the candidate functions (/repo/v2/ledger.sh), run under dash"
cat > "$HOME/t.sh" <<'T'
. /repo/v2/ledger.sh
show() { if v=$(bz_read "$@"); then echo "present '$v'"; else echo "absent (rc $?)"; fi; }
echo "  OnlyUser      : $(show kwinrc OnlyUser org.kde.kdecoration2)"
echo "  Empty         : $(show kwinrc Empty org.kde.kdecoration2)"
echo "  OnlyDefaults  : $(show kwinrc OnlyDefaults org.kde.kdecoration2)"
echo "  nested Image  : $(show kwinrc Image Greeter Wallpaper org.kde.image General)"
echo "  'Panel 2'     : $(show kwinrc floating PlasmaViews 'Panel 2')"
# record -> change -> restore, for a key that was absent (lower layer has Normal) and one that was present
s1=absent; v1=; if v1=$(bz_read kwinrc BorderSize org.kde.kdecoration2); then s1=present; fi
s2=absent; v2=; if v2=$(bz_read kwinrc floating PlasmaViews 'Panel 2'); then s2=present; fi
bz_write kwinrc BorderSize Tiny org.kde.kdecoration2; echo "  bz_write BorderSize=Tiny rc=$?"
bz_write kwinrc floating 0 PlasmaViews 'Panel 2';     echo "  bz_write [PlasmaViews][Panel 2] floating=0 rc=$?"
BZ_TYPE=bool bz_write kwinrc blurEnabled yes Plugins; echo "  BZ_TYPE=bool bz_write blurEnabled=yes rc=$? -> $(grep '^blurEnabled' "$XDG_CONFIG_HOME/kwinrc")"
bz_write kwinrc Key x Locked;                         echo "  bz_write on an immutable key rc=$?"
bz_write kwinrc Dash -- org.kde.kdecoration2;         echo "  bz_write value '--' rc=$? -> $(grep '^Dash' "$XDG_CONFIG_HOME/kwinrc")"
echo "  changed : BorderSize='$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize)' floating='$(kreadconfig6 --file kwinrc --group PlasmaViews --group 'Panel 2' --key floating)'"
bz_restore kwinrc BorderSize "$s1" "$v1" org.kde.kdecoration2; echo "  bz_restore BorderSize ($s1) rc=$?"
bz_restore kwinrc floating "$s2" "$v2" PlasmaViews 'Panel 2';  echo "  bz_restore floating ($s2 '$v2') rc=$?"
echo "  restored: BorderSize='$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize)' (from kdedefaults) floating='$(kreadconfig6 --file kwinrc --group PlasmaViews --group 'Panel 2' --key floating)'; BorderSize lines in the user file: $(grep -c BorderSize "$XDG_CONFIG_HOME/kwinrc")"
T
dash "$HOME/t.sh"
echo; echo "===== 4e. does bz_write/bz_restore notify?"
dbus-monitor --session "type='signal',interface='org.kde.kconfig.notify'" > "$HOME/n.log" 2>&1 & M=$!; sleep 1
dash -c '. /repo/v2/ledger.sh; bz_write kwinrc BorderSize Tiny org.kde.kdecoration2; bz_restore kwinrc BorderSize absent "" org.kde.kdecoration2'
sleep 1; kill $M; grep -E 'member=ConfigChanged|string "' "$HOME/n.log" | sed 's/^ *//' | tr '\n' ' ' | sed 's/signal /\n    signal /g' | cut -c1-200; echo
