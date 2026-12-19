#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
mkdir -p "$work/c"
cp out/SALLE.PRG "$work/c/"
echo "Height captures in $work"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
for m in st ste; do
  rom=104; t=250
  if [ "$m" = ste ]; then rom=162; t=750; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro --auto SALLE.PRG \
    --frames $((t+220)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at "$t" 0a --joy-at $((t+16)) 02 --joy-at $((t+25)) 06 --joy-at $((t+41)) 00 \
    --joy-at $((t+48)) 80 --joy-at $((t+51)) 00 --joy-at $((t+56)) 81 --joy-at $((t+59)) 00 \
    --joy-at $((t+100)) 80 --joy-at $((t+103)) 00 --joy-at $((t+108)) 80 --joy-at $((t+111)) 00 \
    --joy-at $((t+114)) 82 --joy-at $((t+117)) 00 \
    --joy-at $((t+162)) 80 --joy-at $((t+165)) 81 --joy-at $((t+170)) 00 \
    --joy-at $((t+194)) 8a --joy-at $((t+200)) 00 >"$work/$m.log" 2>&1 &
done
wait
ruby salle/niveaux.rb "$work"
