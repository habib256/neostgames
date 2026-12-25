# Données du prototype de montée. Un pilier de 80 pixels de rayon tourne
# devant la paroi du puits. Un tour complet vaut 512 crans, une cellule de
# dalle seize crans, un étage 24 pixels.
Dir.chdir(ARGV.fetch(0,__dir__))
require 'open3'
require 'stringio'
require_relative '../../../sdk/tools/toile'
require_relative '../../../assets/valbrume/lettres'

TOUR=512
RAYON=80          # fût du pilier
SAILLIE=100       # nez des dalles
ETAGE=24
# Noir, acier, cuir et or suivent la banque de Bram. 4, 9, 11 et 12 sont libres.
ENCRES=%w[000 102 224 446 346 754 776 777 113 213 567 411 335 313 522 732]

def image(nom,w,h,gris=false)
  flux,err,ok=Open3.capture3('magick',"art/#{nom}.png",'-filter','Lanczos','-resize',"#{w}x#{h}!",
    *(gris ? %w[-colorspace Gray -normalize -unsharp 0x0.6+0.6+0] : %w[-unsharp 0x0.72+0.25+0.02]),
    '-depth','8','rgb:-',binmode:true)
  raise err unless ok.success? && flux.bytesize==w*h*3
  flux.bytes.each_slice(3).each_slice(w).to_a
end

NIVEAUX=ENCRES.map{|s|s.chars.map{|c|c.to_i*255.0/7}}
def ecart(p,q)
  r,v,b=p[0]-q[0],p[1]-q[1],p[2]-q[2]
  3*r*r+5*v*v+2*b*b+(r+2*v+b)**2/4
end
$proches={}
def encre(p,x,y)
  a,b,t=$proches[p.map{|c|c>>2}]||=begin
    tri=(0..15).sort_by{|i|ecart(p,NIVEAUX[i])}
    a=tri[0]
    # Fondre deux encres voisines par un damier dans les dégradés doux.
    b=tri[1,4].select{|i|NIVEAUX[a].zip(NIVEAUX[i]).sum{|u,v|(u-v)**2}<56**2}.min_by do |i|
      ecart(p,NIVEAUX[a].zip(NIVEAUX[i]).map{|u,v|(u+v)/2})
    end
    mieux=b && ecart(p,NIVEAUX[a].zip(NIVEAUX[b]).map{|u,v|(u+v)/2})<0.6*ecart(p,NIVEAUX[a])
    [a,b,mieux]
  end
  t && (x+y).odd? ? b : a
end

# Seuls les quatre-vingts pixels de chaque bord du puits restent visibles.
HAUT_PUITS=480
puits=image('puits',320,HAUT_PUITS)
t=Toile.new(160,HAUT_PUITS,0)
HAUT_PUITS.times{|y|160.times{|x|u=x<80 ? x : x+160;t.l[y][x]=encre(puits[y][u],u,y)}}
File.open('out/puits.bin','wb'){|f|t.export(f)}

# La pierre se répète huit fois par tour et tous les deux étages. La
# lumière vient de la gauche. Une image par cran, 64 en tout.
PIERRE=[0,1,8,2,12,3,10,7]
SEUILS=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
def pierre(v,x,y)
  n=(v*(PIERRE.size-1)).clamp(0,PIERRE.size-1)
  i=n.floor
  # Trame serrée autour du passage seulement, pour garder des arêtes nettes.
  i+=1 if ((n-i)-0.5)*2.2+0.5>(SEUILS[y&3][x&3]+0.5)/16
  PIERRE[[i,PIERRE.size-1].min]
end
# Le 68000 calcule ces images au chargement (pilier.i) : la disquette ne
# porte que la texture en seize gris, l'éclairage et l'angle de chaque
# colonne. La même formule, ici, sert de référence au test.
gris=image('pilier',64,2*ETAGE,true).map{|l|l.map{|p|(p[0]*15/255.0).round}}
angles=160.times.map{|x|Math.asin((x+0.5-RAYON)/RAYON)}
teintes=160.times.map do |x|
  lumiere=0.10+0.86*[Math.cos(angles[x]+0.45),0].max**0.8
  4.times.map{|y|16.times.map{|n|pierre((0.12+0.88*n/15)*lumiere,x,y)}}
end
tours=angles.map{|a|(a*TOUR/(2*Math::PI)).floor}
# Huit colonnes par MOVEP. Chaque paire prélève deux colonnes de la
# texture, dont l'écart dépend de la projection. Une seule suite de
# nuances par écart suffit pour tous les angles et toutes les lignes.
def texture(nom,motifs,lumieres,crans)
  largeur=motifs.first.first.size
  haut=motifs.first.size
  phases=lumieres.first.size
  octets=lumieres.size/8
  raise 'Invalid texture layout' unless octets.even? && [2,4].include?(phases) && haut%phases==0
  ecarts=[]
  adresses=octets.times.flat_map do |b|
    crans.times.flat_map do |cran|
      4.times.map do |paire|
        x=b*8+paire*2
        u=yield(x,cran)%largeur
        ecart=(yield(x+1,cran)-u)%largeur
        ecarts<<ecart unless ecarts.include?(ecart)
        (ecarts.index(ecart)*largeur+u)*haut*2
      end
    end
  end
  pas=ecarts.size*largeur*haut*2
  raise 'Pair table too large' if pas*motifs.size>30720
  # Prolonger la texture pour éviter le modulo dans la boucle 68000.
  taille=(largeur+ecarts.max)*haut
  sources=motifs.each_index.flat_map do |i|
    ecarts.flat_map{|e|[i*taille,i*taille+e*haut]}
  end
  pixels=motifs.flat_map do |m|
    (largeur+ecarts.max).times.flat_map{|x|m.map{|ligne|ligne[x%largeur]}}
  end
  # La table du pixel droit est utilisée seize fois par pixel gauche.
  tons=lumieres.each_slice(2).flat_map do |g,d|
    phases.times.flat_map{|y|d[y]+g[y]}
  end
  fiche=[sources.size/2-1,largeur*haut-1,(phases-1)*1024,octets-1,
         phases-1,haut-1,octets*4,crans-1,motifs.size-1,pas]
  raise 'Texture offset overflow' unless (fiche+sources+adresses).all?{|v|v.between?(0,32767)}
  File.binwrite("out/#{nom}.bin",(fiche+sources).pack('n*')+pixels.pack('C*'))
  File.binwrite("out/#{nom}_tons.bin",tons.map{|t|4*t}.pack('C*'))
  # Le fût avance d'une colonne par cran. Ne conserver que le départ
  # et la borne de chaque paire, les autres crans se déduisent sur ST.
  if nom=='roche'
    raise 'Unexpected pillar geometry' unless [octets,crans,largeur,haut]==[20,64,64,48]
    tour=largeur*haut*2
    adresses=adresses.each_slice(crans*4).flat_map do |bloc|
      bloc.each_slice(4).to_a.transpose.flat_map do |suite|
        base=suite.first/tour*tour
        suite.each_with_index do |v,i|
          raise 'Irregular pillar rotation' unless v==base+(suite.first+i*haut*2)%tour
        end
        [suite.first,base+tour]
      end
    end
  end
  File.binwrite("out/#{nom}_angles.bin",adresses.pack('n*'))
end
# Chacun des quatre octets d'un long alimente un plan vidéo.
bits=8.times.flat_map{|x|16.times.flat_map{|c|4.times.map{|p|c[p]<<(7-x)}}}
File.binwrite('out/bits.bin',bits.pack('C*'))
texture('roche',[gris],teintes,64){|x,cran|tours[x]+cran}
# Pour les 16 pixels d'un mot vidéo, grouper les colonnes qui lisent
# la même fenêtre de 16 bits décalée dans la ligne de neige circulaire.
# Au centre du fût une seule lecture suffit, aux bords la vue s'incurve.
File.open('out/givre.i','w') do |f|
  tours.each_slice(16) do |colonnes|
    masques=Hash.new(0)
    colonnes.each_with_index{|u,i|masques[(u-i)%64]|=0x8000>>i}
    masques.each_with_index do |(u,masque),k|
      reg=k.zero? ? 'd0' : 'd1'
      f.puts "    move.w #{2*u}(a1),#{reg}"
      f.puts "    and.w #$%04x,#{reg}"%masque unless masque==65535
      f.puts "    or.w d1,d0" unless k.zero?
    end
    f.puts "    GivreMot"
  end
end
# La neige : quatre lots de passes, puis deux tons sur quatre lignes.
require_relative 'neige'
lumieres=160.times.map{|x|0.10+0.86*[Math.cos(angles[x]+0.45),0].max**0.8}
passes=Neige.passes(gris)
tons=[1,2].map{|ton|4.times.map{|y|160.times.map{|x|Neige.encre(ton,lumieres[x],x,y,SEUILS)}}}
t=Toile.new(160,8,0)
8.times{|y|t.l[y]=tons[y/4][y&3]}
File.open('out/tons.bin','wb'){|f|t.export(f)}
File.binwrite('out/passes.bin',passes.map{|l|l.map{|y,ton,bits|[y*80,((ton-1)*4+(y&3))*80].pack('n2')+[bits.join].pack('B*')}.join+[65535].pack('n')}.join)
debuts=[0];passes.each{|l|debuts<<debuts.last+l.size*12+2}
File.write('out/passes.i',"DebutsPasses dc.w #{debuts.take(4).join(',')}\n")
warn "Snow: #{passes.map{|l|"#{l.size} rows, #{l.count{|p|p[2].all?(1)}} plain"}.join('; ')}"
matiere=Array.new(48){[0]*64}
([[]]+passes).each_with_index do |lot,n|
  lot.each{|y,ton,bits|bits.each_with_index{|b,u|matiere[y][u]=ton if b==1}}
  next unless [0,4].include?(n) || ENV['NEIGE']
  File.open("out/pilier#{n+1}.bin",'wb') do |f|
    64.times do |cran|
      t=Toile.new(160,2*ETAGE,0)
      (2*ETAGE).times do |y|
        160.times do |x|
          u=(tours[x]+cran)&63
          m=matiere[y][u]
          t.l[y][x]=m==0 ? teintes[x][y&3][gris[y][u]] : tons[m-1][y&3][x]
        end
      end
      t.export(f)
    end
  end
end

# Couronnes de dalles entières, 224 pixels à partir de x = 48. Le jeu y
# découpe les tronçons. Le 68000 les calcule au chargement (couronne.i).
# La banque écrite ici sert au test.
require_relative 'dalles'
raise 'Bad ledge tiles' unless Dalles::MOTIFS.all?{|m|m.size==Dalles::HAUT && m.all?{|l|l.size==Dalles::LARGE}}
colonnes=Dalles.colonnes(SAILLIE)
tons_dalles=Dalles.tons
lumiere=colonnes.map{|_,a,b|[a,b].map{|n|n==255 ? [0]*16 : tons_dalles.fetch(n)}}
motifs=Dalles::MOTIFS.map{|m|m.map{|l|l.chars.map(&:hex)}}
texture('nez',motifs,lumiere,16){|x,cran|(colonnes[x].first+cran*5)/4}
File.binwrite('out/dalles.bin',Dalles.banque(SAILLIE))

# Embrasures des portes, vues sous tous les angles. Cinq lignes types par
# angle : couronnement, cintre, linteau, montants, seuil. La baie est
# creusée dans le fût, son tableau se voit du côté extérieur.
ARC=116
CREUX=74
File.open('out/embrasures.bin','wb') do |f|
  2.times do |jour|
    (-ARC..ARC).each do |cran|
      bord=->(d,rayon){rayon*Math.sin((cran+d).clamp(-127,127)*2*Math::PI/TOUR)}
      x0=(160+bord.(-12,RAYON)).floor
      groupe=[x0/16,17].min
      5.times do |type|
        l=48.times.map do |i|
          x=groupe*16+i+0.5-160
          next -1 unless x.abs<RAYON
          e=Math.asin(x/RAYON)*TOUR/(2*Math::PI)-cran
          cadre=[8,10,12,11,12][type]
          baie=[0,5,7,7.5,0][type]
          a=e.abs
          next -1 if a>cadre
          if a<baie
            fond=cran>0 ? x<bord.(baie,CREUX) : x>bord.(-baie,CREUX)
            next 13 if cran!=0 && !fond
            next jour==1 ? (a<baie-2 ? 7 : 10) : 0
          end
          clair=e<0
          case type
          when 0 then 5
          when 4 then a>10 ? 14 : 15
          else a>cadre-1 ? 14 : a<baie+1 ? (clair ? 5 : 14) : 15
          end
        end
        f.write([groupe*8].pack('n'))
        l.each_slice(16) do |b|
          f.write([b.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)},*4.times.map{|k|b.reduce(0){|m,c|m*2+(c<0 ? 0 : c[k])}}].pack('n5'))
        end
      end
    end
  end
end

# Abscisses du nez des dalles puis du fût, sur un tour entier.
File.binwrite('out/sinus.bin',[SAILLIE,RAYON].flat_map{|r|TOUR.times.map{|k|(r*Math.sin(2*Math::PI*k/TOUR)).round}}.pack('n*'))
File.binwrite('out/palette.bin',ENCRES.map{|s|s.to_i(16)}.pack('n*'))
# L'aube au sommet. Eira attend sur la corniche, Bram la rejoint au
# centre. Encres 4, 9, 11 et 12 et acier choisis par encres.rb.
require_relative '../encres'
require_relative '../../valbrume/raid/generators/compagne'
SOL_AUBE=172
AUBE=%w[000 102 224 446 346 754 776 777 113 213 567 411 335 313 522 732]
flux,err,ok=Open3.capture3('magick','art/aube.png','-filter','Lanczos','-resize','320x','-gravity','north','-crop','320x172+0+14','+repage',
  '-unsharp','0x0.72+0.25+0.02','-depth','8','rgb:-',binmode:true)
raise err unless ok.success? && flux.bytesize==320*172*3
aube=Encres.choisis(flux,AUBE).first
t=Toile.new(320,200,0)
t.l[14,172]=Paysage.fondu(flux,aube)
eira=compagne(1).l
bas=eira.rindex{|l|l.max>=0}
# Profil lointain, même silhouette que sur la corniche, sous la neige.
gauche,droite=eira.flat_map{|l|l.each_index.select{|x|l[x]>=0}}.minmax
haut=eira.index{|l|l.max>=0}
ombre=eira[haut..bas].each_slice(2).map do |lignes|
  (0...16).reduce(0){|m,i|m*2+(lignes.any?{|l|l[droite-i*(droite-gauche)/15]>=0} ? 1 : 0)}
end
File.binwrite('out/silhouette.bin',([ombre.size-1]+ombre).pack('n*'))
habits=[0,1,8,2,3,10,6,7,15,5,14,13,4,6,11,12]
eira.each_with_index{|l,y|l.each_with_index{|c,x|t.p(226-x,SOL_AUBE-1-bas+y,habits.fetch(c)) if c>=0}}
File.open('out/aube.bin','wb'){|f|f.write(aube.map{|s|s.to_i(16)}.pack('n*'));t.export(f)}

# Petits objets, 16 x 12, masque et quatre plans par ligne.
def lutin(lignes)
  t=Toile.new(16,12)
  lignes.each_with_index{|l,y|raise "Bad sprite row #{l}" unless l.size==16;l.chars.each_with_index{|c,x|t.p(x,y,c.hex) if c!='.'}}
  t
end
CARAPACE=%w[...00......00... ..0f0.0000.0f0.. ..0600f55f0060.. ...00ffffff00... ..00577665f500.. .0f5665ff5fe500.
            .0f5ef0000fee50. 00be07000070eb00 0600fe0000ef0060]
LUTINS=[
  CARAPACE+%w[0.0d00....00d0.0 ..0d0......0d0.. ..00........00..],
  CARAPACE+%w[.00.0d0..0d0.00. ....0d0..0d0.... .....00..00.....],
  # Gemme, deux éclats.
  %w[................ .....000000..... ....07766aa0.... ...0776aaaa30... ..076aaaaa3340.. ..07aaaaa33440..
     ...0aaaa33440... ....0aa33440.... .....0a3440..... ......0440...... .......00....... ................],
  %w[................ .....000000..... ....07777760.... ...0777777aa0... ..0777777aaa30.. ..077777aaa330..
     ...0777aaa330... ....077aa330.... .....07a330..... ......0a30...... .......00....... ................],
  # Levier à gauche, à droite.
  %w[..000........... .0ff50.......... .0f550.......... ..00a0.......... ...0a30......... ....0a30........
     .....0a30....... ...0000a0000.... ..0aaa33322220.. ..0a3333222220.. ..0322222222d0.. ..000000000000..],
  %w[...........000.. ..........07aa0. ..........07a30. ..........0a00.. .........03a0... ........03a0....
     .......03a0..... ....0000a0000... ..0aaa33322220.. ..0a3333222220.. ..0322222222d0.. ..000000000000..],
  # Clé des runes.
  %w[................ ..0000.......... .066550......... 0650056000000000 0600005666666660 060..0555f5f55f0
     0600005f0f0f0f00 0550055000505050 .0ff5f0..0f0f0f0 ..0000...0000000 ................ ................],
  # Cadenas des portes fermées.
  %w[.....000000..... ....0a7aa330.... ...0a300003a0... ...0a0....0a0... ..000000000000.. ..066666665550..
     ..0655500555f0.. ..0655000055f0.. ..0655500555f0.. ..065550055ff0.. ..05ffffffffe0.. ..000000000000..]]
LUTINS.concat(LUTINS.take(2).map(&:reverse))  # le scarabée sur le dos
# Huit décalages de deux pixels, 240 octets chacun.
File.open('out/lutins.bin','wb'){|f|LUTINS.each{|l|lutin(l).decalages(f,pas:2)}}

# Consignes de trente-six lettres, centrées. L'ordre fixe leur numéro.
CONSIGNES={Niveau1:'1  THE FORGE',Niveau2:'2  THE FIRST FROST',Niveau3:'3  THE QUARTZ DEEPS',
  Niveau4:'4  THE FROZEN KINGS',Niveau5:'5  THE CROWN OF SNOW',Intro:'UP JUMP  FIRE HAMMER  TAP TWICE RUN',
  Serrure:'LOCKED! FIND THE RUNE KEY',Passage:'UP TO WALK THROUGH THE PILLAR',
  Portee:'KEY IN HAND  UP+FIRE THROWS IT UP',Levier:'STRIKE THE LEVER TO SWAP THE RUNES',
  Mains:'HANDS FULL! FIRE PUTS THE KEY DOWN',Carapace:'STUNNED! STRIKE IT AGAIN',
  Monte:'STAND ON THE LIFT AND LET IT RISE',VentG:'WIND LEFT   STAY ON THE LEDGE',VentD:'WIND RIGHT  STAY ON THE LEDGE',
  Sauve:'DOOR SAVED',Fin:'BRAM AND EIRA  TOGETHER AGAIN',Ecu:'HOLD FIRE THEN PUSH  SHIELD UP',
  Palier:'REST POINT SAVED   FLOOR 25',Gauche:'RUNE KEY  LEFT',Droite:'RUNE KEY  RIGHT',
  PlusHaut:'RUNE KEY  ABOVE',Calme:'THE WIND IS STILL   EIRA IS NEAR',
  Depart:'WALK RIGHT  JUMP TO THE FIRST LEDGE',SautD:'JUMP RIGHT',SautG:'JUMP LEFT',
  CleForge:'JUMP RIGHT  KEY ON FLOOR 08',RetourForge:'DROP LEFT TO THE DOOR ON FLOOR 05',
  PassageG:'GO LEFT TO THE DOOR  THEN PRESS UP',
  PassageD:'GO RIGHT TO THE DOOR  THEN PRESS UP',Ascenseur:'JUMP LEFT ONTO THE LIFT',
  Detour:'JUMP LEFT BACK TO THE DOOR',Descends:'DROP BACK TO THE DOOR BELOW',Fourche:'RIGHT TO CLIMB  LEFT FOR A GEM',
  Braise:'JUMP RIGHT ON EMBER FOR THE KEY',Quartz:'CARRY THE KEY LEFT OVER QUARTZ',
  Change:'HIT THE LEVER TO LIGHT EMBER',Inverse:'HIT THE LEVER TO LIGHT QUARTZ',
  Depose:'FIRE TO DROP THE KEY BY THE LEVER',Reprends:'STEP AWAY THEN TAKE THE KEY BACK',
  Dessous:'RUNE KEY  BELOW',CleBasse:'GET THE KEY FIRST  FLOOR 13',
  CleHaute:'GET THE KEY FIRST  FLOOR 27',Sommet:'UP AT THE DOOR TO REACH EIRA',
  FissureG:'CRACKING! JUMP LEFT',FissureD:'CRACKING! JUMP RIGHT',Arme:'RELEASE FIRE FOR A HEAVY BLOW'}
raise 'Message too long' if CONSIGNES.values.any?{|c|c.size>36}
File.write('out/consignes.i',CONSIGNES.keys.each_with_index.map{|n,i|"Dit#{n} equ #{i}\n"}.join)

lettres=(' '..'Z').flat_map{|c|(FONT[c]||(c=='!' ? [4,4,4,4,4,0,4] : FONT[' '])).then{|g|g+[0]*(8-g.size)}.map{|n|(n<<2)&255}}
{'+'=>[0,4,4,31,4,4,0],'5'=>[31,16,30,1,1,17,14],'6'=>[14,16,16,30,17,17,14],'7'=>[31,1,2,4,8,8,8],
 '8'=>[14,17,17,14,17,17,14],'9'=>[14,17,17,15,1,1,14],':'=>[0,4,0,0,0,4,0]}.each{|c,g|lettres[(c.ord-32)*8,8]=(g.map{|n|n<<2}+[0])}
File.binwrite('out/lettres.bin',lettres.pack('C*'))
# Préparer les sept lignes des textes fixes pour les copier par paires
# de lettres. Ainsi, même une alerte très brève se lit dès son apparition.
bandeaux=CONSIGNES.values.flat_map do |message|
  colonnes=message.center(36).bytes.map{|c|lettres[(c-32)*8,7]}
  colonnes.transpose.flatten
end
File.binwrite('out/bandeaux.bin',bandeaux.pack('C*'))
require_relative 'tour'

# Une ligne de quatre octets par tronçon de Plan. Selon la clé de ce
# tronçon, garder le chemin aller, celui du retour ou celui de la porte
# ouverte. Les deux balcons à levier dépendent aussi de la couleur en jeu.
pistes={
  [0,0]=>:Depart, [1,4]=>:SautD, [2,8]=>:SautD, [2,1]=>:SautD,
  [3,12]=>:SautD, [4,21]=>:SautD,
  [5,25]=>[0,:CleForge,:PassageD,:PassageD], [6,0]=>:SautG,
  [7,29]=>:SautG, [8,27]=>[0,:Droite,:RetourForge,:RetourForge],
  [5,11]=>:SautD, [6,17]=>:SautG, [7,13]=>:SautG, [8,9]=>:SautG,
  [9,2]=>:PassageG, [9,18]=>:Ascenseur, [10,24]=>:Detour,
  [12,10]=>[1,:Braise,:Quartz,:SautG],
  [13,15]=>[1,:SautD,:SautG,:SautG], [13,19]=>[1,:Droite,:SautG,:SautG],
  [13,6]=>[1,:CleBasse,:SautG,:SautG], [14,1]=>[1,:CleBasse,:SautD,:SautD],
  [15,6]=>[1,:CleBasse,:PassageD,:PassageD], [15,24]=>:SautG,
  [16,30]=>:Detour, [16,20]=>:SautG, [17,14]=>:Ascenseur, [20,7]=>:SautG,
  [21,1]=>:PassageG, [21,17]=>:Fourche, [22,14]=>:SautD, [23,17]=>:Descends,
  [22,23]=>:SautD, [23,27]=>:SautD, [24,30]=>:SautD,
  [25,2]=>[2,:Braise,:Quartz,:SautG],
  [26,10]=>[2,:SautD,:SautG,:SautG], [27,12]=>[2,:Droite,:SautG,:SautG],
  [26,30]=>[2,:CleHaute,:SautG,:SautG], [27,26]=>[2,:CleHaute,:SautG,:SautG],
  [28,22]=>[2,:CleHaute,:SautD,:SautD], [29,26]=>[2,:CleHaute,:SautD,:SautD],
  [30,30]=>[2,:CleHaute,:Sommet,:Sommet]
}
File.open('out/consignes.i','a') do |f|
  f.puts 'Pistes'
  Tour::ETAGES.times do |r|
    lignes=Tour::DALLES.select{|d|d[0]==r}.map do |_,a|
      p=pistes.fetch([r,a])
      k,*avis=p.is_a?(Array) ? p : [nil,p,p,p]
      raise "Bad key route #{p}" unless avis.size==3 && (!k || Tour::CLES[k])
      [k ? 10+14*k : 0,*avis.map{|nom|CONSIGNES.keys.index(nom) || raise("Missing hint #{nom}")}]
    end
    f.puts "    dc.b "+(lignes.flatten+[0]*((4-lignes.size)*4)).join(',')
  end
end
