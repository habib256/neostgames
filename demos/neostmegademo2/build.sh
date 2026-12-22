#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "${1:-}" != --ready ]; then
    make -C ../.. scrolling vibe etincelle
fi
./voyage-build.sh
# Un seul calendrier pour les générateurs, le menu et la VBL.
ruby -e 'd=File.read("spectacle.h")[/^#define DATES (.*)$/,1].split(","); puts "DureeSuite equ #{d.pop}", "Debuts dc.w #{d.shift}", "Suivants dc.w #{d.join(",")}"' >out/dates.i
cc -O2 -Wall -Wextra musique.c -lm -o out/musique
cc -O2 -Wall -Wextra decors.c -lm -o out/decors
out/musique >out/partition2
magick atelier.png -resize '320x200!' -depth 8 rgb:out/piece.rgb
out/decors <out/piece.rgb >out/art
m68k-elf-gcc -m68000 -mshort -mpcrel -O2 -DSUITE -fno-tree-loop-distribute-patterns -ffreestanding -fomit-frame-pointer -fwrapv -Wall -c carte.c -o out/carte.o
m68k-elf-as -m68000 faces.s -o out/faces.o
echo 'SECTIONS { . = 0; .text : { *(.entree) *(.text*) *(.rodata*) } }' >out/carte.ld
m68k-elf-ld --emit-relocs -T out/carte.ld -o out/carte.elf out/carte.o out/faces.o "$(m68k-elf-gcc -m68000 -print-libgcc-file-name)"
m68k-elf-objdump -r -j .text out/carte.elf >out/carte.reloc
if grep -E 'R_68K_(32|16|8)[[:space:]]' out/carte.reloc; then exit 1; fi
m68k-elf-objcopy -j .text -O binary out/carte.elf out/carte.bin
m68k-elf-gcc -m68000 -mshort -mpcrel -O2 -fno-tree-loop-distribute-patterns -ffreestanding -fomit-frame-pointer -fwrapv -Wall -c effets.c -o out/effets.o
m68k-elf-as -m68000 pixels.s -o out/pixels.o
m68k-elf-ld --emit-relocs -T out/carte.ld -o out/suite.elf out/effets.o out/pixels.o out/faces.o "$(m68k-elf-gcc -m68000 -print-libgcc-file-name)"
m68k-elf-objdump -r -j .text out/suite.elf >out/suite.reloc
if grep -E 'R_68K_(32|16|8)[[:space:]]' out/suite.reloc; then exit 1; fi
m68k-elf-objcopy -j .text -O binary out/suite.elf out/suite.bin
sh assemble.sh
