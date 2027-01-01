#!/bin/bash
# e2b.sh - bursts of theme changes, start limits, lost events, overlapping runs.
ST=~/.local/state/bootedtest; D=org.example.booted.dark; Li=org.example.booted.light; B=org.kde.breeze.desktop; PKG=~/.config/kdedefaults/package
U=bootedtest-follow
res() { systemctl --user show $U.path $U.service -p Id,ActiveState,Result | paste -sd' '; }
fix() { systemctl --user reset-failed $U.path $U.service 2>/dev/null; systemctl --user start $U.path; }
n() { grep -c ' start ' $ST/sync.log; }
consistent() { local id=$(cat $PKG) a=$(grep -s ^AnimationDurationFactor ~/.config/kdeglobals); case $id in org.example.booted.*) [ -n "$a" ];; *) [ -z "$a" ];; esac && echo "extras match ($id)" || echo "MISMATCH ($id, anim='$a')"; }
burst() { local n0=$(n) t0=$(date +%s%N); for i in 1 2 3 4 5; do plasma-apply-lookandfeel -a $D; plasma-apply-lookandfeel -a $B; done >/dev/null 2>&1; local t1=$(date +%s%N); sleep 4; echo "10 real theme changes in $(( (t1-t0)/1000000 )) ms: activations=$(( $(n)-n0 )); $(consistent); $(res)"; }
tick() { printf %s "$1" > $PKG; }
fast() { local n0=$(n); for i in $(seq 1 $1); do tick $D; sleep $2; tick $B; sleep $2; done; sleep 3; echo "$((2*$1)) bare rewrites of the file, $2 s apart: activations=$(( $(n)-n0 )); $(consistent); $(res)"; }
rm -f $ST/extras/anim $ST/extras/align; kwriteconfig6 --file breezerc --group Windeco --key TitleAlignment --delete ''   # forget the user changes of e2a
echo "limits: $(systemctl --user show $U.service -p StartLimitIntervalUSec,StartLimitBurst | paste -sd' ') $(systemctl --user show $U.path -p TriggerLimitIntervalUSec,TriggerLimitBurst,StartLimitIntervalUSec,StartLimitBurst | paste -sd' ')"
plasma-apply-lookandfeel -a $B >/dev/null 2>&1; sleep 2; fix
echo "== 1. burst"; burst; 
echo "-- one more ordinary theme change afterwards:"; plasma-apply-lookandfeel -a $D >/dev/null 2>&1; sleep 3; echo "$(consistent); $(res)"
journalctl --user -u $U.path -u $U.service -o cat --no-pager -n 400 | grep -i -E 'limit|too quickly|fail' | grep -v pids.max | sort | uniq -c
echo "-- recovery by hand:"; fix; res
echo "== 2. fast rewrites"; plasma-apply-lookandfeel -a $B >/dev/null 2>&1; sleep 12; fix; fast 10 0.3; fix; sleep 11; fast 50 0.02; fix
journalctl --user -u $U.path -u $U.service -o cat --no-pager -n 600 | grep -i -E 'limit|too quickly' | sort | uniq -c
echo "== 3. lost events: change the id at a random moment around the end of a sync run, 60 rounds"
sleep 11; fix; miss=0; for i in $(seq 1 60); do tick $D; sleep 0.$(printf %03d $((RANDOM%250))); tick $B; sleep 1; consistent | grep -q MIS && { miss=$((miss+1)); tick $B; sleep 0.6; }; systemctl --user is-failed -q $U.service && { echo "round $i: start limit"; fix; }; done; echo "rounds that ended with the wrong extras: $miss of 60"
