# Le lecteur 68000 utilise toujours les mêmes indices et les mêmes
# miroirs résidents. Sur disque, trier séparément les deux groupes
# puis rassembler les octets de même rang avant de passer dans RaidPack.
def colonnes(nom,lignes)
  taille=lignes.size*lignes.first.size
  raise 'Invalid staging size' unless taille.even? && taille<=128000
  flux=lignes.transpose.flatten.pack('C*')
  raise 'Invalid column size' unless flux.bytesize==taille
  File.binwrite("out/#{nom}",flux)
end

# Le lecteur du pont sait aussi boucler le sol. Les 64 derniers pixels
# du raccord sont identiques au début de la ligne sur les seize phases.
sol=File.binread('out/rempart.dat')
raise 'Invalid ground size' unless sol.size==16*17*96
File.binwrite('out/muret.dat',sol.scan(/.{96}/m).map do |r|
  raise 'Invalid ground overlap' unless r[0,32]==r[64,32]
  r[0,64]
end.join)

blocs=File.binread('out/raid.blc').bytes.each_slice(10).to_a
residents=File.size('out/miroirs.blc')/10
ordre=blocs.each_index.sort_by{|i|[i<residents ? 0 : 1,blocs[i]]}
raise 'Expected transparent block zero' unless ordre.first==0 && blocs.first.all?(&:zero?)
index=ordre.each_with_index.to_h
lignes=File.binread('out/campagne.lig').unpack('n*')
# Pour chaque pose, compter les groupes réellement visibles après
# décalage. Le miroir présente les mêmes effectifs au décalage opposé.
masques=blocs.map{|b|b[0]*256+b[1]}
# RowPacking partage les suffixes et préfixes des lignes. Une ligne
# commence à n'importe quel mot et peut chevaucher la suivante.
silhouettes=lignes.each_cons(4).map do |r|
  r.reduce(0){|m,id|(m<<16)|masques.fetch(id/5)}
end
groupes=silhouettes.map do |opaque|
  16.times.map do |bit|
    pixels=opaque<<(16-bit)
    5.times.count{|i|pixels[16*i,16]!=0}
  end
end
actifs=File.binread('out/campagne.dat')
poses=actifs.unpack('s>*').each_slice(48).map do |pose|
  pose.map do |i|
    raise 'Unaligned sprite row' unless i.even?
    (i+32768)/2
  end
end
maximum=poses.map do |pose|
  pose.map{|i|groupes.fetch(i)}.transpose.map(&:sum).max
end.max
# Les marges des deux côtés s'échangent au miroir. Le décalage
# subpixel de la page détermine ensuite les mots à restaurer.
cadres=poses.map do |pose|
  rangs=pose.map{|i|silhouettes.fetch(i)}
  tous=rangs.reduce(:|)
  premier=rangs.index(&:positive?)
  dernier=rangs.rindex(&:positive?)
  raise 'Empty pose' unless premier && dernier
  gauche=64-tous.bit_length
  droite=(tous & -tous).bit_length-1
  raise 'Sprite too narrow for two groups' if 64-gauche-droite<=16
  [gauche,droite,premier,dernier-premier]
end
# Un cadre retient aussi l'adresse de sa première ligne.
# L'intérieur reste séquentiel pour les deux chemins de dessin du 68000.
# Les marges transparentes et les poses identiques ne coûtent plus 96 octets.
extraits={}
liste=String.new(encoding: Encoding::BINARY)
reperes=cadres.map.with_index do |cadre,i|
  _,_,haut,hauteur=cadre
  segment=actifs.byteslice(i*96+haut*2,(hauteur+1)*2)
  debut=extraits[segment] ||= liste.size.tap{liste << segment}
  raise 'Hero frame offset overflow' if debut>32767
  cadre.pack('C4')+[debut].pack('n')
end
# Le cache de Bram compare l'adresse de la première ligne, le sens et
# le décalage. Un même segment doit aussi garder la même hauteur de départ.
raise 'Ambiguous hero cache key' unless reperes.uniq.size==extraits.size
reperes.each_with_index do |entree,i|
  _,_,haut,hauteur,debut=entree.unpack('C4n')
  mots=liste.byteslice(debut,(hauteur+1)*2).unpack('s>*')
  visuel=Array.new(48,0)
  mots.each_with_index{|m,j|visuel[haut+j]=silhouettes.fetch((m+32768)/2)}
  raise 'Hero frame mask mismatch' unless visuel==poses[i].map{|k|silhouettes.fetch(k)}
  raise 'Hero frame colors mismatch' unless mots==poses[i][haut,hauteur+1].map{|k|2*k-32768}
end
File.binwrite('out/cadres.dat',reperes.join)
File.binwrite('out/poses.dat',liste)
colonnes('colonnes.dat',liste.bytes.each_slice(2).to_a)
raise 'Invalid pose cache' unless maximum.between?(1,240)
File.write('out/cachepose.i',"GroupesPose equ #{maximum}\n")
codes=lignes.map do |v|
  raise 'Invalid block index' unless (v%5).zero?
  index.fetch(v/5)*5
end
raise 'Block remapping mismatch' unless codes.map{|v|ordre.fetch(v/5)*5}==lignes
File.binwrite('out/colonnes.lig',codes.pack('n*'))
colonnes('colonnes.blc',ordre.map{|i|blocs[i]})

# Les poses des gobelins alternent des décalages et des numéros de
# motifs. Les regrouper par octet rend leurs répétitions visibles au
# compresseur. Le 68000 restitue les tables avant la première image.
colonnes('horde.col',File.binread('out/horde.dat').bytes.each_slice(4).to_a)
colonnes('motifs.col',File.binread('out/horde.blc').bytes.each_slice(2).to_a)

# L'orbe occupe deux mots par plan. Les zéros à gauche et à droite
# sont rétablis dans les registres du 68000, sans occuper la banque.
sort={}
index=File.binread('out/sort.dat').unpack('n*').each_slice(30).map do |r|
  ligne=r.each_slice(6).flat_map do |v|
    raise 'Unexpected orb extent' unless v.values_at(0,3,4,5).all?(&:zero?)
    v[1,2]
  end
  sort[ligne] ||= sort.size*20
end
raise 'Invalid orb index' unless index.size==256
File.binwrite('out/sort.idx',index.pack('n*')+sort.keys.flatten.pack('n*'))

# Les corps projetés ont déjà des listes de blocs triées par ligne.
# Vérifier les deux index indépendants et borner les surfaces à effacer.
def cadres_chutes(repertoire,nombre)
  flux=File.binread("#{repertoire}/chute.dat")
  dico=File.binread("#{repertoire}/chute.blc")
  raise 'Invalid fall table' unless flux.unpack1('n')==nombre*2
  flux.unpack("n#{nombre}").map do |pos|
    lignes=Array.new(48,0)
    ancien=-1
    loop do
      adr=flux.unpack1("@#{pos}n")
      break if adr==65535
      y,x=adr.divmod(160)
      bloc=flux.unpack1("@#{pos+2}n")
      raise 'Invalid fall position' unless adr>ancien && y<48 && x<=24 && x%8==0
      raise 'Invalid fall block' unless bloc%20==0 && bloc+20<=dico.size
      masque=dico.unpack1("@#{bloc}n")
      lignes[y]|=masque<<(48-x*2)
      ancien=adr
      pos+=4
    end
    tous=lignes.reduce(:|)
    raise 'Empty fall pose' if tous.zero?
    haut=lignes.index(&:positive?)
    gauche=64-tous.bit_length
    droite=(tous & -tous).bit_length-1
    raise 'Invalid fall width' if 64-gauche-droite<=16
    [gauche,droite,haut,lignes.rindex(&:positive?)-haut].pack('C4')
  end
end
terre=cadres_chutes('out',20)
quai=cadres_chutes('out/port',40)
raise 'Inconsistent hero falls' unless terre.take(10)==quai.take(10)
File.binwrite('out/chute.cadres',(terre+quai[10,20]).join)

# Le second motif est le reflet horizontal exact du premier. Conserver
# seulement l'orientation d'origine, y compris dans la banque du port.
inverse=File.binread('out/inverse.dat').bytes
%w[chute port/chute archer].each do |nom|
  reflets=[]
  blocs=File.binread("out/#{nom}.blc").bytes.each_slice(20).map do |b|
    ligne=b.first(10)
    raise 'Invalid mirror pair' unless ligne.each_slice(2).flat_map{|a,c|[inverse[c],inverse[a]]}==b.drop(10)
    reflets << b.drop(10)
    ligne
  end
  # Le PRG de mesure lit directement les poses du tireur et les blocs
  # de chute propres aux gobelins. Les projectiles gardent le lecteur commun.
  if nom=='archer'
    taille=File.binread('out/archer.idx')[20*96..].unpack('n*').max+10
    File.binwrite('out/archer.reflets',reflets.flatten.pack('C*')[0,taille])
  elsif nom=='chute'
    File.binwrite('out/chute.reflets',reflets.flatten.pack('C*')[-6140,6140])
  end
  File.binwrite("out/#{nom}.simple",blocs.flatten.pack('C*'))
  colonnes("#{nom}.col",blocs) unless nom.start_with?('port/')
end
colonnes('tireurs.col',File.binread('out/tireurs.simple').bytes.each_slice(10).to_a)
colonnes('tireurs.adresses',File.binread('out/tireurs.idx').bytes.each_slice(2).to_a)
