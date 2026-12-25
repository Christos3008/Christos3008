#!/bin/bash
# Builds the whole map: the simple version (assets/Map.rbxm), and the sculpted models that the game shows close by
# (assets/Looks.rbxm). Needs g++ and lune. Unchanged models come from the cache.
set -e
cd "$(dirname "$0")/../.."
W=${SCENERY_DIR:-/tmp/starfall-scenery}
C="$W/cache/$(cat tools/sculpt/scenery.cpp tools/sculpt/sculpt.cpp | md5sum | head -c 10)"
mkdir -p "$C" "$W/out"
if [ ! -f "$W/scenery" ] || [ tools/sculpt/scenery.cpp -nt "$W/scenery" ]; then
	g++ -O3 -march=native -ffast-math -std=c++17 -pthread -Wno-unused-function -o "$W/scenery" tools/sculpt/scenery.cpp tools/sculpt/vendor/*.cpp
fi
lune run tools/bake-map "$W/recipes.txt"
"$W/scenery" "$W/recipes.txt" "$W/out" "$C"
lune run tools/sculpt/shelve "$W/out" assets/Looks.rbxm src/shared/LookInfo.luau
