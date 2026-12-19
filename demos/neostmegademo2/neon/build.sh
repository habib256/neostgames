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
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v NEON ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/NEON.PRG ::AUTO/
mdir -i "$disk" ::AUTO
