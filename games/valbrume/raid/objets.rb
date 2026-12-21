# Entrées réelles, d'abord dans les champs puis sur le marché déverrouillé.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,'uk',18) do |s|
    a=s.parcours(45,{12=>2,36=>0},%i[Coeurs Flacon PriseFlacon])
    raise 'Wrong red potion' unless a.any?{|f|f[:PriseFlacon]==9 && f[:Coeurs]==4} &&
      a.last.values_at(:Coeurs,:Flacon)==[5,0]
  end
  SondeValbrume.essai(machine) do |s|
    depart={29=>128,39=>0,89=>128,97=>0}
    champs=%i[X Etat Hauteur Coeurs Mana Points Reprises PieceLibre ObjetPort
              SurCoffre SonActif Quartier]
    piece=s.parcours(165,depart.merge(132=>9,158=>0),champs)
    raise 'No early coin' unless piece.any?{|f|f[:PieceLibre]==1}
    raise 'Wrong coin reward' unless piece.last.values_at(:PieceLibre,:Points,:Mana,:Coeurs)==[0,50,0,8]
    coup=s.parcours(175,depart.merge(130=>1,143=>129,151=>0),champs)
    raise 'Silent dive' unless coup.any?{|f|f[:Hauteur]>0 && f[:Etat]==30 && f[:SonActif]==23}
    File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(6,23,96250,butin:33200))
    marche=depart.merge(RouteValbrume.marche(255,0))
    a=s.parcours(1045,marche,champs)
    raise 'Missed barrel' unless a.any?{|f|f[:ObjetPort]==6 && f[:Hauteur]>=31}
    raise 'No open chest' unless a.any?{|f|f[:ObjetPort]==2 && f[:Reprises]==4}
    raise 'Wrong loot' unless a.last.values_at(:ObjetPort,:Reprises,:Mana,:Points,:Coeurs)==[0,4,0,100,8]
    sol=s.parcours(810,marche.select{|k,_|k<750},champs)
    raise 'Harmless barrel' unless sol.last[:Coeurs]==7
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
      raise "Low kick failed in level #{niveau}" unless pied.last.values_at(*sondes)==[8,0,suite]
      retour=avance.merge(658=>9,676=>8,698=>4)
      saut=s.parcours(765,retour,sondes)
      raise "Lost trap in level #{niveau}" unless saut[698].values_at(*sondes)==[8,1,suite] && saut.last[:Coeurs]==7
      brise=s.parcours(765,retour.merge(708=>130,720=>4),sondes)
      raise "Cannot break trap on return in level #{niveau}" unless brise.last[:Coeurs]==8
    end
    puts "#{machine}: red potion, low kick, jumping and returning over fire and ice OK"
    puts "#{machine}: coins, diving sound, rolling barrel, chest, extra life and raised jump OK"
  end
end
