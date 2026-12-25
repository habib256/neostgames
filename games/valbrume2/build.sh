#!/bin/sh
# Deux programmes et un lanceur sur une disquette de 720 Kio. Demande
# Pack68, voir sdk/tools/pack68/UTILISATION.md.
set -eu
cd "$(dirname "$0")"
mkdir -p out
asm=${VASM:-../../tools/bin/vasmm68k_mot}
export PACK68_HOME="${PACK68_HOME:-$HOME/.cache/pack68}"
ruby fabrique.rb mer
# La montée prépare aussi les poses et la musique communes aux deux actes.
JEU=1 sh montee/build.sh
"$asm" -m68000 -Ftos -nosym -no-opt -L out/mer.lst -o out/MER.PRG mer.s
ruby colis.rb
"$asm" -quiet -m68000 -Ftos -nosym -no-opt -o out/VALBRUM2.PRG lanceur.s
mkdir -p out/HDD
"$asm" -quiet -DDISQUEDUR -m68000 -Ftos -nosym -no-opt -o out/HDD/VALBRUM2.PRG lanceur.s
# Nom court pour le démarrage automatique sous TOS 1.62. Conserver
# aussi le nom habituel pour les installations et raccourcis existants.
cp out/HDD/VALBRUM2.PRG out/HDD/VAL2.PRG
cp out/SEA.PAK out/BRAM.PAK out/CLIMB.PAK out/HDD/
sh ../../sdk/tools/disque.sh out/Beyond.st VALBRUME2 out/VALBRUM2.PRG out/SEA.PAK out/BRAM.PAK out/CLIMB.PAK
