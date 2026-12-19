#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
ruby animations/hybrid/disk.rb
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/HYBRID.PRG animations/hybrid/player.s
mkdir -p out/packed
ruby ../../sdk/tools/pack.rb "$asm" out/HYBRID.PRG out/packed/HYBRID.PRG
sh ../../sdk/tools/disque.sh out/Hybrid.st HYBRID out/packed/HYBRID.PRG
