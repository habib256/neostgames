#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out/packed
ruby art.rb
asm=${VASM:-vasmm68k_mot}
"$asm" -m68000 -Ftos -nosym -opt-size -L out/spark.lst -o out/SPARK.PRG vol.s
ruby ../../sdk/tools/pack.rb "$asm" out/SPARK.PRG out/packed/SPARK.PRG --dense
disk=out/Etincelle.st
sh ../../sdk/tools/disque.sh "$disk" SPARK out/packed/SPARK.PRG
