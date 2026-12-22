#!/bin/sh
set -eu
ruby raid/generators/banques.rb
case "$(basename "$1")" in
  Iles.st|Valbrume-II-*) mcopy -o -i "$1" out/MER.PAK out/MINES.PAK :: ;;
  *) mcopy -o -i "$1" out/continent/VAL.PAK out/PORT.PAK :: ;;
esac
