#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
: "${NEOST_ROOT:?Set NEOST_ROOT to the NeoST checkout}"
sh examples/scroll/build.sh
w=$(mktemp -d /tmp/ngscroll.XXXXXX)
trap 'rm -f "$w"/*.ppm "$w"/*.log "$w"/blank.st "$w"/c/*.PRG; rmdir "$w/c" "$w"' EXIT
mkdir "$w/c"
dd if=/dev/zero of="$w/blank.st" bs=1024 count=720 2>/dev/null
mformat -i "$w/blank.st" -a -t 80 -h 2 -s 9 ::
programmes=SCROLL
if [ "${AVEC_C:-0}" = 1 ]; then programmes="SCROLL SCROLLC"; fi
for prg in $programmes; do
    cp "examples/scroll/out/$prg.PRG" "$w/c/"
    for m in st ste; do
        t=240; rom=104
        if [ "$m" = ste ]; then t=660; rom=162; fi
        "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" \
          --machine "$m" --mem 1m --disk "$w/blank.st" --disk-ro \
          --gemdos "$w/c" --gemdos-ro --auto "$prg.PRG" --frames $((t+105)) \
          --shot-from "$t" --shot-every 1 "$w/frame" >"$w/test.log" 2>&1 || { cat "$w/test.log"; exit 1; }
        ruby examples/scroll/controle.rb "$w/frame" "$m"
        rm -f "$w"/frame*.ppm
    done
done
