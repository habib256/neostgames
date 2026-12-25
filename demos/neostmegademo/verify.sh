#!/bin/sh
# Monter une copie par session. Le test couvre le générique et le retour au logo.
set -eu
NEOST_ROOT=$(cd "${1:-${NEOST_ROOT:?Set NEOST_ROOT}}" && pwd)
export NEOST_ROOT
cd "$(dirname "$0")"
work=$(mktemp -d)
echo "Test captures in $work"
for model in st ste; do
    mkdir "$work/$model"
    ruby ../../sdk/tools/headless.rb "$model" disk "out/NeoST Megademo.st" \
        --frames 38508 --shot-every 37 "$work/$model/f" \
        --sound-dump "$work/$model/sound.wav" --scancode-at 38158 39
    # Le cube souvenir montre chaque face quelques trames seulement : captures serrées.
    mkdir "$work/$model/cube"
    ruby ../../sdk/tools/headless.rb "$model" disk "out/NeoST Megademo.st" \
        --frames 28400 --save-state "$work/$model/cube.state"
    ruby ../../sdk/tools/headless.rb "$model" disk "out/NeoST Megademo.st" \
        --load-state "$work/$model/cube.state" \
        --frames 2450 --shot-every 7 "$work/$model/cube/f"
done
python3 check.py "$work/st" "$work/ste"
# Sortie par Espace et clavier (souris rapide, Espace pendant une lecture).
sh sortie.sh "$NEOST_ROOT"
