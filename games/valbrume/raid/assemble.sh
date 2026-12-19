#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
asm=${VASM:-../../tools/bin/vasmm68k_mot}
ruby raid/generators/partition.rb
ruby raid/generators/hache.rb
ruby raid/generators/prologue.rb
ruby raid/generators/champs.rb
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
# Le roi échange son index avec les motifs des gobelins au même emplacement.
ruby -e 'abort "King bank overflow" if File.size("out/roi.dat")>File.size("out/horde.idx")+File.size("out/pleins.dat")'
"$asm" -DROUTE=1 -DRAID=1 -m68000 -Ftos -nosym -no-opt -o out/RAID.PRG salle/salle.s
# Le banc et le lancement GEMDOS gardent le binaire brut et ses symboles.
# Construire la disquette à part pour conserver la précédente en cas d'échec.
travail=$(mktemp -d out/.raid.XXXXXX)
trap 'rm -f "$travail/RAID.PRG" "$travail/Raid.st"; rmdir "$travail"' EXIT
# Sur disquette, ne transporter que la phase zéro des trois panoramas.
"$asm" -DROUTE=1 -DRAID=1 -DDISQUETTE=1 -m68000 -Ftos -nosym -no-opt -o "$travail/RAID.PRG" salle/salle.s >/dev/null
cp "$travail/RAID.PRG" out/AVENTURE.PRG
ruby ../../sdk/tools/pack.rb "$asm" "$travail/RAID.PRG" "$travail/RAID.PRG" --lazy
disk="$travail/Raid.st"
sh ../../sdk/tools/disque.sh "$disk" RAID "$travail/RAID.PRG"
if [ -f raid/banques.sh ]; then sh raid/banques.sh "$disk"; fi
mdir -i "$disk" ::AUTO
mv "$disk" out/Raid.st
