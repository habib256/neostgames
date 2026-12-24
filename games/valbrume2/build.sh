#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out
asm=${VASM:-../../tools/bin/vasmm68k_mot}
ruby art.rb
ruby bram.rb
ruby musique.rb
"$asm" -m68000 -Ftos -nosym -no-opt -L out/mer.lst -o out/MER.PRG mer.s
ruby ../../sdk/tools/pack.rb "$asm" out/MER.PRG out/BRAM.PRG --lazy
sh ../../sdk/tools/disque.sh out/Beyond.st VALBRUME2 out/BRAM.PRG
