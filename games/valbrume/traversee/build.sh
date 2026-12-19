#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
ruby ../../assets/valbrume/paysage.rb --route
ruby ../../assets/valbrume/ballade.rb
ruby traversee/adapte.rb
if [ "${1:-}" != --assets ]; then ./traversee/assemble.sh; fi
