#!/bin/sh
# Parcours déterministe. Aucun accès en écriture à la disquette publiée.
set -eu
cd "$(dirname "$0")"
: "${NEOST_ROOT:?Set NEOST_ROOT to the NeoST directory}"
work=$(mktemp -d /tmp/spark.XXXXXX)
trap 'rm -f "$work"/x*.ppm "$work/empty.st" "$work/c/SPARK.PRG"; rmdir "$work/c" "$work"' EXIT
mkdir "$work/c"
cp out/SPARK.PRG "$work/c"
dd if=/dev/zero of="$work/empty.st" bs=1024 count=720 2>/dev/null
mformat -i "$work/empty.st" -a -t 80 -h 2 -s 9 ::
for m in st ste; do
    rom=104; t=250
    if [ "$m" = ste ]; then rom=162; t=750; fi
    "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" \
      --machine "$m" --mem 1m --frames $((t+170)) --disk "$work/empty.st" --disk-ro \
      --gemdos "$work/c" --gemdos-ro --auto SPARK.PRG --shot-from "$t" --shot-every 50 "$work/x" \
      --joy-at $((t+10)) 80 --joy-at $((t+14)) 00 --joy-at $((t+80)) 09 --joy-at $((t+92)) 00
    ruby - "$work" "$t" <<'RUBY'
dir,t=ARGV
titre,vol,monte= [0,50,100].map do |n|
  f=File.binread(format('%s/x%05d.ppm',dir,t.to_i+n))
  raise 'Invalid frame' unless f.start_with?("P6\n416 285\n255\n")
  lambda{|x,y,w,h|h.times.map{|j|f[15+((38+y+j)*416+48+x)*3,w*3]}.join}
end
raise 'Fire ignored' if titre.call(0,184,320,16)==vol.call(0,184,320,16)
raise 'Score unchanged' if titre.call(288,4,16,12)==monte.call(288,4,16,12)
# Le reflet blanc de l'œil est à x+23, y+9, quelle que soit la pose.
raise 'Joystick direction ignored' unless (10..14).any?{|n|monte.call(71+n*3,101-n*3,2,2).bytes.all?{|c|c>220}}
puts 'Spark joystick, movement and score OK'
RUBY
done
