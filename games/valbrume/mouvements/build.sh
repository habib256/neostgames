#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
ruby mouvements/atelier.rb
ruby mouvements/controle.rb
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/NAIN.PRG mouvements/atelier.s
disk="out/Nain.st"
# Conserver le PRG brut pour le débogueur. Le chargeur du SDK déplie
# la version disquette dans la mémoire déjà réservée par le programme.
mkdir -p out/packed
ruby ../../sdk/tools/pack.rb "$asm" out/NAIN.PRG out/packed/NAIN.PRG
sh ../../sdk/tools/disque.sh "$disk" NAIN out/packed/NAIN.PRG
mdir -i "$disk" ::AUTO
if command -v magick >/dev/null 2>&1; then
  magick out/nain.ppm -transparent magenta out/Nain.png
fi
if command -v magick >/dev/null 2>&1; then
  magick out/gobelin.ppm -transparent magenta out/Gobelin.png
  magick out/arene.ppm out/Arene.png
  ruby mouvements/export.rb
fi
