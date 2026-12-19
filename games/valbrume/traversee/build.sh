#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./salle/build.sh --prg
ruby ../../assets/valbrume/paysage.rb --route
ruby ../../assets/valbrume/ballade.rb
ruby traversee/adapte.rb
./traversee/assemble.sh
