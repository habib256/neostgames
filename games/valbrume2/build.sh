#!/bin/sh
# Deux programmes et un lanceur sur une disquette de 720 Kio. Demande
# Pack68, voir sdk/tools/pack68/UTILISATION.md.
set -eu
cd "$(dirname "$0")"
mkdir -p out
asm=${VASM:-../../tools/bin/vasmm68k_mot}
export PACK68_HOME="${PACK68_HOME:-$HOME/.cache/pack68}"
ruby art.rb
ruby bram.rb
ruby musique.rb
"$asm" -m68000 -Ftos -nosym -no-opt -L out/mer.lst -o out/MER.PRG mer.s
JEU=1 sh montee/build.sh
ruby colis.rb
"$asm" -quiet -m68000 -Ftos -nosym -no-opt -o out/VALBRUM2.PRG lanceur.s
sh ../../sdk/tools/disque.sh out/Beyond.st VALBRUME2 out/VALBRUM2.PRG out/SEA.PAK out/BRAM.PAK out/CLIMB.PAK
