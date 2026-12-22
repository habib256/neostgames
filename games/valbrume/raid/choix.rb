# Deux décisions au même embranchement du marché, sans écrire en mémoire.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

r=RouteValbrume
ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine) do |s|
    File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(6,23,96250,butin:33200))
    depart={29=>128,39=>0,89=>128,97=>0}.merge(r.marche(255,0),r.gestes([[1066,128,6],[1160,130,2,6,30]]))
    etat=%i[Quartier Vague AvanceRaid ObjetPort RestePiste Coeurs Reprises Points
            Mana ManaVague Ruban PV PV2 PV3 PV4 GestesVus Charge DefiPort AlertePort Alarmes FaitLieu Mode Mode3 RenvoiBombe DureeBond PrimesVague FoudrePrete]
    # Les coups précédant l'invite ne doivent pas appeler les renforts.
    a=s.parcours(2850,depart.merge(1350=>8,1354=>0,1358=>8,1380=>0),etat)
    raise 'No fork after the market' unless a[1340].values_at(:Vague,:AvanceRaid,:Mana)==[1,1,0]
    raise 'Rush opened too early' unless a[1360][:Vague]==1
    raise 'No immediate ambush' unless a[1380].values_at(:Vague,:ObjetPort,:PV,:PV2,:PV3,:PV4,:Charge,:DefiPort)==[2,0,3,3,2,0,0,2]
    raise 'Supplies on short route' unless a.drop(1340).all?{|f|f[:ObjetPort]==0} && a[1380][:Points]==a[1340][:Points]
    reprise=a.find{|f|f[:Reprises]==3 && f[:Vague]==2 && f[:Coeurs]==5}
    raise 'Retry changed the chosen route' unless reprise && reprise.values_at(:Vague,:PV,:PV2,:PV3,:PV4,:DefiPort,:Mana)==[2,3,3,2,0,2,a[1380][:ManaVague]]
    raise 'No backup on failure' unless a.any?{|f|f[:AlertePort]==2 && f[:PV3]>0 && f[:Mode3]!=5}

    # La pause conserve le temps restant, les marques et la sentinelle.
    attente=s.parcours(1650,depart.merge(1350=>8,1354=>0,1358=>8,1380=>0),
      %i[Suspendu T3 DefiPort AlertePort SansFaute Exploits],
      clavier:{1420=>0x19,1490=>0x19},maintien:10)
    pause=attente.select{|f|f[:Suspendu]!=0}
    raise 'Ambush advanced on pause' unless pause.size.between?(67,73) &&
      pause.uniq.size==1 && pause.first[:T3]>0 && pause.first[:DefiPort]==2
    raise 'Ambush did not resume' unless attente.last.values_at(:Suspendu,:DefiPort,:AlertePort)==[0,0,2]

    # Une seule course par vague. Briser la garde, renvoyer le tonnelet,
    # puis bloquer au dernier instant et porter le marteau en vol.
    course=[[10,8],[18,8,1,22]]
    serie=depart.dup
    [[[106,130,1,6],[133,128,5]],[[147,130,1,6]],
     [[115,132,1,7],[122,128,1,18],[140,8,1,6],[146,136,1,7]]].each_with_index do |coups,i|
      serie.merge!(r.gestes(course,coups).transform_keys{|t|1340+i*300+t})
    end
    c=s.parcours(2310,serie.merge(2250=>8,2290=>0),etat)
    raise 'Merchant chest missing' unless c.last.values_at(:Vague,:Alarmes,:FaitLieu,:ObjetPort)==[5,3,1,1]
    (2..4).each do |v|
      vague=c.select{|f|f[:Vague]==v}
      raise "Missing challenge #{v}" unless vague.any?{|f|f[:DefiPort]==v}
      raise "Backup called #{v}" unless vague.last.values_at(:AlertePort,:AvanceRaid,:Coeurs,:Reprises)==[1,1,5,4]
      raise "Visible reserve #{v}" if vague.any?{|f|f[:PV3]>0 && f[:Mode3].between?(1,4)}
    end
    raise 'No guard break' unless c.any?{|f|f[:Vague]==2 && f[:PrimesVague]==1}
    raise 'No return' unless c.any?{|f|f[:Vague]==3 && f[:RenvoiBombe]==1}
    raise 'No flying counter' unless c.any?{|f|f[:Vague]==4 && f[:PrimesVague]==8}

    # Une alerte manquée ne condamne pas la vague. Laisser entrer
    # l'escorte, puis dépenser la magie conservée depuis le marché.
    if machine=='st'
      [[234,132],[234,132],[255,136]].each_with_index do |(t,sens),i|
        debut=1340+i*300
        g=serie.merge(1218=>8,1260=>0,1263=>2,1280=>0).select{|date,_|date<debut}
        riposte=[[t,2,1,6],[t+9,sens,1,6],[t+91,130,2,5,26],[t+152,128,10]]
        g.merge!(r.gestes(course,riposte).transform_keys{|date|date+debut})
        secours=s.parcours(debut+t+400,g,etat)
        raise "Failed challenge blocked wave #{i+2}" unless
          secours.last.values_at(:Vague,:AlertePort,:AvanceRaid,:Reprises)==[i+2,2,1,4]
      end
    end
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
    raise 'Missing clean route bonus' unless arrivee && arrivee[:Ruban]==10 &&
      arrivee[:Points]-b[1340][:Points]==550 && arrivee[:ManaVague]==1
    # Continuer à pied en supprimant seulement le dernier saut.
    dernier=marche.select{|_,j|j==9}.keys.max
    sans_piece=marche.select{|t,_|t<dernier}
    c=s.parcours(2090,approche.merge(sans_piece),etat)
    rate=c.find{|f|f[:Vague]==2 && f[:PV]>0}
    raise 'Missed coin charged hammer' unless rate && rate[:FoudrePrete]==0 &&
      rate[:Points]==arrivee[:Points]-50
    puts "#{machine}: duel, bomb, arrow, retry, clean detour and final coin OK"
  end
end
