#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
mkdir -p "$work/c"
cp out/SALLE.PRG "$work/c/"
echo "Jump captures in $work"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
for m in st ste; do
  rom=104; t=250
  if [ "$m" = ste ]; then rom=162; t=750; fi
  # Petit et grand sauts, relance avant le sol, piqué, demi-tour,
  # course puis lâcher du manche, échelle et saut depuis les barreaux.
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro --auto SALLE.PRG \
    --frames $((t+420)) --shot-from "$t" --shot-every 1 "$work/$m" --scancode-at $((t-20)) 22 \
    --joy-at "$t" 01 --joy-at $((t+4)) 00 \
    --joy-at $((t+40)) 01 --joy-at $((t+85)) 00 \
    --joy-at $((t+90)) 01 --joy-at $((t+115)) 00 --joy-at $((t+122)) 01 --joy-at $((t+135)) 02 --joy-at $((t+158)) 00 \
    --joy-at $((t+165)) 09 --joy-at $((t+177)) 05 --joy-at $((t+201)) 00 \
    --joy-at $((t+210)) 04 --joy-at $((t+216)) 00 --joy-at $((t+220)) 04 --joy-at $((t+235)) 01 --joy-at $((t+258)) 00 \
    --joy-at $((t+275)) 04 --joy-at $((t+281)) 00 --joy-at $((t+285)) 04 --joy-at $((t+340)) 00 --joy-at $((t+345)) 01 \
    --joy-at $((t+365)) 09 --joy-at $((t+400)) 00 >"$work/$m.log" 2>&1 &
done
wait
ruby salle/saut.rb "$work"
