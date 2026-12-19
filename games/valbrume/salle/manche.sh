#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=${1:-$(mktemp -d)}
echo "Joystick captures in $work"
cp out/Salle.st "$work/Manche.st"
# Après les déplacements, sélectionner chaque autre geste en regardant à gauche.
set --
n=0
# Pioche, caisse, retour pioche (cache), chope (éviction), caisse (rechargement).
for i in 2 3 2 4 3 5 6 7 8; do
  debut=$((5450+n*120))
  set -- "$@" --joy-at "$debut" 82
  n=$((n+1))
  j=0
  while [ "$j" -lt "$i" ]; do
    set -- "$@" --joy-at "$((debut+20+6*j))" 88 --joy-at "$((debut+23+6*j))" 80
    j=$((j+1))
  done
  set -- "$@" --joy-at "$((debut+75))" 00
done
for m in st ste; do
  rom=104
  if [ "$m" = ste ]; then rom=162; fi
  "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" --machine "$m" --mem 1m \
    --disk "$work/Manche.st" --disk-ro --scancode-at 4370 22 --frames 6540 --shot-from 4499 --shot-every 5 "$work/$m" \
    --joy-at 4520 04 --joy-at 4526 00 --joy-at 4530 04 --joy-at 4610 00 --joy-at 4620 01 --joy-at 4700 02 --joy-at 4780 00 \
    --joy-at 4790 08 --joy-at 4796 00 --joy-at 4800 08 --joy-at 4820 09 --joy-at 4825 08 --joy-at 4960 00 \
    --joy-at 4970 80 --joy-at 4976 00 --joy-at 5020 82 --joy-at 5050 88 --joy-at 5060 80 --joy-at 5080 00 \
    --joy-at 5130 02 --joy-at 5160 00 --joy-at 5180 04 --joy-at 5186 00 --joy-at 5190 04 --joy-at 5390 00 "$@" >"$work/$m.log" 2>&1 &
done
wait
ruby salle/verifie.rb "$work" joystick
