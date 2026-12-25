#!/bin/bash
# Draws every icon, button and frame of the interface and packs them into assets/Art.rbxm.
# Needs node with playwright, three.js (its folder in $THREE), python with pillow, numpy and imagequant, and lune.
# build.sh all | frames | icon names...   (only what is named is drawn again, the rest is taken from the last time)
set -e
cd "$(dirname "$0")/../.."
W=${ART_DIR:-/tmp/starfall-art}
mkdir -p "$W/icons" "$W/frames" "$W/out"
case "$1" in
all) node tools/art/draw.cjs "$W/icons" icons & node tools/art/draw.cjs "$W/frames" frames; wait ;;
frames) node tools/art/draw.cjs "$W/frames" frames ;;
"") ;;
*) node tools/art/draw.cjs "$W/icons" icons "$@" ;;
esac
python3 tools/art/passes.py "$W"
rm -f "$W"/out/sheet*.bin
python3 tools/art/pack.py "$W" "$W/out"
lune run tools/art/pack "$W/out" assets/Art.rbxm
