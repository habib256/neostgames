#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./raid/assemble.sh
# Sans chemin explicite, ne pas accumuler les captures des deux TOS.
if [ "$#" -eq 0 ]; then
  work=$(mktemp -d /tmp/raid.XXXXXX)
  trap 'rm -f "$work"/*.probe "$work"/st*.ppm "$work"/st*.log; rmdir "$work"' EXIT
else
  work=$1
fi
echo "Raid captures in $work"
. ./captures.sh
scenario_pal() {
  ruby raid/mesure.rb "$1" "$2" "$work"
}
captures_pal
ruby raid/controle.rb "$work"
