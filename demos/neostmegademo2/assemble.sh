#!/bin/sh
set -eu
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -DSUITE=1 ${OPTIONS:-} -m68000 -Ftos -nosym -no-opt -o out/INSIDE.PRG voyage.s
disk="out/NeoST Megademo II.st"
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v INSIDE ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/INSIDE.PRG ::AUTO/
mdir -i "$disk" ::AUTO
