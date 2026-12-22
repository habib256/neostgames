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
  gestes[2635]=0
  # Du premier archer au roi. Rejoindre chaque tireur de son côté
  # avant la série, puis repartir au double appui vers la droite.
  # Chaque ligne donne les gestes d'une vague en VBL depuis le démarrage.
  # F = nombre de frappes, G/D = durée de marche, C = durée de course.
  parcours=[
    %w[2665G72 2737D12 2752F3 2794G144 2941F2 2973C88],
    %w[3084F4 3141D18 3162F1 3174D90 3267F2 3304C56],
    %w[3378F7 3480G24 3507F3 3549G144 3696F2 3728C88],
    %w[3839F1 3851D18 3872F13 4064D114 4181F2 4243C56],
    %w[4522F3 4574C56],
    %w[4650G24 4677F4 4734D18 4755F3 4797D78 4878F2 4915C56],
    %w[4994F4 5051D18 5072F4 5129G156 5288F2 5325C88],
    %w[5431F10 5578G12 5593F3 5635D144 5782F2 5814C56],
    %w[5893F1 5905D12 5920F12 6097G6 6106F2 6133G12 6148F2 6175G6 6184F2 6211G12 6226F2 6253G138 6394F2 6456C88],
    %w[6762F3 6814C56],
    %w[6890G24 6917F8 7034G144 7181F2 7213C88],
    %w[7324F4 7381G18 7402F5 7474D72 7549F2 7586C56],
    %w[7660F12 7837G150 7990F2 8022C88],
    %w[8133F1 8145D18 8166F15 8388D12 8403F2 8430D138 8571F2]
  ]
  # Sur STE, engager la dernière course une VBL plus tôt.
  avance=machine=='ste' ? 1 : 0
  parcours.flatten.each do |geste|
    date,action,valeur=geste.split(/([FGDC])/)
    t=date.to_i
    t-=avance if t>=8022
    n=valeur.to_i
    case action
    when 'F'
      n.times{|i|gestes.merge!(t+i*15=>128,t+i*15+4=>0)}
    when 'C'
      gestes.merge!(t=>8,t+4=>0,t+8=>8,t+n=>0)
    else
      gestes.merge!(t=>(action=='G' ? 4 : 8),t+n=>0)
    end
  end
  gestes.merge!(duel(8624-avance)).sort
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
