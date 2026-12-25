# Comparer les banques réellement assemblées aux deux orientations
# de la salle, y compris les motifs retournés sur le 68000.
require_relative '../apply'
Dir.chdir(File.expand_path('../..',__dir__))
def data(name)
  File.binread("out/#{name}")
end
[['actifs','salle-actifs','salle-reflets'],['reserve','salle-reserve','reserve-reflets'],
 ['actifs','route','reflets'],['campagne','raid','miroirs']].each do |bank,route,mirror_bank|
  normal=data("#{route}.blc")
  residents=data("#{mirror_bank}.blc")
  inverse=data('inverse.dat').bytes
  raise 'Invalid bit reversal' unless 256.times.all?{|i|inverse[i]==i.to_s(2).rjust(8,'0').reverse.to_i(2)}
  raise 'Invalid mirror size' unless residents.bytesize%10==0 && residents.bytesize<=normal.bytesize
  colors=route.start_with?('salle-') ? (0..15).to_a : [0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14]
  blocks=data("#{bank}.blc").unpack('n*').each_slice(10).to_a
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
  puts "#{route}: verified #{blocks.size} blocks in both directions"
end
# La disquette transpose les octets et change les indices sans déplacer
# un seul motif de part et d'autre de la limite des miroirs résidents.
def decolonnes(nom,largeur)
  flux=data(nom)
  flux.bytes.each_slice(flux.size/largeur).to_a.transpose.flatten.pack('C*')
end
poses=decolonnes('colonnes.dat',2)
raise 'Disk pose offsets' unless poses==data('poses.dat')
originaux=data('campagne.dat').unpack('s>*').each_slice(48).to_a
cadres=data('cadres.dat').scan(/.{6}/m)
raise 'Missing sprite bounds' unless cadres.size==originaux.size
cadres.each_with_index do |bloc,i|
  gauche,droite,haut,n,debut=bloc.unpack('C4n')
  raise "Frame bounds #{i}" unless gauche+droite<48 && haut+n<48 && debut.even?
  lignes=poses.byteslice(debut,2*(n+1)).unpack('s>*')
  raise "Wrong visible rows #{i}" unless lignes==originaux[i].slice(haut,n+1)
end
original=data('raid.blc')
compact=decolonnes('colonnes.blc',10)
seuil=data('miroirs.blc').size
lignes=data('campagne.lig').unpack('n*')
indices=data('colonnes.lig').unpack('n*')
raise 'Disk line count' unless indices.size==lignes.size && original.size==compact.size
lignes.zip(indices).each do |avant,apres|
  raise 'Mirror residency' unless (avant*2<seuil)==(apres*2<seuil)
  raise 'Disk sprite motif' unless original.byteslice(avant*2,10)==compact.byteslice(apres*2,10)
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
# La pointe ferrée doit coïncider avec la zone de frappe du pied.
kick=data('fers.dat').byteslice(32,32).bytes.each_slice(2).to_a
raise 'Low kick path' unless kick==FERS.first
(8..11).each do |k|
  x,y=kick.fetch(k)
  raise 'Low kick contact' unless y>=33 && COUPS.first.fetch(k).l[y][x]==10
end
# Même silhouette à la jonction saut/attaque. Le marteau est solidaire
# du poing et le 68000 lit exactement sa trajectoire dans la banque.
clips=ValbrumeEdits.forge_project.fetch('clips').to_h{|c|[c.fetch('action'),c]}
dive=clips.fetch('Diving hammer')
raise 'Jump transition' unless dive.fetch('frames').first==clips.fetch('Battle jump').fetch('frames')[7]
arc=dive.fetch('rigs').map do |r|
  fer=r.fetch('hammer')
  main=r.fetch('hand')
  longueur=Math.hypot(fer['x']-main['x'],fer['y']-main['y'])
  raise 'Detached hammer' unless fer['parent']=='hand' && (longueur-13).abs<0.01
  fer.values_at('x','y').map(&:round)
end
raise 'Air hammer arc' unless arc.first[0]<10 && arc[2][1]<8 && arc[5][0]>50 && arc[5][1]>=32
unless ENV['VALBRUME_FORGE']=='0' || ENV['ATLAS_ORIGINAL']=='1'
  rise=clips.fetch('Uppercut').fetch('rigs').map{|r|r.fetch('hammer').values_at('x','y').map(&:round)}
  raise 'Uppercut contact' unless data('fers.dat').byteslice(64,32)==rise.flatten.pack('C*')
  raise 'Uppercut timing' unless (8..11).select{|k|rise[k][1].between?(12,18)}==[9,10]
  raise 'Air hammer contact' unless data('fers.dat').byteslice(176,16)==arc.flatten.pack('C*')
end
checked=0
{'actifs'=>ACTIFS_NAIN,'campagne'=>ACTIFS_NAIN, 'reserve'=>(7..12).to_a+(32..41).to_a}.each do |bank,order|
  rows=data("#{bank}.lig").unpack('n*')
  poses=data("#{bank}.dat").unpack('s>*')
  dictionary=data("#{bank}.blc").unpack('n*').each_slice(10).map do |words|
    mask,*planes=words.first(5)
    15.downto(0).map{|b|mask[b]==0 ? -1 : planes.each_with_index.sum{|v,j|v[b]<<j}}
  end
  expected=order.flat_map do |i|
    BANQUES_NAIN.fetch(i).map.with_index do |t,k|
      bank=='campagne' && !pose_raid?(i,k) ? BANQUES_NAIN[0].first : t
    end
  end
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
    checked+=1 unless bank=='campagne'
  end
end
raise 'Missing poses' unless checked==560
timeline=data('envol.dat').unpack('n*').each_slice(2).map(&:last)
raise 'Death order' unless timeline.map{|v|v>>8}.uniq==(0..9).to_a && timeline.all?{|v|(v&255)<10}
puts "Verified #{checked} active and reserve poses and death order"
