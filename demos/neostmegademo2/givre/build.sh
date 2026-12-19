#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
ruby givre/alpes.rb
ruby givre/cloches.rb
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/GIVRE.PRG givre/neige.s
disk="out/Givre.st"
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v GIVRE ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/GIVRE.PRG ::AUTO/
mdir -i "$disk" ::AUTO
