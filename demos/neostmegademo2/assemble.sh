#!/bin/sh
set -eu
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -I../../sdk/ -DSUITE=1 ${OPTIONS:-} -m68000 -Ftos -nosym -no-opt -o out/INSIDE.PRG voyage.s
sh ../../sdk/tools/disque.sh out/Inside.st INSIDE out/INSIDE.PRG
# Les trois programmes autonomes restent inchangés. Leurs variantes pour
# le chargeur acceptent un numéro de chapitre avant l'entrée superviseur.
case "$asm" in */*) asm="$(cd "$(dirname "$asm")" && pwd)/$(basename "$asm")";; esac
dest="$PWD/out"
"$asm" -I../../sdk/ -DSUITE=1 -DCOLLECTION=1 ${OPTIONS:-} -m68000 -Ftos -nosym -no-opt -o out/SHOW.PRG voyage.s
ruby orbite.rb
(cd ../vibedemo && "$asm" -DCOLLECTION=1 -m68000 -Ftos -nosym -no-opt -o "$dest/VIBE.PRG" vibe.s)
(cd ../../games/etincelle && "$asm" -DCOLLECTION=1 -m68000 -Ftos -nosym -no-opt -o "$dest/SPARK.PRG" vol.s)
ruby portail.rb
magick course.png -depth 8 rgb:out/course.rgb
ruby attente.rb
ruby scrolling/pack.rb --collection
"$asm" -DCOLLECTION=1 -m68000 -Ftos -nosym -no-opt -o out/MEGA2.PRG scrolling/charge.s
disk="out/NeoST Megademo II.st"
sh ../../sdk/tools/disque.sh "$disk" MEGA2 out/MEGA2.PRG out/mega/INSIDE.LZ out/mega/VIBE.LZ \
    out/mega/SPARK.LZ out/mega/NEON.LZ out/mega/VALBRUME.LZ out/mega/FORGES.LZ out/mega/GIVRE.LZ PACK68.TXT
mdir -i "$disk" ::
