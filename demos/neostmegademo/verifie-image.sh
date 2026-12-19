#!/bin/sh
# Comparer les contenus utiles et ignorer la date et le numéro de volume FAT.
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -f "$work/AUTO/MEGADEMO.PRG" "$work/GALERIE.DAT"; rmdir "$work/AUTO" "$work"' EXIT
mkdir "$work/AUTO"
verifie() {
    for nom in AUTO/MEGADEMO.PRG GALERIE.DAT; do
        mcopy -o -i "$1" "::$nom" "$work/$nom"
    done
    (cd "$work" && shasum -a 256 -c -) <"$2"
}
verifie 'out/NeoST Megademo.st' tests/FLOPPY.sha256
verifie '../neostmegademo-belier/out/NeoST - Iron Dawn.st' ../neostmegademo-belier/tests/FLOPPY.sha256
