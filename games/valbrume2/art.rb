require_relative 'nef'
require_relative 'paysage'
require_relative 'chenal'
require_relative '../../assets/valbrume/lettres'

# Encres ST, dans l'ordre des plans. La mer utilise 8 à 12.
ENCRES=Paysage::FJORD
# Le ciel se refroidit, les rouges du dragon et les blancs de la voile
# gardent leur éclat. Huit paliers de lumière sur le ST à trois bits.
ORAGE=%w[001 012 123 234 345 556 775 777 002 014 025 146 467 301 611 731]
File.open('out/palette.bin','wb') do |f|
  8.times do |k|
    palette=ENCRES.zip(ORAGE).map.with_index do |(a,b),i|
      # Étaler les transitions des composantes sur les sept intervalles.
      a.chars.zip(b.chars).map.with_index{|(x,y),j|((7-k)*x.hex+k*y.hex+(i+j*2)%7)/7}.join.hex
    end
    f.write(palette.pack('n*'))
  end
end
graine=Random.new(790)
File.binwrite('out/pluie.bin',90.times.flat_map{[graine.rand(320),160*graine.rand(34...162)]}.pack('n*'))
File.binwrite('out/filets.bin',16.times.map{|x|0x80008000>>x}.pack('N*'))

class Horizon < Gravure
  def initialize
    super(320,200,8)
    # La côte se termine à y=106. Garder la mer jusqu'au fond du creux
    # pour que la descente du bateau ne révèle jamais le fond de page.
    @@vue||=Paysage.fondu(Paysage.source('fjord',1,1,136).first,ENCRES)
    l[0,136]=@@vue.map(&:dup)
    l[136,20]=l[116,20].map(&:dup)
    # Étoiles et oiseaux au-dessus du bras de mer.
    [[74,16],[243,9],[270,24],[59,8],[25,3]].each do |x,y|
      r(x-1,y,3,1,5)
      r(x,y-1,1,3,5)
      p(x,y,7)
    end
    [[202,57,4],[214,53,5],[224,60,3],[74,65,4],[82,61,3]].each do |x,y,a|
      trait(1,x-a,y,x-2,y,x,y+2,x+2,y-1,x+a,y-1)
    end
  end
end

def centre(t,y,s,c=7,pas=6)
  x=(320-(s.size-1)*pas-5)/2
  s.chars.each_with_index{|a,i|texte(t.l,x+i*pas,y,a,1,c)}
end

def ornement(t,x,y)
  t.disque(x,y,3,1)
  t.trait(5,x-3,y,x,y-3,x+3,y,x,y+3,x-3,y)
  t.p(x,y,7)
end

# Initiales et empattements du frontispice.
def titre(t)
  lettres={
    'V'=>%w[f83e 701c 7018 3818 3810 1c10 1c20 0e20 0e40 0740 0780 0380 0300 0100],
    'A'=>%w[0100 0380 0380 05c0 05c0 08e0 08e0 1ff0 1070 1038 2038 201c 601c f87e],
    'L'=>%w[fe00 3800 3800 3800 3800 3800 3800 3800 3800 3800 3808 3818 3838 fff8],
    'B'=>%w[ffc0 3870 3838 3838 3870 38e0 3fc0 3870 3838 3838 3838 3830 3870 ffc0],
    'R'=>%w[ff80 38e0 3870 3870 3870 38e0 3fc0 3b80 39c0 38e0 3870 3838 381c fe0e],
    'U'=>%w[fe3e 3818 3818 3818 3818 3818 3818 3818 3818 3818 3818 1c30 0e60 07c0],
    'M'=>%w[f81f 381e 3c3e 3c3e 3e5e 365e 379e 339e 339e 311e 311e 301e 301e f87f],
    'E'=>%w[fff8 3838 3818 3808 3840 38c0 3fc0 38c0 3840 3800 3808 3818 3838 fff8],
    'I'=>%w[fe 38 38 38 38 38 38 38 38 38 38 38 38 fe]}
  pixels=[]
  'VALBRUMEII'.chars.zip([79,94,111,125,140,155,172,190,211,220]).each do |a,x|
    lettres.fetch(a).each_with_index do |row,j|
      row.hex.to_s(2).rjust(row.size*4,'0').chars.each_with_index do |bit,i|
        pixels << [x+6+i,j+5] if bit=='1'
      end
    end
  end
  pixels.each{|x,y|t.disque(x,y+1,1,0)}
  pixels.each{|x,y|t.p(x,y,[7,7,6,6,6,6,5,15,5,5,6,6,7,6][y-5])}
  sous_titre=Gravure.new(320,34,0)
  centre(sous_titre,24,'BEYOND THE SEAS',6,8)
  sous_titre.l.each_with_index do |row,y|
    row.each_with_index{|c,x|t.disque(x,y,1,0) if c==6}
  end
  centre(t,24,'BEYOND THE SEAS',6,8)
  [1,-1].each do |s|
    x=160+s*69
    t.fil(x,27,x+s*36,27,3);t.fil(x,27,x+s*21,27,5);ornement(t,x,27)
  end
end

# L'accalmie révèle la même cascade et les mêmes palmiers qu'à terre.
ile=Paysage.fondu(Paysage.source('crique',1,1,132).first,ENCRES)
File.open('out/decor.bin','wb') do |f|
  t=Horizon.new
  t.l.slice!(156..)
  fond=Gravure.new(320,122)
  fond.l.replace(t.l[34,122])
  fond.export(f)
  [0,1,2].each do |etat|
    b=Gravure.new(320,34)
    b.l.replace((etat==2 ? ile : t.l).take(34).map(&:dup))
    case etat
    when 0 then titre(b)
    when 1
      centre(b,7,'I   THE BEACON',6,7)
    when 2
      b.r(0,0,320,16,1)
      centre(b,7,'CORAL COVE',6,7)
    end
    if etat!=0
      piece=Chenal.piece(0)
      piece.l.each_with_index{|l,y|l.each_with_index{|c,x|b.p(x,y+5,c) if c>=0}}
    end
    b.export(f)
  end
end

FONT['+']=[0,4,4,31,4,4,0]
File.open('out/cap.bin','wb') do |f|
  [['L/R MOVE','HOLD FIRE','LET GO JUMP','DOWN DIVE'],
   ['L/R TRIM','HOLD FIRE','TAP UP JUMP','DOWN DIVE']].each do |ordres|
    t=Gravure.new(320,14,8)
    [48,112,192,264].zip(ordres){|x,s|texte(t.l,x-3*s.size,4,s,1,7)}
    [10,309].each{|x|ornement(t,x,7)}
    t.export(f)
  end
  t=Gravure.new(320,14,8)
  centre(t,4,'DEMO  FIRE TO SAIL  2 BEACH  3 MINES  4 CLIMB')
  t.export(f)
end

# Le menu et la démonstration laissent le bateau sur le même plan.
File.open('out/menu.bin','wb') do |f|
  # Sept choix de sept lignes. La frise tient dans les mêmes 66 lignes.
  t=Gravure.new(320,16,8)
  centre(t,3,'FIRE PLAY  C CODE  P PAUSE  M MODES',7)
  t.trait(11,14,12,305,12)
  t.export(f)
  (-1..5).each do |choix|
    t=Gravure.new(320,7,8)
    [14,51,88,130,172,214].each_with_index do |x,i|
      texte(t.l,x,0,%w[SURF SAIL BEACH MINES CLIMB DEMO][i],1,choix==i-1 ? 6 : 12)
      ornement(t,x-8,3) if choix==i-1
    end
    t.export(f)
  end
  Gravure.new(320,1,8).export(f)
end
# Continue n'est pas toujours disponible. Garder un seul masque, sans puis
# avec ses losanges, et laisser le 68000 choisir l'encre. Origine x=240.
File.open('out/suite.bin','wb') do |f|
  [false,true].each do |choisi|
    t=Gravure.new(80,13,0)
    texte(t.l,20,2,'CONTINUE',1,5)
    ornement(t,10,5) if choisi
    f.write([t.l[2,7].flatten.map{|c|[5,7].include?(c) ? 1 : 0}.join].pack('B*'))
  end
end

Chenal.houle
Chenal.embruns

# La crête de chaque travée interpole exactement ses deux sondes.
# Seules les lignes obliques (0 à 8) demandent un masque. Le dessin
# s'arrête à y=165, même sous la grande lame à y=112.
File.open('out/vagues.bin','wb') do |f|
  # Les motifs se répètent sur 32 pixels. Les quatre phases conservent
  # une lecture séquentielle des plans même dans les plus hauts creux.
  table=[]
  f.write("\0"*136)
  4.times do |k|
    (-8..8).each do |pente|
      t=Toile.new(16,58)
      16.times do |i|
        x=k*8+i
        y=8+(i*pente/16.0).round
        # Deux courants de décalages différents. La mousse s'étire
        # sur le dos et se fragmente sur les pentes qui montent.
        a=(1.5*Math.sin(x*Math::PI/16)).round
        b=(1.3*Math.sin((x+5)*Math::PI/8)).round
        eau=(x+pente)%32
        t.r(i,y,1,58-y,8)
        t.r(i,y,1,21-a,9)
        t.r(i,y,1,12+a,10)
        t.r(i,y,1,6+b,11)
        t.r(i,y,1,2+(a>0 ? 1 : 0),12)
        t.p(i,y,7) unless eau.between?(22,26)
        t.p(i,y+1,7) if eau<10 || eau==18
        t.p(i,y+3+b,12) if eau.between?(12,22)
        t.p(i,y+5+a,12) if eau<8
        t.p(i,y+7+b,11) if eau<19
        t.p(i,y+9-a,12) if pente<0 && eau.between?(17,20)
        t.p(i,y+10-a,11) if eau.between?(17,24)
        t.fil(i,y+11+b,i,y+12+b,11) if eau.between?(3,11)
        t.p(i,y+4,7) if pente<=-4 && eau.between?(2,4)
        t.r(i,y+14+a,1,2,10) if eau<15
        t.p(i,y+16+b,8) if eau.between?(22,28)
        t.p(i,y+19-a,10) if eau.between?(19,27)
        t.p(i,y+23-a,9) if eau<14
      end
      t.l.shift(8+[pente,0].min)
      u=Toile.new(16,pente.abs)
      u.l.replace(t.l.shift(pente.abs))
      table << f.pos
      u.export(f,true)
      raise 'Unexpected deep water pattern' if t.l[26..].flatten.any?{|c|c!=8}
      t.l.slice!(26..)
      t.export(f)
    end
  end
  f.rewind
  f.write(table.pack('n*'))
end

# Le clapot au premier plan défile plus vite que la houle.
File.open('out/clapot.bin','wb') do |f|
  t=Toile.new(128,20,8)
  128.times do |x|
    y=6+(3*Math.sin(x*Math::PI/64)+2*Math.sin(x*Math::PI/32)).round
    t.r(x,y,1,8,9);t.r(x,y,1,3,10)
    t.p(x,y,11) if x%61<23
    t.p(x,y+1,12) if x%61<10
    t.r(x,y+5,1,2,8) if x%43<21
    t.p(x,y+9,9) if x%37<18
  end
  # Seize décalages au pixel. Trois groupes de garde permettent au
  # 68000 de lire quatre motifs de suite, même en bout de période.
  motifs={}
  indices=16.times.flat_map do |phase|
    t.l.flat_map do |ligne|
      mots=ligne.rotate(phase).each_slice(16).map{|part|motifs[part]||=motifs.size*8}
      mots+mots.take(3)
    end
  end
  f.write(indices.pack('n*'))
  atlas=Toile.new(16,motifs.size)
  atlas.l.replace(motifs.keys)
  atlas.export(f)
  raise 'Wave tile offset overflow' if motifs.size*8>32768
end

nef=Nef.new(ENCRES,ORAGE)
# L'angle correspond à l'ordonnée du demi-segment, au seizième de pixel.
# Garder les angles les plus serrés au voisinage de l'horizontale.
inclinaisons=[2,5,8,11,15,20,27,37]
angles=inclinaisons.reverse.map{|a|-a}+[0]+inclinaisons
File.binwrite('out/angles.bin',(-224..224).map{|i|
  a=Math.asin(i.fdiv(16*22))*180/Math::PI
  angles.each_index.min_by{|k|(angles[k]-a).abs}*4
}.pack('n*'))
poses=angles.map{|a|nef.tourne(a)}
File.open('out/nef.bin','wb') do |f|
  offset=poses.length*4
  poses.each{|p|f.write([offset].pack('N'));offset+=p.size}
  poses.each{|p|f.write(p)}
end

# Jets de proue et traînée, en deux intensités. Les gouttelettes décrivent
# une parabole durant huit images, avec des départs décalés.
File.open('out/embruns.bin','wb') do |f|
  [false,true].each do |avant|
    [false,true].each do |fort|
      8.times do |k|
        t=Gravure.new(32,16)
        (fort ? 15 : 8).times do |i|
          age=(k+3*i)%8
          u=age*(1+i%3)
          x=avant ? 6+u : 27-u
          y=11-(age*(8-age)*(fort ? 0.63 : 0.36)*(1-i%4*0.17)).round
          t.p(x,y,i.even? ? 7 : 12)
          t.p(x-1,y+1,11) if age<5
        end
        20.times do |i|
          x=avant ? 4+i : 29-i
          y=11+i/10
          t.r(x,y-((i+k*2)%7)/3,1,3,i%4==0 ? 12 : 7) if (i+k)%5!=1
        end
        t.export(f,true)
      end
    end
  end
end

# L'ombre au pied du saut suit exactement les quatre travées centrales.
# Deux tailles selon le dégagement de la quille au-dessus de la mer.
File.open('out/ombre.bin','wb') do |f|
  [31,23].each do |largeur|
    4.times do |k|
      (-8..8).each do |pente|
        t=Toile.new(16,16)
        16.times do |i|
          x=k*16+i-32
          next if x.abs>=largeur
          y=5+(i*pente/16.0).round-[pente,0].min
          h=(3*(1-x*x.fdiv(largeur*largeur))).ceil
          t.r(i,y-h,1,2*h,9)
          t.r(i,y-h+1,1,2*h-2,8) if h>1
          t.p(i,y+1,10) if x%13<4
        end
        t.export(f,true)
      end
    end
  end
end

# Au décollage le dernier appui s'éloigne sous le vent. La gerbe
# s'étire, se fragmente et disparaît, même si le bateau reste en vol.
File.open('out/ressac.bin','wb') do |f|
  8.times do |k|
    t=Gravure.new(64,20)
    44.times do |i|
      age=k+1
      x=60-(age*(3+i%7*0.52)).round-i%6
      y=15-(age*(8-age)*(0.15+i*3%9*0.09)).round
      t.p(x,y,i.even? ? 7 : 12)
      t.p(x+1,y+1,11) if k<5
      t.fil(x,y,60-4*age,15,12) if k<2 && i%5==1
    end
    t.r(32-4*k,15,26-k*2,1,12)
    t.export(f,true)
  end
end

# À la réception chaque gerbe s'ouvre en éventail. Les filets d'eau
# se brisent puis retombent en gouttes indépendantes sur la mousse.
File.open('out/gerbe.bin','wb') do |f|
  [false,true].each do |avant|
    [0.65,1.0].each do |force|
      10.downto(1) do |k|
        t=Gravure.new(48,32)
        44.times do |i|
          age=[k-i%4*0.55,0].max
          v=1.1+i%11*0.36
          x=(5+age*v).round
          x=47-x unless avant
          y=26-(age*(10-age)*(0.35+i*7%13*0.055)*force).round
          if age<4
            t.fil(x,y,avant ? 5 : 42,26,11)
            t.disque(x,y,age<2 ? 2 : 1,12)
          end
          t.p(x,y,7)
          t.p(x+1,y+1,12) if k<8
        end
        40.times do |x|
          h=(Math.sin(x*Math::PI/40)*(11-k)*force).round
          t.r(x+3,26-h,1,h+1,12)
          t.p(x+3,26-h,7)
          t.p(x+3,27,11) if x%9<5
        end
        t.export(f,true)
      end
    end
  end
end

# Halo du phare. La variante éteinte rétablit les pixels du ciel.
File.open('out/feu.bin','wb') do |f|
  ciel=Horizon.new
  3.times do |i|
    t=Gravure.new(32,24)
    t.l.replace(ciel.l[50,24].map{|row|row[272,32]})
    if i>0
      t.trait(6,18-7*i,11,18+6*i,11)
      t.trait(6,18,11-5*i,18,11+5*i)
      t.disque(18,11,2+i*2,5)
      t.disque(18,11,1+i*2,6)
      t.disque(18,11,i+1,7)
      t.trait(7,18-i*5,11,18+5*i,11)
      t.trait(7,18,11-4*i,18,11+4*i)
    end
    t.export(f)
  end
end

FONT.merge!("5"=>[31,16,30,1,1,17,14],"6"=>[6,8,16,30,17,17,14],
            "7"=>[31,1,2,4,8,8,8],"8"=>[14,17,17,14,17,17,14],"9"=>[14,17,17,15,1,2,12])
# Chaque chiffre tient dans un octet par ligne. Le dernier chiffre
# du chronomètre est décalé à droite pour laisser place au point.
File.binwrite('out/temps.bin',[2,1].flat_map do |decalage|
  10.times.flat_map{|n|FONT.fetch(n.to_s).map{|ligne|ligne<<decalage}}
end.pack('C*'))

# Le dernier ponton s'avance par la droite. Ses piliers se prolongent
# sous le creux le plus bas. Les vagues passent devant eux.
quai=Gravure.new(80,80)
[9,39,69].each do |x|
  quai.r(x-5,35,11,45,0)
  quai.r(x-4,36,9,44,13)
  quai.r(x-4,36,2,44,15)
  quai.r(x,36,2,44,1)
  quai.r(x-5,35,11,2,5)
  [38,40,58,60].each{|y|quai.fil(x-5,y,x+5,y+2,6)}
end
[0,6,5,15,13,1,13,13,0,13,1,0].each_with_index{|c,y|quai.r(0,44+y,80,1,c)}
(3..79).step(9){|x|quai.p(x,48,1);quai.p(x,47,6)}
quai.r(66,14,7,30,1);quai.r(67,14,2,30,15)
quai.r(64,6,11,13,0);quai.r(65,7,9,10,5);quai.r(67,7,4,9,7)
quai.forme(1,62,6,69,0,76,6)
quai.trait(5,62,6,69,0,75,6)
quai.r(63,18,13,1,6)
# La lanterne signale le passage vers la plage.
quai.r(25,21,4,23,1)
quai.r(26,21,1,23,5)
quai.forme(0,14,24,33,24,33,20,45,28,33,36,33,32,14,32)
quai.forme(15,15,25,34,25,34,23,42,28,34,33,34,31,15,31)
quai.trait(6,16,26,34,26,34,24,41,28)
quai.trait(13,17,29,30,29,35,28)
# Quatre colonnes décalées, coupées au bord droit par groupes de seize
# pixels. Les piliers et la lanterne ont de longues suites identiques.
# Un enregistrement contient l'ordonnée, le nombre de lignes et un motif.
colonnes=[]
4.times do |phase|
  t=Toile.new(96,80)
  quai.l.each_with_index{|row,y|t.l[y][phase*4,80]=row}
  s=StringIO.new(''.b)
  t.export(s,true)
  blocs=s.string.unpack('n*').each_slice(5).each_slice(6).to_a.transpose
  blocs.take(5).each do |col|
    suite=[]
    y=0
    col.chunk(&:itself).each do |mot,lignes|
      suite.concat([y*160,lignes.size-1,*mot]) unless mot[0]==65535
      y+=lignes.size
    end
    colonnes << (suite+[65535]).pack('n*')
  end
end
File.open('out/quai.bin','wb') do |f|
  # Phase 0 : premier groupe entier. Phases 1 à 3 : décalage 4, 8, 12.
  adresses=21.times.flat_map do |n|
    hauteur=(n+3)/4
    [160-hauteur*8,hauteur-1,21*6+colonnes.take((-n)%4*5).sum(&:size)]
  end
  f.write(adresses.pack('n*'))
  f.write(colonnes.join)
end

Chenal.calques

# Le clapot et les embruns cèdent leur place au tableau déplié à terre.
require_relative '../../sdk/tools/dense'
eau=File.binread('out/clapot.bin')
taille_clapot=eau.size
%w[menu cap embruns].zip([10560,6720,2352]).each do |nom,taille|
  bloc=File.binread("out/#{nom}.bin")
  raise "Water layout mismatch for #{nom}" unless bloc.size==taille
  eau << bloc
end
# La mer de l'île porte le reflet de son propre soleil. Le bas de la vue,
# caché par les vagues, reprend ses dernières lignes.
vue=Toile.new(320,122)
vue.l.replace((ile+ile[108,24])[34,122])
flux=StringIO.new(''.b)
vue.export(flux)
eau << flux.string
File.binwrite('out/eau.bin',NgDense.compress(eau))

require_relative 'tempete'
Tempete.compile(nef,eau.size,taille_clapot)
require_relative 'plage'
require_relative 'campagne'
require_relative 'retour'
require_relative 'archers'
require_relative 'crabes'
require_relative 'gardiens'
File.binwrite('out/crique.dense',NgDense.compress(File.binread('out/crique.bin')))
