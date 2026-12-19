#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out
ruby art.rb
"${VASM:-vasmm68k_mot}" -m68000 -Ftos -nosym -no-opt -o out/SPARK.PRG vol.s
disk=out/Etincelle.st
sh ../../sdk/tools/disque.sh "$disk" SPARK out/SPARK.PRG
