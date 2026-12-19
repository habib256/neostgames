#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -DROUTE=1 -m68000 -Ftos -nosym -no-opt -o out/ROUTE.PRG salle/salle.s
disk=out/Route.st
mkdir -p out/packed
ruby ../../sdk/tools/pack.rb "$asm" out/ROUTE.PRG out/packed/ROUTE.PRG
sh ../../sdk/tools/disque.sh "$disk" ROUTE out/packed/ROUTE.PRG
mdir -i "$disk" ::AUTO
