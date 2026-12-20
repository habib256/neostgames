# Capacité des embuscades, parade haute/basse, flèches et riposte.
# Le banc fixe seulement la patrouille initiale. Tout le reste se joue
# à la manette par le même chemin que le premier disque.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

CHAMPS=%i[Bilan HorlogeJeu X Sens Action Hauteur HauteurEcu Coeurs Protection RepitParade
  FenetreEcu DureeBond Rebond TeinteChoc TirsArcher SensFleche FlecheX FlecheY
  ChuteFleche PV Mode T Style A PV2 Mode2 T2 Style2 A2 PV3 Mode3 T3 Style3 A3
  PV4 Mode4 T4 A4 P4 Dir4].freeze
PARADES={18=>128,31=>132,39=>128,78=>129,84=>128,98=>129,111=>134,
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
  raise 'More than two windups' unless a.map{|r|menaces(r)}.max==2
  chocs=a.each_index.select{|i|i>0 && a[i][:RepitParade]==12 && a[i-1][:RepitParade]!=12}
  raise "Impact spacing #{chocs}" unless chocs.size>=4 && chocs.each_cons(2).all?{|u,v|v-u>=12}
  raise 'Incomplete bow cycle' unless (0..11).all?{|p|a.any?{|r|r[:P4]==p}}
  raise 'Incomplete walk' unless (12..19).all?{|p|a.any?{|r|r[:P4]==p}}
  # Retourner la garde et la riposte, puis absorber les gestes pendant le gel.
  b=s.parcours(139,PARADES,CHAMPS)
  raise 'Lost health despite parries' unless b.all?{|r|r[:Coeurs]==8}
  raise 'Missing perfect arrow block' unless b.any?{|r|r[:ChuteFleche]>0 && r[:DureeBond]>0}
  raise 'Missing high block' unless b.any?{|r|r[:Mode]==6 && r[:HauteurEcu]==1 && r[:Sens]==1}
  raise 'Missing low block' unless b.any?{|r|r[:Mode2]==6 && r[:HauteurEcu]==65535 && r[:Sens]==65535}
  raise 'Wrong counter direction' unless b.last[:PV2]<4 && b.last[:PV]==5
  [chocs.size,chocs.each_cons(2).map{|u,v|v-u}.min]
end

def arc(s,gauche)
  # À gauche déplacer d'abord Bram d'un pas pour présenter le bouclier
  # du bon côté, puis laisser le temps à la seconde entrée.
  garde=gauche ? {6=>4,11=>0,18=>128,31=>136,39=>128} : PARADES.select{|t,_|t<60}
  b=s.parcours(160,garde,CHAMPS)
  impact=b.index{|r|r[:ChuteFleche]>0}
  raise 'Arrow not caught by shield' unless impact && b.last[:Coeurs]==8
  chute=b.select{|r|r[:ChuteFleche]>0}.map{|r|r[:FlecheY]}
  raise 'Arrow did not fall off screen' unless chute.min<160 && chute.max>=200 && b.last[:SensFleche]==0
  raise 'Static shield triggered a leap' unless b.all?{|r|r[:DureeBond]==0 && r[:Rebond]==0}
  mauvais=s.parcours(125,garde.merge(68=>129),CHAMPS)
  raise 'High shield stopped a chest shot' unless mauvais.last[:Coeurs]==7
  a=s.parcours(125,{10=>2},CHAMPS)
  raise 'Crouch dodged arrow' unless a.last[:Coeurs]==7
  # La parade juste ne saute que sur décision du joueur.
  sens=gauche ? 4 : 8
  bond=garde.merge(impact-10=>129,impact-4=>128,impact+3=>sens,
                   impact+17=>128+sens,impact+24=>0)
  c=s.parcours(impact+62,bond,CHAMPS)
  raise 'Missing leap' unless c.any?{|r|r[:Rebond]!=0 && r[:Hauteur]>=12}
  raise 'Archer survived the hammer' unless c.last[:PV4]==0 && c.last[:Coeurs]==8
  raise 'Wrong archery equipment' if c.any?{|r|r[:PV4]>0 && r[:P4]>19}
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,'uk',4) do |s|
    n,minimum=embuscade(s)
    puts "#{machine}: four entries, #{n} impacts, #{minimum} ticks minimum, three precise blocks and counter OK"
  end
  [5,6].each do |banc|
    SondeValbrume.essai(machine,'uk',banc){|s|arc(s,banc==6)}
  end
  puts "#{machine}: left and right bow, vulnerable crouch, shield height, falling arrows and leap OK"
end
