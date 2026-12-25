#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
echo "Bounce captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  t=$2
  ruby ../../sdk/tools/headless.rb "$m" prg out/SALLE.PRG \
    --frames $((t+145)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at "$t" 09 --joy-at $((t+26)) 00 \
    --joy-at $((t+75)) 05 --joy-at $((t+101)) 00
}
captures_pal
ruby salle/rebond.rb "$work"
