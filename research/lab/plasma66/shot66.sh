#!/bin/bash
# shot66.sh OUT.png - picture of the whole virtual desktop; works only in a session started with XVFB=1
sleep "${2:-0}"; magick "xwd:/tmp/fb/Xvfb_screen0" -alpha off -strip "$1" && identify -format '%f %wx%h %k colours\n' "$1"
