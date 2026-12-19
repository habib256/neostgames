#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
mkdir -p "$work/c"
cp out/SALLE.PRG "$work/c/"
echo "Bounce captures in $work"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
for m in st ste; do
  rom=104; t=250
  if [ "$m" = ste ]; then rom=162; t=750; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro --auto SALLE.PRG \
    --frames $((t+145)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at "$t" 09 --joy-at $((t+26)) 00 \
    --joy-at $((t+75)) 05 --joy-at $((t+101)) 00 >"$work/$m.log" 2>&1 &
done
wait
ruby salle/rebond.rb "$work"
