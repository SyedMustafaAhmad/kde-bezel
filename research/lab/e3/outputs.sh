#!/bin/bash
# Print how KWin describes its virtual output, then try to change scale/mode at runtime with kscreen-doctor.
sleep 2
show() { kscreen-doctor -o 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -E 'Output|Modes|Geometry|Scale' | tr -s '\t\n' ' '; echo; }
echo "initial:   $(show)"
kscreen-doctor output.Virtual-0.scale.1.5 > /dev/null 2>&1; sleep 1
echo "scale 1.5: $(show)"
kscreen-doctor output.Virtual-0.scale.2 > /dev/null 2>&1; sleep 1
echo "scale 2:   $(show)"
kscreen-doctor output.Virtual-0.rotation.right > /dev/null 2>&1; sleep 1
echo "rotated:   $(show)"
kscreen-doctor output.Virtual-0.addCustomMode.1920.1080.60000.full > /dev/null 2>&1; sleep 1
echo "custom:    $(show)"
cat "$XDG_CONFIG_HOME/kwinoutputconfig.json" | tr -s ' \n' ' ' | cut -c1-700; echo
