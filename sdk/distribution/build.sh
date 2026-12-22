#!/bin/sh
# Depuis macOS, produire les trois convertisseurs dans des arbres séparés.
set -eu
cd "$(dirname "$0")/.."
build() {
    target=$1
    shift
    cmake -S tools/ngtool -B "out/dist-build/$target" -DCMAKE_BUILD_TYPE=Release "$@"
    cmake --build "out/dist-build/$target" --config Release
    cmake --install "out/dist-build/$target" --config Release --prefix "out/dist-tools/$target"
}
build macos-universal '-DCMAKE_OSX_ARCHITECTURES=x86_64;arm64'
build windows-x86_64 -DCMAKE_SYSTEM_NAME=Windows -DCMAKE_C_COMPILER=x86_64-w64-mingw32-gcc \
    '-DCMAKE_EXE_LINKER_FLAGS=-static-libgcc -s -Wl,--no-insert-timestamp'
CC="${ZIG:-zig} cc -target x86_64-linux-musl -static -s"
export CC
build linux-x86_64 -DCMAKE_SYSTEM_NAME=Linux
