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
sh ../../sdk/tools/disque.sh "$disk" VALBRUME out/VALBRUME.PRG
mdir -i "$disk" ::AUTO
