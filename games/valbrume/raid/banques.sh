#!/bin/sh
set -eu
ruby raid/banques.rb
mcopy -i "$1" out/PORT.PAK ::PORT.PAK
mcopy -i "$1" out/MINES.PAK ::MINES.PAK
