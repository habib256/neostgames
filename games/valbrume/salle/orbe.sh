#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
work=${1:-$(mktemp -d)}
echo "Fireball captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  t=$2
  ruby ../../sdk/tools/headless.rb "$m" prg out/SALLE.PRG \
    --frames $((t+440)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at "$t" 04 --joy-at $((t+44)) 00 \
    --key-hold 52 --scancode-at $((t+48)) 39 \
    --joy-at $((t+132)) 02 --joy-at $((t+136)) 0a --joy-at $((t+139)) 08 \
    --joy-at $((t+141)) 88 --joy-at $((t+150)) 00 \
    --joy-at $((t+190)) 80 --joy-at $((t+245)) 00 \
    --joy-at $((t+280)) 80 --joy-at $((t+305)) 88 --joy-at $((t+315)) 80 --joy-at $((t+335)) 00 \
    --joy-at $((t+380)) 02 --joy-at $((t+386)) 08 --joy-at $((t+397)) 88 --joy-at $((t+405)) 00
}
captures_pal
ruby salle/orbe.rb "$work"
