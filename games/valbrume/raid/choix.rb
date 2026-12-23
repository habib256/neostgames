# Le parcours du marché entre deux rencontres, sans écrire en mémoire.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

r=RouteValbrume
ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine) do |s|
    File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(6,23,96250,butin:33200))
    depart={29=>128,39=>0,89=>128,97=>0}.merge(r.marche(255,0),r.gestes([[1066,128,6],[1160,130,2,6,30]]))
    etat=%i[Quartier Vague AvanceRaid ObjetPort RestePiste Coeurs Reprises Points
            Mana ManaVague Ruban PV PV2 PV3 PV4 GestesVus Charge AlertePort FaitLieu Mode Mode3 RenvoiBombe DureeBond PrimesVague FoudrePrete]
    approche=depart.merge(1218=>8,1260=>0,1263=>2,1280=>0)
    marche=r.marche(1350,1)
    b=s.parcours(2180,approche.merge(marche),etat)
    suite=b.drop(1340).select{|f|f[:ObjetPort]>0}
    raise 'Supply route incomplete' unless suite.map{|f|f[:RestePiste]}.uniq==[5,4,3,2,1]
    trajet=suite.chunk{|f|f[:RestePiste]}.map{|_,lot|lot[lot.size/2][:ObjetPort]}
    raise 'Wrong market pickups' unless trajet==[10,9,6,6,10]
    raise 'Clearance not remembered' unless (suite.first[:GestesVus] & (1<<1))!=0
    arrivee=b.find{|f|f[:Vague]==2 && f[:PV]>0}
    # Seule la pièce située après les deux fûts électrise le marteau.
    raise 'Early market thunder' if suite.any?{|f|f[:RestePiste]>1 && f[:FoudrePrete]!=0}
    raise 'Final coin did not charge hammer' unless arrivee && arrivee[:FoudrePrete]==1
    # 400 de parcours et trois pièces de piste. La pièce de la première
    # rencontre est semée dès son début : elle ne compte plus ici.
    gain=arrivee && arrivee[:Points]-b[1340][:Points]
    raise "Missing clean route bonus #{arrivee&.values_at(:Ruban,:ManaVague)} #{gain}" unless arrivee && arrivee[:Ruban]==10 &&
      gain==550 && arrivee[:ManaVague]==1
    # Continuer à pied en supprimant seulement le dernier saut.
    dernier=marche.select{|_,j|j==9}.keys.max
    sans_piece=marche.select{|t,_|t<dernier}
    c=s.parcours(2090,approche.merge(sans_piece),etat)
    rate=c.find{|f|f[:Vague]==2 && f[:PV]>0}
    raise 'Missed coin charged hammer' unless rate && rate[:FoudrePrete]==0 &&
      rate[:Points]==arrivee[:Points]-50
    puts "#{machine}: market route, pickups, clean bonus and final coin OK"
  end
end
