# Contrats du premier disque sur les variables de l'exécutable brut.
# Les banques, les entrées et les fichiers de profil sont les seuls stimuli.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

ETAT=%i[Bilan Panneau Reprises Coeurs Envol Vague Secteur NiveauMax NiveauDepart
        Port PauseRecit Points Record Mana ManaVague Flacon FlaconX Tempete ForceSort
        PV PV2 PV4 Action Lecon HauteurEcu TirsArcher ChuteFleche PlanDemo SeuilDemo
        Difficulte LigneMenu ModeMenu Serment Couronne RoiVie Epreuve].freeze
MENU={75=>128,81=>0}.freeze
DEPART=MENU.merge(133=>128,139=>0).freeze

def titre(s)
  # Deux pressions vers le haut depuis Start, puis maintenir Feu.
  # Revenir aussi du combat avec Échap et demander une nouvelle visite.
  gestes=MENU.merge(112=>1,120=>0,136=>1,144=>0,170=>128,226=>0,
                    251=>128,257=>0,300=>128,306=>0,795=>4,802=>0,836=>128,844=>0)
  touches={400=>1,408=>129,460=>1,525=>129,712=>32,724=>160}
  a=s.parcours(896,gestes,ETAT+%i[TitreDemande VisiteUsee],clavier:touches)
  raise 'Missing title row' unless a[160].values_at(:Panneau,:LigneMenu)==[1,6]
  raise 'Held fire left the title' unless a[215].values_at(:Bilan,:Panneau,:VisiteUsee)==[3,0,0]
  raise 'Cannot restart after title' unless a[365].values_at(:Bilan,:Secteur,:Coeurs)==[0,1,8]
  raise 'Menu unavailable in combat' unless a[442][:Panneau]==1
  raise 'ESC did not restore title' unless a[665].values_at(:Bilan,:Panneau,:TitreDemande)==[3,0,0]
  raise 'Demo unavailable after menu' unless a[768][:PlanDemo]==1
  raise 'Cannot reopen menu after demo' unless a.last.values_at(:Panneau,:LigneMenu)==[1,0]
  puts "#{s.machine}: title row, held fire, combat, ESC, demo and menu OK"
end

def vies(s)
  a=s.parcours(3270,DEPART.merge(2910=>128,3230=>0),ETAT)
  raise 'Invalid normal game' unless a[150].values_at(:Coeurs,:Reprises,:Difficulte)==[8,3,0]
  phases=a.drop(150).chunk{|r|r[:Panneau]}.map{|x,g|[x,g]}
  raise 'End of game sequence' unless phases.map(&:first)==[0,2,0,2,0,2,0,3,1]
  combats=phases.select{|x,_|x==0}.map(&:last)
  raise 'Extra continue' unless combats.map{|g|g.last[:Reprises]}==[3,2,1,0]
  combats.each do |g|
    raise 'Partial life refill' unless g.any?{|r|r[:Coeurs]==8}
    raise 'Wrong wave after KO' unless g.last[:Vague]==1 && g.last[:Secteur]==1
  end
  raise 'Game over too short' unless phases[-2].last.size>=140
  raise 'Held fire restarted the game' unless a.last[:Bilan]==5
  puts "#{s.machine}: 8 hearts, 3 wave retries, game over and main menu with fire held OK"
end

def ecole(s,clavier)
  gestes=MENU.dup
  5.times{|i|gestes.merge!(113+i*16=>2,118+i*16=>0)}
  gestes.merge!(203=>128,209=>0,267=>128,273=>0,
                366=>128,378=>132,384=>128,459=>129,596=>130,694=>128,776=>0)
  # Déclencher le sort avant l'impact du partenaire vers le top 844.
  # Un coup entre Bas et arrière + Feu annule la préparation.
  touches={}
  if clavier
    touches={837=>0x32,863=>0xb2}
  else
    gestes.merge!(827=>2,837=>132,844=>0)
  end
  a=s.parcours(1160,gestes,ETAT,clavier:touches)
  raise 'Skipped combat exercise' unless a.map{|r|r[:Lecon]}.uniq==(0..7).to_a
  cours=a.select{|r|r[:Lecon]!=0}
  raise 'Training changed the score' unless cours.all?{|r|r[:Points]==0 && r[:Coeurs]==8 && r[:Reprises]==3}
  raise 'No intercepted arrow' unless cours.any?{|r|r[:Lecon]==5 && r[:ChuteFleche]>0}
  raise 'No magic supply' unless cours.any?{|r|r[:Lecon]==6 && r[:Mana]==3}
  sort=cours.select{|r|r[:Tempete]>0}
  raise 'Storm missing or repeated' unless sort.size.between?(65,72) && sort.all?{|r|r[:ForceSort]==3 && r[:Mana]==0}
  raise 'Storm did no damage' unless sort.last[:PV]==0
  raise 'No return from tutorial' unless a.last[:Bilan]==5 && a.last[:NiveauMax]==1
  puts "#{s.machine}: 6 exercises, bow, #{clavier ? 'keyboard' : 'joystick'} storm and safe exit OK"
end

def voyage(s)
  # Les deux premiers coups laissent une fiole. La prendre en marchant
  # puis attendre la seconde patrouille pour lancer la magie.
  gestes=DEPART.merge(191=>128,197=>0,222=>128,228=>0,244=>8,248=>0,252=>8,329=>0,
                      390=>2,399=>136,404=>0)
  a=s.parcours(560,gestes,ETAT)
  raise 'Missing mana drop' unless a.any?{|r|r[:Flacon]==2 && r[:Mana]==0}
  raise 'Missing pickup' unless a.any?{|r|r[:Mana]==1 && r[:Flacon]==0}
  raise 'No wave checkpoint' unless a.any?{|r|r[:Vague]==2 && r[:ManaVague]==1}
  raise 'Missing magic attack' unless a.any?{|r|r[:Tempete]>0 && r[:ForceSort]==1 && r[:Mana]==0}
  raise 'Missing healing drop' unless a.any?{|r|r[:Flacon]==1}
  puts "#{s.machine}: ground pickup, stored crystal, spell and health drop OK"
end

def profil(s)
  un="#{s.dossier}/VALBRM1.SAV"
  deux="#{s.dossier}/VALBRM2.SAV"
  File.binwrite(un,SondeValbrume.profil(3,10))
  File.binwrite(deux,SondeValbrume.profil(5,11)[0,29])
  # Un nouveau profil incomplet ne doit jamais effacer l'ancien.
  a=s.parcours(260,DEPART,ETAT)
  raise 'Profile obscured the title' unless a[60][:Bilan]==3 && a[60][:PauseRecit]==0
  raise 'Bad level restore' unless a.last.values_at(:NiveauMax,:Secteur,:Record)==[3,3,2345] && a.last[:PauseRecit]>0
  b=s.parcours(430,DEPART.merge(250=>1,258=>0,280=>128,288=>0),ETAT,clavier:{200=>1,208=>129},ecriture:true)
  raise 'Escape quit to desktop' unless b[235][:Bilan]==5
  raise 'Unmodified profile rewritten' unless File.size(deux)==29
  File.binwrite(deux,SondeValbrume.profil(5,11))
  port=DEPART.merge(650=>8,658=>0,680=>128,688=>0)
  a=s.parcours(850,port,ETAT,clavier:{602=>1,611=>129})
  raise 'Port unavailable' unless a.any?{|r|r[:Port]==1 && r[:Bilan]==4}
  raise 'Return from port failed' unless a.last.values_at(:Port,:Secteur,:Bilan,:Record,:NiveauMax)==[0,1,0,2345,5]
  b=s.parcours(980,DEPART.merge(900=>128,908=>0),ETAT,clavier:{602=>1,611=>129,662=>1,673=>129})
  raise 'Harbor did not restore title' unless b[850].values_at(:Port,:Secteur,:Bilan,:PauseRecit)==[0,1,3,0]
  raise 'Title lost the selected level' unless b.last.values_at(:Panneau,:NiveauDepart,:NiveauMax,:Record)==[1,5,5,2345]
  puts "#{s.machine}: V3 recovery, level selection, harbor and return to fields OK"
end

def progression(s)
  # Gagner les champs en Normal depuis une sauvegarde de la RC14.
  # Le profil suivant doit conserver le record et donner accès au bois.
  corps=['VBRM',1,20,7,0,8350].pack('a4nnNnn')
  ancien=corps+[Zlib.crc32(corps)].pack('N')
  fichier="#{s.dossier}/VALBRM1.SAV"
  File.binwrite(fichier,ancien)
  gestes=RouteValbrume.gestes(RouteValbrume::CHAMPS,[[2310,1],[2360,128]])
  a=s.parcours(2500,gestes,ETAT,clavier:{2260=>1,2270=>129},ecriture:true)
  raise 'Lost legacy score' unless a[50][:Record]==8350
  raise 'Missing level unlock' unless a[2240].values_at(:Secteur,:NiveauMax,:Reprises)==[2,2,3]
  raise 'Two-crystal attack missing' unless a.any?{|r|r[:Tempete]>0 && r[:ForceSort]==2}
  raise 'Profile overwritten' unless File.binread(fichier)==ancien
  sauve=File.binread("#{s.dossier}/VALBRM2.SAV")
  raise 'Invalid save or CRC' unless sauve==SondeValbrume.profil(2,8,8350)
  b=s.parcours(250,DEPART,ETAT)
  raise 'Forest not playable' unless b.last.values_at(:NiveauDepart,:Secteur,:Record)==[2,2,8350]
  puts "#{s.machine}: normal fields cleared, two crystals, quit, legacy record and forest restart OK"
end

def delai(s)
  n=s.zone=='us' ? 1800 : 1500
  a=s.parcours(n+175,{65=>8,79=>0,n+113=>4,n+122=>0,n+140=>128,n+146=>0},
               %i[PlanDemo DelaiDemo SeuilDemo Panneau Bilan])
  raise 'Wrong demo delay' unless a[20][:SeuilDemo]==n
  t=a.index{|r|r[:PlanDemo]>0}
  raise "Unexpected demo time #{t}" unless t && (t-79-n).abs<=3
  raise 'Direction did not restore title' unless a[n+132].values_at(:PlanDemo,:Bilan)==[0,3]
  raise 'Demo return blocked the menu' unless a.last[:Panneau]==1
  puts "#{s.machine} #{s.zone}: idle demo in #{n} ticks and return to title OK"
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine) do |s|
    titre(s)
    ecole(s,machine=='ste')
    voyage(s)
    vies(s)
    progression(s)
    profil(s)
    delai(s)
  end
  SondeValbrume.essai(machine,'us'){|s|delai(s)}
end
