# Identifiant sur disque, nom du menu, palette, coupe haute, rotation,
# puis, si nécessaire, bord gauche et largeur du cadrage.
PAYSAGES=[
  ['sommets','PEAKS',0,62],
  ['seracs','GLACIER',1,25,-125],
  ['lac','LAKE',1,80],
  ['melezes','LARCHES',0,54,-94],
  ['cascade','ICEFALL',1,68,38,212,1140],
  ['fjord','FJORD',1,60],
  ['arche','ICE ARCH',1,4,36],
  ['volcan','VOLCANO',3,41],
  ['delta','RIVER',1,15,-26],
  ['banquise','ICEBERGS',1,52,48],
  ['cirque','HALF DOME',2,52],
  ['pins','SNOW PINES',0,0,24,0,1536,704],
  ['nunataks','ROCK FINS',3,32],
  ['gorge','CANYON',2,49,-36],
  ['col','CLOUD SEA',3,120],
  ['aiguilles','SPIRES',2,30,-74],
  ['cretes','CORNICES',3,89,-72],
  ['basalte','BASALT',3,78,27]
].freeze

# Une lecture par ligne de la campagne, indépendante du tirage de piste.
# Départ, deuxième versant, col. Les groupes de dix jalonnent la montée
# en difficulté sans imposer un cycle de décors au joueur.
ITINERAIRES=[
  [0,3,14], [1,6,16], [2,8,15], [11,7,14], [4,5,17],
  [10,13,15], [9,1,16], [3,11,14], [12,0,17], [5,9,16],
  [7,2,14], [6,4,15], [8,10,17], [13,12,16], [0,1,15],
  [11,2,14], [4,8,17], [5,6,16], [10,3,15], [9,12,14],
  [7,0,16], [13,5,17], [3,4,14], [1,10,15], [8,11,16],
  [12,6,17], [2,5,14], [9,7,16], [0,11,15], [13,8,17],
  [6,9,16], [10,7,14], [4,12,17], [2,3,15], [1,5,16],
  [11,10,14], [7,13,17], [8,0,15], [12,1,16], [3,7,14],
  [5,8,17], [9,4,16], [10,12,15], [2,6,14], [0,13,17],
  [4,1,16], [3,8,15], [6,11,14], [12,5,17], [7,1,15]
].freeze
RANG_COL=14
raise 'Invalid mountain crossing' unless ITINERAIRES.all?{|a,b,c|
  a!=b && [a,b].all?{|i|i.between?(0,RANG_COL-1)} && c.between?(RANG_COL,PAYSAGES.size-1)
}
raise 'Repeated mountain crossing' unless ITINERAIRES.map{|a,b,_|[a,b].sort}.uniq.size==ITINERAIRES.size
