#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
if [ "${1:-}" != --menu ]; then
  ./neon/build.sh
  ./valbrume/build.sh
  ./forges/build.sh
  ./givre/build.sh
fi
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
ruby scrolling/menu.rb
"$asm" -m68000 -Ftos -nosym -no-opt -o out/MENU.PRG scrolling/menu.s
ruby scrolling/pack.rb
"$asm" -m68000 -Ftos -nosym -no-opt -o out/SCROLL.PRG scrolling/charge.s
disk=out/Scrolling.st
sh ../../sdk/tools/disque.sh "$disk" SCROLLING out/SCROLL.PRG out/MENU.LZ out/NEON.LZ out/VALBRUME.LZ out/FORGES.LZ out/GIVRE.LZ
mdir -i "$disk" ::
