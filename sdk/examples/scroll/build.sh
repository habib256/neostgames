#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out
ruby panorama.rb
asm=${VASM:-vasmm68k_mot}
"$asm" -I../.. -m68000 -Ftos -no-opt -nosym -o out/SCROLL.PRG scroll.s
if [ "${AVEC_C:-0}" = 1 ]; then
    m68k-elf-gcc -m68000 -mpcrel -Os -ffreestanding -fomit-frame-pointer -Wall -Werror \
      -I../../include/c -c camera.c -o out/camera.o
    # Une seule fonction autonome. Refuser toute référence à reloger.
    if m68k-elf-objdump -r out/camera.o | grep R_68K_; then exit 1; fi
    m68k-elf-objcopy -j .text -O binary out/camera.o out/camera.bin
    "$asm" -I../.. -m68000 -Ftos -no-opt -nosym -DAVEC_C=1 -o out/SCROLLC.PRG scroll.s
fi
