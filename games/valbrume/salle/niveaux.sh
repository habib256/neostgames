#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
echo "Height captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  t=$2
  ruby ../../sdk/tools/headless.rb "$m" prg out/SALLE.PRG \
    --frames $((t+220)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at "$t" 0a --joy-at $((t+16)) 02 --joy-at $((t+25)) 06 --joy-at $((t+41)) 00 \
    --joy-at $((t+48)) 80 --joy-at $((t+51)) 00 --joy-at $((t+56)) 81 --joy-at $((t+59)) 00 \
    --joy-at $((t+100)) 80 --joy-at $((t+103)) 00 --joy-at $((t+108)) 80 --joy-at $((t+111)) 00 \
    --joy-at $((t+114)) 82 --joy-at $((t+117)) 00 \
    --joy-at $((t+162)) 80 --joy-at $((t+165)) 81 --joy-at $((t+170)) 00 \
    --joy-at $((t+194)) 8a --joy-at $((t+200)) 00
}
captures_pal
ruby salle/niveaux.rb "$work"
