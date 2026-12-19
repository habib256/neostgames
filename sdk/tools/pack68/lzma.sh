#!/bin/sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
cd "${PACK68_HOME:?}"
m68k-elf-gcc -m68000 -mpcrel -O3 -ffreestanding -ffunction-sections -fdata-sections -I"$here/include" -I7zip/C -nostdlib -Wl,--gc-sections,-Ttext=0 "$here/entry.S" "$here/lzma.c" 7zip/C/LzmaDec.c -lgcc -o lzma.elf
m68k-elf-objcopy -O binary lzma.elf lzma.bin
