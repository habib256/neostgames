#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./traversee/build.sh --assets
ruby raid/generators/ennemis.rb
ruby raid/generators/bandeau.rb
ruby raid/generators/roi.rb
ruby raid/generators/chute.rb
ruby raid/generators/arcade.rb
ruby raid/generators/titre.rb
if [ -f raid/generators/port.rb ]; then ruby raid/generators/port.rb; fi
if [ -f raid/generators/marins.rb ]; then ruby raid/generators/marins.rb; fi
if [ "${VALBRUME_I:-0}" != 1 ]; then
  ruby raid/generators/mines.rb
  ruby raid/generators/monstres.rb
fi
./raid/assemble.sh
# Arrêter la construction si la mémoire de 1 Mo ou la disquette débordent.
if [ "${VALBRUME_I:-0}" = 1 ]; then ruby raid/memoire.rb; fi
