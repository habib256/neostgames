#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
echo "Combat captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  t=$2
  ruby ../../sdk/tools/headless.rb "$m" prg out/SALLE.PRG \
    --frames $((t+330)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at "$t" 08 --joy-at $((t+12)) 00 \
    --joy-at $((t+20)) 80 --joy-at $((t+23)) 00 \
    --joy-at $((t+28)) 80 --joy-at $((t+31)) 00 \
    --joy-at $((t+35)) 80 --joy-at $((t+38)) 00 \
    --joy-at $((t+95)) 04 --joy-at $((t+98)) 00 --joy-at $((t+102)) 04 --joy-at $((t+105)) 00 \
    --joy-at $((t+125)) 08 --joy-at $((t+129)) 00 --joy-at $((t+131)) 08 --joy-at $((t+150)) 88 --joy-at $((t+154)) 00 \
    --joy-at $((t+180)) 09 --joy-at $((t+194)) 81 --joy-at $((t+199)) 00 \
    --joy-at $((t+225)) 08 --joy-at $((t+228)) 00 --joy-at $((t+231)) 0a --joy-at $((t+235)) 00 \
    --joy-at $((t+260)) 82 --joy-at $((t+280)) 86 --joy-at $((t+284)) 82 \
    --joy-at $((t+288)) 86 --joy-at $((t+292)) 82 --joy-at $((t+296)) 00
}
captures_pal
ruby salle/combat.rb "$work"
