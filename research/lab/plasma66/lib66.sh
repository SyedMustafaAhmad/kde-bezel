# helpers for the live Plasma 6.6 runs (source inside a session started with XVFB=1)
js() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1" 2>&1; }
px() { # print the colour of the wallpaper (middle of the screen) and of the panel (bottom centre, 20 px up), with a name for the fixture colours
  magick xwd:/tmp/fb/Xvfb_screen0 -alpha off /tmp/px.png
  local w p; w=$(magick /tmp/px.png -crop 1x1+700+500 +repage -format '%[hex:u.p{0,0}]' info:); p=$(magick /tmp/px.png -crop 1x1+1000+1172 +repage -format '%[hex:u.p{0,0}]' info:)
  case $w in FFFF00*) w="$w(F66Wall light)";; 800080*) w="$w(F66Wall dark)";; 00C000*) w="$w(F66User)";; C05A1A*) w="$w(other)";; *) w="$w(something else: Next or none)";; esac
  echo "wallpaper=$w panel=$p"
}
img() { js 'desktops().forEach(d=>{d.currentConfigGroup=["Wallpaper","org.kde.image","General"];print("Image=\""+d.readConfig("Image")+"\" ")})' | tr -d '\n'; }
appimg() { grep -n '^Image=' "$XDG_CONFIG_HOME/plasma-org.kde.plasma.desktop-appletsrc" | tr '\n' ' '; }
st() { printf '%-66s| %s | %s file:[%s] style=%s\n' "$1" "$(px)" "$(img)" "$(appimg)" "$(kreadconfig6 --file plasmarc --group Theme --key name)"; }
la() { plasma-apply-lookandfeel -a "$1" ${2:-} >/dev/null 2>&1; }
