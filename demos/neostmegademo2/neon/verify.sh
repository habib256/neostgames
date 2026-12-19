#!/bin/sh
# Les captures sont temporaires. Ne jamais monter l’image de construction.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Captures in $work"
for model in st ste; do
    rom=104
    if [ "$model" = ste ]; then rom=162; fi
    mkdir "$work/$model"
    cp out/Neon.st "$work/$model/d.st"
    "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$model" --mem 1m \
        --disk "$work/$model/d.st" --disk-ro --frames 3400 --shot-from 1699 --shot-every 1 "$work/$model/f" \
        --sound-dump "$work/$model/s.wav" --scancode-at 3250 39 >"$work/$model/log" 2>&1
done
ruby neon/controle.rb "$work"
