# Données du prototype de montée. Un pilier de 80 pixels de rayon tourne
# devant la paroi du puits. Un tour complet vaut 512 crans, une cellule de
# dalle seize crans, un étage 24 pixels.
Dir.chdir(__dir__)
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
File.binwrite('out/roche.bin',64.times.flat_map{|u|(2*ETAGE).times.map{|y|gris[y][u]*8}}.pack('C*'))
File.binwrite('out/teintes.bin',teintes.flatten.pack('C*'))
File.binwrite('out/tours.bin',tours.map{|u|u&63}.pack('C*'))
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
File.binwrite('out/motifs_dalles.bin',Dalles::MOTIFS.flat_map{|m|Dalles::LARGE.times.flat_map{|x|m.map{|l|l[x].hex*8}}}.pack('C*'))
File.binwrite('out/colonnes.bin',Dalles.colonnes(SAILLIE).flat_map{|p,a,b|a==255 ? [0,255,255] : [p,a*16,b*16]}.pack('C*'))
File.binwrite('out/tons_dalles.bin',Dalles.tons.flatten.pack('C*'))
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
habits=[0,1,8,2,3,10,6,7,15,5,14,13,4,6,11,12]
eira.each_with_index{|l,y|l.each_with_index{|c,x|t.p(226-x,SOL_AUBE-1-bas+y,habits.fetch(c)) if c>=0}}
File.open('out/aube.bin','wb'){|f|f.write(aube.map{|s|s.to_i(16)}.pack('n*'));t.export(f)}

# bram.rb range les motifs par silhouette : les pleins ouvrent la banque
# et se passent de masque.
masques=File.binread('../out/masques.bin').bytes
pleins=masques.index{|m|m!=0}
raise 'Solid patterns must come first' if masques.drop(pleins).include?(0)
File.write('out/motifs.i',"MotifsPleins equ #{pleins}\n")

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
  Monte:'STAND ON THE LIFT AND LET IT RISE',Rafale:'HERE COMES THE GUST! STAY DOWN',
  Fin:'BRAM AND EIRA  TOGETHER AGAIN',Ecu:'HOLD FIRE THEN PUSH  SHIELD UP'}
raise 'Message too long' if CONSIGNES.values.any?{|c|c.size>36}
File.write('out/consignes.i',CONSIGNES.each_with_index.map{|(n,c),i|"Dit#{n} equ #{i}\n"}.join+
  "Consignes\n"+CONSIGNES.values.map{|c|"    dc.b \"#{c.center(36)}\",0\n"}.join+"    even\n")

lettres=(' '..'Z').flat_map{|c|(FONT[c]||(c=='!' ? [4,4,4,4,4,0,4] : FONT[' '])).then{|g|g+[0]*(8-g.size)}.map{|n|(n<<2)&255}}
{'5'=>[31,16,30,1,1,17,14],'6'=>[14,16,16,30,17,17,14],'7'=>[31,1,2,4,8,8,8],
 '8'=>[14,17,17,14,17,17,14],'9'=>[14,17,17,15,1,1,14],':'=>[0,4,0,0,0,4,0]}.each{|c,g|lettres[(c.ord-32)*8,8]=(g.map{|n|n<<2}+[0])}
File.binwrite('out/lettres.bin',lettres.pack('C*'))
require_relative 'tour'
