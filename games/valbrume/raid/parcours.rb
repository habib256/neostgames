# Gestes de référence partagés par les parcours de campagne et de défi.
# Deux pressions vers le bas choisissent Facile.
def choisit_facile
  {200=>2,210=>0,222=>2,232=>0}
end

# PRG de développement, sans le menu du premier disque. L'ancien trajet
# répétait les mêmes coups de face et laissait les archers hors de portée.
# Échelonner les entrées au joystick puis rejoindre le roi au corps à corps.
def traverse_continent(machine='st')
  gestes=choisit_facile
  6.times do |i|
    t=260+i*370+(i/5)*200
    n=i==4 ? 23 : 18
    n.times{|j|gestes.merge!(t+j*15=>128,t+j*15+4=>0)}
    t+=n*15-5
    gestes.merge!(t=>8,t+4=>0,t+8=>8,t+100=>0)
  end
  gestes.delete_if{|t,_|t>2635}
  # Chaque séquence dure 86 tops. Les dates sont relatives au premier
  # geste de la séquence, en comptant les temps d'armé et de récupération.
  motifs={
    marche: {2=>8,6=>0,10=>8,85=>0},
    avance: {2=>8,6=>0,10=>8,69=>0,74=>128,78=>0},
    attente: {1=>0},
    charge: {2=>4,8=>0,10=>128,18=>132,61=>0,76=>128,80=>0},
    boule: {2=>4,13=>0,16=>128,22=>132,37=>0,58=>128,62=>0,74=>128,78=>0},
    fente: {2=>136,6=>0,21=>128,25=>0,44=>128,52=>136,69=>0},
    tir: {3=>128,11=>136,33=>0,55=>128,60=>0,72=>128,78=>0},
    retour: {3=>128,11=>132,33=>0,55=>128,60=>0,72=>128,78=>0}
  }
  {serie:128,haut:129,bas:130,gauche:132,droite:136}.each do |nom,bouton|
    pas=[129,130].include?(bouton) ? 30 : 15
    motifs[nom]=(3..83).step(pas).flat_map{|t|[[t,bouton],[t+4,0]]}.to_h
  end
  {ouest:4,est:8}.each do |nom,d|
    motifs[nom]={2=>d,6=>0,10=>d,54=>0,56=>d+128,60=>0,71=>128,76=>0}
    motifs[d==4 ? :tir_g : :tir_d]={2=>d,9=>0,11=>128,16=>d+128,20=>0,
                                  48=>128,56=>d+128,63=>0,80=>128,84=>0}
  end
  suite=lambda do |t,actions|
    actions.each do |nom|
      motifs.fetch(nom).each{|debut,v|gestes[t+debut]=v}
      t+=86
    end
    t
  end
  t=suite.call(2635,%i[charge serie marche serie est est marche serie ouest ouest
                       marche tir est tir_d avance serie avance haut serie])
  # Sur STE le passage du deuxième pont tombe une trame plus tôt.
  # Partir dès la chute de la cible et ajuster deux assauts sur le pont.
  ste=machine=='ste'
  t-=19 if ste
  gestes.delete_if{|date,_|date>t}
  pont=ste ? %i[marche fente ouest ouest marche serie] : %i[marche fente ouest tir_g marche fente]
  t=suite.call(t,pont+%i[gauche est marche droite ouest retour tir_g marche
                         attente attente marche serie avance gauche serie ouest ouest marche])
  t=suite.call(t,[ste ? :bas : :droite]+%i[est serie marche bas serie boule
                                            marche haut haut est tir_d])
  gestes.merge!(duel(ste ? t : t+1)).sort
end

def gestes_iles
  gestes={248=>0x84,254=>0}
  frappe=lambda do |t,n,pas,bouton,duree=4,repos=0|
    n.times do |i|
      gestes[t+i*pas]=bouton
      gestes[t+i*pas+duree]=repos
    end
  end
  course=lambda do |t,duree,dir=8|
    gestes.merge!(t=>dir,t+4=>0,t+6=>dir,t+duree=>0)
  end
  frappe.call(422,3,35,0x82)
  course.call(530,95)
  frappe.call(650,1,0,0x81)
  frappe.call(694,2,31,0x82)
  course.call(785,54)
  frappe.call(840,1,0,0x80,15)
  course.call(893,91,4)
  frappe.call(985,4,31,0x82)
  course.call(1120,89)
  frappe.call(1214,11,15,0x80)
  frappe.call(1390,6,17,0x80)
  course.call(1530,60)
  frappe.call(1596,2,36,0x81)
  frappe.call(1744,1,0,0x80,20)
  course.call(1818,29)
  frappe.call(1847,18,15,0x88,4,8)
  gestes[2120]=0
  # Le nouveau chargement des Mines avance le premier combat de deux VBL.
  gestes.map{|t,v|[t>300 ? t-2 : t,v]}.sort
end

# Accès direct par Gauche + Feu. Les cinq formations des îles tournent
# d'un rang à chaque décor. Réutiliser les gestes du premier passage,
# en gardant les 200 tops de chaque conversation avant de reprendre.
def entrees
  actions=choisit_facile
  port=gestes_iles.map{|t,v|[t>300 ? t+19 : t,v]}
  port.each{|t,v|actions[t]=v if t<1835}
  course=lambda do |t,duree|
    actions.merge!(t=>8,t+4=>0,t+6=>8,t+duree=>0)
  end
  course.call(1835,60)
  # Début des cinq combats au port. Pour le kobold seul et la dernière
  # paire, la course dépend de la distance restant à parcourir.
  plages=[413..546,613..852,853..1217,1218..1601,1602..1834]
  reprises=[[2090,2330,2695,3079,3372],
            [3770,4135,4519,4804,5000],
            [5440,5824,6109,6305,6545]]
  reprises.each_with_index do |niveau,i|
    niveau.each_with_index do |t,j|
      formation=(i+1+j)%5
      plage=plages.fetch(formation)
      port.each do |n,v|
        next unless plage.cover?(n)
        instant=t+n-plage.begin
        actions[instant]=v if instant<6750
      end
      course.call(t+233,60) if formation==4
      course.call(t+130,100) if formation==0
    end
  end
  # Approcher le Gardien dès son apparition et viser le foyer ouvert.
  course.call(6754,29)
  18.times do |i|
    t=6783+15*i
    actions.merge!(t=>0x88,t+4=>8)
  end
  actions[7053]=0
  actions.sort
end

# Approche, contre juste avant la masse, armé, rupture et coup chargé
# à genoux. Même séquence en accès direct et dans la campagne.
def duel(t)
  {10=>8,57=>0,73=>2,80=>0,106=>128,134=>0,182=>128,220=>0,
   270=>128,300=>0,336=>2,342=>0,370=>128,408=>0}.transform_keys{|n|n+t}
end

# Les trois actes sans raccourci. Feu seul après chaque bilan.
def campagne
  gestes={}
  # La fente interrompt la dernière riposte dans les deux premières
  # arènes. Les cinq vagues du port passent désormais en cinq séries.
  # Avancer les départs de douze VBL pour le chargement des partitions.
  [[260,5,nil,nil,2668],[2885,5,4300,4325,5318]].each do |debut,tours,recul,tir,suite|
    tours.times do |n|
      t=debut+n*300
      dernier=n==tours-1
      (dernier ? 15 : 14).times do |i|
        gestes[t+i*15]=0x80
        gestes[t+i*15+4]=0
      end
      unless dernier
        gestes[t+205]=8
        gestes[t+209]=0
        # Le dernier combo retarde la reprise de quelques tops.
        intervalle=(n==3 ? 8 : debut==2885 && n==2 ? 7 : 6)
        gestes[t+205+intervalle]=8
        gestes[t+295]=0
      end
    end
    unless recul
      gestes.merge!(duel(1671))
      gestes[suite]=0x80
      gestes[suite+4]=0
      next
    end
    gestes[recul]=4
    gestes[recul+20]=0
    4.times do |i|
      t=tir+88*i
      gestes.merge!(t=>0x80,t+4=>0x88,t+8=>0x80,t+54=>0)
    end
    gestes[suite]=0x80
    gestes[suite+4]=0
  end
  gestes_iles.each{|t,v|gestes[t+5068]=v if t>300}
  # Le passage au quai et les deux traversées déplacent les entrées
  # du port puis du Kraken. La première série du port suit la scène d'Eira.
  gestes.sort.map do |t,b|
    t+=t<2885 ? 0 : t<4300 ? 318 : 1066
    attente=[540,840,1140,6740,6970,7340].count{|debut|t>=debut}*200
    # Les banques du large et des îles ont des temps de décompression distincts.
    attente+=2 if t.between?(1450,1675)
    attente-=10 if t>=5366
    attente+=19 if t>6500
    [t+attente,b]
  end
end
