# Compression LZ du SDK et dépliage sur place. Le flux est d'abord poussé en
# fin de zone ; la marge garantit que l'écriture ne rattrape jamais la lecture.
require_relative '../../sdk/tools/pack'
require_relative '../../sdk/tools/prediction'
brut=File.binread('out/banque.bin')
brut << 0 if brut.size.odd?
# Séparer les octets hauts et bas par blocs, puis conserver le dernier
# fragment tel quel. Le SDK vérifie l'aller-retour des deux opérations.
bloc=8192
raise 'Invalid bank block count' unless (brut.size/bloc).between?(1,65536)
filtre=Prediction.split_words(brut,block:bloc)
flux=RaidPack.compresse(filtre,optimal:true)
zone=RaidPack.in_place_bytes(flux)
utile=flux.size
flux << 0 if flux.size.odd?
File.binwrite('out/banque.lz',flux)
etiquettes=File.read('out/banque.lst').scan(/^(\h{8}) (\w+)$/).map(&:reverse)
raise 'Bank labels' unless etiquettes.any?{|n,_|n=='SprVague'}
File.write('out/banque.i',etiquettes.map{|n,a|"#{n} equ Banque+$#{a}\n"}.join+
  "BANQUE_BLOC equ #{bloc}\nBANQUE_NB equ #{brut.size/bloc}\n"+
  "BANQUE_FLUX equ #{utile}\nBANQUE_RANGE equ #{flux.size}\nBANQUE_ZONE equ #{zone}\n")
puts "Bank: #{brut.size} -> #{flux.size} bytes, unpacked in place over #{zone}"
