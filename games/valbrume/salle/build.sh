#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
# En développement, réassembler à chaque essai mais ne redessiner les
# banques que si une source change ou si un fichier requis manque.
mode=${1:---disk}
case "$mode" in
  --disk|--prg) ;;
  *) echo "Usage: $0 [--disk|--prg]" >&2; exit 2 ;;
esac
stamp=out/.salle-assets
regen=false
if [ "$mode" = --disk ] || [ ! -f "$stamp" ]; then regen=true; fi
for source in ../../sdk/tools/toile.rb salle/*.rb mouvements/*.rb ../../assets/valbrume/nain.rb ../../assets/valbrume/lettres.rb; do
  if [ "$source" -nt "$stamp" ]; then regen=true; fi
done
for data in $(sed -n 's/^.*incbin "\(out\/[^"]*\)".*$/\1/p' salle/salle.s); do
  if [ ! -s "$data" ]; then regen=true; fi
done
if [ "$regen" = true ]; then
  ruby salle/genere.rb
  touch "$stamp"
fi
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/SALLE.PRG salle/salle.s
if [ "$mode" = --prg ]; then exit 0; fi
disk="out/Salle.st"
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v SALLE ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/SALLE.PRG ::AUTO/
mdir -i "$disk" ::AUTO
