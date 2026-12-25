# Gestes de référence partagés par les parcours de campagne et de défi.
# Deux pressions vers le bas choisissent Facile.
def choisit_facile
  {200=>2,210=>0,222=>2,232=>0}
end

# PRG de développement. Une ligne par vague, en VBL depuis le démarrage.
# F et B comptent les frappes simples et basses. Les autres durées sont
# en VBL. C/L = double appui droite/gauche, G = marche, J/K = saut
# vers la gauche/droite pour passer la flèche et atteindre l'archer.
def traverse_continent(machine='st',combat_roi:true)
  gestes=choisit_facile
  ste=machine=='ste'
  parcours=[
    %w[260F18 525C100],
    %w[630F18 895C100],
    %w[1000F18 1265C100],
    ste ? %w[1370F18 1635C115] : %w[1370F18 1635C87],
    ste ? %w[1750F18 2080C100] : %w[1722F23 2080C100],
    %w[2310F18 2575C60],
    %w[2645L144 2789F9 2973C80],
    %w[3053F6 3205C40 3245F3 3304C56],
    %w[3378F7 3480G24 3507F3 3549L94 3643F3 3728C84],
    %w[3812B9 4048C71 4119F3 4243C56],
    %w[4522F3 4574C56],
    %w[4650B7 4818C68 4886F3 4931C60],
    %w[4991B7 5159L86 5245F3 5290C92],
    %w[5382B9 5598C84 5682F3 5727C60],
    %w[5826F11 6006J32 6038L58 6096F3 6260C96],
    %w[6563F3 6615C60],
    %w[6675B7 6843L88 6931F3 6976C92],
    %w[7068B7 7236C78 7314F3 7359C60],
    %w[7458F11 7632J32 7664L58 7722F3 7767C92],
    %w[7878B7 8046K36 8082C44 8126F3]
  ]
  parcours.flatten.each do |geste|
    date,action,valeur=geste.split(/([FBCLGJK])/)
    t=date.to_i
    # Décalage d'une VBL sur STE à partir du pont, puis une seconde
    # au dernier archer de gauche. Les gestes gardent leur durée.
    t+=1 if ste && date.to_i>=4650
    t+=1 if ste && date.to_i>=7458
    n=valeur.to_i
    case action
    when 'F','B'
      pas,bouton=action=='F' ? [15,128] : [24,130]
      n.times{|i|gestes.merge!(t+i*pas=>bouton,t+i*pas+4=>0)}
    when 'C','L'
      direction=action=='C' ? 8 : 4
      gestes.merge!(t=>direction,t+4=>0,t+8=>direction,t+n=>0)
    else
      gestes.merge!(t=>{'G'=>4,'J'=>5,'K'=>9}.fetch(action),t+n=>0)
    end
  end
  gestes.merge!(duel(ste ? 8226 : 8224)) if combat_roi
  gestes.sort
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
