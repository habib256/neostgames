#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Test captures and logs in $work"
cp out/Nain.st "$work/anim.st"
for m in st ste; do
  rom=104
  if [ "$m" = ste ]; then rom=162; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/anim.st" --disk-ro --frames 5440 --shot-from 4899 --shot-every 1 "$work/n$m" \
    --scancode-at 4800 02 --scancode-at 5100 39 --scancode-at 5130 4d --scancode-at 5160 4b \
    --scancode-at 5190 39 --scancode-at 5260 07 --scancode-at 5410 01 >"$work/$m.log" 2>&1
done
ruby mouvements/verifie.rb "$work"
