#!/bin/sh
# Variante autonome à l'exécution, construite sur une copie de la première démo.
set -eu
cd "$(dirname "$0")"
base=../neostmegademo
# Même profondeur que la démo pour garder les chemins SDK et outils.
stage=../../.build/iron-dawn${SUFFIXE:-}
edition="$PWD/edition.patch"
mkdir -p "$stage" out
cp "$base"/*.[sch] "$base"/*.py "$base"/*.sh "$base"/*.i "$base"/*.txt "$stage/"
cp -R "$base/polices" "$stage/"
# Découpage sans rééchantillonnage, en retirant les filets des deux planches.
magick aube.png -crop 2x2@ +repage -shave 4x4 "$stage/jour%d.png"
magick forge.png -crop 2x2@ +repage -shave 4x4 "$stage/nuit%d.png"
cp "$stage/jour0.png" "$stage/pilot.png"
cp "$stage/jour2.png" "$stage/vol.png"
cp "$stage/jour3.png" "$stage/auto.png"
cp "$stage/nuit1.png" "$stage/cosmos.png"
# La galerie utilise les cases 1 et 3 de la première planche, puis les quatre suivantes.
magick "$stage/jour1.png" "$stage/nuit0.png" -append +duplicate +append "$stage/depart.png"
magick guerrier-du-belier.png manta-evasion.png -resize '785x488!' +append "$stage/duo.png"
magick "$stage/nuit2.png" "$stage/nuit3.png" +append "$stage/fin.png"
magick "$stage/duo.png" "$stage/fin.png" -append "$stage/retour.png"
mkdir -p "$stage/tests"
(cd "$stage" && patch -p0 < "$edition" && sh build.sh)
cp "$stage/out/NeoST Megademo.st" 'out/NeoST - Iron Dawn.st'
