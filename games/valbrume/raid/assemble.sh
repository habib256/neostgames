#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
asm=${VASM:-../../tools/bin/vasmm68k_mot}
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
ruby ../../sdk/tools/pack.rb "$asm" "$travail/RAID.PRG" "$travail/RAID.PRG"
disk="$travail/Raid.st"
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v RAID ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" "$travail/RAID.PRG" ::AUTO/
if [ -f raid/banques.sh ]; then sh raid/banques.sh "$disk"; fi
mdir -i "$disk" ::AUTO
mv "$disk" out/Raid.st
