#!/bin/sh
# Un tour entier, retour au bureau après le début du second tour.
set -eu
cd "$(dirname "$0")"
fin=$(sed -n 's/^#define DATES .*,//p' spectacle.h)
fin=$((fin/100*100+5200))
work=$(mktemp -d)
echo "Captures in $work"
capture() {
    mkdir "$work/$1"
    ruby ../../sdk/tools/headless.rb "$1" disk out/Inside.st \
        --frames "$fin" --shot-from 1000 \
        --shot-every "$2" "$work/$1/f" --sound-dump "$work/$1/son.wav" \
        --scancode-at $((fin-700)) 39 >"$work/$1/log" 2>&1
}
capture st "${PAS_ST:-100}" &
pid=$!
capture ste 100
wait "$pid"
ruby controle-suite.rb "$work"
