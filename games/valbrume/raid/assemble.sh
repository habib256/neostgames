#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
export VASM="$asm"
ruby raid/generators/aventure.rb
ruby raid/generators/chargement.rb
ruby raid/generators/impacts.rb
ruby raid/generators/archer.rb
ruby raid/generators/renvoi.rb
ruby raid/generators/colonnes.rb
ruby raid/generators/partition.rb
ruby raid/generators/hache.rb
ruby raid/generators/prologue.rb
ruby raid/generators/champs.rb
ruby raid/generators/etapes.rb
ruby raid/generators/pistes.rb
# Le roi échange son index avec les motifs des gobelins au même emplacement.
ruby -e 'abort "King bank overflow" if File.size("out/roi.dat")>File.size("out/horde.idx")+File.size("out/pleins.dat")'
"$asm" -DROUTE=1 -DRAID=1 -m68000 -Ftos -nosym -no-opt -o out/RAID.PRG salle/salle.s
# Le banc et le lancement GEMDOS gardent le binaire brut et ses symboles.
# Construire la disquette à part pour conserver la précédente en cas d'échec.
travail=$(mktemp -d out/.raid.XXXXXX)
trap 'rm -f "$travail/attente.i" "$travail/BRAM.PRG" "$travail/RAID.PRG" "$travail/Raid.st"; rmdir "$travail"' EXIT
# Sur disquette, ne transporter que la phase zéro des trois panoramas.
assemble_episode() {
optimisation=-no-opt
if [ "${1:-}" = -DCONTINENT=1 ]; then optimisation=-opt-size; fi
"$asm" -DROUTE=1 -DRAID=1 -DDISQUETTE=1 "$@" -m68000 -Ftos -nosym "$optimisation" -o "$travail/RAID.PRG" salle/salle.s >/dev/null
if [ "$#" -eq 0 ]; then cp "$travail/RAID.PRG" out/AVENTURE.PRG; fi
mode=--lazy
if [ "${1:-}" = -DCONTINENT=1 ]; then mode="--dense-deep --rasters"; fi
ruby ../../sdk/tools/pack.rb "$asm" "$travail/RAID.PRG" "$travail/RAID.PRG" $mode
disk="$travail/Raid.st"
# Le lanceur contrôle l'entête avant de démarrer le programme autonome.
ruby -e '
  prg=File.binread(ARGV.first)
  header=prg.byteslice(0,28)
  magic,text,data,bss,symbols,_,_,abs=header.unpack("nN6n")
  abort "Invalid packed program" unless magic==0x601a && data==0 && symbols==0 &&
    abs==0 && bss>=4 && prg.size==text+32 && prg.end_with?("\0"*4)
  puts "TailleTexte equ #{text}", "TailleRam equ #{text+bss}"
  puts "Entete dc.b #{header.bytes.join(",")}"
' "$travail/RAID.PRG" > "$travail/attente.i"
"$asm" "$@" -I"$travail" -m68000 -Ftos -nosym -no-opt -o "$travail/BRAM.PRG" raid/attente.s
}
ruby raid/generators/banques.rb
assemble_episode -DCONTINENT=1 -DLANCEUR=1
# 48 entrées suffisent à la racine. Conserver quatre grappes libres
# pour les deux profils alternés et la marge de fin de volume du TOS.
# Les images en paires et les différences des chutes ramènent le jeu à 80 pistes.
NEOST_TRACKS=80 NEOST_ROOT_SECTORS=3 sh ../../sdk/tools/disque.sh out/Continent.st VALBRUME "$travail/BRAM.PRG" "$travail/RAID.PRG" out/continent/VAL.PAK out/PORT.PAK
if [ "${VALBRUME_I:-0}" = 1 ]; then
  # Aussi jouable par GEMDOS, avec l'épilogue des quais.
  "$asm" -DROUTE=1 -DRAID=1 -DDISQUETTE=1 -DCONTINENT=1 -m68000 -Ftos -nosym -no-opt -o out/AVENTURE.PRG salle/salle.s
else
  assemble_episode -DILES=1 -DLANCEUR=1
  sh ../../sdk/tools/disque.sh out/Iles.st VALBRUME2 "$travail/BRAM.PRG" "$travail/RAID.PRG" out/MER.PAK out/MINES.PAK
  # Version de mesure qui enchaîne les deux épisodes par GEMDOS.
  assemble_episode
fi
cp out/Continent.st "$disk"
mdir -i "$disk" ::AUTO
mv "$disk" out/Raid.st
