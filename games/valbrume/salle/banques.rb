require_relative 'bond'
require_relative 'coups'
require_relative 'puissance'
require_relative 'foulee'
require_relative 'reprise'

require_relative 'garde_nain'
require_relative 'assaut'
require_relative 'braise'
require_relative 'exercices'
# Rangées 7 à 12 : gestes d'occasion. La seconde moitié des pas est
# intercalée par le lecteur, pour préserver les numéros du catalogue.
ORDRE=[12,1,2,3,6,4,7,9,10,11,13,14,0,8,5]
CYCLES=ORDRE.map{|i|i==3 ? BOND : NAIN[i]}+FOULEE.map{|pas|pas.each_slice(2).map(&:last)}+[REPRISE+PAS_BAS]+COUPS+[LOURD]
CYCLES.concat(GARDE_NAIN+ASSAUT+EXERCICES+[BRAISE])
raise 'Bad cycle length' unless CYCLES.flatten.size==528 && CYCLES.slice(22,20).all?{|c|c.size==8}
FOULEE.each_with_index do |pas,i|
  raise 'Invalid stride' unless pas.map(&:l).uniq.size==32 && pas.each_slice(2).map{|t|t.first.l}==NAIN[i+1].map(&:l)
end
raise 'Guard mismatch' unless REPRISE.last.l==NAIN[12].first.l

# Les deux sens utilisent la même table de lignes. Pour regarder à gauche,
# le lecteur inverse l'ordre des quatre blocs et lit leur version miroir.
def banque(nom,rangs)
  blocs={}
  lignes={}
  File.open("out/#{nom}.dat",'wb') do |f|
    rangs.each do |i|
      CYCLES[i].each do |pose|
        pose.l.each do |ligne|
          raise 'Bad sprite width' unless ligne.size==64
          f.write([(lignes[ligne] ||= lignes.size*8)-32768].pack('n'))
        end
      end
    end
  end
  raise 'Row overflow' if lignes.size>8192
  File.open("out/#{nom}.lig",'wb') do |f|
    lignes.each_key do |ligne|
      indices=ligne.each_slice(16).map{|b|blocs[b] ||= blocs.size*5}
      f.write(indices.pack('n4'))
    end
  end
  raise 'Bank overflow' if (blocs.size-1)*5>65535
  File.open("out/#{nom}.blc",'wb') do |f|
    blocs.each_key do |bloc|
      [bloc,bloc.reverse].each do |pixels|
        mots=(-1..3).map do |plan|
          pixels.reduce(0){|m,c|m*2+(c<0 ? 0 : (plan<0 ? 1 : c[plan]))}
        end
        f.write(mots.pack('n5'))
      end
    end
  end
  puts "#{nom}: #{lignes.size} rows, #{blocs.size} blocks, #{File.size("out/#{nom}.dat")+blocs.size*20+lignes.size*8} bytes"
end
banque('actifs',(0..6).to_a+(13..31).to_a+[42])
banque('reserve',(7..12).to_a+(32..41).to_a)
