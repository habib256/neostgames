#!/bin/sh
set -eu
build="${NEOST_ROOT:?Set NEOST_ROOT}/build"
dir="$build/generated/moira/Moira"
# Utiliser exactement les options du cœur déjà compilé par CMake.
flags=$(sed -n 's/^CXX_DEFINES = //p' "$build/CMakeFiles/neost_moira.dir/flags.make")
c++ -std=c++20 -O3 -DNDEBUG $flags -I"$dir" "$(dirname "$0")/probe.cpp" "$build/libneost_core.a" -o "${PACK68_HOME:?}/probe"
