#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out
asm=${VASM:-../../tools/bin/vasmm68k_mot}
# Générateurs indépendants, lancés ensemble. Attendre chacun pour son code.
attente=
for lot in pistes fond bandeaux police air squelette; do
    ruby fabrique.rb "$lot" & attente="$attente $!"
done
status=0
for pid in $attente; do wait "$pid" || status=1; done
[ "$status" = 0 ] || exit 1
"$asm" -m68000 -Fbin -no-opt -quiet -L out/banque.lst -o out/banque.bin banque.s
ruby banque.rb
"$asm" -m68000 -Ftos -nosym -no-opt -quiet -L out/glisse.lst -o out/SNOW.PRG glisse.s
sh ../../sdk/tools/disque.sh out/Descent.st VALBRUME3 out/SNOW.PRG
