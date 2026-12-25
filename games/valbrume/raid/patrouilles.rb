# Capacité des embuscades, parade haute/basse, flèches et riposte.
# Le banc fixe seulement la patrouille initiale. Tout le reste se joue
# à la manette par le même chemin que le premier disque.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

CHAMPS=%i[Bilan HorlogeJeu X Sens Action Hauteur HauteurEcu Coeurs Protection RepitParade
  FenetreEcu DureeBond Rebond TeinteChoc TirsArcher SensFleche FlecheX FlecheY
  ChuteFleche PV Mode T Style A PV2 Mode2 T2 Style2 A2 PV3 Mode3 T3 Style3 A3
  PV4 Mode4 T4 A4 P4 Dir4 Points].freeze
# Une seule hauteur placée au dernier instant par levée : la seconde
# parade précise vient de la levée de l'écu, pas d'un Haut tapoté.
PARADES={18=>128,31=>132,39=>128,78=>0,82=>128,85=>136,90=>128,98=>129,111=>134,
         119=>0,124=>132,129=>0}.freeze

def menaces(r)
  armes=['','2','3'].count do |k|
    r[:"Mode#{k}"]==1 && r[:"T#{k}"]<[16,24,34,12].fetch(r[:"Style#{k}"])
  end
  arme=r[:Mode4]==0 && r[:PV4]!=0 && r[:T4].between?(1,35)
  armes+(arme || (r[:SensFleche]!=0 && r[:ChuteFleche]==0) ? 1 : 0)
end

def embuscade(s)
  a=s.parcours(510,{},CHAMPS)
  raise 'Missing opponents' unless a.first.values_at(:PV,:PV2,:PV3,:PV4)==[5,4,2,1]
  %w[1 2 3 4].each do |i|
    k=i=='1' ? '' : i
    x=:"A#{k}"
    raise 'Spawn inside arena' if a.first[x].between?(1,319)
    entrees=a.take_while{|r|r[:"Mode#{k}"]==5}
    raise 'No entry animation' if entrees.size<10
    # L'horloge avance avant la mise à jour des positions. Une sonde
    # peut donc observer le premier des deux tops en cours de calcul.
    entrees.each_cons(2) do |u,v|
      ecart=((v[x]-u[x]+32768)%65536-32768).abs
      pas=v[:HorlogeJeu]-u[:HorlogeJeu]
      raise "Enemy #{i} entry step #{ecart} in #{pas} ticks" unless ecart<=5*(pas+1) && ecart%5==0
    end
    raise "Enemy #{k} spawned mid-screen" if a.fetch(entrees.size)[x].between?(93,227)
  end
  # Un candidat s'arme puis se voit refuser la place dans le même top.
  # La sonde peut saisir cet instant : exiger deux lectures consécutives.
  raise 'More than two windups' unless a.each_cons(2).map{|u,v|[menaces(u),menaces(v)].min}.max==2
  chocs=a.each_index.select{|i|i>0 && a[i][:RepitParade]==12 && a[i-1][:RepitParade]!=12}
  raise "Impact spacing #{chocs}" unless chocs.size>=4 && chocs.each_cons(2).all?{|u,v|v-u>=12}
  raise 'Incomplete bow cycle' unless (0..11).all?{|p|a.any?{|r|r[:P4]==p}}
  raise 'Incomplete walk' unless (12..19).all?{|p|a.any?{|r|r[:P4]==p}}
  # Retourner la garde et la riposte, puis absorber les gestes pendant le gel.
  b=s.parcours(139,PARADES,CHAMPS)
  raise 'Lost health despite parries' unless b.all?{|r|r[:Coeurs]==6}
  raise 'Missing perfect arrow block' unless b.any?{|r|r[:ChuteFleche]>0 && r[:DureeBond]>0}
  raise 'Missing high block' unless b.any?{|r|r[:Mode]==6 && r[:HauteurEcu]==1 && r[:Sens]==1}
  raise 'Missing low block' unless b.any?{|r|r[:Mode2]==6 && r[:HauteurEcu]==65535 && r[:Sens]==65535}
  raise 'Wrong counter direction' unless b.last[:PV2]<4 && b.last[:PV]==5
  [chocs.size,chocs.each_cons(2).map{|u,v|v-u}.min]
end

# Pendant que Bram saute vers la droite, la caméra compense exactement
# le recul du tireur. Son abscisse écran reste fixe pendant plusieurs pas.
def recul_arc(s)
  a=s.parcours(100,{40=>9,80=>8},CHAMPS+[:CameraX])
  recul=a[80..93]
  # La sonde peut lire l'abscisse au milieu du top : une lecture isolée
  # à un pixel près ne compte pas.
  raise 'Missing scrolling retreat' unless recul.map{|f|f[:A4]}.chunk(&:itself).all?{|x,n|x==226 || (n.size==1 && (x-226).abs==1)} &&
    recul.last[:CameraX]-recul.first[:CameraX]>=12
  phases=recul.map{|f|f[:P4]}.uniq
  raise "Frozen archer boots #{phases}" unless phases.size>=4 && phases.all?{|p|p.between?(12,19)}
  # Sur le Shifter, suivre le cuir clair au ras du sol. Le pied posé
  # traverse la ligne de droite à gauche avant que l'autre prenne appui.
  prefixe=File.join(s.dossier,'bottes')
  s.execute('--gemdos-ro','--frames',(s.origine+94).to_s,
            '--shot-from',(s.origine+80).to_s,'--shot-every','1',prefixe,
            '--joy-at',(s.origine+40).to_s,'09','--joy-at',(s.origine+80).to_s,'08')
  appuis=(80..94).map do |t|
    image=File.binread(format('%s%05d.ppm',prefixe,s.origine+t)).split("\n",4).last
    (210..241).select{|x|image[3*((38+181)*416+48+x),3]=="\x88\x44\x44".b}
  end
  raise "Sliding archer #{appuis}" unless appuis.chunk(&:itself).map(&:first)==
    [[228,229,230],[224,225,226],[222],[216,217,218]]
  puts "#{s.machine}: scrolling retreat and four visible archer foot positions OK"
end

def arc(s,gauche)
  recul_arc(s) unless gauche
  # À gauche déplacer d'abord Bram d'un pas pour présenter le bouclier
  # du bon côté, puis laisser le temps à la seconde entrée.
  garde=gauche ? {6=>4,11=>0,18=>128,31=>136,39=>128} : PARADES.select{|t,_|t<60}
  b=s.parcours(160,garde,CHAMPS)
  impact=b.index{|r|r[:ChuteFleche]>0}
  raise 'Arrow not caught by shield' unless impact && b.last[:Coeurs]==6
  # Le second tir de la clairière peut déjà traverser l’écran au top 160.
  premiere=b.take(impact+36)
  chute=premiere.select{|r|r[:ChuteFleche]>0}.map{|r|r[:FlecheY]}
  raise 'Arrow did not fall off screen' unless chute.min<160 && chute.max>=200 && premiere.last[:SensFleche]==0
  raise 'Static shield triggered a leap' unless b.all?{|r|r[:DureeBond]==0 && r[:Rebond]==0}
  mauvais=s.parcours(125,garde.merge(impact-20=>129),CHAMPS)
  # L'écu haut arrête aussi le trait, sans ouvrir le bond réservé à la hauteur exacte.
  raise 'High shield let a chest shot through' unless mauvais.last[:Coeurs]==6 && mauvais.all?{|r|r[:DureeBond]==0}
  a=s.parcours(125,{10=>2},CHAMPS)
  raise 'Crouch dodged arrow' unless a.last[:Coeurs]==5
  # Caler le saut sur le premier impact sans garde, quel que soit le côté.
  choc=a.index{|r|r[:Coeurs]<6}
  saut=s.parcours(125,{choc-14=>1,choc+10=>0},CHAMPS)
  raise 'Jump failed to clear arrow' unless saut.all?{|r|r[:Coeurs]==6 && r[:ChuteFleche]==0}
  raise 'Missing clean jump bonus' unless saut.last[:Points]==400
  sens_tir=gauche ? 1 : -1
  raise 'Arrow disappeared under boots' unless saut.any?{|r|
    r[:SensFleche]!=0 && r[:Hauteur]>=26 && (r[:FlecheX]-r[:X]).abs<=2}
  raise 'Arrow did not pass behind Bram' unless saut.any?{|r|
    r[:SensFleche]!=0 && (r[:FlecheX]-r[:X])*sens_tir>32}
  tard=s.parcours(125,{choc-4=>1},CHAMPS)
  raise 'Late takeoff dodged arrow' unless tard.last[:Coeurs]==5
  # La parade juste ne saute que sur décision du joueur.
  sens=gauche ? 4 : 8
  bond=garde.merge(impact-24=>129,impact-4=>128,impact+3=>sens,
                   impact+17=>128+sens,impact+24=>0)
  c=s.parcours(impact+62,bond,CHAMPS)
  raise 'Missing leap' unless c.any?{|r|r[:Rebond]!=0 && r[:Hauteur]>=12}
  raise 'Archer survived the hammer' unless c.last[:PV4]==0 && c.last[:Coeurs]==6
  raise 'Wrong archery equipment' if c.any?{|r|r[:PV4]>0 && r[:P4]>19}
  # Une impulsion dès le début du saut doit être retenue jusqu'à portée.
  tot=garde.merge(impact-24=>129,impact-4=>128,impact+3=>sens,
                  impact+8=>128+sens,impact+14=>0)
  d=s.parcours(impact+62,tot,CHAMPS+%i[PrimesVague])
  raise 'Lost early hammer' unless d.last.values_at(:PV4,:Coeurs,:PrimesVague)==[0,6,8]
  raise 'Different leap scores' unless d.last[:Points]==c.last[:Points]
  # Une seule VBL bouton levé. Si la manette livre les deux événements
  # ensemble, la riposte doit quand même décoller avant la frappe.
  bref=garde.merge(impact-24=>129,impact-4=>128,impact+3=>sens,
                   impact+4=>128+sens,impact+8=>0)
  e=s.parcours(impact+62,bref,CHAMPS+%i[PrimesVague])
  raise 'Lost one-tick release' unless e.last.values_at(:PV4,:Coeurs,:PrimesVague,:Points)==[0,6,8,c.last[:Points]]
end

def veteran(s)
  champs=%i[PV Mode P Ruban Points Coeurs TeinteChoc PrimesVague]
  deux={72=>128,76=>0,87=>128,91=>0}
  face=s.parcours(137,deux.merge(102=>128,106=>0),champs)
  raise 'Missing veteran shield' unless face.any?{|r|r.values_at(:Mode,:P,:Ruban)==[7,32,11]}
  raise 'No shield spark' unless face.any?{|r|r[:Mode]==1 && r[:TeinteChoc]==6}
  raise 'Shield failed' unless face.last.values_at(:PV,:Points,:Coeurs,:PrimesVague)==[3,200,6,0]
  bas=s.parcours(137,deux.merge(102=>130,106=>0),champs)
  raise 'Shield break failed' unless bas.last.values_at(:PV,:Points,:Ruban,:PrimesVague)==[0,1150,10,1]
  attente=s.parcours(165,deux,champs)
  raise 'Endless guard' unless attente[120][:Mode]==7 && attente.last[:Mode]!=7
  puts "#{s.machine}: veteran blocks repeated blows, yields to a low kick and lowers shield OK"
end

def tonnerre(s)
  champs=%i[Vague Mana FoudrePrete FoudreVague Foudre Coeurs PV Reprises Panneau]
  sort={28=>2,37=>132,44=>0,165=>8,170=>0,177=>8,249=>0,258=>8,295=>0}
  coups={}
  7.times{|i|coups[350+15*i]=128;coups[354+15*i]=0}
  a=s.parcours(445,sort.merge(coups),champs)
  raise 'Lightning not armed' unless a[110].values_at(:Vague,:FoudrePrete)==[1,1]
  raise 'Missing stored lightning' unless a[320].values_at(:Vague,:FoudrePrete,:FoudreVague)==[2,1,1]
  frappe=a.index{|r|r[:Vague]==2 && r[:Foudre]>0}
  raise 'Lightning attack missing' unless frappe && a[frappe][:PV]==0
  raise 'Lightning used twice' unless a.drop(frappe).all?{|r|r[:FoudrePrete]==0}
  b=s.parcours(1300,sort,champs)
  raise 'Lightning lost on retry' unless b.any?{|r|r.values_at(:Vague,:Reprises,:Coeurs,:FoudrePrete,:Mana)==[2,2,6,1,0]}
  puts "#{s.machine}: three hammers, stored lightning, next melee attack and retry OK"
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,'uk',15) do |s|
    a=s.parcours(140,{1=>129,7=>0,39=>128,98=>0},%i[Mode PV PV2 Charge])
    vol=a.select{|r|[9,10].include?(r[:Mode])}
    raise 'Uppercut failed to launch' unless vol.first&.values_at(:Mode,:PV2)==[9,3]
    raise 'Expected one airborne collision' unless vol.map{|r|r.values_at(:Mode,:PV2)}.uniq==[[9,3],[10,2]]
    raise 'Cannot charge during flight' unless vol.last[:Charge]>0
    raise 'Missing landing' unless a.any?{|r|r[:Mode]==6 && r[:PV]>0}
    raise 'Charged follow-up missed' unless a.any?{|r|r.values_at(:PV,:PV2)==[0,2]}
    b=s.parcours(85,{1=>129,7=>0,30=>128,35=>0},%i[Mode PV PV2 Carambolages Points])
    raise 'Air follow-up missed' unless b.any?{|r|r.values_at(:Mode,:PV,:PV2,:Points)==[14,0,2,1450]}
    raise 'Wrong collision count or score' unless b.last.values_at(:Mode,:PV2,:Carambolages,:Points)==[0,1,2,1950]
    puts "#{machine}: uppercut, collision, neutral volley and charged follow-up OK"
  end
  [[43,1,136,132],[44,-1,132,136]].each do |banc,sens,feu,arriere|
    SondeValbrume.essai(machine,'uk',banc) do |s|
      champs=%i[Mode PV PV2 PV4 Carambolages Points CoupArene SensFleche A X Sens Action]
      a=s.parcours(90,{1=>129,7=>0,30=>feu,35=>0},champs)
      raise 'Missing airborne KO' unless a.any?{|r|r.values_at(:Mode,:PV,:Points)==[9,0,450]}
      vol=a.select{|r|r[:Mode]==14}
      raise 'Wrong volley or KO score' unless vol.first&.values_at(:Sens,:CoupArene,:Points)==[sens&0xffff,15,850]
      raise 'Volley crossed Bram' unless vol.all?{|r|(r[:A]-r[:X])*sens>0} &&
        (vol.last[:A]-vol.first[:A])*sens>0
      attendu=sens<0 ? [3,0,1,1600] : [2,1,1,1350]
      raise 'Wrong volley target or score' unless a.last.values_at(:PV2,:PV4,:Carambolages,:Points)==attendu
      raise 'Wrong arrow outcome' unless a.any?{|r|r[:SensFleche]!=0}==(sens>0)
      # L'ancienne visée permettait de renvoyer le corps à travers Bram.
      garde=s.parcours(60,{1=>129,7=>0,30=>arriere,35=>0},champs)
      raise 'Back + Fire hijacked by volley' unless garde.any?{|r|r[:Action]==6} &&
        garde.none?{|r|r[:Mode]==14} && garde.last[:Points]==450
    end
  end
  puts "#{machine}: volleys follow the hammer both ways, rear guard and archer interruption OK"
  SondeValbrume.essai(machine,'uk',4) do |s|
    n,minimum=embuscade(s)
    puts "#{machine}: four entries, #{n} impacts, #{minimum} ticks minimum, three precise blocks and counter OK"
  end
  [5,6].each do |banc|
    SondeValbrume.essai(machine,'uk',banc){|s|arc(s,banc==6)}
  end
  puts "#{machine}: left and right bow, jump timing, vulnerable crouch, shield height, falling arrows and leap OK"
  SondeValbrume.essai(machine,'uk',7){|s|veteran(s)}
  [1,2].each do |rang|
    SondeValbrume.essai(machine,'uk',15+rang) do |s|
      a=s.parcours(145,{28=>2,37=>132,44=>0},%i[ForceSort Mana Tempete FoudrePrete FinSort])
      raise "Wrong spell #{rang}" unless a.any?{|f|f[:Tempete]>=24 && f[:FinSort]==44+8*rang} &&
        a.last.values_at(:ForceSort,:Mana,:Tempete,:FoudrePrete)==[rang,0,0,0]
    end
  end
  SondeValbrume.essai(machine,'uk',8){|s|tonnerre(s)}
end
