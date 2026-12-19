#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
mkdir -p "$work/c"
cp out/SALLE.PRG "$work/c/"
echo "Fireball captures in $work"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
for m in st ste; do
  rom=104; t=250
  if [ "$m" = ste ]; then rom=162; t=750; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro --auto SALLE.PRG \
    --frames $((t+440)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at "$t" 04 --joy-at $((t+44)) 00 \
    --key-hold 52 --scancode-at $((t+48)) 39 \
    --joy-at $((t+132)) 02 --joy-at $((t+136)) 0a --joy-at $((t+139)) 08 \
    --joy-at $((t+141)) 88 --joy-at $((t+150)) 00 \
    --joy-at $((t+190)) 80 --joy-at $((t+245)) 00 \
    --joy-at $((t+280)) 80 --joy-at $((t+305)) 88 --joy-at $((t+315)) 80 --joy-at $((t+335)) 00 \
    --joy-at $((t+380)) 02 --joy-at $((t+386)) 08 --joy-at $((t+397)) 88 --joy-at $((t+405)) 00 >"$work/$m.log" 2>&1 &
done
wait
ruby salle/orbe.rb "$work"
