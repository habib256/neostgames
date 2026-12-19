#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Captures in $work"
for model in st ste; do
    rom=104
    start=3100
    if [ "$model" = ste ]; then rom=162; start=3600; fi
    mkdir "$work/$model"
    cp out/Forges.st "$work/$model/d.st"
    "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$model" --mem 1m \
        --disk "$work/$model/d.st" --disk-ro --frames "$((start+1240))" \
        --shot-from "$((start-1))" --shot-every 1 "$work/$model/f" >"$work/$model/log" 2>&1
    ruby forges/controle.rb "$work" "$model"
done
