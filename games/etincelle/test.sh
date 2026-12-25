#!/bin/sh
# Parcours déterministe. Aucun accès en écriture à la disquette publiée.
set -eu
cd "$(dirname "$0")"
: "${NEOST_ROOT:?Set NEOST_ROOT to the NeoST directory}"
work=$(mktemp -d /tmp/spark.XXXXXX)
trap 'rm -f "$work"/x*.ppm; rmdir "$work"' EXIT
mtype -i out/Etincelle.st ::/AUTO/SPARK.PRG | cmp - out/packed/SPARK.PRG
disk=${SPARK_DISK:-0}
for m in st ste; do
    t=250
    if [ "$m" = ste ]; then t=750; fi
    if [ "$disk" = 1 ]; then
        # Revenir à la hauteur initiale, perdre les trois vies et repartir.
        t=$((t+150))
        set -- disk out/Etincelle.st --frames $((t+1160)) --shot-every 25 "$work/x" \
          --joy-at $((t+100)) 06 --joy-at $((t+112)) 00 \
          --joy-at $((t+905)) 80 --joy-at $((t+909)) 00 --scancode-at $((t+980)) 01
    else
        set -- prg out/SPARK.PRG --frames $((t+170)) --shot-every 50 "$work/x"
    fi
    ruby ../../sdk/tools/headless.rb "$m" "$@" --shot-from "$t" \
      --joy-at $((t+10)) 80 --joy-at $((t+14)) 00 --joy-at $((t+80)) 09 --joy-at $((t+92)) 00
    ruby - "$work" "$t" <<'RUBY'
require_relative '../../sdk/tools/headless'
dir,t=ARGV
image=lambda{|n|File.binread(format('%s/x%05d.ppm',dir,t.to_i+n))}
capture=lambda do |n|
  f=NgHeadless.screen(format('%s/x%05d.ppm',dir,t.to_i+n))
  lambda{|x,y,w,h|NgHeadless.region(f,x,y,w,h)}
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
