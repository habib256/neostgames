#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=${1:-$(mktemp -d)}
echo "Guard captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  ruby ../../sdk/tools/headless.rb "$m" disk out/Salle.st --frames 4800 --shot-from 4499 --shot-every 1 "$work/$m" \
    --joy-at 4560 08 --joy-at 4566 00 --joy-at 4570 08 --joy-at 4605 00 --joy-at 4610 80 --joy-at 4616 00 \
    --joy-at 4670 04 --joy-at 4676 00 --joy-at 4680 04 --joy-at 4735 00
}
captures_pal
ruby salle/pare.rb "$work"
