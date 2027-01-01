#!/bin/bash
# scene-splash.sh - ksplashqml in testing mode: screenshots every second
. /repo/visual/lib.sh
settle ${1:-4}; ksplashqml --test org.example.vistest.splash > "$OUT/splash.txt" 2>&1 & for i in 1 2 3; do sleep 1; shot splash-$i; done; pkill ksplashqml
