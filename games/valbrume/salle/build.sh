#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
mode=${1:---disk}
case "$mode" in
  --disk|--prg) ;;
  *) echo "Usage: $0 [--disk|--prg]" >&2; exit 2 ;;
esac
ruby salle/fabrique.rb
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/SALLE.PRG salle/salle.s
if [ "$mode" = --prg ]; then exit 0; fi
disk="out/Salle.st"
# Conserver le PRG brut pour le débogueur. Le chargeur du SDK déplie
# la version disquette dans la mémoire déjà réservée par le programme.
mkdir -p out/packed
ruby ../../sdk/tools/pack.rb "$asm" out/SALLE.PRG out/packed/SALLE.PRG
sh ../../sdk/tools/disque.sh "$disk" SALLE out/packed/SALLE.PRG
mdir -i "$disk" ::AUTO
