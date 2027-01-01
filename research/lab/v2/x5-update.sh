#!/bin/bash
# Run 5: colour scheme details and the update path.   rig.sh dbus-run-session -- /repo/v2/x5-update.sh
. /repo/v2/lib.sh
D=org.example.bezelv2.dark
CS() { echo "$XDG_DATA_HOME/color-schemes/$1.colors"; }
hdr() { # label
  local u=$XDG_CONFIG_HOME/kdeglobals
  printf '  %-44s Header/Inactive BG=%-12s Header BG=%-12s Window BG=%-12s WM inactiveBackground=%-12s WM activeBackground=%s\n' "$1" \
    "$(ini "$u" 'Colors:Header][Inactive' BackgroundNormal)" "$(ini "$u" Colors:Header BackgroundNormal)" "$(ini "$u" Colors:Window BackgroundNormal)" "$(ini "$u" WM inactiveBackground)" "$(ini "$u" WM activeBackground)"
}
variant() { # new-name sed-args...   derive a scheme from BezelV2Dark
  local n=$1; shift
  sed -e "s/^ColorScheme=.*/ColorScheme=$n/" -e "s/^Name=.*/Name=$n/" "$@" "$(CS BezelV2Dark)" > "$(CS "$n")"
}
echo "===== 5a. is [Colors:Header][Inactive] honoured?"
fresh x5a; install_fix
echo "  in the stock BreezeDark file:  Header/Inactive BG=$(ini /usr/share/color-schemes/BreezeDark.colors 'Colors:Header][Inactive' BackgroundNormal)  Header BG=$(ini /usr/share/color-schemes/BreezeDark.colors Colors:Header BackgroundNormal)  Window BG=$(ini /usr/share/color-schemes/BreezeDark.colors Colors:Window BackgroundNormal)  [WM] inactiveBackground=$(ini /usr/share/color-schemes/BreezeDark.colors WM inactiveBackground)"
variant BezelV2Loud      -e '/^\[Colors:Header\]\[Inactive\]/,/^$/ s/^BackgroundNormal=.*/BackgroundNormal=255,0,255/'
variant BezelV2LoudNoWM  -e '/^\[Colors:Header\]\[Inactive\]/,/^$/ s/^BackgroundNormal=.*/BackgroundNormal=255,0,255/' -e '/^\[WM\]/,/^$/d'
variant BezelV2LoudTint0 -e '/^\[Colors:Header\]\[Inactive\]/,/^$/ s/^BackgroundNormal=.*/BackgroundNormal=255,0,255/' -e 's/^\[General\]$/[General]\nTintFactor=0/'
variant BezelV2LoudWM    -e '/^\[Colors:Header\]\[Inactive\]/,/^$/ s/^BackgroundNormal=.*/BackgroundNormal=255,0,255/' -e 's/^inactiveBackground=.*/inactiveBackground=0,255,0/'
echo "  scheme files written: Header/Inactive BG in BezelV2Loud = $(ini "$(CS BezelV2Loud)" 'Colors:Header][Inactive' BackgroundNormal); [WM] lines in NoWM variant: $(grep -c '^\[WM\]' "$(CS BezelV2LoudNoWM)"); TintFactor line: $(grep -c '^TintFactor=0' "$(CS BezelV2LoudTint0)")"
for s in BezelV2Dark BezelV2Loud BezelV2LoudNoWM BezelV2LoudWM BezelV2LoudTint0; do
  q plasma-apply-colorscheme $s > /dev/null; hdr "plasma-apply-colorscheme $s"
done
L=$XDG_DATA_HOME/plasma/look-and-feel/org.example.bezelv2.loud; cp -r "$XDG_DATA_HOME/plasma/look-and-feel/$D" "$L"
sed -i 's/org.example.bezelv2.dark/org.example.bezelv2.loud/; s/Bezel V2 Dark/Bezel V2 Loud/' "$L/metadata.json"; sed -i 's/^ColorScheme=.*/ColorScheme=BezelV2Loud/' "$L/contents/defaults"
q plasma-apply-lookandfeel -a org.example.bezelv2.loud > /dev/null; hdr "plasma-apply-lookandfeel -a …loud"

echo; echo "===== 5b. the installed .colors file is changed in place"
fresh x5b; install_fix
q plasma-apply-lookandfeel -a $D > /dev/null
g() { echo "  $1: DecorationFocus=$(ini "$XDG_CONFIG_HOME/kdeglobals" Colors:View DecorationFocus)  ColorSchemeHash=$(ini "$XDG_CONFIG_HOME/kdeglobals" General ColorSchemeHash | cut -c1-12)…  sha1(file)=$(sha1sum "$(CS BezelV2Dark)" | cut -c1-12)…"; }
g "applied"
sed -i 's/^DecorationFocus=255,120,0/DecorationFocus=0,200,0/' "$(CS BezelV2Dark)"
g "file edited, nothing run"
q plasma-apply-colorscheme BezelV2Dark; echo "  [exit $?]"; g "after plasma-apply-colorscheme BezelV2Dark"
q plasma-apply-colorscheme "$(CS BezelV2Dark)"; echo "  [exit $?]"; g "after plasma-apply-colorscheme /full/path"
q plasma-apply-lookandfeel -a $D --keep-auto; g "after plasma-apply-lookandfeel -a ID --keep-auto"

echo; echo "===== 5c. update of the whole theme: what one re-apply refreshes"
fresh x5c; install_fix
q plasma-apply-lookandfeel -a $D > /dev/null
snap() { rm -rf "$HOME/snap-$1"; mkdir -p "$HOME/snap-$1"; cp -a "$XDG_CONFIG_HOME/kdeglobals" "$XDG_CONFIG_HOME/kdedefaults" "$HOME/snap-$1/"; }
dif() { diff -ru "$HOME/snap-$1" "$HOME/snap-$2" | grep -E '^[+-][^+-]|^diff' | sed "s#$HOME/##g" | grep -v 'ColorSchemeHash' ; }
snap v1
P=$XDG_DATA_HOME/plasma/look-and-feel/$D
sed -i 's/^Theme=breeze-dark/Theme=breeze/' "$P/contents/defaults"                       # changed key
printf '\n[kwinrc][org.kde.kdecoration2]\nBorderSize=Large\n' >> "$P/contents/defaults"   # hmm: second group header with the same name
sed -i 's/^DecorationHover=255,120,0/DecorationHover=250,100,0/' "$(CS BezelV2Dark)"      # changed colour
snap v2-files-only; echo "-- diff after only replacing files (expected: none)"; dif v1 v2-files-only
q plasma-apply-lookandfeel -a $D --keep-auto; snap v2-applied
echo "-- diff after plasma-apply-lookandfeel -a ID --keep-auto"; dif v1 v2-applied | sed 's/^/  /' | sort | uniq -c | sort -rn | head -30
echo "-- v3 drops BorderSize and the icon theme key again; re-apply"
sed -i '/^BorderSize=Large/d; /^Theme=breeze$/d' "$P/contents/defaults"
q plasma-apply-lookandfeel -a $D --keep-auto; snap v3-applied
echo "  kdedefaults/kwinrc BorderSize after the key was dropped from the package: '$(ini "$XDG_CONFIG_HOME/kdedefaults/kwinrc" org.kde.kdecoration2 BorderSize)'   kdedefaults/kdeglobals [Icons] Theme: '$(ini "$XDG_CONFIG_HOME/kdedefaults/kdeglobals" Icons Theme)'"
echo "-- does the re-apply remove a user-level override of a theme key? (user sets the cursor theme by hand, then the update re-applies)"
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Breeze_Light
q plasma-apply-lookandfeel -a $D --keep-auto
echo "  user kcminputrc [Mouse] cursorTheme after re-apply: '$(ini "$XDG_CONFIG_HOME/kcminputrc" Mouse cursorTheme || echo '(removed)')'"
