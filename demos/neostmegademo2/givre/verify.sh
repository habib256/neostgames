#!/bin/sh
# Une copie de travail et 241 captures à la fois, soit environ 87 Mo.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
cleanup_givre() {
    rm -f "$work"/f[0-9][0-9][0-9][0-9][0-9].ppm "$work/d.st" "$work/log"
    rmdir "$work"
}
trap cleanup_givre EXIT
trap 'exit 1' HUP INT TERM
for model in st ste; do
    rom=104
    start=2600
    if [ "$model" = ste ]; then rom=162; start=3000; fi
    cp out/Givre.st "$work/d.st"
    if ! "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$model" --mem 1m \
            --disk "$work/d.st" --disk-ro --frames "$((start+240))" \
            --shot-from "$((start-1))" --shot-every 1 "$work/f" >"$work/log" 2>&1; then
        cat "$work/log" >&2
        exit 1
    fi
    ruby givre/controle.rb "$work" "$model" "$start" 240
    rm -f "$work"/f[0-9][0-9][0-9][0-9][0-9].ppm
done
