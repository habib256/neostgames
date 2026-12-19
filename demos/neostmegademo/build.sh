#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p out export
sh compile.sh
python3 flight_music.py
python3 showgen.py
python3 faune3d.py
python3 apercu.py --controle
python3 forge.py
python3 route.py
python3 riviera.py
# Convertisseur Spectrum 512 de NeoST, sans dépendance au reste de l'émulateur.
outil=../../tools/spectrum512
c++ -std=c++17 -O2 -I"$outil" "$outil/util/Spectrum512.cpp" "$outil/spectrum512.cpp" -o out/spectrum512
python3 gallery.py
sh show.sh
