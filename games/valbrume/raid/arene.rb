# Arène du menu, à la place de l'ancienne école : choix des deux
# adversaires, vallée et quais, victoire, KO et retour au menu.
require_relative 'sonde'
Dir.chdir(File.expand_path('..',__dir__))

CHAMPS=%i[Panneau LigneMenu Epreuve Port PageArene FoesArene Coeurs Couronne Capitaine
          Artificier Assauts PV PV2 PV3 PV4 Lecon].freeze
HAUT,BAS,GAUCHE,DROITE,FEU=1,2,4,8,128
# Feu au titre, puis la sixième ligne du menu ouvre la page de l'arène.
PAGE=[BAS,BAS,BAS,BAS,BAS,FEU].freeze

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
    joue=lambda do |touches,suite=0,&extra|
      gestes,t=appuis(PAGE+touches)
      gestes.merge!(extra.call(t)) if extra
      s.parcours(t+suite,gestes,CHAMPS)
    end
    combat=->(etats){etats.find{|f|f[:Epreuve]==5 && f[:Panneau]==0 && f.values_at(:PV,:PV2,:PV3,:PV4).sum>0}}

    # La page s'ouvre sur la vallée, un sabreur et un lancier.
    a=joue.call([])
    raise "Arena page missing #{a.last}" unless a.last.values_at(:Panneau,:LigneMenu,:PageArene,:FoesArene,:Lecon)==[1,0,0xff00,1,0]
    # Le roi et le capitaine se battent seuls. Deux tireurs ne partagent pas le poste.
    a=joue.call([BAS,GAUCHE])
    raise "King must fight alone #{a.last}" unless a.last[:FoesArene]==0x0506
    # Après l'archer, le second choix saute l'archer, l'artificier et le roi.
    a=joue.call([BAS,DROITE,DROITE,DROITE,BAS,DROITE,DROITE])
    raise "Two shooters accepted #{a.last}" unless a.last[:FoesArene]==0x0306
    a=joue.call([DROITE,BAS,GAUCHE])
    raise "Captain must fight alone #{a.last}" unless a.last.values_at(:PageArene,:FoesArene)==[0xffff,0x0506]
    # La sixième ligne rend le menu ordinaire.
    a=joue.call([BAS,BAS,BAS,BAS,BAS,FEU])
    raise "Arena page did not close #{a.last}" unless a.last.values_at(:Panneau,:LigneMenu,:PageArene)==[1,0,0]

    # Vallée. Sabreur seul : victoire, menu, puis second combat sur un simple appui.
    a=joue.call([BAS,BAS,GAUCHE,GAUCHE,FEU],560){|t|marteau(t+40,500)}
    debut=a.index{|f|f[:Epreuve]==5 && f[:PV2]==3}
    raise 'No valley fight' unless debut && a[debut].values_at(:Port,:PV,:PV3,:PV4,:Coeurs)==[0,0,0,0,6]
    gagne=a.each_index.find{|i|i>debut && a[i][:Panneau]==1}
    raise 'Victory did not return to the menu' unless gagne && a[gagne-1][:PV2]==0
    raise 'Second fight did not start' unless a.drop(gagne).any?{|f|f[:Panneau]==0 && f[:PV2]==3}
    raise 'Arena kept reserves' unless a.all?{|f|f[:Panneau]!=2}

    # Lancier et artificier, puis vétéran et sabreur, puis le roi.
    f=combat.call(joue.call([BAS,DROITE,BAS,DROITE,DROITE,DROITE,FEU],40))
    raise "Lancer and bomber #{f}" unless f && f.values_at(:PV,:PV2,:PV3,:PV4,:Artificier)==[0,3,0,1,1] && f[:Assauts]>>8==2
    f=combat.call(joue.call([BAS,DROITE,DROITE,BAS,GAUCHE,FEU],40))
    raise "Veteran and swordsman #{f}" unless f && f.values_at(:PV,:PV2,:PV3,:PV4)==[5,3,0,0]
    a=joue.call([BAS,GAUCHE,FEU],60)
    raise "King duel #{a.last}" unless a.last.values_at(:Epreuve,:Couronne,:Port)==[2,1,0]

    # Quais. Le capitaine salue, le crabe tombe, puis le KO ramène au menu
    # et l'arène de la vallée se recharge depuis la côte.
    f=combat.call(joue.call([DROITE,BAS,GAUCHE,FEU],420))
    raise "Captain #{f}" unless f && f.values_at(:Port,:Capitaine,:PV,:PV2,:PV3,:PV4)==[1,1,5,0,0,0]
    # Chaque pas du premier choix pousse le second : crabe, mousse, puis archer.
    f=combat.call(joue.call([DROITE,BAS,DROITE,DROITE,FEU],420))
    raise "Cabin boy and archer #{f}" unless f && f.values_at(:Port,:PV,:PV2,:PV3,:PV4,:Artificier)==[1,0,0,3,1,0]
    a=joue.call([DROITE,BAS,DROITE,BAS,GAUCHE,GAUCHE,FEU],1000){|t|marteau(t+330,640)}
    debut=a.index{|f|f[:Port]==1 && f[:PV2]==3}
    raise 'No harbor fight' unless debut && a[debut].values_at(:Epreuve,:PV,:PV3,:PV4)==[5,0,0,0]
    gagne=a.each_index.find{|i|i>debut && a[i][:Panneau]==1}
    raise 'Harbor victory did not return to the menu' unless gagne && a[gagne-1][:PV2]==0
    raise 'Harbor rematch reloaded the bank' unless a.drop(gagne).all?{|f|f[:Port]==1} &&
      a.drop(gagne).any?{|f|f[:Panneau]==0 && f[:PV2]==3}
    # Sans défense contre le marin et le crabe, puis retour dans la vallée.
    a=joue.call([DROITE,FEU],2100){|t|{t+1500=>GAUCHE,t+1506=>0,t+1530=>FEU,t+1536=>0}}
    ko=a.index{|f|f[:Port]==1 && f[:Panneau]==3}
    raise 'No harbor defeat' unless ko && a[ko][:Coeurs]==0
    menu=a.each_index.find{|i|i>ko && a[i][:Panneau]==1}
    raise 'Defeat did not return to the menu' unless menu
    raise "Valley arena not reloaded #{a.last}" unless a.drop(menu).any?{|f|
      f[:Port]==0 && f[:PageArene]==0xff00 && f[:Epreuve]==5 && f[:Panneau]==0 && f[:PV2]==3
    }
    puts "#{machine}: arena pairs, king, captain, valley and harbor wins, defeat and reload OK"
  end
end
