#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=${1:-$(mktemp -d)}
echo "Hammer captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  ruby ../../sdk/tools/headless.rb "$m" disk out/Salle.st --frames 4800 --shot-from 4499 --shot-every 1 "$work/$m" \
    --joy-at 4510 80 --joy-at 4570 00 --joy-at 4620 82 --joy-at 4626 00 \
    --joy-at 4660 81 --joy-at 4666 00 --joy-at 4700 80 --joy-at 4704 00 \
    --joy-at 4712 80 --joy-at 4716 00 --joy-at 4736 80 --joy-at 4740 00
}
captures_pal
ruby salle/charge.rb "$work"
