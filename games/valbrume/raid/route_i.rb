# Entrées d'un parcours au joystick en difficulté normale. Tous les tops
# partent de l'installation de la VBL. Une ligne décrit la date, le
# manche, le nombre de pressions (espacées de 15 tops) et leur durée.
module RouteValbrume
  BAS=2
  GAUCHE=4
  DROITE=8
  FEU=128
  HAUT_FEU=FEU|1
  REVERS=FEU|GAUCHE
  DIRECT=FEU|DROITE

  CHAMPS=[[29,FEU,1,10]]
  4.times do |i|
    t=89+i*370
    CHAMPS.concat([[t,FEU,18],[t+265,DROITE],[t+273,DROITE,1,84]])
  end
  CHAMPS.concat([
    [1569,FEU,5], [1652,REVERS,7], [1765,FEU,5], [1848,DROITE],
    [1856,DROITE,1,53], [1939,BAS,1,6], [1945,REVERS,1,5], [2018,FEU,6,5],
    [2126,DROITE], [2134,DROITE,1,71]
  ]).freeze

  FORET=[
    [2407,FEU,7], [2531,DROITE], [2539,DROITE,1,68], [2607,GAUCHE,1,6],
    [2629,FEU,1,10], [2639,DIRECT,1,7], [2646,FEU,1,25], [2671,HAUT_FEU,1,3],
    [2674,FEU,1,7], [2681,GAUCHE,1,18], [2699,REVERS,1,8], [2736,DROITE],
    [2744,DROITE,1,47], [2794,FEU,8], [2930,DROITE], [2938,DROITE,1,86],
    [3024,FEU,3], [3091,BAS], [3098,REVERS,1,6], [3156,FEU,9],
    [3309,DROITE], [3317,DROITE,1,68], [3437,BAS], [3444,REVERS,1,6],
    [3504,FEU,2], [3543,GAUCHE,1,28], [3571,REVERS,3], [3639,GAUCHE],
    [3647,GAUCHE,1,74], [3735,DROITE], [3743,DROITE,1,130], [3883,FEU,5],
    [3969,REVERS,5], [4052,BAS], [4058,REVERS,1,6], [4174,DROITE],
    [4182,DROITE,1,90]
  ].freeze

  PONTS=[
    [4470,FEU,6], [4584,DROITE], [4592,DROITE,1,71], [4693,REVERS,2],
    [4767,BAS], [4773,DIRECT,1,6], [4879,DROITE], [4887,DROITE,1,64],
    [4951,FEU,10], [4969,0], [5125,GAUCHE], [5133,GAUCHE,1,92],
    [5234,REVERS,5], [5299,DROITE], [5307,DROITE,1,100], [5454,BAS],
    [5462,DIRECT,1,6], [5520,REVERS,3], [5577,DROITE,1,34], [5612,FEU,6],
    [5724,GAUCHE], [5732,GAUCHE,1,39], [5784,DROITE], [5792,DROITE,1,111],
    [5913,FEU,5], [5991,REVERS,5], [6079,FEU,5], [6169,BAS],
    [6175,DIRECT,1,7], [6235,REVERS,7], [6354,DROITE], [6362,DROITE,1,98]
  ].freeze

  VILLE=[
    [6621,FEU,8], [6754,DROITE], [6762,DROITE,1,71], [6857,REVERS,5],
    [6935,FEU,6], [7035,GAUCHE], [7043,GAUCHE,1,84], [7132,REVERS,5],
    [7235,DROITE], [7243,DROITE,1,83], [7336,FEU,4], [7406,BAS],
    [7413,REVERS,1,6], [7475,FEU,10], [7636,DROITE], [7644,DROITE,1,48],
    [7728,BAS], [7735,REVERS,1,6], [7797,FEU,11], [7989,DROITE],
    [7997,DROITE,1,55], [8063,FEU,5], [8142,REVERS,5], [8230,FEU,5],
    [8320,BAS], [8327,DIRECT,1,6], [8391,REVERS,2]
  ].freeze

  ROI=[
    [8427,DROITE,1,47], [8490,BAS,1,7], [8523,FEU,1,28], [8599,FEU,1,38],
    [8687,FEU,1,30], [8753,BAS,1,6], [8787,FEU,1,38], [8985,FEU,1,7]
  ].freeze

  QUAIS=[
    [9449,FEU,1,8], [9495,FEU,14], [9700,DROITE], [9706,DROITE,1,84],
    [9795,FEU,14], [10000,DROITE], [10006,DROITE,1,84], [10095,FEU,14],
    [10300,DROITE], [10307,DROITE,1,83], [10395,FEU,14], [10600,DROITE],
    [10608,DROITE,1,82], [10695,FEU,15], [10929,DROITE], [10937,DROITE,1,86],
    [11043,FEU,14], [11749,FEU,1,7]
  ].freeze

  def self.gestes(*etapes)
    touches={}
    etapes.each do |etape|
      etape.each do |t,v,n=1,duree=4|
        n.times do |i|
          debut=t+i*15
          touches[debut]=v
          touches[debut+duree]=0
        end
      end
    end
    touches.sort.to_h
  end

  def self.recit
    gestes(CHAMPS,FORET,PONTS,VILLE,ROI,QUAIS)
  end
end
