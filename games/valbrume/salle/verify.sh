#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=${1:-$(mktemp -d)}
echo "Test captures in $work"
. ./captures.sh
scenario_pal() {
  m=$1
  ruby ../../sdk/tools/headless.rb "$m" disk out/Salle.st --scancode-at 4370 22 --frames 5640 --shot-from 4499 --shot-every 1 "$work/$m" \
    --key-hold 280 --scancode-at 4520 4b --scancode-at 4570 48 \
    --joy-at 4820 08 --joy-at 4830 00 --joy-at 4831 08 --joy-at 5100 00 --scancode-at 5000 1d \
    --joy-at 5310 04 --joy-at 5314 00 --joy-at 5316 04 --joy-at 5590 00 --scancode-at 5595 50
}
captures_pal
ruby salle/verifie.rb "$work"
