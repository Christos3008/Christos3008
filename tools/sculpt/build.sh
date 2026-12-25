#!/bin/bash
# Sculpts every drawing and packs the models into assets/Meshes.rbxm. Needs g++ and lune. Unchanged models come from the cache.
set -e
cd "$(dirname "$0")/../.."
W=${SCULPT_DIR:-/tmp/starfall-sculpt}
mkdir -p "$W/cache" "$W/out"
if [ tools/sculpt/sculpt.cpp -nt "$W/sculpt" ]; then
	g++ -O3 -march=native -ffast-math -std=c++17 -pthread -o "$W/sculpt" tools/sculpt/sculpt.cpp tools/sculpt/vendor/*.cpp
fi
lune run tools/sculpt/pets "$W/recipes.txt"
"$W/sculpt" "$W/recipes.txt" "$W/out" "$W/cache"
lune run tools/sculpt/pack "$W/recipes.txt" "$W/out" assets/Meshes.rbxm
