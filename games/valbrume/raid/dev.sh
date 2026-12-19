#!/bin/sh
# Lancement sans attendre le chargement de la disquette, via un C isolé.
set -eu
cd "$(dirname "$0")/.."
./raid/build.sh
work=$(mktemp -d "${TMPDIR:-/tmp}/neost-raid.XXXXXX")
trap 'rm -f "$work/c/PORT.PAK" "$work/c/MINES.PAK" "$work/c/RAID.PRG" "$work/empty.st"; rmdir "$work/c" "$work" 2>/dev/null || true' EXIT
mkdir "$work/c"
cp out/AVENTURE.PRG "$work/c/RAID.PRG"
cp out/PORT.PAK out/MINES.PAK "$work/c/"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
NEOST_GEMDOS_DIR="$work/c" "$NEOST_ROOT/build/neost" --no-config --auto RAID.PRG \
  "$NEOST_ROOT/roms/tos104uk.img" "$work/empty.st"
