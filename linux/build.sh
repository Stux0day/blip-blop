#!/usr/bin/env bash
# Builds Blip'n Blop on Linux (Release) and installs it in linux/BlipnBlop.
# Needs a C++ compiler, CMake, and the SDL2 and SDL2_mixer development files,
# on Debian or Ubuntu: sudo apt install build-essential cmake libsdl2-dev libsdl2-mixer-dev
# Usage: linux/build.sh [install folder]
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$here/../vc-projects/Blip_n_Blop_3"
build="$here/build"
prefix="${1:-$here/BlipnBlop}"

# One compiler per processor: "--parallel" alone means "make -j" without a limit
jobs="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)"

cmake -S "$src" -B "$build" -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build "$build" --parallel "$jobs"
cmake --install "$build" --prefix "$prefix"

echo "Done. Start the game from its folder: cd \"$prefix\" && ./blipblop"
