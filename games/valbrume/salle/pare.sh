#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=${1:-$(mktemp -d)}
echo "Guard captures in $work"
cp out/Salle.st "$work/Parade.st"
for m in st ste; do
  rom=104
  if [ "$m" = ste ]; then rom=162; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/Parade.st" --disk-ro --frames 4800 --shot-from 4499 --shot-every 1 "$work/$m" \
    --joy-at 4560 08 --joy-at 4566 00 --joy-at 4570 08 --joy-at 4605 00 --joy-at 4610 80 --joy-at 4616 00 \
    --joy-at 4670 04 --joy-at 4676 00 --joy-at 4680 04 --joy-at 4735 00 >"$work/$m.log" 2>&1 &
done
wait
ruby salle/pare.rb "$work"
