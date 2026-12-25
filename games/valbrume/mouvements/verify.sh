#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Test captures and logs in $work"
for m in st ste; do
  ruby ../../sdk/tools/headless.rb "$m" disk out/Nain.st \
    --frames 5440 --shot-from 4899 --shot-every 1 "$work/n$m" \
    --scancode-at 4800 02 --scancode-at 5100 39 --scancode-at 5130 4d --scancode-at 5160 4b \
    --scancode-at 5190 39 --scancode-at 5260 07 --scancode-at 5410 01 >"$work/$m.log" 2>&1
done
ruby mouvements/verifie.rb "$work"
