#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -DROUTE=1 -m68000 -Ftos -nosym -no-opt -o out/ROUTE.PRG salle/salle.s
disk=out/Route.st
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v ROUTE ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/ROUTE.PRG ::AUTO/
mdir -i "$disk" ::AUTO
