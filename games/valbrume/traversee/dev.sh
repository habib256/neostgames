#!/bin/sh
# Lancement sans attendre le chargement de la disquette, via un C isolé.
set -eu
cd "$(dirname "$0")/.."
./traversee/build.sh
work=$(mktemp -d "${TMPDIR:-/tmp}/neost-route.XXXXXX")
trap 'rm -f "$work/c/ROUTE.PRG" "$work/empty.st"; rmdir "$work/c" "$work" 2>/dev/null || true' EXIT
mkdir "$work/c"
cp out/ROUTE.PRG "$work/c/"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
NEOST_GEMDOS_DIR="$work/c" "$NEOST_ROOT/build/neost" --no-config --auto ROUTE.PRG \
  "$NEOST_ROOT/roms/tos104uk.img" "$work/empty.st"
