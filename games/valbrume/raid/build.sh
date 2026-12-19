#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./traversee/build.sh
ruby raid/ennemis.rb
ruby raid/bandeau.rb
ruby raid/roi.rb
ruby raid/chute.rb
ruby raid/arcade.rb
ruby raid/titre.rb
if [ -f raid/port.rb ]; then ruby raid/port.rb; fi
if [ -f raid/marins.rb ]; then ruby raid/marins.rb; fi
ruby raid/mines.rb
ruby raid/monstres.rb
./raid/assemble.sh
