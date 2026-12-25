# Tronçons de piste. Un nœud tous les 16 pixels : dénivelé en 1/256 pixel vers
# le bas, puis objet (type en octet faible, hauteur en octet fort).
RUNE,ROCHER,ARBRE,ARBUSTE,MONTURE,_,RAFALE,FANION=*1..8
COFFRE,POUDRE,GLACE,PONT,CABLE=11,12,15,19,20
SOMMET,MUR,PALIER,BELIER,CORBEAU,YETI,LOUP,BLOC=21,22,23,24,25,26,27,28
BASE=5.4
def lisse(*l) = l.each_cons(2).flat_map{|(a,n),(b,_)|n.times.map{|i|a+(b-a)*(1-Math.cos(Math::PI*i/n))/2}}
def piste(profil,objets={})
  raise 'Object off track' unless objets.keys.all?{|k|k.between?(0,profil.size-1)}
  # Une corde de N travées doit finir dans son tronçon.
  objets.each{|k,(t,n)|raise 'Rope off track' if [PONT,CABLE,PALIER].include?(t) && (k+n>=profil.size || n>32)}
  # L'écran ne garde qu'un nœud sur trois : y caler l'arête la plus vive, et
  # finir sur un multiple de trois pour ne pas dérégler le tronçon suivant.
  arete=(1...profil.size).max_by{|i|(profil[i]-profil[i-1]).abs}
  avance=-arete%3
  profil=[BASE]*avance+profil
  profil+=[BASE]*(-profil.size%3)
  objets=objets.transform_keys{|k|k+avance}
  profil.each_with_index.map{|p,i|t,h=objets[i];[(p*256).round,(t||0)+(h||0)*256]}
end
# Une rune tous les trois nœuds. Un objet déjà posé garde sa place.
def arc(debut,n,bas,haut)
  m=(n-1)*2/3
  (0..m).to_h{|i|[debut+i*3,[RUNE,(bas+(haut-bas)*Math.sin(Math::PI*i/m)).round]]}
end
GARDE=->(_,objet,_){objet}
# Le tirage dépend du niveau.
PISTES=[
  # Pente douce, runes au sol.
  piste([BASE]*28,{2=>[ARBRE],12=>[POUDRE],20=>[ARBUSTE],24=>[ARBRE]}.merge(arc(6,6,14,14),&GARDE)),
  # Bosses régulières : bon terrain pour un premier saut.
  piste(3.times.flat_map{lisse([BASE,4],[8.5,4],[BASE,3],[0.5,3],[BASE,1])},{0=>[ARBUSTE],16=>[ARBRE],30=>[ARBUSTE]}.merge(arc(20,5,18,44),&GARDE)),
  # Grand schuss : une longue pente à dévaler ramassé, puis le tremplin.
  piste(lisse([BASE,4],[11,10],[13,16],[12,6],[3,5],[-4,4],[-5,1])+[16,24,22,16]+lisse([12,8],[BASE,2]),{1=>[RAFALE],5=>[ARBRE],42=>[FANION]}.merge(arc(10,12,14,14),&GARDE).merge(arc(45,5,60,70),&GARDE)),
  # Tremplin : la rampe remonte puis le sol se dérobe.
  piste(lisse([BASE,6],[7,4],[-5,5],[-6,1])+[22,30,26,18,12]+lisse([10,8],[BASE,1])+[BASE]*6,{1=>[RAFALE],9=>[FANION],33=>[POUDRE]}.merge(arc(15,6,40,62),&GARDE)),
  # Pont suspendu : le tablier plie sous Bram et le renvoie.
  piste([BASE]*6+lisse([14,4],[18,5],[4,5],[-7,7],[-4,3],[BASE,1])+[BASE]*6,{4=>[ARBUSTE],6=>[PONT,24],33=>[COFFRE]}.merge(arc(9,8,20,64),&GARDE)),
  # Raidillon dans la forêt.
  piste(lisse([BASE,6],[9.5,14],[9.5,8],[BASE,4]),{1=>[ARBRE],4=>[ARBUSTE],8=>[ARBRE],12=>[ARBRE],17=>[ARBUSTE],22=>[ARBRE],27=>[MONTURE]}),
  # Câble tendu au bout d'un tremplin, à prendre par le haut.
  piste(lisse([BASE,5],[1,4],[-3,2])+[12,11]+lisse([8,6],[4,8],[7,8],[BASE,2])+[BASE]*4,{2=>[ARBRE],13=>[CABLE,20],20=>[ARBUSTE],26=>[ARBRE]}.merge(arc(15,9,50,56),&GARDE)),
  # Toboggan : de longues vagues raides, on décolle à chaque crête.
  piste(lisse([BASE,4],[13,8],[5,5],[14,9],[5,5],[15,9],[BASE,5],[BASE,1]),{2=>[ARBRE],12=>[ARBUSTE],27=>[ARBRE],40=>[COFFRE]}.merge(arc(5,4,14,14),&GARDE).merge(arc(16,5,20,46),&GARDE).merge(arc(30,5,20,46),&GARDE)),
  # Rochers isolés.
  piste([BASE]*8+lisse([BASE,8],[7,8],[BASE,10],[BASE,1]),{8=>[ROCHER],15=>[RAFALE],22=>[ROCHER]}.merge(arc(4,5,20,50),&GARDE).merge(arc(19,4,24,50),&GARDE)),
  # Terrasses.
  piste(4.times.flat_map{[1.5]*4+[13,15,11]},{3=>[ARBUSTE],9=>[RUNE,30],10=>[RUNE,40],16=>[RUNE,30],17=>[RUNE,40],20=>[MONTURE],25=>[POUDRE]}),
  # Ravin : prendre la rampe avec de l'élan, ou remonter la pente d'en face.
  piste(lisse([BASE,8],[8,5],[-5,6],[-5,1])+[34,40,34,20,8,0,-8,-12,-12,-8]+lisse([0,6],[BASE,4]),{3=>[RAFALE],10=>[FANION]}.merge(arc(17,7,60,110),&GARDE)),
  # Champ de rochers et son coffre.
  piste(lisse([BASE,6],[7,20],[7,8],[BASE,2]),{7=>[ROCHER],17=>[ROCHER],28=>[ROCHER],32=>[COFFRE]}.merge(arc(10,4,22,48),&GARDE).merge(arc(20,4,22,48),&GARDE)),
  # Demi-lune : descendre, remonter, s'envoler.
  piste(lisse([BASE,4],[20,6],[14,4],[-9,9],[-10,2])+[26,30,26,20,15,12]+lisse([10,8],[BASE,4])+[BASE]*6,{1=>[RAFALE],22=>[FANION],35=>[MONTURE]}.merge(arc(26,8,56,96),&GARDE)),
  # Long pont, puis câble.
  piste([BASE]*4+lisse([20,5],[16,5],[3,8],[-6,9],[-3,4],[BASE,1])+[BASE]*6,{2=>[ARBRE],4=>[PONT,31],38=>[COFFRE]}.merge(arc(8,11,18,70),&GARDE)),
  # Grand tremplin.
  piste(lisse([BASE,6],[12,10],[12,4],[-8,8],[-9,1])+[30,38,38,30,24,18,14]+lisse([12,10],[BASE,4]),{2=>[ARBRE],19=>[FANION],41=>[MONTURE]}.merge(arc(24,8,60,100),&GARDE)),
  # Slalom de montures : sauter de l'une à l'autre.
  piste(lisse([BASE,6],[8,10],[6,10],[9,8],[BASE,4]),{4=>[MONTURE],14=>[ROCHER],18=>[MONTURE],26=>[POUDRE],32=>[MONTURE]}.merge(arc(8,3,16,30),&GARDE).merge(arc(21,5,20,44),&GARDE)),
  # Longue glisse : deux vagues douces, sans rien sur le chemin.
  piste(lisse([BASE,4],[8.5,10],[BASE,6],[8,8],[BASE,5]),{3=>[ARBRE],27=>[RAFALE]}.merge(arc(12,6,14,14),&GARDE)),
  # Faux plat après une courte descente, puis deux petits rouleaux.
  piste(lisse([BASE,5],[8,7],[0.2,10],[3,4],[7,4],[2,4],[BASE,1]),
    {1=>[ARBRE],12=>[POUDRE],28=>[ARBRE]}.merge(arc(7,12,14,14),&GARDE)),
  # Combe arrondie, longue remontée sans rupture.
  piste(lisse([BASE,7],[10,10],[4,6],[-1,6],[1,6],[BASE,1]),
    {5=>[RAFALE],24=>[FANION],32=>[COFFRE]}.merge(arc(6,10,14,40),&GARDE)),
  # Escalier de neige, trois relances successives.
  piste(3.times.flat_map{lisse([BASE,4],[10,4],[1,5],[BASE,1])},
    {0=>[ARBRE],36=>[POUDRE]}.merge(arc(4,14,14,24),&GARDE)),
  # Bosse d'appel douce, puis série de runes à attraper en planant.
  piste(lisse([BASE,6],[9,9],[-3,5],[12,8],[6,9],[BASE,1]),
    {2=>[ARBRE],13=>[FANION],33=>[ARBRE]}.merge(arc(15,9,26,74),&GARDE)),
]
# Tronçons réservés. Au centre, la couronne et le coffre partagent la
# même abscisse. Jamais de rune à franchir sur la ligne du coffre.
def bifurcation(x)
  {x-16=>[FANION],x-9=>[RUNE,52],x-5=>[RUNE,83],x=>[SOMMET],
   x+5=>[RUNE,83],x+9=>[RUNE,52]}
end
# Les murs se franchissent avec le bélier ou en sautant.
def approche(type)
  {4=>[ARBRE],26=>[type]}.merge(arc(8,9,14,14))
end
MURS={88=>[MUR],110=>[MUR]}
APPROCHE_BELIER=approche(BELIER).merge(bifurcation(62))
ECART_DUO=61
ATELIERS={
  Choix: piste([BASE]*51,bifurcation(29)),
  Initiation: piste([BASE]*120,APPROCHE_BELIER.merge(88=>[MUR])),
  DeuxMurs: piste([BASE]*135,APPROCHE_BELIER.merge(MURS)),
  DeuxSauts: piste([BASE]*180,bifurcation(55).merge(98=>[ROCHER],98+ECART_DUO=>[ROCHER],173=>[ARBRE])),
  Belier: piste([BASE]*150,APPROCHE_BELIER.merge(MURS).merge(132=>[MUR])),
  Corbeau: piste([BASE]*162,approche(CORBEAU).merge(bifurcation(68)).merge(arc(82,9,22,76)).merge(arc(112,12,24,100))),
  Yeti: piste([BASE]*150,approche(YETI).merge(bifurcation(62)).merge(90=>[BLOC],111=>[BLOC],132=>[BLOC])),
  Loup: piste([BASE]*156,approche(LOUP).merge(bifurcation(64)).merge(91=>[PALIER,28],96=>[RUNE,158],102=>[RUNE,148],109=>[COFFRE,150],116=>[RUNE,160])),
  # Deux câbles d'école sur neige régulière. Laisser au premier le
  # temps de sortir de l'anneau avant de préparer le suivant.
  Fil: piste([BASE]*112,{19=>[CABLE,32]}.merge(arc(19,14,30,42),&GARDE)),
  # Après un tremplin, le skieur peut encore être en l'air à la
  # fin du tronçon. Lui laisser une réception avant la balise de saut.
  Degagement: piste([BASE]*72,{8=>[ARBRE],57=>[ARBRE]}.merge(arc(31,8,14,14))),
  # Approche régulière et espace pour redescendre, sans coffre concurrent.
  Haie: piste([BASE]*63,{7=>[FANION],30=>[ARBUSTE]}),
  Saut: piste([BASE]*63,{7=>[FANION],30=>[ROCHER]})
}
PISTES.concat(ATELIERS.values)
# Huit familles techniques. Une piste répétée revient plus souvent.
NIVEAUX=[
  ['FIRST SNOW', [0,1,16,17,16,18,19,20]], # glisser, se baisser
  ['JUMPS',      [1,2,3,7,20,16,3,18]],  # sauter, tourner
  ['ROCKS',      [8,1,2,8,7,19,3,17]],  # premiers obstacles solides
  ['BEASTS',     [5,8,15,2,5,9,1,7]],  # montures
  ['ROPES',      [4,6,8,4,6,2,5,3]],   # ponts et câbles
  ['TERRACES',   [9,11,12,6,9,3,15,4]],
  ['RAVINES',    [10,12,14,11,10,13,5,7]],
  ['MASTER',     [13,14,10,11,6,15,12,9]]
]
# Cinquante niveaux, huit familles techniques. Les deux indices sont
# distincts pour ne jamais adresser une table de huit avec un rang sur 50.
DEBUTS=[1,2,5,10,16,24,33,43]
CAMPAGNE=50.times.map do |i|
  famille=DEBUTS.count{|seuil|seuil<=i+1}-1
  ecart=(36+150*((49-i)/49.0)**1.6).round
  front=650+11*i
  # Les rafales montent en douceur. Au niveau 50, même force maximale.
  rafale=(910*(1-((49-i)/49.0)**1.5)).round
  marge=288-i*4
  aide=[42-i/2,34].max
  # Les quatre premières pistes proposent 3, 4, 5 puis 6 sauts isolés.
  # Ensuite l'intervalle minimal passe de 12 à 2 s, même en schuss.
  if i<4
    intervalle=[28,21,16,13][i]*50
    premier=(15-i)*50
  else
    intervalle=100+(500*((49-i)/45.0)**2).round
    premier=100
  end
  [famille,ecart,front,rafale,marge,aide,intervalle,premier]
end
raise 'Invalid campaign' unless CAMPAGNE.transpose.first.uniq==(0...NIVEAUX.size).to_a &&
  CAMPAGNE.each_cons(2).all?{|a,b|b[0]>=a[0] && b[1]<=a[1] && b[2]>a[2] && b[3]>a[3] && b[4]<a[4] &&
    b[5]<=a[5] && b[6]<=a[6] && b[7]<=a[7]}
# Au début d'une famille, garder quelques tronçons plus faciles de la
# précédente. Les remplacer peu à peu, sans toucher au tronçon vedette.
TIRAGES=CAMPAGNE.each_with_index.map do |(famille,*),i|
  pistes=NIVEAUX[famille].last.dup
  if i==1
    pistes=[1,2,16,17,20,16,19,18] # première pente de schuss
  elsif i==2
    pistes=[1,2,3,17,20,16,19,18]  # premier tremplin court
  elsif famille>=2
    debut=DEBUTS[famille]-1
    fin=(DEBUTS[famille+1] || CAMPAGNE.size+1)-2
    reprises=3*(fin-i)/(fin-debut)
    pistes[8-reprises,reprises]=NIVEAUX[famille-1].last.last(reprises)
  end
  pistes
end
# Au col : peu d'obstacles, des runes partout et des coffres.
# Une rune tous les trois nœuds, soit seize pixels à l'écran.
def vague(debut,n,bas,haut,tour) = (0...n).step(3).to_h{|i|[debut+i,[RUNE,(bas+(haut-bas)*(1-Math.cos(2*Math::PI*i/tour))/2).round]]}
GROTTES=[
  # Longue vague de runes, à suivre par petits sauts.
  piste([BASE]*6+lisse([BASE,6],[7,8],[BASE,10],[BASE,1])+[BASE]*8,{1=>[ARBRE],34=>[ARBUSTE],36=>[COFFRE]}.merge(vague(4,28,14,52,14),&GARDE)),
  # Tremplin et grande arche, un coffre à la réception.
  piste(lisse([BASE,5],[9,5],[-6,6],[-6,1])+[24,32,28,20,14]+lisse([11,8],[BASE,4])+[BASE]*12,{1=>[ARBUSTE],38=>[COFFRE]}.merge(vague(14,18,46,104,18),&GARDE)),
  # Pont sur le gouffre, runes au ras du tablier.
  piste([BASE]*5+lisse([16,4],[17,5],[4,5],[-7,7],[-4,3],[BASE,1])+[BASE]*7,{1=>[COFFRE],4=>[PONT,25],34=>[ARBRE]}.merge(vague(8,18,18,40,9),&GARDE)),
  # Terrasses : une grappe de runes à chaque marche.
  piste(4.times.flat_map{[1.5]*4+[13,15,11,BASE]},{0=>[ARBUSTE],26=>[ARBRE],31=>[COFFRE]}.merge(vague(4,6,16,46,6),&GARDE).merge(vague(12,6,16,46,6),&GARDE).merge(vague(19,6,16,46,6),&GARDE))
]
adresses=[]
flux=''.b
TOUTES=PISTES+GROTTES
TOUTES.each{|p|adresses << flux.size;flux << [p.size].pack('n') << p.flatten.pack('s>*')}
File.binwrite('out/pistes.bin',(adresses.map{|a|a+TOUTES.size*2}.pack('n*')+flux))

# Un seul masque de 16 pixels par ligne de pente sert à la surface
# et aux trois ombres.
PENTE_MAX=63
bords=''.b
table=(-PENTE_MAX..PENTE_MAX).map do |d|
  a=bords.size
  bas=[0,d].min
  d.abs.times do |k|
    m=16.times.reduce(0){|v,x|v*2+(d*(x+0.5)/16<=bas+k+0.5 ? 1 : 0)}
    bords << [m].pack('n')
  end
  a
end
File.binwrite('out/bords.bin',table.map{|a|a+table.size*2}.pack('n*')+bords)
# Normale divisée par sa norme au carré, pente en 1/64.
File.binwrite('out/normales.bin',(-256..255).flat_map{|i|s=i/64.0;[s/(1+s*s),1/(1+s*s)].map{|v|(v*32767).round}}.pack('s>*'))
# Arc tangente du premier octant, 64 pas pour 45 degrés, tour en 256.
File.binwrite('out/arcs.bin',(0..64).map{|i|(Math.atan(i/64.0)*128/Math::PI).round}.pack('C*')+"\0")
require_relative 'encres'
require_relative 'paysages'
raise 'Missing landscape route' unless ITINERAIRES.size==CAMPAGNE.size
File.binwrite('out/lumieres.bin',4.times.flat_map{|p|lumieres(p)}.pack('n*'))
raise "Unknown track" unless TIRAGES.all?{|l|l.size==8 && l.uniq.size>2 && l.all?{|i|i<PISTES.size}}
File.open('out/pistes.i','w') do |f|
  f.puts "NbPistes equ #{PISTES.size}", "NbGrottes equ #{GROTTES.size}"
  f.puts "NbLumieres equ #{NB_LUMIERES}", "PasLumiere equ #{PAS_LUMIERE}"
  ATELIERS.each_key.with_index{|k,i|f.puts "Piste#{k} equ #{PISTES.size-ATELIERS.size+i}"}
  f.puts "NbNiveaux equ #{CAMPAGNE.size}", "EcartDuo equ #{ECART_DUO}"
end
puts "Tracks: #{PISTES.size} segments, #{PISTES.sum(&:size)} nodes, #{CAMPAGNE.size} levels"
File.open('out/tirages.i','w') do |f|
  f.puts 'Tirages',TIRAGES.map{|l|"    dc.b #{l.join(',')}"}
  f.puts 'Campagne',CAMPAGNE.map{|r|"    dc.w #{r.join(',')}"}
  f.puts 'HeuresDepart',"    dc.b #{CAMPAGNE.each_index.map{|i|heure_vue(i,0)}.join(',')}",'    even'
end

# École de glisse. Les 29 premiers nœuds sont communs à tous les départs.
# Chaque parcours se termine avant le premier col, sans tirage de bêtes.
EXERCICES=[
  [1,:SALTOS,2,[16,16,16,16,16], 'LAND 2 FLIPS',
   'HOLD FIRE THROUGH A JUMP', 'RELEASE AND JUMP AGAIN'],
  [1,:COFFRES,2,[:Choix,:Choix,:Choix], 'OPEN 2 CHESTS',
   'TAKE THE LOW LINE', 'HOLD DOWN UNDER THE CROWN'],
  [3,:SAUTS,2,[:DeuxSauts], 'JUMP OVER BOTH ROCKS',
   'TAP FIRE WHEN JUMP APPEARS', 'LAND BEFORE THE NEXT ROCK'],
  [5,:CORDES,1,[:Fil,:Fil], 'RIDE A CABLE',
   'TAP FIRE WHEN JUMP APPEARS', 'TWO CHANCES TO RIDE THE WIRE'],
  [4,:SOMMETS,1,[:Corbeau], 'FLY THROUGH THE CROWN',
   'STAY LOW TO CATCH THE RAVEN', 'HOLD FIRE BRIEFLY THEN GLIDE'],
  [4,:CORDES,1,[:Loup], 'RIDE THE HIGH PLATFORM',
   'WAIT FOR JUMP ON THE WOLF', 'JUMP THEN TAP FIRE IN AIR'],
  [1,:LIENS,1,[16,16,16,16,16], 'LINK TWO TRICKS IN ONE JUMP',
   'IN AIR HOLD UP UNTIL GOLD', 'THEN HOLD DOWN UNTIL GOLD'],
  [3,:FRACAS,2,[:DeuxSauts], 'POLAR BEAR - BREAK 2 ROCKS',
   'STAY ON THE SNOW', 'RIDE THROUGH BOTH MARKERS'],
  [1,:TRIPLE,1,[16,16,16,16,16], 'SNOW HARE - TRIPLE HOP',
   'TAP FIRE TO JUMP', 'TAP TWICE MORE IN THE AIR'],
  [1,:AILE,1,[16,16,16,16,16], 'FROST DRAGON - FLY HIGH',
   'HOLD FIRE ABOVE THE PINES', 'GLIDE OR HOLD DOWN TO DIVE']
]
File.open('out/ecole.i','w') do |f|
  f.puts "NbExercices equ #{EXERCICES.size}", "Exercices"
  EXERCICES.each do |niveau,compteur,but,piste,*lignes|
    segments=piste.map{|s|s.is_a?(Symbol) ? PISTES.size-ATELIERS.size+ATELIERS.keys.index(s) : s}
    raise 'Invalid practice track' if segments.size>6 || segments.any?{|i|PISTES.fetch(i).any?{|_,t|t%256==MONTURE}}
    raise 'Missing cable' if piste.include?(:Fil) && ATELIERS[:Fil].none?{|_,t|t%256==CABLE}
    raise 'Invalid practice goal' unless but.between?(1,9) && lignes.size==3 && lignes.all?{|s|s.size<=28}
    f.puts "    dc.w C_#{compteur}*2,#{but},#{niveau}",
           "    dc.b #{segments.fill(16,segments.size...6).join(',')}"
    lignes.each{|s|f.puts "    dc.b '#{s.center(28)}'"}
  end
  f.puts 'TailleExercice equ (*-Exercices)/NbExercices'
  # Même famille et rotation des décors que le niveau de la campagne.
  f.puts "ModDepartLibre dc.b '   FREE SKI   LEVEL 00/#{CAMPAGNE.size}   '", 'NomsPistes'
  CAMPAGNE.each_with_index do |(famille,*),i|
    nom="#{PAYSAGES.fetch(ITINERAIRES[i].first)[1]} - #{NIVEAUX.fetch(famille).first}"
    f.puts "    dc.b '#{nom.center(28)}'"
  end
  f.puts 'NomsBalade'
  PAYSAGES.each do |_,nom,*|
    f.puts "    dc.b '#{nom.center(14)}LEVEL 00/#{CAMPAGNE.size}   '"
  end
end
