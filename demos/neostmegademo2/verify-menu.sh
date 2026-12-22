#!/bin/sh
# Contrôler le son, la sélection circulaire, le retour du jeu et la sortie.
set -eu
cd "$(dirname "$0")"
: "${NEOST_ROOT:?Set NEOST_ROOT to the NeoST directory}"
ruby controle-musique.rb
# Le paramètre zéro lance la séquence Vibe complète et conserve les transitions.
ruby - <<'RUBY'
catalogue=File.read('out/choix.i').scan(/dc\.b (\d+),(\d+)/).map{|r|r.map(&:to_i)}
raise 'Expected one continuous Vibe entry at 20' unless catalogue.size==24 &&
  catalogue[18]==[6,0] && catalogue.count{|id,_|id==6}==1
RUBY
work=$(mktemp -d)
trap 'rm -f "$work"/x*.ppm "$work/test.st" "$work/menu.wav"; rmdir "$work"' EXIT
for model in st ste; do
    rom=104; t=500
    if [ "$model" = ste ]; then rom=162; t=1000; fi
    cp 'out/NeoST Megademo II.st' "$work/test.st"
    "$NEOST_ROOT/build/neost-headless" "$NEOST_ROOT/roms/tos${rom}uk.img" \
      --machine "$model" --mem 1m --disk "$work/test.st" --disk-ro \
      --frames $((t+1500)) --shot-from "$t" --shot-every 100 "$work/x" \
      --sound-dump "$work/menu.wav" --scancode-at $((t+50)) 32 \
      --scancode-at $((t+100)) 48 --scancode-at $((t+250)) 1f \
      --scancode-at $((t+350)) 1c --scancode-at $((t+1000)) 01 \
      --scancode-at $((t+1350)) 01
    ruby - "$work" "$t" <<'RUBY'
dir,t=ARGV
image=lambda { |n| File.binread(format('%s/x%05d.ppm',dir,t.to_i+n)).split("\n",4).last }
# Échantillon au milieu de la pastille, avant le chiffre.
selection=lambda do |n|
  pixels=image.call(n)
  (0..4).select { |i| pixels.getbyte(((38+75+i*23)*416+48+31)*3+1)>210 }
end
raise 'Initial selection' unless selection.call(0)==[0]
raise 'Up did not wrap to Etincelle' unless selection.call(200)==[4]
# Relire les chiffres 21 à 25 au centre des pixels doublés de la police.
last=image.call(200)
digit=lambda do |row,x|
  7.times.map do |y|
    offset=((38+69+row*23+y*2)*416+48+x+1)*3
    5.times.reduce(0) { |bits,i| bits*2+(last.getbyte(offset+i*6+1)==0 ? 1 : 0) }
  end
end
units=[[4,12,4,4,4,4,14],[14,17,1,2,4,8,31],[30,1,1,14,1,1,30],
       [2,6,10,18,31,2,2],[31,16,16,30,1,1,30]]
units.each_with_index do |unit,row|
  raise "Expected menu item #{21+row}" unless digit.call(row,33)==[14,17,1,2,4,8,31] && digit.call(row,45)==unit
end
# Le soulignement doit passer de la première vitesse à la deuxième.
def vitesse(pixels)
  (0..3).select { |i| pixels.getbyte(((38+176)*416+48+208+16*i)*3+1)>210 }
end
raise 'Speed change failed' unless vitesse(image.call(200))==[0] && vitesse(image.call(300))==[1]
raise 'Game did not start' unless image.call(900).bytes.each_slice(3).count{|r,g,b| r>170 && b<130}>500
raise 'Lost speed' unless vitesse(image.call(1200))==[1]
raise 'Lost selection' unless selection.call(1300)==[4]
raise 'No desktop' unless image.call(1500).scan(/\x00[\xee\xff]\x00/n).size>40000
audio=File.binread(dir+'/menu.wav')
range=lambda do |n|
  samples=audio.byteslice(44+(t.to_i+n)*3840,38400).unpack('s<*')
  samples.max-samples.min
end
raise 'No music' unless range.call(0)>100
raise 'Mute failed' unless range.call(150)<100 && range.call(1100)<100
puts 'Menu music, mute, navigation, game and desktop OK'
RUBY
done
