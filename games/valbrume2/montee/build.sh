#!/bin/sh
# La montée. ../build.sh l'appelle et la range avec le jeu. Seule, elle
# donne aussi out/Montee.st pour les essais : make montee.
set -eu
cd "$(dirname "$0")"
mkdir -p out ../out
asm=${VASM:-../../../tools/bin/vasmm68k_mot}
[ -f ../out/motifs.bin ] || (cd .. && ruby bram.rb)
[ -f ../out/musique.i ] || (cd .. && ruby musique.rb)
cp ../out/musique.i out/musique.i
ruby genere.rb
"$asm" ${BANC:+-DBANC} -quiet -m68000 -Ftos -nosym -no-opt -L out/montee.lst -o out/CLIMB.PRG montee.s
[ -z "${JEU:-}" ] || exit 0
ruby ../../../sdk/tools/pack.rb "$asm" out/CLIMB.PRG out/PACKED.PRG --optimal --fast-raid --auto-filters
sh ../../../sdk/tools/disque.sh out/Montee.st CLIMB out/PACKED.PRG
