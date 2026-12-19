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
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v NAIN ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/NAIN.PRG ::AUTO/
mdir -i "$disk" ::AUTO
if command -v magick >/dev/null 2>&1; then
  magick out/nain.ppm -transparent magenta out/Nain.png
fi
if command -v magick >/dev/null 2>&1; then
  magick out/gobelin.ppm -transparent magenta out/Gobelin.png
  magick out/arene.ppm out/Arene.png
  ruby mouvements/export.rb
fi
