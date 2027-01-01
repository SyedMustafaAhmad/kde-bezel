#!/bin/bash
# Generates throwaway wallpaper packages for E4 into $1 (default /lab/wp). Run inside the rig (needs ImageMagick "magick").
# Images are flat colours with a text label, so they stay tiny and are recognisable in screenshots and logs.
set -eu
OUT=${1:-/lab/wp}
rm -rf "$OUT"; mkdir -p "$OUT"
png() { # file WxH colour label
  local px=$(( ${2%x*} / 24 ))
  magick -size "$2" "xc:$3" -gravity center -fill white -pointsize "$px" -annotate 0 "$4\n$2" -strip -define png:compression-level=9 "$1"
}
meta() { # dir id name
  mkdir -p "$1"
  printf '{\n    "KPlugin": {\n        "Authors": [ { "Name": "Bezel lab" } ],\n        "Id": "%s",\n        "License": "CC0-1.0",\n        "Name": "%s"\n    }\n}\n' "$2" "$3" > "$1/metadata.json"
}
svg() { # file W H bg label
  cat > "$1" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="$2" height="$3" viewBox="0 0 $2 $3">
  <rect width="$2" height="$3" fill="$4"/>
  <g stroke="#ffffff" stroke-width="1" fill="none">
    <circle cx="$(( $2 / 2 ))" cy="$(( $3 / 2 ))" r="$(( $3 / 3 ))"/>
    <line x1="0" y1="0" x2="$2" y2="$3"/>
    <line x1="0" y1="$3" x2="$2" y2="0"/>
  </g>
  <text x="$(( $2 / 2 ))" y="$(( $3 / 2 ))" font-family="Noto Sans" font-size="$(( $3 / 20 ))" fill="#ffffff" text-anchor="middle">$5 ${2}x${3} (vector)</text>
</svg>
SVG
}

# 1. PNG-only package with light and dark sets
P=$OUT/BezelTest; meta "$P" BezelTest "Bezel Test"; mkdir -p "$P/contents/images" "$P/contents/images_dark"
for s in 1080x1920 1920x1080 2560x1600 2880x1920 3440x1440 3840x2160 5120x2880; do png "$P/contents/images/$s.png" $s "#c05a1a" "BezelTest light"; done
for s in 1920x1080 2880x1920 5120x2880; do png "$P/contents/images_dark/$s.png" $s "#2a1a10" "BezelTest dark"; done

# 2. One SVG named with a 3:2 size next to a 16:9 PNG
P=$OUT/BezelTestSvg; meta "$P" BezelTestSvg "Bezel Test SVG"; mkdir -p "$P/contents/images" "$P/contents/images_dark"
svg "$P/contents/images/3000x2000.svg" 3000 2000 "#1a5ac0" "BezelTestSvg light"
png "$P/contents/images/5120x2880.png" 5120x2880 "#1a5ac0" "BezelTestSvg light"
svg "$P/contents/images_dark/3000x2000.svg" 3000 2000 "#101a2a" "BezelTestSvg dark"

# 3. SVG whose file name carries no size
P=$OUT/BezelTestSvgNoSize; meta "$P" BezelTestSvgNoSize "Bezel Test SVG without size"; mkdir -p "$P/contents/images"
svg "$P/contents/images/base.svg" 3000 2000 "#1ac05a" "BezelTestSvgNoSize"

# 4. A single SVG claiming a large 16:9 size
P=$OUT/BezelTestOneSvg; meta "$P" BezelTestOneSvg "Bezel Test single SVG"; mkdir -p "$P/contents/images"
svg "$P/contents/images/5120x2880.svg" 5120 2880 "#5a1ac0" "BezelTestOneSvg"

# 5. Loose single files
svg "$OUT/loose-3000x2000.svg" 3000 2000 "#808000" "loose svg"
png "$OUT/loose-1920x1080.png" 1920x1080 "#008080" "loose png"
( cd "$OUT" && find . -type f -printf '%p\t%s bytes\n' | sort )
