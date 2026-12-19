#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./traversee/assemble.sh
work=${1:-$(mktemp -d)}
mkdir -p "$work/c"
cp out/ROUTE.PRG "$work/c/"
echo "Route captures in $work"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
for m in st ste; do
  rom=104; t=250
  if [ "$m" = ste ]; then rom=162; t=750; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro --auto ROUTE.PRG \
    --frames $((t+490)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at $((t+10)) 08 --joy-at $((t+14)) 00 --joy-at $((t+16)) 08 --joy-at $((t+128)) 09 --joy-at $((t+165)) 08 \
    --joy-at $((t+184)) 00 --key-hold 34 --scancode-at $((t+191)) 39 \
    --joy-at $((t+248)) 04 --joy-at $((t+252)) 00 --joy-at $((t+254)) 04 --joy-at $((t+467)) 00 >"$work/$m.log" 2>&1 &
done
wait
ruby traversee/controle.rb "$work"
