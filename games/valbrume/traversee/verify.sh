#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./traversee/assemble.sh
work=${1:-$(mktemp -d)}
echo "Route captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  t=$2
  ruby ../../sdk/tools/headless.rb "$m" prg out/ROUTE.PRG \
    --frames $((t+490)) --shot-from "$t" --shot-every 1 "$work/$m" \
    --joy-at $((t+10)) 08 --joy-at $((t+14)) 00 --joy-at $((t+16)) 08 --joy-at $((t+128)) 09 --joy-at $((t+165)) 08 \
    --joy-at $((t+184)) 00 --key-hold 34 --scancode-at $((t+191)) 39 \
    --joy-at $((t+248)) 04 --joy-at $((t+252)) 00 --joy-at $((t+254)) 04 --joy-at $((t+467)) 00
}
captures_pal
ruby traversee/controle.rb "$work"
