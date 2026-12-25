# Bandeaux à une seule phase, chiffres et barre d'état.
require_relative '../../sdk/tools/toile'
require_relative '../../assets/valbrume/lettres'
FONT.merge!('5'=>[31,16,30,1,1,17,14],'6'=>[14,16,30,17,17,17,14],'7'=>[31,1,2,4,8,8,8],
            '8'=>[14,17,17,14,17,17,14],'9'=>[14,17,17,15,1,1,14])
OR=[7,7,10,10,10,9,9]
NEIGE=[15,15,15,14,14,14,14]
# Ces exploits paient et sonnent, sans texte : l'écran reste au jeu.
MUETS=%w[Saisie Trone Moulinet Plane Poirier Ecart Envol Pont Cable Coffre Fracas Foret Glacier Royaume Grotte But Serie Ami]
BANDEAUX={
  'Logo'=>['VALBRUME III',3,OR],  'Feu'=>['PRESS FIRE',2,NEIGE],'Salto'=>['BACKFLIP',2,OR],
  'Double'=>['DOUBLE FLIP',2,OR],'Avant'=>['FRONTFLIP',2,OR],
  'Super'=>['SUPER SPEED',2,[7,7,10,10,13,13,13]],'Franc'=>['PERFECT',2,NEIGE],'Triple'=>['MEGA FLIP',2,[7,7,10,10,13,13,13]],'Raven'=>['RAVEN - HOLD FIRE',2,NEIGE],
  'Rude'=>['LEVEL THE BOARD',1,OR],
  'Saute'=>['JUMP',2,OR],'Relance'=>['PERFECT PUSH',1,OR],
  'Souffle'=>['BOOST DOWN DOWN / SPACE',2,OR],
  'Sauve'=>['PERFECT SAVE',2,OR],'Frole'=>['CLOSE CALL',2,NEIGE],
  'Sommet'=>['HIGH LINE',1,OR],'Abri'=>['SHELTER',1,OR],
  'Choix'=>['DOWN FOR CHEST / HOLD FIRE FOR GOLD',1,NEIGE],
  'Lache'=>['RELEASE UP',1,OR],
  'AppelOurs'=>['DOWN - POLAR BEAR',1,OR],'AppelDragon'=>['DOWN - FROST DRAGON',1,OR],
  'AppelLievre'=>['DOWN - SNOW HARE',1,OR],
  'Ours'=>['BEAR - SMASH ROCKS',1,NEIGE],'Lievre'=>['HARE - TAP FIRE THREE TIMES',1,NEIGE],
  'Dragon'=>['FIRE TO CLIMB / DOWN TO DIVE',1,NEIGE],
  'TripleBond'=>['TRIPLE HOP',1,OR],'Ciel'=>['HIGH FLIGHT',1,OR],
  'Loup'=>['WOLF - FIRE TWICE',1,NEIGE],'Yeti'=>['YETI - BREAK ROCKS',1,NEIGE],
  'Ram'=>['RAM - BREAK ICE',2,NEIGE],'Mission'=>['GOAL CLEAR',2,OR],
  'Deferle'=>['OUT OF HEARTS',1,[15,15,13,13,13,13,13]],
  'Niv1'=>['1 - FIRST SNOW',2,OR],'Niv2'=>['2 - JUMPS',2,OR],'Niv3'=>['3 - ROCKS',2,OR],
  'Niv4'=>['4 - BEASTS',2,OR],'Niv5'=>['5 - ROPES',2,OR],'Niv6'=>['6 - TERRACES',2,OR],
  'Niv7'=>['7 - RAVINES',2,OR],'Niv8'=>['8 - MASTER',2,OR]
}
# Une série de trois objectifs par descente, au bilan et dans la pause.
defis=[
  [:PROPRE,500,'500 M WITHOUT A CRASH','CLEAN METRES'],[:SALTOS,1,'LAND A FLIP','FLIPS LANDED'],
  [:MONTURES,2,'RIDE 2 MOUNTS','MOUNTS RIDDEN'],[:RUNES,30,'COLLECT 30 RUNES','RUNES COLLECTED'],
  [:COMBO,3,'REACH COMBO X3','BEST COMBO'],[:DOUBLES,1,'LAND A DOUBLE FLIP','DOUBLE FLIPS'],
  [:FRANCS,3,'LAND 3 PERFECT','PERFECT LANDINGS'],[:SAISIES,1,'LAND A DOWN TRICK','DOWN TRICKS'],
  [:CORDES,1,'RIDE A ROPE OR BRIDGE','ROPE OR BRIDGE'],[:COFFRES,2,'OPEN 2 CHESTS','CHESTS OPENED'],
  [:AVANT,1,'LAND A FRONTFLIP','FRONTFLIPS'],[:FROLES,1,'GET A CLOSE CALL','CLOSE CALLS']
]
raise 'Incomplete goal set' unless (defis.size%3).zero?
table=defis.map do |compteur,but,texte,court|
  raise 'Goal too wide' if texte.size>25 || court.size>16 || but>999
  "    dc.w C_#{compteur}*2,#{but}\n    dc.b '   #{texte.ljust(25)}'\n    dc.b '   #{court.ljust(16)} 000/000 '\n"
end
File.write('out/defis.i',"NbSeries equ #{defis.size/3}\nObjectifs\n"+table.join)
# Les deux lignes d'une chute tiennent dans les 28 pixels de ciel
# disponibles. La consigne de récupération reste au même emplacement.
causes={'Chute'=>'BAD LANDING','Obstacle'=>'HIT OBSTACLE','Plante'=>'HEAD FIRST'}
causes.each_key{|nom|BANDEAUX[nom]=['GET UP',2,[15,15,13,13,13,13,13]]}
sources=BANDEAUX.map do |nom,(mots,z,c)|
  # Petite ligne sous la barre. Seul le logo du titre garde ses grandes lettres.
  mots=mots.sub(/^\d - /,'') if nom.start_with?('Niv')
  z=1 unless nom=='Logo'
  cause=causes[nom]
  w=([mots.size*z,cause.to_s.size].max*6+4+15)/16*16
  raise "Banner too wide: #{mots}" if w>320
  h=nom=='Logo' ? 22 : 7*z+4+(cause ? 9 : 0)
  raise 'Banner too tall' if h>28
  l=Array.new(h){Array.new(w,-1)}
  texte(l,(w-cause.size*6+1)/2,2,cause,1,NEIGE) if cause
  texte(l,(w-mots.size*6*z+z)/2,nom=='Logo' ? 0 : h-7*z-2,mots,z,c.flat_map{|v|[v]*z})
  t=Toile.new(w,h)
  h.times{|y|w.times{|x|next if l[y][x]<0;(-1..1).each{|j|(-1..1).each{|i|t.p(x+i,y+j,1) if (x+i).between?(0,w-1)}}}}
  h.times{|y|w.times{|x|t.p(x,y,l[y][x]) if l[y][x]>=0}}
  File.open("out/b_#{nom.downcase}.bin",'wb'){|f|t.export(f,true)}
  "Ban#{nom} dc.w #{(320-w)/32*16},#{w/16},#{h}\n    incbin \"out/b_#{nom.downcase}.bin\"\n"
end
File.write('out/bandeaux.i',sources.join)
File.write('out/muets.i',MUETS.map{|n|"Ban#{n} equ 0\n"}.join)
barre=Toile.new(320,12,1)
# Runes et niveau ; cœurs et flammes se dessinent en jeu.
texte(barre.l,160,3,'LV',1,12)
# Un casque doré pour les vies à gauche des trois cœurs.
[0x42,0x66,0x3c,0x3c,0x7e,0x24,0x18].each_with_index do |bits,y|
  8.times{|x|barre.p(192+x,3+y,y==4 ? 7 : 10) if bits[7-x]==1}
end
barre.disque(100,5,3,10);barre.disque(99,4,1,7)
# Boule de neige devant la jauge de l'avalanche.
barre.disque(245,5,4,14);barre.disque(244,4,2,15)
File.open('out/barre.bin','wb'){|f|barre.export(f)}
# Au bilan, deux lisières au bord de l'écran. Quatre touches gravées
# dans la bande du bas, sans panneau sur le décor ni sur le personnage.
entete=Toile.new(320,12,1)
entete.r(0,11,320,1,3)
[7,106,225,312].each do |x|
  [1,3,5,3,1].each_with_index{|l,y|entete.r(x-l/2,3+y,l,1,y<2 ? 7 : 10)}
end
texte(entete.l,196,2,'PTS',1,12)
texte(entete.l,292,2,'M',1,12)
File.open('out/entete.bin','wb'){|f|entete.export(f)}
def touche(t,x,mot,doree=false)
  w=mot.size*6+5
  c=doree ? 10 : 12
  t.r(x+1,3,w-2,12,c)
  t.r(x,4,w,10,c)
  t.r(x+1,3,w-2,1,doree ? 7 : 15)
  t.r(x+1,14,w-2,1,doree ? 9 : 8)
  texte(t.l,x+3,5,mot,1,1)
end
File.open('out/actions.bin','wb') do |f|
  [['NEW RUN','RETRY','MENU'],['RETRY','MENU','NEXT'],['CONTINUE','RESET','MENU']].each do |principal,gauche,droite|
    t=Toile.new(320,17,1)
    t.r(0,0,320,1,3)
    touche(t,6,'FIRE',true)
    texte(t.l,40,5,principal,1,15)
    [[92,gauche,-1],[177,droite,1]].each do |x,action,sens|
      touche(t,x,'  FIRE')
      [1,3,5,7].each_with_index{|l,i|t.r(x+5+sens*(2-i),8-l/2,1,l,1)}
      t.r(x+10,8,5,1,1)
      t.r(x+12,6,1,5,1)
      texte(t.l,x+46,5,action,1,15)
    end
    touche(t,259,'UP')
    texte(t.l,281,5,'STATS',1,15)
    t.export(f)
  end
end
etoile=Toile.new(16,9)
[1,1,3,5,9,5,3,1,1].each_with_index do |n,y|
  n.times{|i|etoile.p(10-n/2+i,y,(y-4).abs<2 && (i-n/2).abs<2 ? 15 : 10)}
end
File.open('out/etoile.bin','wb'){|f|etoile.export(f,true)}
File.binwrite('out/chiffres.bin',10.times.flat_map{|i|FONT.fetch(i.to_s).map{|v|v<<2}+[0]}.pack('C*'))

# Vie : zéro à six demi-cœurs, trois cœurs de sept pixels sur deux mots.
COEUR=[0b0110110,0b1111111,0b1111111,0b1111111,0b0111110,0b0011100,0b0001000]
File.binwrite('out/coeurs.bin',7.times.flat_map{|vie|COEUR.map{|l|
  3.times.sum{|i|r=vie-2*i;v=r>=2 ? l : r==1 ? l&0b1111000 : 0;v<<(32-9-i*9)}}}.pack('N*'))
# Charges : zéro à trois flammes, dans deux mots elles aussi.
FLAMME=[0b0001000,0b0011000,0b0011010,0b0111110,0b1111110,0b1101110,0b0111100]
File.binwrite('out/flammes.bin',4.times.flat_map{|n|FLAMME.map{|l|n.times.sum{|i|l<<(32-9-i*9)}}}.pack('N*'))
