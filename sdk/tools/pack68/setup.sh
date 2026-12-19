#!/bin/sh
# Cache de travail dédié, indépendant des productions et du SDK.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "${PACK68_HOME:?Set PACK68_HOME to a dedicated directory}"
PACK68_HOME=$(cd "$PACK68_HOME" && pwd)
export PACK68_HOME
cd "$PACK68_HOME"
fetch() {
    dir=${1##*/}
    if [ ! -e "$dir" ]; then
        git init -q "$dir"
        git -C "$dir" fetch --depth=1 "https://github.com/$1.git" "$2"
        git -C "$dir" checkout -q --detach FETCH_HEAD
    fi
    test "$(git -C "$dir" rev-parse HEAD)" = "$2" || { echo "Wrong revision for $dir" >&2; exit 1; }
}
fetch arnaud-carre/L-Packer 1339e3685b3ab3f111cd0646043ce44d53877c12
fetch arnaud-carre/STrinkler cdafa260efa924c6d8d094b86dd3e35dfdc7ca07
fetch HansWessels/gup 95875dc9e494257161b5c1e17fc1839aa5079e94
fetch arnaud-carre/lz4-68k 773f8a083764d2fd001408f65ffcb94ae8e13a6c
fetch ip7z/7zip d3296e39e1f1f92c7b41c0c3848e65640428d42d
cmake -S L-Packer -B lp -DCMAKE_BUILD_TYPE=Release
cmake --build lp -j3
make -C STrinkler/src CXXFLAGS='-std=c++17 -O3'
(
    cd gup
    sh configure
    for part in include lib compress arcman; do make -C "$part"; done
    # huffman.c manque à la liste des objets de libcompress.a.
    (cd compress && cc -O2 -DHAVE_CONFIG_H -I../include -c huffman.c && ar rcs libcompress.a huffman.o)
    make -C unix gup
)
ruby "$here/decoders.rb"
sh "$here/lzma.sh"
