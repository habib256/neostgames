#!/bin/sh
# Les captures sont temporaires. Ne jamais monter l’image de construction.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Captures in $work"
for model in st ste; do
    mkdir "$work/$model"
    ruby ../../sdk/tools/headless.rb "$model" disk out/Valbrume.st --frames 3800 --shot-from 1999 --shot-every 1 "$work/$model/f" \
        --sound-dump "$work/$model/s.wav" --scancode-at 3700 39 >"$work/$model/log" 2>&1
done
ruby valbrume/controle.rb "$work"
