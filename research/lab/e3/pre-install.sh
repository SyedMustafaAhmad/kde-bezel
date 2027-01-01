#!/bin/bash
# Pre-install the lab test packages into the (fresh) HOME before the session starts.
set -u
kpackagetool6 -t Plasma/LookAndFeel -i /repo/testpkgs/lookandfeel/org.example.bezeltest.dark
mkdir -p "$XDG_DATA_HOME/wallpapers" "$XDG_DATA_HOME/color-schemes"
cp -r /lab/wp/BezelTest /lab/wp/BezelTestSvg /lab/wp/BezelTestOneSvg "$XDG_DATA_HOME/wallpapers/"
cp /repo/testpkgs/color-schemes/BezelTestUser.colors "$XDG_DATA_HOME/color-schemes/"
