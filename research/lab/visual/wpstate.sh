# sourced: prints the wallpaper settings stored for each desktop, and the colour of one wallpaper pixel in a fresh screenshot
wp() { shot "$1"; local a=~/.config/plasma-org.kde.plasma.desktop-appletsrc
  echo "$1: pixel(60,60)=$(magick "$OUT/$1.png" -format '%[pixel:p{60,60}]' info:)  theme=$(cat ~/.config/kdedefaults/package)"
  echo "   plugin=$(grep -h '^wallpaperplugin=' $a | sort | uniq -c | tr '\n' ' ') stored: $(grep -hE '^(Image|PreviewImage|FillMode|Color)=' $a | tr '\n' ' ') groups: $(grep -c '^\[Containments.*Wallpaper' $a)"; }
