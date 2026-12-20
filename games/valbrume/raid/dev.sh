#!/bin/sh
# Lancement sans attendre le chargement de la disquette, via un C isolé.
set -eu
cd "$(dirname "$0")/.."
./raid/build.sh
work=$(mktemp -d "${TMPDIR:-/tmp}/neost-raid.XXXXXX")
trap 'rm -f "$work/empty.st"; rmdir "$work" 2>/dev/null || true' EXIT
# Garder les deux sauvegardes hors des produits de compilation.
drive="$PWD/.local/raid"
if [ "${VALBRUME_I:-0}" = 1 ]; then
  drive="$drive/continent"
fi
mkdir -p "$drive"
# Le retour des quais relit la banque du val dans le PRG sous ce nom.
cp out/AVENTURE.PRG out/VAL.PAK out/PORT.PAK "$drive/"
if [ "${VALBRUME_I:-0}" != 1 ]; then
  cp out/MER.PAK out/MINES.PAK "$drive/"
fi
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
NEOST_GEMDOS_DIR="$drive" "$NEOST_ROOT/build/neost" --no-config --auto AVENTURE.PRG \
  "$NEOST_ROOT/roms/tos104uk.img" "$work/empty.st"
