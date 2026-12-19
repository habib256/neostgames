#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out
cc -O2 -Wall -Wextra partition.c -lm -o out/partition
out/partition >out/son
m68k-elf-gcc -m68000 -mshort -mpcrel -O2 -fno-tree-loop-distribute-patterns -ffreestanding -fomit-frame-pointer -fwrapv -Wall -c carte.c -o out/carte.o
m68k-elf-as -m68000 faces.s -o out/faces.o
echo 'SECTIONS { . = 0; .text : { *(.entree) *(.text*) *(.rodata*) } }' >out/carte.ld
m68k-elf-ld --emit-relocs -T out/carte.ld -o out/carte.elf out/carte.o out/faces.o "$(m68k-elf-gcc -m68000 -print-libgcc-file-name)"
m68k-elf-objdump -r -j .text out/carte.elf >out/carte.reloc
if grep -E 'R_68K_(32|16|8)[[:space:]]' out/carte.reloc; then exit 1; fi
m68k-elf-objcopy -j .text -O binary out/carte.elf out/carte.bin
asm=${VASM:-../../tools/bin/vasmm68k_mot}
if ! test -x "$asm"; then asm=${VASM:-vasmm68k_mot}; fi
"$asm" -m68000 -Ftos -nosym -no-opt -o out/VOYAGE.PRG voyage.s
disk="out/Travelling.st"
dd if=/dev/zero of="$disk" bs=1024 count=720 2>/dev/null
mformat -i "$disk" -a -t 80 -h 2 -s 9 -v INSIDE ::
mmd -i "$disk" ::AUTO
mcopy -i "$disk" out/VOYAGE.PRG ::AUTO/
mdir -i "$disk" ::AUTO
