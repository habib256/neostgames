#!/bin/sh
# Dossier C: isolé par lancement. Une disquette vierge évite que NeoST
# ne monte par défaut un autre logiciel dans A:.
set -eu
cd "$(dirname "$0")/.."
case "${1:-}" in
  ""|--test) ;;
  *) echo "Usage: $0 [--test]" >&2; exit 2 ;;
esac
./salle/build.sh --prg
work=$(mktemp -d "${TMPDIR:-/tmp}/neost-salle.XXXXXX")
trap 'rm -f "$work/c/SALLE.PRG" "$work/empty.st" "$work/screen.ppm"; rmdir "$work/c" "$work" 2>/dev/null || true' EXIT
mkdir "$work/c"
cp out/SALLE.PRG "$work/c/"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
if [ "${1:-}" = --test ]; then
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos104uk.img" --machine st --mem 1m \
    --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro \
    --auto SALLE.PRG --frames 275 --screenshot "$work/screen.ppm"
  ruby salle/demarrage.rb "$work/screen.ppm"
else
  NEOST_GEMDOS_DIR="$work/c" "$NEOST_ROOT/build/neost" --no-config --auto SALLE.PRG \
    "$NEOST_ROOT/roms/tos104uk.img" "$work/empty.st"
fi
