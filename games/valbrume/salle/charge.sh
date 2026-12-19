#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=${1:-$(mktemp -d)}
echo "Hammer captures in $work"
cp out/Salle.st "$work/Charge.st"
for m in st ste; do
  rom=104
  if [ "$m" = ste ]; then rom=162; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/Charge.st" --disk-ro --frames 4800 --shot-from 4499 --shot-every 1 "$work/$m" \
    --joy-at 4510 80 --joy-at 4570 00 --joy-at 4620 82 --joy-at 4626 00 \
    --joy-at 4660 81 --joy-at 4666 00 --joy-at 4700 80 --joy-at 4704 00 \
    --joy-at 4712 80 --joy-at 4716 00 --joy-at 4736 80 --joy-at 4740 00 >"$work/$m.log" 2>&1 &
done
wait
ruby salle/charge.rb "$work"
