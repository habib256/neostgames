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
modele=hybrid-${VALBRUME_FORGE:-1}
regen=false
if [ "$mode" = --disk ] || [ ! -f "$stamp" ] || [ "$(cat "$stamp")" != "$modele" ]; then regen=true; fi
for source in animations animations/apply.rb animations/compact.rb animations/forge/kit.json animations/forge/*.js animations/hybrid/*.rb animations/hybrid/*.js animations/hybrid/*.rb animations/hybrid/*.json animations/kaykit/*.js animations/kaykit/motions.json ../../sdk/tools/rig/*.js animations/edits.json ../../sdk/tools/toile.rb salle/*.rb mouvements/*.rb ../../assets/valbrume/nain.rb ../../assets/valbrume/lettres.rb; do
  if [ "$source" -nt "$stamp" ]; then regen=true; fi
done
for data in $(sed -n 's/^.*incbin "\(out\/[^"]*\)".*$/\1/p' salle/salle.s); do
  if [ ! -s "$data" ]; then regen=true; fi
done
if [ "$regen" = true ]; then
  ruby salle/genere.rb
  printf '%s\n' "$modele" > "$stamp"
fi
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
