#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
ruby neon/ville.rb
cc -O2 -Wall -Wextra musique.c -lm -o out/musique
out/musique >out/partition2
# Seize mesures, bloc de six trames, huit octets par entrée.
dd if=out/partition2 of=out/neon.ym bs=8 skip=768 count=256 2>/dev/null
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/NEON.PRG neon/pluie.s
disk="out/Neon.st"
sh ../../sdk/tools/disque.sh "$disk" NEON out/NEON.PRG
mdir -i "$disk" ::AUTO
