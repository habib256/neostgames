#!/bin/sh
# Un tour entier, retour au bureau après le début du second tour.
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
echo "Captures in $work"
capture() {
    mkdir "$work/$1"
    cp 'out/NeoST Megademo II.st' "$work/$1/test.st"
    "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${2}uk.img" --machine "$1" --mem 1m \
        --disk "$work/$1/test.st" --disk-ro --frames 33000 --shot-from 1000 \
        --shot-every "$3" "$work/$1/f" --sound-dump "$work/$1/son.wav" \
        --scancode-at 32300 39 >"$work/$1/log" 2>&1
}
capture st 104 "${PAS_ST:-100}" &
pid=$!
capture ste 162 100
wait "$pid"
ruby controle-suite.rb "$work"
