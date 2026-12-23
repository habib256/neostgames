# Arène du menu, à la place de l'ancienne école : lieu, adversaires, vie,
# hasard, manches, verdict, revanche et retour au menu.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

CHAMPS=%i[Panneau LigneMenu Epreuve Port Quartier Secteur PageArene FoesArene TirageArene MancheArene
          CoupArene Coeurs Couronne Capitaine Artificier Assauts PV PV2 PV3 PV4].freeze
HAUT,BAS,GAUCHE,DROITE,FEU=1,2,4,8,128
# Feu au titre, puis la deuxième ligne du menu ouvre la page de l'arène.
PAGE=[BAS,FEU].freeze
# La page s'ouvre sur deux adversaires au hasard. Choisir le sabreur et le
# lancier, puis revenir au lieu.
PAIRE=[BAS,DROITE,BAS,DROITE,DROITE,HAUT,HAUT].freeze

# Appuis espacés de 12 tops, menu ouvert avant le top 90.
def appuis(touches,t=90)
  gestes={29=>FEU,39=>0}
  touches.each do |v|
    gestes[t]=v
    gestes[t+6]=0
    t+=12
  end
  [gestes,t]
end

# Feu toutes les 12 trames : trois coups suffisent contre un sabre seul.
def marteau(debut,duree)
  debut.step(debut+duree,12).to_h{|n|[n,FEU]}.merge(debut.step(debut+duree,12).to_h{|n|[n+5,0]})
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine) do |s|
    joue=lambda do |touches,suite=0,clavier={},&extra|
      gestes,t=appuis(PAGE+PAIRE+touches)
      gestes.merge!(extra.call(t)) if extra
      s.parcours(t+suite,gestes,CHAMPS,clavier:clavier.transform_keys{|k|k+t},maintien:5)
    end
    combat=->(etats){etats.find{|f|f[:Epreuve]==5 && f[:Panneau]==0 && f.values_at(:PV,:PV2,:PV3,:PV4).sum>0}}
    quais=[DROITE]*4

    # La page s'ouvre sur les champs et sur deux adversaires au hasard.
    gestes,t=appuis(PAGE)
    a=s.parcours(t,gestes,CHAMPS)
    raise "Random default missing #{a.last}" unless a.last.values_at(:PageArene,:FoesArene)==[0xff01,0x0607]
    a=joue.call([])
    raise "Arena page missing #{a.last}" unless a.last.values_at(:Panneau,:LigneMenu,:PageArene,:FoesArene)==[1,0,0xff01,1]
    # Le roi et le capitaine se battent seuls. Deux tireurs ne partagent pas le poste.
    a=joue.call([BAS,GAUCHE,GAUCHE])
    raise "King must fight alone #{a.last}" unless a.last[:FoesArene]==0x0506
    # Après l'archer, le second choix saute l'archer, l'artificier et le roi.
    a=joue.call([BAS,DROITE,DROITE,DROITE,BAS,DROITE,DROITE])
    raise "Two shooters accepted #{a.last}" unless a.last[:FoesArene]==0x0306
    a=joue.call(quais+[BAS,GAUCHE,GAUCHE])
    raise "Captain must fight alone #{a.last}" unless a.last.values_at(:PageArene,:FoesArene)==[0xff05,0x0506]
    # La dernière ligne rend le menu ordinaire.
    a=joue.call([BAS,BAS,BAS,BAS,FEU])
    raise "Arena page did not close #{a.last}" unless a.last.values_at(:Panneau,:LigneMenu,:PageArene)==[1,0,1]

    # Champs. Sabreur seul : deux manches, verdict, puis la revanche sur Feu.
    a=joue.call([BAS,BAS,GAUCHE,GAUCHE,GAUCHE,FEU],900){|t|marteau(t+40,840)}
    debut=a.index{|f|f[:Epreuve]==5 && f[:PV2]==3}
    raise 'No valley fight' unless debut && a[debut].values_at(:Port,:Secteur,:PV,:PV3,:PV4,:Coeurs,:MancheArene)==[0,1,0,0,0,6,0x0100]
    raise 'Second round missing' unless a.any?{|f|f[:MancheArene]==0x0201 && f[:PV2]==3 && f[:Coeurs]==6}
    verdict=a.index{|f|f[:Panneau]==3 && f[:MancheArene]==0x0202}
    raise 'No victory verdict' unless verdict
    raise 'Rematch did not start' unless a.drop(verdict).any?{|f|f[:Panneau]==0 && f[:MancheArene]==0x0100 && f[:PV2]==3}
    raise 'Arena kept reserves' unless a.all?{|f|f[:Panneau]!=2}

    # Le bandeau nomme le coup qui touche, puis rend la manche.
    noms=a.map{|f|f[:CoupArene]}
    raise "Thrust and combo not named #{noms.uniq}" unless noms.include?(1) && noms.include?(2)
    raise 'Move name never expires' unless noms.each_cons(2).any?{|u,v|u>0 && v==0}
    {BAS|FEU=>5,HAUT|FEU=>4}.each do |geste,nom|
      a=joue.call([BAS,BAS,GAUCHE,GAUCHE,GAUCHE,FEU],500){|t|marteau(t+40,440).transform_values{|v|v.zero? ? 0 : geste}}
      raise "Move #{nom} not named #{a.map{|f|f[:CoupArene]}.uniq}" unless a.any?{|f|f[:CoupArene]==nom}
    end

    # Lancier et artificier, vétéran et sabreur, vie doublée, forêt, roi et hasard.
    f=combat.call(joue.call([BAS,DROITE,BAS,DROITE,DROITE,DROITE,FEU],40))
    raise "Lancer and bomber #{f}" unless f && f.values_at(:PV,:PV2,:PV3,:PV4,:Artificier)==[0,3,0,1,1] && f[:Assauts]>>8==2
    f=combat.call(joue.call([BAS,DROITE,DROITE,BAS,GAUCHE,FEU],40))
    raise "Veteran and swordsman #{f}" unless f && f.values_at(:PV,:PV2,:PV3,:PV4)==[5,3,0,0]
    f=combat.call(joue.call([BAS,BAS,BAS,DROITE,FEU],40))
    raise "Doubled life #{f}" unless f && f.values_at(:PV,:PV2)==[6,6]
    f=combat.call(joue.call([BAS,BAS,BAS,GAUCHE,FEU],40))
    raise "Single life #{f}" unless f && f.values_at(:PV,:PV2)==[1,1]
    f=combat.call(joue.call([DROITE,FEU],60))
    raise "Forest arena #{f}" unless f && f.values_at(:Port,:Secteur)==[0,2]
    a=joue.call([BAS,GAUCHE,GAUCHE,FEU],60)
    raise "King duel #{a.last}" unless a.last.values_at(:Epreuve,:Couronne,:Port)==[2,1,0]
    a=joue.call([BAS,GAUCHE,BAS,GAUCHE,GAUCHE,FEU],60)
    tirage=a.last[:TirageArene]
    raise "Random pair #{a.last}" unless a.last[:FoesArene]==0x0607 && (tirage>>8)<6 && (tirage&255)<7 &&
      [2,5].include?(a.last[:Epreuve])

    # Quais. Le capitaine salue, le mousse et l'archer entrent, puis le marché s'installe.
    f=combat.call(joue.call(quais+[BAS,GAUCHE,GAUCHE,FEU],420))
    raise "Captain #{f}" unless f && f.values_at(:Port,:Quartier,:Capitaine,:PV,:PV2,:PV3,:PV4)==[1,0,1,5,0,0,0]
    # Chaque pas du premier choix pousse le second : crabe, mousse, puis archer.
    f=combat.call(joue.call(quais+[BAS,DROITE,DROITE,FEU],420))
    raise "Cabin boy and archer #{f}" unless f && f.values_at(:Port,:PV,:PV2,:PV3,:PV4,:Artificier)==[1,0,0,3,1,0]
    f=combat.call(joue.call(quais+[DROITE,FEU],700))
    raise "Market arena #{f}" unless f && f.values_at(:Port,:Quartier,:PV,:PV2)==[1,1,4,3]
    # Crabe seul : match gagné, verdict, revanche sans relire la côte.
    a=joue.call(quais+[BAS,DROITE,BAS,DROITE,DROITE,DROITE,FEU],1300){|t|marteau(t+330,960)}
    debut=a.index{|f|f[:Port]==1 && f[:PV2]==3}
    raise 'No harbor fight' unless debut && a[debut].values_at(:Epreuve,:PV,:PV3,:PV4)==[5,0,0,0]
    verdict=a.each_index.find{|i|i>debut && a[i][:Panneau]==3 && a[i][:MancheArene]==0x0202}
    raise 'No harbor verdict' unless verdict
    raise 'Harbor rematch reloaded the bank' unless a.drop(verdict).all?{|f|f[:Port]==1} &&
      a.drop(verdict).any?{|f|f[:Panneau]==0 && f[:PV2]==3}
    # Sans défense contre le marin et le crabe : deux manches perdues, verdict,
    # Échap rend la page, puis les champs se rechargent depuis la côte.
    a=joue.call(quais+[FEU],2900,{1900=>1}) do |t|
      g={}
      4.times{|i|g[t+1930+i*12]=GAUCHE; g[t+1936+i*12]=0}
      g.merge(t+1990=>FEU,t+1996=>0)
    end
    ko=a.index{|f|f[:Port]==1 && f[:Panneau]==3}
    raise 'No harbor defeat' unless ko && a[ko].values_at(:Coeurs,:MancheArene)==[0,0x0200]
    menu=a.each_index.find{|i|i>ko && a[i][:Panneau]==1}
    raise 'Escape did not return to the arena page' unless menu && a[menu][:PageArene]>>8==0xff
    raise "Valley arena not reloaded #{a.last}" unless a.drop(menu).any?{|f|
      f[:Port]==0 && f[:PageArene]==0xff01 && f[:Epreuve]==5 && f[:Panneau]==0 && f[:PV2]==3
    }
    puts "#{machine}: arena places, pairs, life, random, rounds, verdict, rematch, move names and reload OK"
  end
end
