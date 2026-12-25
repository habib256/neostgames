#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=${1:-$(mktemp -d)}
echo "Joystick captures in $work"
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
. ./captures.sh
scenario_pal() {
  m=$1
  shift 2
  ruby ../../sdk/tools/headless.rb "$m" disk out/Salle.st --scancode-at 4370 22 --frames 6540 --shot-from 4499 --shot-every 5 "$work/$m" \
    --joy-at 4520 04 --joy-at 4526 00 --joy-at 4530 04 --joy-at 4610 00 --joy-at 4620 01 --joy-at 4700 02 --joy-at 4780 00 \
    --joy-at 4790 08 --joy-at 4796 00 --joy-at 4800 08 --joy-at 4820 09 --joy-at 4825 08 --joy-at 4960 00 \
    --joy-at 4970 80 --joy-at 4976 00 --joy-at 5020 82 --joy-at 5050 88 --joy-at 5060 80 --joy-at 5080 00 \
    --joy-at 5130 02 --joy-at 5160 00 --joy-at 5180 04 --joy-at 5186 00 --joy-at 5190 04 --joy-at 5390 00 "$@"
}
captures_pal "$@"
ruby salle/verifie.rb "$work" joystick
