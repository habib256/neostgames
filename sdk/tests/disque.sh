#!/bin/sh
# Géométrie, copie binaire et conservation de l’image en cas d'échec.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -f "$tmp/DEMO.PRG" "$tmp/SON.DAT" "$tmp/test 1.st" "$tmp/ok.st" "$tmp/read"; rmdir "$tmp"' EXIT
printf '\140\032\000\001' > "$tmp/DEMO.PRG"
printf '\377\000\012' > "$tmp/SON.DAT"
disk="$tmp/test 1.st"
sh tools/disque.sh "$disk" SDK "$tmp/DEMO.PRG" "$tmp/SON.DAT"
test "$(wc -c < "$disk")" -eq 737280
mtype -i "$disk" ::AUTO/DEMO.PRG >"$tmp/read"
cmp "$tmp/DEMO.PRG" "$tmp/read"
mtype -i "$disk" ::SON.DAT >"$tmp/read"
cmp "$tmp/SON.DAT" "$tmp/read"
cp "$disk" "$tmp/ok.st"
if sh tools/disque.sh "$disk" SDK "$tmp/DEMO.PRG" "$tmp/missing.dat" 2>/dev/null; then exit 1; fi
cmp "$disk" "$tmp/ok.st"
# Franchir plusieurs secteurs et conserver le dernier octet isolé.
ruby -e 'File.binwrite(ARGV.first,Random.new(68000).bytes(4097))' "$tmp/SON.DAT"
sh tools/disque.sh "$disk" SDK "$tmp/DEMO.PRG" "$tmp/SON.DAT"
mtype -i "$disk" ::SON.DAT >"$tmp/read"
cmp "$tmp/SON.DAT" "$tmp/read"
cp "$disk" "$tmp/ok.st"
dd if=/dev/zero of="$tmp/SON.DAT" bs=1024 count=720 2>/dev/null
if sh tools/disque.sh "$disk" SDK "$tmp/DEMO.PRG" "$tmp/SON.DAT" 2>/dev/null; then exit 1; fi
cmp "$disk" "$tmp/ok.st"
echo "SDK: disk layout, multi-sector data, missing file and full disk recovery OK"
