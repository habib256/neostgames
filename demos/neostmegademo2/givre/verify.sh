#!/bin/sh
# Une copie de travail et 241 captures à la fois, soit environ 87 Mo.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
cleanup_givre() {
    rm -f "$work"/f[0-9][0-9][0-9][0-9][0-9].ppm "$work/log"
    rmdir "$work"
}
trap cleanup_givre EXIT
trap 'exit 1' HUP INT TERM
for model in st ste; do
    start=2600
    if [ "$model" = ste ]; then start=3000; fi
    if ! ruby ../../sdk/tools/headless.rb "$model" disk out/Givre.st --frames "$((start+240))" \
            --shot-from "$((start-1))" --shot-every 1 "$work/f" >"$work/log" 2>&1; then
        cat "$work/log" >&2
        exit 1
    fi
    ruby givre/controle.rb "$work" "$model" "$start" 240
    rm -f "$work"/f[0-9][0-9][0-9][0-9][0-9].ppm
done
