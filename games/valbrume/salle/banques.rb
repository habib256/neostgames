require_relative 'poses'
export_orbes

# Les deux sens utilisent la même table de lignes. Pour regarder à gauche,
# le lecteur inverse l'ordre des quatre blocs et lit leur version miroir.
def banque(nom,rangs)
  blocs={}
  lignes={}
  poses=[]
  rangs.each do |i|
    BANQUES_NAIN[i].each_with_index do |pose,k|
      pose=BANQUES_NAIN[0].first if block_given? && !yield(i,k)
      pose.l.each do |ligne|
        raise 'Bad sprite width' unless ligne.size==64
        poses << (lignes[ligne] ||= lignes.size)
      end
    end
  end
  rows=lignes.each_key.map { |ligne| ligne.each_slice(16).map { |b| blocs[b] ||= blocs.size*5 } }
  if nom!='reserve'
    # Les premiers indices ont un miroir résident sur la route.
    # Compter les occurrences réelles, y compris les lignes répétées.
    poids=Array.new(blocs.size,0)
    poses.each{|i|rows[i].each{|v|poids[v/5]+=1}}
    blocs=blocs.sort_by{|_,v|[-poids[v/5],v]}.to_h
    rang={}
    blocs.each_value.with_index{|v,i|rang[v]=i*5}
    rows.each{|row|row.map!{|v|rang.fetch(v)}}
    require_relative '../animations/compact'
    words,index=RowPacking.pack(rows)
  else
    raise 'Row overflow' if lignes.size>8192
    words=rows.flatten
    index=rows.each_index.map { |i| i*4 }
  end
  File.binwrite("out/#{nom}.dat",poses.map { |i| index[i]*2-32768 }.pack('n*'))
  File.binwrite("out/#{nom}.lig",words.pack('n*'))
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
  puts "#{nom}: #{lignes.size} rows, #{blocs.size} blocks, #{File.size("out/#{nom}.dat")+blocs.size*20+words.size*2} bytes"
end
ACTIFS_NAIN=(0..6).to_a+(13..31).to_a+[42,43,44]
banque('actifs',ACTIFS_NAIN)
# Garder des indices fixes pour les deux lecteurs 68000. Les cases
# inaccessibles partagent les lignes de la garde au lieu de leurs motifs.
def pose_raid?(i,k)
  case i
  when 5 then [0,2,4,6,8].include?(k)              # flexion de Mouvement
  when 6 then [2,3,4,7,8,10,11,12,13].include?(k) # PoseEcu
  when 13,14,20,26 then false # blessure de salle, échelle, écrasant simple, contre-pied
  else true
  end
end
banque('campagne',ACTIFS_NAIN){|i,k|pose_raid?(i,k)}
banque('reserve',(7..12).to_a+(32..41).to_a)
