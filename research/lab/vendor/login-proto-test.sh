#!/bin/bash
# login-proto-test.sh - as root in the rig: list, apply, let the greeter's own start program run, undo, list again
H=$(getent passwd plasmalogin | cut -d: -f6); install -d -m 750 -o plasmalogin -g plasmalogin "$H"
st() { (cd /; find "$H" /etc/plasmalogin.conf -printf '%M %u:%g %p\n' 2>/dev/null | grep -v kdedefaults/; cat /etc/plasmalogin.conf "$H/.config/kdeglobals" 2>/dev/null) | sort > /tmp/st.$1; md5sum < /tmp/st.$1; }
run() { (cd /tmp; setpriv --reuid plasmalogin --regid plasmalogin --clear-groups env HOME="$H" XDG_RUNTIME_DIR=/tmp/plrt QT_FORCE_STDERR_LOGGING=1 dbus-run-session -- timeout 4 startplasma-login-wayland >/dev/null 2>&1)
  echo "greeter: package=$(cat "$H/.config/kdedefaults/package") scheme=$(grep ColorScheme= "$H/.config/kdedefaults/kdeglobals") style=$(grep name= "$H/.config/kdedefaults/plasmarc") accent=$(sed -n '/^\[Colors:View\]/,/^$/s/^DecorationFocus=//p' "$H/.config/kdeglobals")"; }
install -d -m 700 -o plasmalogin /tmp/plrt; run; echo "before: $(st a)"
/repo/vendor/mkfix.sh /root/.local/share; chmod 700 /root
/repo/vendor/login-proto.sh apply org.example.vendortest.dark VendorTest /root/.local/share && run
find "$H" -maxdepth 5 -not -name '*.sycoca*' -printf '%M %u %p\n' | grep -vE 'kdedefaults/|/$' | head -30; ls -l /etc/plasmalogin.conf; grep -v '^#' /etc/plasmalogin.conf | grep .
/repo/vendor/login-proto.sh undo; echo "after undo: $(st b)"; diff /tmp/st.a /tmp/st.b; run
