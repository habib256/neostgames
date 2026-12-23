require_relative '../../../../sdk/tools/pack'
require_relative 'depart'
require_relative 'phare'
# Le socle est peint une seule fois. Tous les autres calques sont
# indexés en groupes de seize pixels avec une liste opaque séparée.
def assemble_corps(pieces)
  flux=pieces.map do |t|
    masques=[];pleins=[]
    t.l.each_with_index do |l,y|
      l.each_slice(16).with_index do |bloc,x|
        next if bloc.all?(&:negative?)
        masque=bloc.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}
        plans=4.times.map{|b|bloc.reduce(0){|v,c|v*2+(c<0 ? 0 : c[b])}}
        adr=y*160+x*8
        masque.zero? ? pleins << [adr,*plans] : masques << [adr,masque,*plans]
      end
    end
    [masques.length-1,*masques.flatten,pleins.length-1,*pleins.flatten].pack('n*')
  end
  pos=flux.size*2
  index=flux.map{|s|debut=pos;pos+=s.size;debut}
  corps=index.pack('n*')+flux.join
  raise 'Boss overflow' if corps.size>24576
  corps.ljust(24576,"\0")
end

# Les phases suivantes du panorama sont produites sur le 68000.
def decor(rep)
  %w[horizon rue rive pont rempart].map do |nom|
    taille=File.size("out/#{nom}.dat")
    taille/=16 if %w[rue rive rempart].include?(nom)
    data=File.binread("out/#{rep}/#{nom}.dat",taille)
    data[2560,10880]=File.binread("out/#{rep}.ciel") if nom=="horizon"
    if rep=="port" && nom=="rue"
      taille=8448
      data=File.binread("out/flotte.dat")
    end
    raise "Invalid size #{nom}" unless data.size==taille
    data
  end
end

def archive(rep,signature,blocs,table,pieces,dossier: "out")
  unless rep=='val'
    base=rep=='mer' ? 'port' : rep
    hud=File.binread("out/#{base}/raid-hud.dat")
    raise 'Invalid HUD' unless hud.size==File.size('out/raid-hud.dat')
    n=File.size('out/roi.dat')
    raise 'Boss masks overflow' if table.size>n
    blocs << hud
    blocs.push(table.ljust(n,"\0"),assemble_corps(pieces)) if pieces
    # Partition interactive, directement exploitable dans la zone Musique.
    musique=File.binread("out/#{base}.mus")
    raise 'Invalid score' unless musique.size==2304*11
    blocs << musique
  end
  raise "Archive index overflow" if blocs.length>14
  File.open("#{dossier}/#{rep.upcase}.PAK",'wb') do |f|
    index=signature.b
    f.seek(512)
    # Lot principal, puis éventuellement une seconde lecture. Ne
    # compléter le dernier secteur qu'une fois par lot.
    debut=512
    lot=0
    blocs.each do |brut|
      code=RaidPack.compresse(brut,lazy:true,depth:%w[val port].include?(rep) ? 256 : 32)
      raise 'Input buffer overflow' if code.size>128000
      somme=code.each_byte.reduce(0){|s,b|(((s<<1)|(s>>31))+b)&0xffffffff}
      if f.pos-debut+code.size>128000
        raise 'Too many batches' unless lot.zero?
        lot=f.pos-debut
        f.write("\0"*(-lot%512))
        debut=f.pos
      end
      index << [code.size,somme].pack('N2')
      f.write(code)
    end
    reste=f.pos-debut
    f.write("\0"*(-reste%512))
    index << "\0"*(116-index.size)
    index << (lot.zero? ? [reste,0] : [lot,reste]).pack('N2')
    f.rewind
    f.write(index.ljust(512,"\0"))
    f.seek(0,IO::SEEK_END)
    puts "#{rep} #{blocs.sum(&:size)} -> #{f.pos} bytes, #{lot+reste} before sector padding"
  end
end

blocs=decor('port')
[%w[horde.dat],%w[horde.blc],%w[horde.idx pleins.dat],%w[chute.dat],%w[chute.simple]].each do |noms|
  blocs << noms.map do |nom|
    data=File.binread("out/port/#{nom}")
    raise "Invalid size #{nom}" unless data.size==File.size("out/#{nom}")
    data
  end.join
end
# Même organisation en colonnes que dans le programme du continent.
# Les listes d'adresses ont un pas de quatre octets, les mots de
# masque un pas de deux. Le voilier est à la fin de la seconde zone.
{5=>4,6=>2}.each do |i,pas|
  brut=blocs.fetch(i)
  raise 'Invalid harbor column size' unless brut.size%pas==0 && brut.size<=128000
  blocs[i]=brut.bytes.each_slice(pas).to_a.transpose.flatten.pack('C*')
end
# Le cache du tireur tient entre les motifs des marins et la voile.
taille_arc=Integer(File.read('out/cachearc.i').split.last)*14+2
raise 'No room for archer' unless File.binread('out/port/horde.blc',taille_arc,File.size('out/horde.blc')-14960-taille_arc)=="\0"*taille_arc
# Les accessoires du port remplacent les motifs du roi après le duel.
objets=File.binread('out/obstacles.dat')
place=File.size('out/roi.dat')
raise 'Harbor props overflow' if objets.size>place
archive('port','VBPA',blocs+[depart(:eira),objets.ljust(place,"\0")],'',nil)
# Les quatorze blocs historiques restent autonomes. Le dénouement
# est lu à la victoire. Les quartiers restent accessibles depuis la fin.
File.open('out/PORT.PAK','ab'){|f|f.write(Phare.banque,Phare.adieux,File.binread('out/marees.dat'))}
def horizons(nom)
  data=File.binread("out/#{nom}.vue")
  [data[0,40960],data[40960,26624]]
end
# Le moulin se trouve déjà dans le programme, visible pendant la lecture
# de VAL.PAK. Les quais prennent sa place dans le cache d'arène.
pres,suite=horizons('val')
quais=File.binread('out/quais.dat').ljust(116*160,"\0")
raise 'Invalid harbor preview' unless quais.size==116*160
# La disquette joue toujours la visite des onze lieux, même lors de la
# construction des deux épisodes. Garder les quatre destinations du chargeur.
Dir.mkdir('out/continent') unless Dir.exist?('out/continent')
visite=suite[0,128*160].ljust(suite.bytesize,"\0")
archive('val','VBVA',[quais,pres[116*160..],visite,"\0"*(2*96*160)],nil,nil,dossier: 'out/continent')
# Le programme GEMDOS à deux épisodes utilise aussi les deux escales en mer.
if ENV['VALBRUME_I']=='1'
  File.binwrite('out/VAL.PAK',File.binread('out/continent/VAL.PAK'))
else
  archive('val','VBVA',[quais,pres[116*160..],suite,File.binread('out/escales.dat')],nil,nil)
end
# Les entrées sont décompactées avant la zone source des deux nouvelles vues.
raise 'Val archive overlaps scenery' if File.size('out/VAL.PAK')-512>96256
exit if ENV['VALBRUME_I']=='1'

require_relative 'kraken'
require_relative 'gardien'
pieces=pieces_kraken
# Les trois pièces mobiles sont restaurées sur la page qui les a portées.
bandes=[]
(1..5).each do |bras|
  (6..8).each do |queue|
    lignes=(84...188).map do |y|
      [bras,queue,9,10,11].flat_map{|i|pieces[i].l[y].each_index.select{|x|pieces[i].l[y][x]>=0}}
    end
    y=84
    plan=[]
    lignes.each_slice(4).map{|l|l.flatten.minmax}.chunk_while{|a,b|a==b}.each do |g|
      a,b=g.first
      if a
        n=(b/16-a/16+1)*8
        plan.concat([y*160+a/16*8,g.size*4-1,160-n,-n/2])
      end
      y+=4*g.size
    end
    bandes << [*plan,-1].pack('n*')
  end
end
pos=bandes.size*2
table=bandes.map{|s|debut=pos;pos+=s.size;debut}.pack('n*')+bandes.join
raise 'Kraken masks overflow' if table.size>File.size('out/roi.dat')
large=File.binread('out/port/large.dat',2560)+File.binread('out/large.ciel')
pont=File.binread('out/port/pont.dat')
sol=File.binread('out/port/rempart.dat',1632)
voiles=File.binread('out/navire.dat')
archive('mer','VBS8',[large,pont,sol,depart(:mer),voiles],table,pieces)
# Un seul exemplaire de chaque groupe de 16 pixels. Le ST retourne
# chaque groupe une seule fois à l'entrée des îles, jamais en combat.
def bestiaire
  brut=File.binread('out/mines/monstres.dat')
  raise 'Invalid bestiary' unless brut.size==6*8*1440
  dico={"\0".b*10=>0}
  lignes=[]
  poses=brut.unpack('a30'*48*48).each_slice(48).map do |rangs|
    bits=rangs.map{|r|r.unpack('nx8nx8n').reduce(0){|a,b|(a<<16)|b}}
    tous=bits.reduce(:|)
    raise 'Empty monster' if tous.zero?
    haut=bits.index(&:positive?)
    bas=bits.rindex(&:positive?)
    gauche=48-tous.bit_length
    droite=(tous & -tous).bit_length-1
    raise 'Monster too narrow' if 48-gauche-droite<=16
    index=48*8+4+lignes.size*6
    rangs[haut..bas].each do |r|
      lignes << r.unpack('a10a10a10').map{|bloc|dico[bloc] ||= dico.size*10}
    end
    [index,haut*160,bas-haut,gauche,droite].pack('n3C2')
  end
  # Rapprocher les formes puis les couleurs homologues pour RaidPack.
  # Le masque et les deux plans hauts discriminent le mieux les motifs.
  ordre=dico.keys.sort_by{|bloc|bloc.unpack('nnnnn').values_at(0,3,4,1,2)}
  positions=Array.new(dico.size)
  ordre.each_with_index{|bloc,i|positions[dico.fetch(bloc)/10]=i*10}
  raise 'Invalid blank block' unless positions.first==0
  indices=lignes.flatten.map{|offset|positions.fetch(offset/10)}
  index=poses.join+[lignes.size-1,dico.size*5-1].pack('n2')+indices.pack('n*')
  raise 'Monster index overflow' if index.size>12000
  raise 'Monster dictionary overflow' if dico.size>2800
  colonnes=ordre.join.ljust(28000,"\0").bytes.each_slice(10).to_a.transpose
  index.ljust(12000,"\0")+colonnes.flatten.pack('C*')
end
monstres=bestiaire
tirs=File.binread('out/mines/tirs.dat')
raise 'Invalid shots' unless tirs.size==3840
gardien=pieces_gardien
archive('mines','VBM9',decor('mines')+[monstres,tirs,File.binread('out/ile.plans')]+horizons('ile'),table_gardien(gardien),gardien)
