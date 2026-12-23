# Entrées réelles, d'abord dans les champs puis sur le marché déverrouillé.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,'uk',18) do |s|
    a=s.parcours(45,{12=>2,36=>0},%i[Coeurs Flacon PriseFlacon])
    raise 'Wrong red potion' unless a.any?{|f|f[:PriseFlacon]==9 && f[:Coeurs]==5} &&
      a.last.values_at(:Coeurs,:Flacon)==[6,0]
  end
  SondeValbrume.essai(machine) do |s|
    depart={29=>128,39=>0,89=>128,97=>0}
    champs=%i[X Etat Hauteur Coeurs Mana Points Reprises PieceLibre ObjetPort ObstacleX ChuteOr CameraX
              SurCoffre SonActif Quartier]
    piece=s.parcours(165,depart.merge(132=>9,158=>0),champs)
    or_libre=piece.select{|f|f[:PieceLibre]==1}
    # La pièce jaillit du sol à sa place, puis ne bouge plus dans le décor.
    raise 'Coin did not rise from the ground' unless or_libre.first[:ChuteOr]>=40 &&
      or_libre.each_cons(2).all?{|u,v|v[:ChuteOr]<=u[:ChuteOr]} && or_libre.any?{|f|f[:ChuteOr]==0}
    raise 'Coin slid over the ground' unless or_libre.map{|f|(f[:CameraX]+f[:ObstacleX])%65536}.uniq.size==1
    raise 'Wrong coin reward' unless piece.last.values_at(:PieceLibre,:Points,:Mana,:Coeurs)==[2,50,0,6]
    suite=s.parcours(234,depart.merge(132=>9,158=>0,201=>9,229=>0),champs)
    # Trois pièces se suivent : la troisième attend après la deuxième.
    raise 'Second coin missing' unless suite.any?{|f|f[:PieceLibre]==2} &&
      suite.last.values_at(:PieceLibre,:Points,:Mana,:Coeurs)==[3,100,0,6]
    coup=s.parcours(175,depart.merge(130=>1,143=>129,151=>0),champs)
    raise 'Silent dive' unless coup.any?{|f|f[:Hauteur]>0 && f[:Etat]==30 && f[:SonActif]==23}
    File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(6,23,96250,butin:33200))
    marche=depart.merge(RouteValbrume.marche(255,0))
    a=s.parcours(1045,marche,champs)
    raise 'Missed barrel' unless a.any?{|f|f[:ObjetPort]==6 && f[:Hauteur]>=31}
    raise 'No open chest' unless a.any?{|f|f[:ObjetPort]==2 && f[:Reprises]==4}
    raise 'Wrong loot' unless a.last.values_at(:ObjetPort,:Reprises,:Mana,:Points,:Coeurs)==[0,4,0,100,6]
    # Le fût doit rouler derrière Bram lorsque le coffre arrive, puis
    # le coffre ouvert doit rester sur la piste pendant la pièce haute.
    suivi=s.parcours(985,marche,%i[ObjetPort NbPieges Pieges CameraX])
    raise 'Barrel vanished behind Bram' unless suivi[805][:ObjetPort]==1 &&
      suivi[805][:NbPieges]==1 && suivi[805][:Pieges].between?(95,145) &&
      suivi[805][:Pieges]+suivi[805][:CameraX]<suivi[790][:Pieges]+suivi[790][:CameraX]
    raise 'Open chest vanished' unless suivi.last.values_at(:ObjetPort,:NbPieges)==[10,2]
    retour=marche.select{|k,_|k<610}.merge(625=>9,655=>8,702=>4,765=>0)
    piece_sol=s.parcours(805,retour,%i[ObjetPort Points NbPieges])
    raise 'Missed coin lost or counted twice' unless piece_sol[700].values==[6,0,1] &&
      piece_sol.last[:Points]==50
    sol=s.parcours(810,marche.select{|k,_|k<750},champs)
    raise 'Harmless barrel' unless sol.last[:Coeurs]==5
    # Le fût renvoyé traverse le bord droit, puis le coffre chargé
    # lance la patrouille avec un point de moins sur la première cible.
    retour_fut=marche.select{|k,_|k<750}.merge(749=>130,762=>8,910=>128,970=>0)
    fut=s.parcours(1040,retour_fut,champs+%i[RetourFut Tonneau PV PV2 Breche Exploits])
    vol=fut.select{|f|f[:RetourFut]==1}
    raise 'No barrel return' unless vol.size>=10 && vol.last[:ObstacleX]>315
    raise 'Barrel came back' unless vol.each_cons(2).all?{|a,b|a[:ObstacleX]<=b[:ObstacleX]} &&
      fut.drop_while{|f|f[:RetourFut]!=1}.drop_while{|f|f[:RetourFut]==1}.none?{|f|f[:ObjetPort]==6}
    choc=fut.find{|f|f[:PV]>0 && f[:PV2]>0}
    raise 'Wrong barrel damage or bonus' unless choc &&
      choc.values_at(:Tonneau,:Coeurs,:PV,:PV2,:Breche,:Exploits,:Points)==[1,6,2,2,1,1,450]
    moyen=s.parcours(810,retour_fut.merge(749=>136),%i[Etat RetourFut Coeurs Points ObjetPort])
    raise 'Forward kick failed' unless moyen.any?{|f|f[:Etat]==18 && f[:RetourFut]==1} &&
      moyen.last.values_at(:Coeurs,:Points,:ObjetPort)==[6,450,1]
    g=marche.select{|k,_|k<877}.merge(878=>9,898=>1,913=>0,933=>1,958=>0)
    b=s.parcours(980,g,champs)
    raise 'Unstable lid' unless b[914..930].all?{|f|f.values_at(:SurCoffre,:Hauteur)==[1,32]}
    raise 'Lost jump height' unless b.map{|f|f[:Hauteur]}.max==56
    raise 'Chest opened by boots' unless b.last.values_at(:SurCoffre,:ObjetPort,:Reprises)==[1,1,3]
    plongeon=s.parcours(985,g.merge(946=>129,960=>0),champs)
    raise 'Dive failed to open chest' unless plongeon.any?{|f|
      f[:ObjetPort]==2 && f[:Etat]==30 && f[:Reprises]==4
    } && plongeon.last.values_at(:SurCoffre,:Hauteur,:ObjetPort,:Reprises)==[0,0,10,4]
    # Même approche pour la première flamme et la première pointe de glace.
    {8=>9,9=>5}.each do |niveau,suite|
      File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(niveau,23,96250,butin:33200))
      avance=depart.merge(255=>8,297=>0,551=>8)
      sondes=%i[Coeurs NbPieges ObjetPort]
      pied=s.parcours(740,avance.merge(660=>130,670=>8),sondes)
      raise "Low kick failed in level #{niveau}" unless pied.last.values_at(*sondes)==[6,0,suite]
      retour=avance.merge(658=>9,676=>8,698=>4)
      saut=s.parcours(765,retour,sondes)
      raise "Lost trap in level #{niveau}" unless saut[698].values_at(*sondes)==[6,1,suite] && saut.last[:Coeurs]==5
      brise=s.parcours(765,retour.merge(708=>130,720=>4),sondes)
      raise "Cannot break trap on return in level #{niveau}" unless brise.last[:Coeurs]==6
    end
    puts "#{machine}: red potion, low kick, jumping and returning over fire and ice OK"
    puts "#{machine}: coins, diving sound, rolling barrel, chest, extra life and raised jump OK"
  end
end
