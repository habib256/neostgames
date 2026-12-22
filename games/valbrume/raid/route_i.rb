# Entrées d'un parcours au joystick en difficulté normale. Tous les tops
# partent de l'installation de la VBL. Une ligne décrit la date, le
# manche, le nombre de pressions, leur durée et l'intervalle entre deux
# débuts de geste (15 tops par défaut).
require_relative 'generators/pistes'

module RouteValbrume
  BAS=2
  GAUCHE=4
  DROITE=8
  FEU=128
  HAUT_FEU=FEU|1
  BAS_FEU=FEU|BAS
  REVERS=FEU|GAUCHE
  DIRECT=FEU|DROITE

  def self.champs(approche)
    [
      [29,FEU,1,10], [89,FEU,7], [221,DROITE,1,approche], [268,BAS,1,15],
      [296,DROITE,1,38], [359,FEU,10], [596,DROITE,1,38],
      [652,FEU,18], [999,DROITE,1,34], [1039,BAS,1,14], [1055,FEU,18],
      [1402,DROITE,1,38], [1491,BAS,1,6], [1500,REVERS,1,6],
      [1564,FEU,10]
    ]
  end

  CHAMPS=champs(43).freeze

  def self.gestes(*etapes)
    touches={}
    etapes.each do |etape|
      etape.each do |t,v,n=1,duree=4,intervalle=15|
        n.times do |i|
          debut=t+i*intervalle
          touches[debut]=v
          touches[debut+duree]=0
        end
      end
    end
    touches.sort.to_h
  end

  # Du bois à la dernière patrouille des quais, GEMDOS.
  GEM=[
    # Bois
    [1811,GAUCHE,1,44], [1866,DROITE,1,38], [2120,DROITE], [2128,DROITE,1,54], [2183,FEU,7],
    [2478,DROITE,1,34], [2516,BAS,1,14], [2575,BAS,1,6], [2584,REVERS,1,6], [2665,FEU,10],
    [2918,DROITE,1,38], [2968,GAUCHE,1,6], [2979,GAUCHE,1,46], [3026,FEU,17], [3310,BAS,1,16],
    [3358,DROITE,1,38], [3447,BAS,1,6], [3456,REVERS,1,6], [3540,FEU,10],
    [3767,DROITE,1,38], [3865,BAS,1,6], [3874,REVERS,1,6], [3955,FEU,10],
    # Ponts
    [4222,DROITE,1,38], [4476,DROITE], [4484,DROITE,1,39], [4524,FEU,9],
    [4834,DROITE,1,38], [4873,BAS,1,14], [4890,FEU,18],
    [5237,DROITE,1,38], [5290,FEU,16],
    [5640,DROITE,1,38], [5690,FEU,6], [5788,BAS_FEU,2,5,26], [5845,FEU,8],
    [6044,DROITE,1,38], [6099,FEU,6], [6194,BAS_FEU,1,5], [6220,BAS_FEU,1,5], [6246,BAS_FEU,1,5], [6274,FEU,10], [6450,BAS,1,16],
    # Ville
    [6499,DROITE,1,38], [6760,FEU,2], [6806,BAS_FEU,1,6], [6836,FEU,10],
    [7117,DROITE,1,34], [7157,BAS,1,14], [7173,FEU,18],
    [7520,GAUCHE,1,58], [7579,BAS,1,13], [7593,DROITE,1,38], [7643,DROITE,1,34], [7680,FEU,16],
    [7997,GAUCHE,1,66], [8064,BAS,1,13], [8078,DROITE,1,38], [8236,BAS,1,6], [8245,DIRECT,1,6], [8326,FEU,8],
    [8482,DROITE,1,38], [8537,FEU,21],
    # Roi
    [8891,DROITE,1,35], [8929,DROITE,1,47], [8992,BAS,1,7], [9025,FEU,1,28], [9101,FEU,1,38], [9189,FEU,1,30], [9255,BAS,1,6], [9289,FEU,1,38], [9487,FEU,1,7],
    # Quais
    [9990,FEU,1,8], [10036,FEU,10],
    [10411,DROITE,1,38], [10467,FEU,18],
    [10814,DROITE,1,38], [10870,FEU,18],
    [11217,GAUCHE,1,25], [11243,BAS,1,14], [11258,DROITE,1,38], [11346,BAS,1,6], [11355,REVERS,1,6], [11439,BAS_FEU,4,5,26], [11546,FEU,9],
    [11758,DROITE,1,38], [11806,DROITE], [11814,DROITE,1,42], [11857,FEU,18],
  ].freeze

  # Du bois à la dernière patrouille des quais, lecteur A avec chargement de la banque du port.
  DISC=[
    # Bois
    [1811,GAUCHE,1,44], [1866,DROITE,1,38], [2120,DROITE], [2128,DROITE,1,54], [2183,FEU,7],
    [2477,DROITE,1,34], [2515,BAS,1,14], [2574,BAS,1,6], [2583,REVERS,1,6], [2664,FEU,10],
    [2917,DROITE,1,38], [2967,FEU,6], [3065,BAS_FEU,2,5,26], [3122,FEU,8],
    [3321,DROITE,1,38], [3363,BAS,1,16], [3410,BAS,1,6], [3419,REVERS,1,6], [3503,FEU,10],
    [3730,DROITE,1,38], [3778,FEU,7], [3923,BAS_FEU,2,6,26], [3978,FEU,9],
    # Ponts
    [4185,DROITE,1,38], [4439,DROITE], [4447,DROITE,1,39], [4487,FEU,9],
    [4797,DROITE,1,38], [4836,BAS,1,14], [4853,FEU,18],
    [5200,DROITE,1,38], [5258,FEU,16],
    [5603,DROITE,1,38], [5660,FEU,6], [5758,BAS_FEU,2,5,26], [5815,FEU,8],
    [6012,DROITE,1,38], [6066,FEU,6], [6161,BAS_FEU,1,5], [6187,BAS_FEU,1,5], [6213,BAS_FEU,1,5], [6241,FEU,10],
    # Ville
    [6597,DROITE,1,38], [6858,FEU,2], [6904,BAS_FEU,1,6], [6934,FEU,10],
    [7209,DROITE,1,38], [7254,GAUCHE], [7262,GAUCHE,1,67], [7329,REVERS,5], [7405,BAS_FEU,1,5], [7417,BAS,1,13], [7431,BAS_FEU,1,5], [7457,BAS_FEU,1,5], [7485,FEU,12],
    [7742,GAUCHE,1,62], [7815,DROITE,1,38], [7865,DROITE,1,34], [7902,FEU,16],
    [8327,GAUCHE,1,66], [8394,BAS,1,13], [8408,DROITE,1,38], [8566,BAS,1,6], [8575,DIRECT,1,6], [8656,FEU,8],
    [8912,DROITE,1,38], [8971,FEU,21],
    # Roi
    [9432,DROITE,1,35], [9470,DROITE,1,47], [9533,BAS,1,7], [9566,FEU,1,28], [9642,FEU,1,38], [9730,FEU,1,30], [9796,BAS,1,6], [9830,FEU,1,38], [10028,FEU,1,7],
    # Quais
    [11509,FEU,1,8], [11555,FEU,10],
    [11930,DROITE,1,38], [11970,BAS,1,14], [12019,BAS,1,6], [12028,DIRECT,1,6], [12113,BAS_FEU,3,5,26], [12193,FEU,12],
    [12450,DROITE,1,38], [12490,BAS,1,14], [12539,BAS,1,6], [12548,DIRECT,1,6], [12633,BAS_FEU,3,5,26], [12713,FEU,12],
    [12970,DROITE,1,34], [13005,BAS,1,14], [13058,BAS,1,6], [13067,REVERS,1,6], [13151,BAS_FEU,4,5,26], [13258,FEU,9],
    [13470,GAUCHE,1,151], [13632,DROITE,1,38], [13680,DROITE], [13688,DROITE,1,42], [13730,FEU,18],
  ].freeze

  # Pendant la marche vers la droite, anticiper de la largeur de la pose,
  # du temps d'armement ou de la course du tonneau. Le premier trajet de
  # chaque quartier laisse le dialogue se terminer sans appuyer sur Feu.
  SAUTS={'t'=>[76,14], 'f'=>[39,18], 'g'=>[39,18], 'l'=>[39,-11]}.freeze
  def self.marche(t,i)
    g={t=>DROITE}
    if i%5==0
      g[t+42]=0
      g[t+296]=DROITE
      t+=298
    else
      t+=34
    end
    piste=Pistes::PASSAGES.fetch(i).first.split
    return g.merge(t+5=>0) if piste.empty?
    piste.each do |obstacle|
      t+=16*obstacle[1..].to_i
      case obstacle[0]
      when 'o'
        t-=15
      when 'm'
        g[t-31]=FEU
        g[t-26]=DROITE
        t-=4
      when 's'
        # Se figer hors de la verticale pendant la chute du glaçon.
        g[t-34]=0
        g[t-18]=DROITE
        t-=4
      when 'c'
        g[t-34]=DROITE|BAS
        g[t+24]=DROITE
        t+=14
      when 't','f','g','l'
        avance,retard=SAUTS.fetch(obstacle[0])
        t-=avance
        g[t]=DROITE|1
        g[t+(obstacle[0]=='t' ? 18 : 13)]=DROITE
        t+=retard
        # Le deuxième et le troisième fût entrent depuis le bord après le saut.
        t+=4 if i==3 && obstacle[0]=='t'
      else
        raise "Unknown obstacle #{obstacle}"
      end
    end
    g[[t+(piste.last[0]=='l' ? 42 : 10),g.keys.max+3].max]=0
    g
  end

  # Tops de départ GEMDOS et disquette. Coups relatifs à la fin de la
  # marche. La quatrième colonne remplace la troisième sur disquette.
  PATROUILLES=[
    # Marché
    [12204, 14078, [[23,FEU,12]]],
    [13272, 15146, [[22,FEU,6], [116,DROITE,1,65], [181,FEU,5]]],
    [14227, 16101, [[43,BAS,1,6], [52,REVERS,1,5], [134,BAS_FEU,2,5,27]]],
    [15033, 16907, [[39,BAS_FEU,2,5,26], [91,FEU,9]]],
    [16002, 17876, [[112,BAS,1,6], [121,DIRECT,1,5], [203,BAS_FEU,1,5]]],
    # Chantier
    [16977, 18851, [[7,FEU,9]]],
    [18076, 19950, [[4,FEU,10], [163,GAUCHE,1,41], [204,FEU,2], [238,GAUCHE,1,134], [372,FEU,3,5]]],
    [19241, 21115, [[18,FEU,18]]],
    [20311, 22185, [[22,FEU,6], [116,DROITE,1,65], [181,FEU,5]]],
    [21310, 23184, [[72,BAS,1,6], [81,REVERS,1,5], [163,BAS_FEU,2,5,27], [218,FEU,5]]],
    # Fonderie
    [22467, 24341, [[12,GAUCHE,1,6], [23,GAUCHE,1,46], [70,FEU,17]], [[4,GAUCHE,1,5], [13,GAUCHE,1,47], [62,REVERS,5], [141,FEU,5]]],
    [23695, 25463, [[10,FEU,14], [228,GAUCHE], [236,GAUCHE,1,72], [308,FEU,12]]],
    [24994, 26762, [[4,FEU,3], [61,BAS_FEU,1,5], [83,FEU,9]]],
    [25927, 27695, [[7,DROITE,1,5], [16,DROITE,1,29], [47,DIRECT,5], [126,FEU,6]]],
    [26905, 28673, [[3,DROITE,1,13], [21,FEU,13], [219,BAS_FEU,3,5,26], [299,FEU,5]], [[4,DROITE,1,13], [22,FEU,13], [220,BAS_FEU,3,5,26], [300,FEU,5]]],
    # Grotte
    [28156, 29924, [[23,FEU,12]]],
    [29280, 31048, [[43,BAS,1,6], [52,REVERS,1,5], [134,BAS_FEU,2,5,27], [189,FEU]]],
    [30281, 32049, [[6,DROITE,1,5], [15,DROITE,1,29], [46,DIRECT,5], [125,FEU,15]], [[7,DROITE,1,5], [16,DROITE,1,29], [47,DIRECT,5], [126,FEU,15]]],
    [31338, 33106, [[4,FEU,5], [94,BAS_FEU,1,5], [116,FEU,14]]],
    [32432, 34200, [[95,BAS,1,6], [104,DIRECT,1,5], [186,BAS_FEU,2,5,27], [241,FEU]]],
    # Écluse
    [33562, 35330, [[7,FEU,12], [185,GAUCHE,1,136], [321,FEU,3,5]]],
    [34870, 36638, [[3,FEU,7], [118,BAS_FEU,1,5], [140,FEU,6]], [[2,FEU,7], [117,BAS_FEU,1,5], [139,FEU,6]]],
    [35788, 37556, [[7,GAUCHE,1,5], [16,GAUCHE,1,47], [65,REVERS,5], [144,FEU,5]]],
    [36727, 38495, [[4,FEU,2], [48,BAS_FEU,1,5], [70,FEU,19], [355,DROITE,1,155], [510,DIRECT,2]]],
    [38042, 39810, [[51,BAS,1,6], [60,REVERS,1,6], [144,FEU,10]]],
    # Phare
    [39228, 40996, [[7,FEU,12], [197,GAUCHE,1,152], [349,FEU,3]]],
    [40438, 42206, [[4,DROITE,1,13], [22,FEU,13], [220,BAS_FEU,3,5,26], [300,FEU,3]], [[3,DROITE,1,13], [21,FEU,13], [219,BAS_FEU,3,5,26], [299,FEU,3]]],
    [41490, 43258, [[10,FEU,14], [228,GAUCHE], [236,GAUCHE,1,72], [308,FEU,12]]],
    [42686, 44454, [[99,BAS,1,6], [108,DIRECT,1,6], [191,BAS_FEU,2,5,26], [246,FEU,10]]],
    [43800, 45676, [[10,FEU,2], [60,BAS_FEU,1,6], [91,BAS_FEU,1,6], [120,HAUT_FEU,1,6], [154,BAS_FEU,1,6]], [[10,FEU,2], [60,HAUT_FEU,1,6], [91,HAUT_FEU,1,6], [120,BAS_FEU,1,6], [154,BAS_FEU,1,6]]],
  ].freeze

  def self.quartiers(disquette)
    g={}
    PATROUILLES.each_with_index do |(t,u,gestes_jeu,gestes_st),i|
      pas=marche(disquette ? u : t,i)
      attaque=pas.keys.max+3
      coups=disquette && gestes_st ? gestes_st : gestes_jeu
      g.merge!(pas)
      g.merge!(gestes(coups).transform_keys{|n|attaque+n})
    end
    g
  end

  # Un appui long ne doit compter qu'une fois. Laisser passer les trois
  # réponses, le départ et le début du générique avant le retour au menu.
  def self.signal(t)
    gestes([[t,FEU,1,80],[t+123,FEU,2,6,36],[t+770,FEU,1,10]])
  end

  def self.recit
    gestes(CHAMPS,GEM).merge(quartiers(false),signal(45009)).sort.to_h
  end

  ORIGINE=4398
  FIN=ORIGINE+47655
  def self.lecteur
    partie=gestes(champs(30),DISC).merge(quartiers(true),signal(46885))
    {3600=>FEU,3608=>0}.merge(partie.transform_keys{|t|ORIGINE+t}).sort.to_h
  end
end
