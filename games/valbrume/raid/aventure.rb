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

def garde(s)
  depart={29=>128,39=>0,89=>128,96=>0}
  champs=%i[Action Sens HauteurEcu Coeurs PV PrimesVague Points]
  # Espace seul, Feu puis avant, et quart de tour avant puis Feu.
  [[{}, {130=>0x39}], [{130=>128,138=>136,145=>128,164=>0},{}],
   [{130=>2,134=>10,138=>8,140=>136,150=>128,164=>0},{}]].each do |g,touches|
    a=s.parcours(167,depart.merge(g),champs+%i[Canal Orbe Charge],clavier:touches,maintien:30)
    raise 'Shield shortcut failed' unless a[146..156].all?{|f|f.values_at(:Action,:Charge)==[6,0]} &&
      a.last[:Action]==0 && a.all?{|f|f[:Canal]==0 && f[:Orbe]==0 && f[:Action]!=42}
  end
  estoc=s.parcours(150,depart.merge(130=>136,140=>0),champs)
  raise 'Lost thrust' unless estoc.any?{|f|f[:Action]==29}
  axes=depart.merge(144=>132,165=>128,172=>129,179=>130,187=>136,193=>132,201=>128)
  a=s.parcours(208,axes,champs)
  poses=a.select{|r|r[:Action]==6}.map{|r|r.values_at(:Sens,:HauteurEcu)}.uniq
  raise 'Lost shield control' unless poses==[[1,0],[1,1],[1,65535],[65535,0]]
  raise 'Shield dropped while turning' unless a.drop(150).all?{|r|r[:Action]==6 && r[:Coeurs]==8}
  # Une impulsion sans contact doit conserver le revers vers l'arrière.
  a=s.parcours(160,depart.merge(141=>132,145=>0),champs)
  raise 'Lost quick backhand' unless a.any?{|r|r[:Action]==31 && r[:Sens]==65535}
  a=s.parcours(206,depart.merge(128=>128,133=>0,139=>132,153=>128,170=>129,
                              176=>130,184=>128,199=>0),champs)
  suite=a.drop(122).map{|r|r[:Action]}.reject(&:zero?).uniq
  raise 'Buffered guard triggered a combo' unless suite==[27,6] && a.last.values_at(:Coeurs,:PV)==[8,1]
  # La flèche gauche peut précéder Ctrl de deux tops au clavier.
  a=s.parcours(200,depart,champs,clavier:{142=>0x4b,144=>0x1d},maintien:38)
  raise 'Keyboard shield late' unless a[168][:Action]==6 && a.last.values_at(:Coeurs,:PV)==[8,2]
  a=s.parcours(196,depart.merge(164=>132,169=>0,173=>128,177=>0),champs)
  raise 'Backhand after parry' if a.any?{|r|r[:Action]==31}
  raise 'Lost counter bonus' unless a.last.values_at(:Coeurs,:PV,:PrimesVague,:Points)==[8,1,1,300]
  puts "#{s.machine} #{s.zone}: directional guard, backhand, attack recovery, keyboard and counter OK"
end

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
  # Le cours accepte aussi bien la parade seule que le bond offensif.
  touches={}
  if clavier
    gestes.delete(776)
    gestes.merge!(802=>8,819=>136,825=>0)
    touches={921=>0x32,943=>0xb2}
  else
    gestes.merge!(827=>2,837=>132,844=>0)
  end
  # Vérifier la rondache du partenaire avant de la contourner.
  gestes.merge!(1104=>128,1109=>0,1150=>(clavier ? 129 : 130),1156=>0)
  a=s.parcours(1380,gestes,ETAT+%i[Rebond Etat Mode TeinteChoc DureeChoc],clavier:touches)
  raise 'Skipped combat exercise' unless a.map{|r|r[:Lecon]}.uniq==(0..8).to_a
  cours=a.select{|r|r[:Lecon]!=0}
  raise 'Training changed the score' unless cours.all?{|r|r[:Points]==0 && r[:Coeurs]==8 && r[:Reprises]==3}
  raise 'No intercepted arrow' unless cours.any?{|r|r[:Lecon]==5 && r[:ChuteFleche]>0}
  saut=cours.select{|r|r[:Lecon]==5}
  if clavier
    raise 'Training leap missing' unless saut.any?{|r|r[:Rebond]!=0} && saut.any?{|r|r[:Etat]==30 && r[:PV4]==0}
  else
    raise 'Forced leap in training' unless saut.all?{|r|r[:Rebond]==0}
  end
  raise 'No magic supply' unless cours.any?{|r|r[:Lecon]==6 && r[:Mana]==3}
  sort=cours.select{|r|r[:Tempete]>0}
  raise 'Storm missing or repeated' unless sort.size.between?(65,72) && sort.all?{|r|r[:ForceSort]==3 && r[:Mana]==0}
  raise 'Storm did no damage' unless sort.last[:PV]==0
  garde=cours.select{|r|r[:Lecon]==7}
  raise 'Training guard missing' unless garde.any?{|r|r[:Mode]==7 && r[:TeinteChoc]==6 && r[:DureeChoc]>0}
  raise 'Training guard never broken' unless garde.any?{|r|r[:PV]==0 && r[:Etat]==(clavier ? 19 : 18)}
  raise 'No return from tutorial' unless a.last[:Bilan]==5 && a.last[:NiveauMax]==1
  puts "#{s.machine}: 7 exercises, bow, #{clavier ? 'keyboard' : 'joystick'} storm, shield break and safe exit OK"
end

def repit(s)
  # Droite avant le signal, retour à gauche, attente,
  # faux départ et enfin marche continue vers la droite.
  # Dépasser le délai de la démo sur ST PAL. Sur STE, utiliser la
  # flèche du clavier en PAL et un double appui au manche en NTSC.
  t=s.machine=='st' && s.zone=='uk' ? 2100 : 760
  marche=[[t,8,1,42]]
  clavier={}
  course=s.machine=='ste' && s.zone=='us'
  if course
    marche=[[t,8],[t+8,8,1,23]]
  elsif s.machine=='ste'
    marche=[]
    clavier[t]=0x4d
  end
  gestes=RouteValbrume.gestes([[29,128,1,10],[89,128,7],[200,8,1,118],
    [342,4],[350,4,1,41],[393,2,1,7],[406,2,1,18],[430,4,1,44],[710,8,1,14]],marche)
  a=s.parcours(t+57,gestes,%i[Vague PV AvanceRaid PasDroite X CameraX Mana Points PlanDemo Flacon Etat],
               clavier:clavier,maintien:43)
  mort=(1...a.size).find{|i|a[i-1][:PV]>0 && a[i][:PV]==0 && a[i][:Vague]==1}
  signal=a.index{|f|f[:AvanceRaid]>0}
  attente=s.zone=='us' ? 60 : 50
  raise "Wrong respite #{mort}..#{signal}" unless mort && signal && (signal-mort-attente).abs<=2
  raise 'Held right accepted' unless a[signal..317].all?{|f|f[:AvanceRaid]==2 && f[:PasDroite]==0}
  raise 'Left or idle advanced wave' unless a[325..709].all?{|f|f[:AvanceRaid]==1 && f[:PasDroite]==0}
  raise 'Standing pickup' unless a[320].values_at(:Mana,:Flacon)==[0,2]
  raise 'Short crouch picked up potion' unless a[404].values_at(:Mana,:Flacon)==[0,2]
  raise 'Pickup without crouch' unless a[406..424].any?{|f|f[:Etat]==5 && f[:Mana]==1}
  raise 'Lost pickup or repeated bonus' unless a[700][:Mana]==1 && a[signal..t].map{|f|f[:Points]}.uniq.size==1
  raise 'Incomplete walk carried over' unless a[720][:PasDroite].between?(6,12) && a[740][:PasDroite]==0
  depart=a.index{|f|f[:Vague]==2}
  raise 'Idle advanced wave' unless a[740..t].all?{|f|f.values_at(:PlanDemo,:Vague,:PasDroite)==[0,1,0]}
  depart_prevu=t+(course ? 25 : 33)
  raise 'Missing fresh start' unless depart && (depart-depart_prevu).abs<=3 && a[depart][:AvanceRaid]==0
  position=->(f){f[:X]+f[:CameraX]}
  ancre=course ? t+8 : t
  raise 'Wrong distance' unless (position[a[depart]]-position[a[ancre]]).between?(32,33)
  puts "#{s.machine} #{s.zone}: respite, release, pickup, cancelled walk and right start OK"
end

def voyage(s)
  # Les deux premiers coups laissent une fiole. S’arrêter pour la prendre
  # puis appeler la seconde patrouille et finir le premier à la foudre.
  gestes=DEPART.merge(191=>128,197=>0,222=>128,228=>0,244=>8,248=>0,252=>8,267=>0,270=>2,291=>0,
                      341=>8,378=>0,411=>2,420=>136,425=>0,491=>128,499=>0)
  a=s.parcours(560,gestes,ETAT)
  raise 'Missing mana drop' unless a.any?{|r|r[:Flacon]==2 && r[:Mana]==0}
  raise 'Missing pickup' unless a.any?{|r|r[:Mana]==1 && r[:Flacon]==0}
  raise 'No wave checkpoint' unless a.any?{|r|r[:Vague]==2 && r[:ManaVague]==1}
  raise 'Missing magic attack' unless a.any?{|r|r[:Tempete]>0 && r[:ForceSort]==1 && r[:Mana]==0}
  raise 'Missing healing drop' unless a.any?{|r|r[:Flacon]==1}
  puts "#{s.machine}: ground pickup, stored crystal, spell and health drop OK"
end

# Entrer au marché depuis une sauvegarde étendue. Un tonneau arrive
# pendant la marche, puis le coffre immobilise le décor jusqu'au coup.
def marche(s)
  File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(6,23,96250,butin:33200))
  commandes={29=>128,39=>0,89=>128,97=>0,550=>8,1240=>0,1276=>128,1282=>0,
             1315=>8,1420=>9,1433=>8,1460=>0}
  a=s.parcours(2050,commandes,%i[Bilan Panneau Vague Quartier ObjetPort RestePiste X ObstacleX
    Coeurs Mana Points Reprises PauseRecit AvanceRaid CameraX PV PV2 NiveauDepart RecordComplet Record])
  raise 'Lost market selection' unless a[545].values_at(:NiveauDepart,:Quartier,:Vague,:Bilan)==[6,1,1,0]
  raise 'Wrong record' unless (a[545][:RecordComplet]<<16)+a[545][:Record]==96250
  raise 'No barrel damage' unless a[545][:Coeurs]==8 && a[920][:Coeurs]==7
  attente=a[950..1265]
  raise 'Walked through a chest' unless attente.all?{|f|f[:ObstacleX]-f[:X]==28 &&
    f.values_at(:ObjetPort,:RestePiste,:Points,:PV,:PV2,:AvanceRaid)==[1,2,50,0,0,0]} &&
    attente.map{|f|f[:CameraX]}.uniq.size==1
  raise 'Chest did not open' unless a[1276..1315].any?{|f|f[:ObjetPort]==2 && f[:Reprises]==4} && a[1315][:ObjetPort]==10
  raise 'Missed high coin' unless a[1480].values_at(:ObjetPort,:Mana,:Points,:PV,:PV2)==[0,0,100,3,2]
  reprise=a.drop(1480).find{|f|f[:Reprises]==3 && f[:Coeurs]==8 && f[:Bilan]==0}
  raise 'Lost loot or repeated passage' unless reprise &&
    reprise.values_at(:Quartier,:Vague,:ObjetPort,:Mana,:Points,:PV,:PV2)==[1,1,0,0,100,3,2]
  puts "#{s.machine}: market, barrel hit, chest, high coin and fight retry with loot OK"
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
  # Dépenser les deux cristaux sur la quatrième vague puis ouvrir la
  # garde du dernier vétéran avec deux coups bas avant les frappes.
  debut=RouteValbrume::CHAMPS.take_while{|t,*_|t<1055}
  gestes=RouteValbrume.gestes(debut,[[1090,2,1,6],[1099,132,1,6],[1370,8,1,38],
    [1420,128,12],[1605,130,2,5,26],[1657,128,10],[1866,8,1,38],[2190,1],[2240,128]])
  a=s.parcours(2380,gestes,ETAT,clavier:{2140=>1,2150=>129},ecriture:true)
  raise 'Lost legacy score' unless a[50][:Record]==8350
  raise 'Missing level unlock' unless a[2110].values_at(:Secteur,:NiveauMax,:Reprises)==[2,2,3]
  raise 'Two-crystal attack missing' unless a.any?{|r|r[:Tempete]>0 && r[:ForceSort]==2}
  raise 'Profile overwritten' unless File.binread(fichier)==ancien
  sauve=File.binread("#{s.dossier}/VALBRM2.SAV")
  raise 'Invalid save or CRC' unless sauve==SondeValbrume.profil(2,8,8350)
  b=s.parcours(250,DEPART,ETAT)
  raise 'Forest not playable' unless b.last.values_at(:NiveauDepart,:Secteur,:Record)==[2,2,8350]
  puts "#{s.machine}: normal fields cleared, two crystals, quit, legacy record and forest restart OK"
end

# Après un tour complet, passer le pont une seconde fois, quitter
# la visite au manche, la rappeler avec D et lancer le phare avec Feu.
# Le profil V4 dépasse 65 535 et ne doit pas perdre son mot haut.
def tour(s)
  hz=s.zone=='us' ? 60 : 50
  fin=150*hz
  sortie=fin+24*hz
  File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(11,100,103625,butin:34800))
  gestes={sortie=>4,sortie+9=>0,sortie+135=>128,sortie+145=>0,sortie+215=>128,sortie+222=>0}
  a=s.parcours(sortie+700,gestes,%i[Bilan PlanDemo Vague Quartier SeuilDemo VueVisite Port
    Panneau NiveauDepart NiveauMax PauseRecit ObjetPort RecordComplet Record],clavier:{sortie+60=>0x20},maintien:10)
  plans=a.take(sortie).chunk{|f|f[:PlanDemo]}.map{|i,z|[i,z.size]}
  ordre=[0,1,2,3,4,13,21,22,23,24,25,26,1,2,3]
  raise "Wrong demo sequence #{plans}" unless plans.map(&:first)==ordre
  raise 'Unexpected idle delay' unless (plans.first.last-30*hz).abs<=1
  duree=plans[1,11].sum(&:last)
  raise "Wrong demo length #{duree}" unless (duree-120*hz).abs<=1
  raise 'Short scene' unless plans[1,11].all?{|_,t|t.between?(10*hz,11*hz+1)}
  raise 'Bridge still cached' unless a[sortie+50].values_at(:VueVisite,:PlanDemo,:Bilan)==[0,0,3]
  raise 'D did not restart the tour' unless a[sortie+120][:PlanDemo]==1
  raise 'Fire did not reach menu' unless a[sortie+200][:Panneau]==1
  f=a.last
  raise "Bad saved stage #{f}" unless f.values_at(:NiveauDepart,:NiveauMax,:Quartier,:Vague,:Bilan,:ObjetPort)==[11,11,6,1,0,10]
  raise 'High score truncated' unless (f[:RecordComplet]<<16)+f[:Record]==103625
  puts "#{s.machine} #{s.zone}: 11 levels in #{duree} ticks, bridge, title, D, menu and saved beacon OK"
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
    garde(s)
    titre(s)
    ecole(s,machine=='ste')
    repit(s)
    voyage(s)
    vies(s)
    progression(s)
    profil(s)
    delai(s)
    marche(s) if machine=='st'
    tour(s) if machine=='ste'
  end
  SondeValbrume.essai(machine,'us') do |s|
    garde(s)
    repit(s)
    delai(s)
    tour(s) if machine=='st'
  end
end
