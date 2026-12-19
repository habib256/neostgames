#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p out
ruby forges/acier.rb
ruby forges/frappe.rb
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/FORGES.PRG forges/forge.s
disk="out/Forges.st"
sh ../../sdk/tools/disque.sh "$disk" FORGES out/FORGES.PRG
mdir -i "$disk" ::AUTO
