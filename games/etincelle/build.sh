#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out
ruby art.rb
"${VASM:-vasmm68k_mot}" -m68000 -Ftos -nosym -no-opt -o out/SPARK.PRG vol.s
disk=out/Etincelle.st
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v SPARK ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/SPARK.PRG ::AUTO/
