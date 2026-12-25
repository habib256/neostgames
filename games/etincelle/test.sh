#!/bin/sh
# Parcours déterministe. Aucun accès en écriture à la disquette publiée.
set -eu
cd "$(dirname "$0")"
: "${NEOST_ROOT:?Set NEOST_ROOT to the NeoST directory}"
work=$(mktemp -d /tmp/spark.XXXXXX)
trap 'rm -f "$work"/x*.ppm "$work/test.st" "$work/c/SPARK.PRG"; rmdir "$work/c" "$work"' EXIT
mkdir "$work/c"
cp out/SPARK.PRG "$work/c"
cp out/Etincelle.st "$work/test.st"
mtype -i "$work/test.st" ::/AUTO/SPARK.PRG | cmp - out/packed/SPARK.PRG
disk=${SPARK_DISK:-0}
if [ "$disk" != 1 ]; then
    mformat -i "$work/test.st" -a -t 80 -h 2 -s 9 ::
fi
for m in st ste; do
    rom=104; t=250
    if [ "$m" = ste ]; then rom=162; t=750; fi
    if [ "$disk" = 1 ]; then
        # Revenir à la hauteur initiale, perdre les trois vies et repartir.
        t=$((t+150))
        set -- --frames $((t+1160)) --shot-every 25 "$work/x" \
          --joy-at $((t+100)) 06 --joy-at $((t+112)) 00 \
          --joy-at $((t+905)) 80 --joy-at $((t+909)) 00 --scancode-at $((t+980)) 01
    else
        set -- --frames $((t+170)) --shot-every 50 "$work/x" \
          --gemdos "$work/c" --gemdos-ro --auto SPARK.PRG
    fi
    "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" \
      --machine "$m" --mem 1m --disk "$work/test.st" --disk-ro --shot-from "$t" \
      --joy-at $((t+10)) 80 --joy-at $((t+14)) 00 --joy-at $((t+80)) 09 --joy-at $((t+92)) 00 "$@"
    ruby - "$work" "$t" <<'RUBY'
dir,t=ARGV
image=lambda{|n|File.binread(format('%s/x%05d.ppm',dir,t.to_i+n))}
capture=lambda do |n|
  f=image.call(n)
  raise 'Invalid frame' unless f.start_with?("P6\n416 285\n255\n")
  lambda{|x,y,w,h|h.times.map{|j|f[15+((38+y+j)*416+48+x)*3,w*3]}.join}
end
titre,vol,monte=[0,50,100].map(&capture)
raise 'Fire ignored' if titre.call(0,184,320,16)==vol.call(0,184,320,16)
raise 'Score unchanged' if titre.call(288,4,16,12)==monte.call(288,4,16,12)
# Le reflet blanc de l'œil est à x+23, y+9, quelle que soit la pose.
raise 'Joystick direction ignored' unless (10..14).any?{|n|monte.call(71+n*3,101-n*3,2,2).bytes.all?{|c|c>220}}
puts 'Spark joystick, movement and score OK'
if ENV['SPARK_DISK']=='1'
  vies=[0,325,800,875].map{|n|capture.call(n).call(128,4,48,12)}
  raise 'Hearts did not update' unless vies.uniq.size==4
  perdu,reparti=[875,925].map(&capture)
  raise 'Game over missing' if [titre,vol].any?{|p|p.call(0,184,320,16)==perdu.call(0,184,320,16)}
  raise 'Retry ignored' unless reparti.call(0,184,320,16)==vol.call(0,184,320,16) &&
    reparti.call(128,4,176,12)==titre.call(128,4,176,12)
  # GEM peut revenir en moyenne résolution sur TOS 1.62.
  bureau=image.call(1150)
  if bureau.start_with?("P6\n640 200\n255\n")
    pixels=bureau.byteslice(15,640*200*3)
  else
    pixels=capture.call(1150).call(0,0,320,200)
  end
  raise 'No desktop' unless pixels.scan(/\x00[\xee\xff]\x00/n).size>pixels.size/3*5/8
  puts 'Spark disk boot, hearts, retry and desktop OK'
end
RUBY
done
