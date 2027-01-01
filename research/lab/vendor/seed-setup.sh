#!/bin/bash
# seed-setup.sh - what plasma-setup's helper does for the account it creates (src/auth/authhelper.cpp, setnewuserglobaltheme and
# setnewuserdisplayscaling): copy kdeglobals, kwinoutputconfig.json and kwinrc from the setup user's home
mkdir -p "$HOME/.config"; for f in kdeglobals kwinoutputconfig.json kwinrc; do cp "/lab/homes/${SETUP_HOME:-psetup}/.config/$f" "$HOME/.config/"; done
