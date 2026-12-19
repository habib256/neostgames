# Comparer les banques réellement assemblées aux deux orientations
# de la salle, y compris les motifs retournés sur le 68000.
require_relative '../apply'
Dir.chdir(File.expand_path('../..',__dir__))
def data(name)
  File.binread("out/#{name}")
end
normal=data('route.blc')
residents=data('reflets.blc')
inverse=data('inverse.dat').bytes
raise 'Invalid bit reversal' unless 256.times.all?{|i|inverse[i]==i.to_s(2).rjust(8,'0').reverse.to_i(2)}
raise 'Invalid mirror size' unless residents.bytesize%10==0 && residents.bytesize<=normal.bytesize
colors=[0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14]
blocks=data('actifs.blc').unpack('n*').each_slice(10).to_a
raise 'Invalid forward bank' unless normal.bytesize==blocks.size*10
blocks.each_with_index do |words,i|
  raw=normal.byteslice(i*10,10)
  mirror=residents.byteslice(i*10,10)
  if !mirror || mirror.empty?
    mirror=raw.bytes.each_slice(2).flat_map{|a,b|[inverse[b],inverse[a]]}.pack('C*')
  end
  [raw,mirror].each_with_index do |bytes,side|
    mask,*planes=bytes.unpack('n5')
    original=words.slice(side*5,5)
    raise 'Mask mismatch' unless mask==original.shift
    16.times do |bit|
      ink=planes.each_with_index.sum{|v,j|v[bit]<<j}
      src=original.each_with_index.sum{|v,j|v[bit]<<j}
      raise "Palette mismatch #{i}" unless ink==colors.fetch(src)
    end
  end
end
# Contrôler l'entrelacement de la marche et de la course, les décalages
# signés des lignes compactées et la priorité des retouches de l'auteur.
require 'tmpdir'
Dir.mktmpdir do |tmp|
  Dir.chdir(tmp) do
    Dir.mkdir('out')
    require_relative '../../salle/banques'
  end
end
# Index de Contact pour l'action 27. La pointe lumineuse doit rester
# sur le trajet effectivement lu par le jeu, même dans la pose de retrait.
tips=data('fers.dat').byteslice((27-19)*8*2,16).bytes.each_slice(2).to_a
raise 'Dagger contact path' unless tips==PORTEES.first
raise 'Short dagger lunge' unless tips[4][0]-tips[2][0]>=30 && tips[5][0]>=62
[4,5].each do |k|
  x,y=tips.fetch(k)
  raise 'Dagger tip missing' unless ASSAUT.first.fetch(k).l[y][x]==10
end
low=data('fers.dat').byteslice(144,16).bytes.each_slice(2).to_a
raise 'Low thrust path' unless low==PORTEES[1]
[4,5].each do |k|
  x,y=low.fetch(k)
  raise 'Invalid thrust heights' unless tips[k][1]<=18 && y>=32 && ASSAUT[1][k].l[y][x]==10
end
checked=0
{'actifs'=>(0..6).to_a+(13..31).to_a+[42,43,44], 'reserve'=>(7..12).to_a+(32..41).to_a}.each do |bank,order|
  rows=data("#{bank}.lig").unpack('n*')
  poses=data("#{bank}.dat").unpack('s>*')
  dictionary=data("#{bank}.blc").unpack('n*').each_slice(10).map do |words|
    mask,*planes=words.first(5)
    15.downto(0).map{|b|mask[b]==0 ? -1 : planes.each_with_index.sum{|v,j|v[b]<<j}}
  end
  expected=order.flat_map{|i|BANQUES_NAIN.fetch(i)}
  raise 'Invalid frame count' unless poses.size==expected.size*48
  expected.each_with_index do |t,k|
    t.l.each_with_index do |line,y|
      pos=(poses.fetch(48*k+y)+32768)/2
      decoded=rows.slice(pos,4).flat_map do |offset|
        raise 'Invalid block offset' unless (offset%5).zero?
        dictionary.fetch(offset/5)
      end
      raise "Wrong pixels #{bank} #{k} row #{y}" unless decoded==line
    end
    checked+=1
  end
end
raise 'Missing poses' unless checked==560
timeline=data('envol.dat').unpack('n*').each_slice(2).map(&:last)
raise 'Death order' unless timeline.map{|v|v>>8}.uniq==(0..9).to_a && timeline.all?{|v|(v&255)<10}
puts "Verified #{blocks.size} blocks in both directions, #{checked} active and reserve poses and death order"
