#!/bin/sh
set -eu
: "${NEOST_ROOT:?Set NEOST_ROOT}"
w=$(mktemp -d)
trap 'rm -f "$w/game.st"; rmdir "$w"' EXIT
cp "$1" "$w/game.st"
"$NEOST_ROOT/build/neost" --no-config "$NEOST_ROOT/roms/tos104uk.img" "$w/game.st"
