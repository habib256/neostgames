#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out
asm=${VASM:-../../tools/bin/vasmm68k_mot}
# Générateurs indépendants, lancés ensemble. Attendre chacun pour son code.
attente=
for outil in 'ruby pistes.rb' 'ruby fond.rb' 'ruby bandeaux.rb' 'ruby police.rb' 'ruby air.rb' 'node squelette.js'; do
    $outil & attente="$attente $!"
done
for pid in $attente; do wait "$pid"; done
"$asm" -m68000 -Fbin -no-opt -quiet -L out/banque.lst -o out/banque.bin banque.s
ruby banque.rb
"$asm" -m68000 -Ftos -nosym -no-opt -quiet -L out/glisse.lst -o out/SNOW.PRG glisse.s
sh ../../sdk/tools/disque.sh out/Descent.st VALBRUME3 out/SNOW.PRG
