#!/bin/sh
set -eu
cd "$(dirname "$0")"
python3 art.py
python3 ruban.py
"${VASM:-vasmm68k_mot}" -m68000 -Ftos -no-opt -nosym -o out/VIBE.PRG vibe.s
disk=out/VibeDemo.st
sh ../../sdk/tools/disque.sh "$disk" VIBE out/VIBE.PRG
