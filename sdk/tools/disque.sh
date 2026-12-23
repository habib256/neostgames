#!/bin/sh
# Disquette ST 720 Kio, ou 738 Kio avec NEOST_TRACKS=82 quand une production
# a besoin des deux pistes de plus. Le premier programme va dans AUTO, les banques
# suivantes à la racine, dans l’ordre indiqué. Ne publier qu’après succès.
set -eu
if [ "$#" -lt 3 ]; then
    echo "Usage: sh disque.sh image.st LABEL program.PRG [files ...]" >&2
    exit 2
fi
dest=$1
label=$2
prg=$3
shift 3
case "$dest" in
    *.[sS][tT]) ;;
    *) echo "Expected .st destination" >&2; exit 2 ;;
esac
test ! -d "$dest"
work=$(mktemp -d "$(dirname "$dest")/.disque.XXXXXX")
disk="$work/image.st"
trap 'rm -f "$disk"; rmdir "$work"' EXIT
pistes=${NEOST_TRACKS:-80}
case "$pistes" in 80|81|82) ;; *) echo "Expected 80 to 82 tracks" >&2; exit 2 ;; esac
dd if=/dev/zero of="$disk" bs=1024 count=$((pistes*9)) 2>/dev/null
# La géométrie reste celle d'une disquette double face. Un petit
# catalogue peut libérer des secteurs pour les sauvegardes du jeu.
if [ -n "${NEOST_ROOT_SECTORS:-}" ]; then
    mformat -i "$disk" -a -t "$pistes" -h 2 -s 9 -r "$NEOST_ROOT_SECTORS" -v "$label" ::
else
    mformat -i "$disk" -a -t "$pistes" -h 2 -s 9 -v "$label" ::
fi
mmd -i "$disk" ::AUTO
mcopy -i "$disk" "$prg" ::AUTO/
if [ "$#" -gt 0 ]; then
    mcopy -i "$disk" "$@" ::
fi
mv "$disk" "$dest"
