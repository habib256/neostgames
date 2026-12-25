#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Captures in $work"
for model in st ste; do
    start=3100
    if [ "$model" = ste ]; then start=3600; fi
    mkdir "$work/$model"
    ruby ../../sdk/tools/headless.rb "$model" disk out/Forges.st --frames "$((start+1240))" \
        --shot-from "$((start-1))" --shot-every 1 "$work/$model/f" >"$work/$model/log" 2>&1
    ruby forges/controle.rb "$work" "$model"
done
