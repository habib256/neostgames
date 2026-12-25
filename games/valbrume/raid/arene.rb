# Le lieu se règle sur la ligne Arena. Les dates de Feu fixent les tirages
# sans écrire dans la mémoire du jeu.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

CHAMPS=%i[Panneau LigneMenu PageOptions NiveauDepart ModeMenu Difficulte Serment
          EnArene LieuArene Epreuve Port Quartier Secteur Paysage TirageArene MancheArene
          CoupArene Coeurs Couronne Capitaine PV PV2 PV3 PV4 Record CacheChemin].freeze
HAUT,BAS,GAUCHE,DROITE,FEU=1,2,4,8,128
MENU=[[29,FEU,1,10],[90,BAS]].freeze
QUAIS=[104,DROITE,4,5,12].freeze

def joue(s,fin,appuis,clavier={})
  s.parcours(fin,RouteValbrume.gestes(MENU,appuis),CHAMPS,clavier:clavier,maintien:5)
end

def manches(s)
  # Un seul Feu depuis Arena lance les champs. Le sabreur et le lancier
  # reviennent pour la seconde manche. Le tirage de la revanche donne le roi.
  a=joue(s,630,[[103,FEU],[150,FEU,40,5,12]])
  raise 'Arena did not start directly' unless a[130].values_at(:Panneau,:EnArene,:Epreuve,:Secteur,
    :TirageArene,:PV,:PV2,:PV3,:PV4,:Coeurs,:MancheArene)==[0,1,5,1,1,3,3,0,0,6,0x0100]
  raise 'Second round missing' unless a.any?{|f|
    f.values_at(:MancheArene,:TirageArene,:PV,:PV2,:Coeurs)==[0x0201,1,3,3,6]}
  verdict=a.index{|f|f[:Panneau]==3 && f[:MancheArene]==0x0202}
  raise 'No victory verdict' unless verdict
  raise 'Missing new draw on rematch' unless a.drop(verdict).any?{|f|
    f.values_at(:Panneau,:EnArene,:Epreuve,:TirageArene,:Couronne,:Paysage)==[0,1,2,0x0506,1,1]}
  raise 'Arena kept reserves or changed the record' if a.any?{|f|f[:Panneau]==2 || f[:Record]!=0}
  noms=a.take(verdict).map{|f|f[:CoupArene]}
  raise "Thrust and combo not named #{noms.uniq}" unless noms.include?(1) && noms.include?(2)
  raise 'Move name never expires' unless noms.each_cons(2).any?{|u,v|u>0 && v==0}
  {BAS|FEU=>5,HAUT|FEU=>4}.each do |geste,nom|
    a=joue(s,390,[[103,FEU],[150,geste,20,5,12]])
    raise "Move #{nom} not named" unless a.any?{|f|f[:CoupArene]==nom}
  end
end

def ponts(s)
  # Parcourir les onze lieux dans les deux sens, jouer sur les ponts
  # et les quitter pendant le calcul des arches. Retourner en forêt.
  choix=[[110,GAUCHE],[130,DROITE,11,5,12],[265,DROITE,3,5,12],[315,FEU],
         [680,GAUCHE],[700,FEU]]
  # Depuis Arena, descendre sur Options et régler le siège, la difficulté
  # et la rune. Back ramène sur Play.
  options=[[845,BAS],[865,FEU],[885,DROITE],[905,BAS],[925,DROITE],[945,BAS],
           [965,DROITE],[985,BAS],[1005,FEU],[1030,FEU]]
  a=joue(s,1080,choix+options,{640=>1,808=>1})
  lieux=a[100..260].chunk{|f|f[:LieuArene]}.map(&:first)
  raise "Missing arena location #{lieux}" unless lieux==[1,11,*(1..11)]
  raise 'Bridges not selected' unless a[350].values_at(:EnArene,:Epreuve,:Secteur)==[1,5,3]
  raise 'Escape lost arena selection' unless a[665].values_at(:Panneau,:LigneMenu,:LieuArene)==[1,1,3]
  raise 'Forest not selected' unless a[770].values_at(:EnArene,:Epreuve,:Secteur)==[1,5,2]
  # Premier mot du sentier. frises.rb compare les seize phases complètes.
  sol=File.binread('out/champs.dat',2,16640).unpack1('n')
  raise 'Bridge did not reuse the path' if a[665][:CacheChemin]==sol
  raise 'Bridge left on forest floor' unless a[770][:CacheChemin]==sol
  raise 'Arena changed the story level' unless a.all?{|f|f[:NiveauDepart]==1}
  raise 'Campaign settings lost' unless a[1000].values_at(:PageOptions,:ModeMenu,:Difficulte,:Serment)==[1,1,1,1]
  raise 'Play still in arena' unless a.last.values_at(:Panneau,:PageOptions,:EnArene,:Epreuve)==[0,0,0,1]

  # Un tirage du roi ne doit pas imposer le décor habituel de son duel.
  roi=joue(s,260,[[114,DROITE],[181,FEU]]).last
  raise "King left the forest #{roi}" unless roi.values_at(:EnArene,:Epreuve,:Couronne,:Secteur,:Paysage)==[1,2,1,2,2]
end

def cote(s)
  a=joue(s,970,[QUAIS,[181,FEU],[650,DROITE],[690,FEU]],{600=>1})
  raise 'Captain must fight alone' unless a.any?{|f|
    f.values_at(:Port,:Quartier,:Capitaine,:PV,:PV2,:PV3,:PV4)==[1,0,1,5,0,0,0]}
  raise 'Market draw failed' unless a.any?{|f|
    f.values_at(:Port,:Quartier,:Capitaine,:PV,:PV2,:PV3,:PV4)==[1,1,0,4,0,3,0]}

  # Défaite face au crabe et au marin, revanche sur place, puis retour
  # dans la vallée depuis la côte sans repasser par la campagne.
  a=joue(s,1900,[QUAIS,[195,FEU],[1190,FEU],[1380,GAUCHE,4,5,12],[1440,FEU]],{1340=>1})
  ko=a.index{|f|f[:Port]==1 && f[:Panneau]==3}
  raise 'No harbor defeat' unless ko && a[ko].values_at(:Coeurs,:MancheArene)==[0,0x0200]
  raise 'Harbor rematch failed' unless a[ko..1300].all?{|f|f[:Port]==1} &&
    a[1300].values_at(:Panneau,:EnArene,:MancheArene)==[0,1,0x0100]
  raise 'Escape lost harbor selection' unless a[1360].values_at(:Panneau,:LigneMenu,:LieuArene)==[1,1,5]
  raise 'Valley arena not reloaded' unless a.drop(1450).any?{|f|
    f.values_at(:Port,:EnArene,:LieuArene,:Secteur,:Panneau)==[0,1,1,1,0] && f[:Coeurs]>0}
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine) do |s|
    manches(s)
    ponts(s)
    cote(s)
    puts "#{machine}: direct arena, random draws, rounds, moves, rematches, forest floor, campaign options and reload OK"
  end
end
