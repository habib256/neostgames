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
sh ../../sdk/tools/disque.sh "$disk" GIVRE out/GIVRE.PRG
mdir -i "$disk" ::AUTO
