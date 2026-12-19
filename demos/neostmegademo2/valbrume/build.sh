#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
ruby ../../assets/valbrume/paysage.rb
ruby ../../assets/valbrume/ballade.rb
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/VALBRUME.PRG valbrume/pont.s
disk="out/Valbrume.st"
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v VALBRUME ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/VALBRUME.PRG ::AUTO/
mdir -i "$disk" ::AUTO
