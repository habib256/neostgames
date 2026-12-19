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
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v SCROLLING ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/SCROLL.PRG ::AUTO/
mcopy -i "$disk" out/MENU.LZ out/NEON.LZ out/VALBRUME.LZ out/FORGES.LZ out/GIVRE.LZ ::
mdir -i "$disk" ::
