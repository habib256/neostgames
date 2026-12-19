#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./raid/assemble.sh
# Sans chemin explicite, ne pas accumuler les captures des deux TOS.
if [ "$#" -eq 0 ]; then
  work=$(mktemp -d /tmp/raid.XXXXXX)
  trap 'rm -f "$work/c/PORT.PAK" "$work/c/MINES.PAK" "$work/mesure.lst" "$work/mesure.prg" "$work/resultats" "$work"/*.probe "$work"/st*.ppm "$work"/st*.log "$work/empty.st" "$work/c/RAID.PRG"; rmdir "$work/c" "$work"' EXIT
else
  work=${1:?}
fi
mkdir -p "$work/c"
cp out/RAID.PRG out/PORT.PAK out/MINES.PAK "$work/c/"
echo "Raid captures in $work"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
pids=""
for m in st ste; do
  rom=104; t=250
  if [ "$m" = ste ]; then rom=162; t=750; fi
  set --
  if [ "${MESURE:-0}" = 1 ]; then
    sondes=$(ruby raid/mesure.rb "$work" "$rom" "$m" "$t")
    set -- $sondes
  fi
  # Même parcours jusqu'au roi. Sur ST, se retirer puis tirer des orbes.
  tours="10 310 610 910 1210 1510"
  if [ "$m" = ste ]; then tours="$tours 1810"; fi
  for n in $tours; do
    fin=$((n+195))
    if [ "$m" = st ] && [ "$n" = 1210 ]; then fin=1420; fi
    for i in $(seq "$n" 15 "$fin"); do
      set -- "$@" --joy-at $((t+i)) 80 --joy-at $((t+i+4)) 00
    done
    if [ "$m" = st ] && [ "$n" = 1210 ]; then
      set -- "$@" --joy-at $((t+1480)) 04 --joy-at $((t+1500)) 00
      # Quatre boules de forge au joystick.
      for j in 1505 1593 1681 1769; do
        set -- "$@" --joy-at $((t+j)) 80 --joy-at $((t+j+4)) 88 \
          --joy-at $((t+j+8)) 80 --joy-at $((t+j+54)) 00
      done
      break
    fi
    reprise=211
    if [ "$n" = 910 ]; then reprise=213; fi
    set -- "$@" --joy-at $((t+n+205)) 08 --joy-at $((t+n+209)) 00 --joy-at $((t+n+reprise)) 08 --joy-at $((t+n+295)) 00
  done
  set -- "$@" --joy-at $((t+2430)) 80 --joy-at $((t+2435)) 00
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro --auto RAID.PRG \
    --frames $((t+2850)) --shot-from "$t" --shot-every 12 "$work/$m" \
    "$@" >"$work/$m.probe" 2>"$work/$m.log" &
  pids="$pids $!"
done
for pid in $pids; do wait "$pid"; done
# Parade de la première lame puis riposte sur une brève pression.
"$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos104uk.img" --machine st --mem 1m \
  --disk "$work/empty.st" --disk-ro --gemdos "$work/c" --gemdos-ro --auto RAID.PRG \
  --joy-at 260 80 --joy-at 264 00 --joy-at 333 02 --joy-at 342 00 \
  --joy-at 345 80 --joy-at 348 00 --frames 370 --shot-from 344 --shot-every 4 \
  "$work/strike" >"$work/strike.log" 2>&1
if [ "${MESURE:-0}" = 1 ]; then
  ruby raid/controle.rb "$work" >"$work/resultats" || { cat "$work/resultats"; exit 1; }
  cat "$work/resultats"
  ruby raid/mesure.rb "$work"
else
  ruby raid/controle.rb "$work"
fi
