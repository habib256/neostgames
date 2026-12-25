#!/bin/sh
# Deux tours de caméra, gel de la trajectoire, déplacement manuel puis retour GEM.
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
echo "Captures in $work"
for model in st ste; do
    shift_frames=0
    if [ "$model" = ste ]; then shift_frames=500; fi
    mkdir "$work/$model"
    ruby ../../sdk/tools/headless.rb "$model" disk out/Travelling.st \
        --frames "$((2750+shift_frames))" --shot-from "$((200+shift_frames))" \
        --shot-every 1 "$work/$model/f" --sound-dump "$work/$model/son.wav" \
        --scancode-at "$((2100+shift_frames))" 19 --scancode-at "$((2200+shift_frames))" 4d --key-hold 45 --scancode-at "$((2450+shift_frames))" 39
done
ruby controle.rb "$work"
