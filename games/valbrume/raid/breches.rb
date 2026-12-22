# Les passages sont joués au manche depuis le choix du niveau. La charge
# ne doit pas distribuer les bonus du reste du parcours ni la prime.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

r=RouteValbrume
sondes=%i[Quartier Vague Breche ObjetPort RestePiste AlertePort PV PV2 PV3 PV4 T2 T3
          Coeurs FoudrePrete Points Artificier Reprises AvanceRaid Mana]
SondeValbrume.essai('st') do |s|
  [877,1095,902,658,666,963].each_with_index do |t,i|
    q=i+1
    File.binwrite("#{s.dossier}/VALBRM1.SAV",SondeValbrume.profil(5+q,23,96250,butin:33200))
    g={29=>128,39=>0,89=>128,97=>0}.merge(r.marche(255,5*i))
    g.select!{|a,_|a<t}
    if q==4 || q==6
      g.merge!(t=>9,t+8=>137,t+17=>8,t+34=>0)
    else
      g.merge!(t+40=>128,t+96=>0)
    end
    a=s.parcours(t+(q==3 ? 1400 : 160),g,sondes)
    j=a.index{|x|x[:Breche]==q && x[:ObjetPort]==0 && x[:AlertePort]==q+2}
    raise "Missing shortcut #{q} #{a.last}" unless j && j.between?(t,t+125)
    f=a[j+1]
    raise "Unexpected loot #{q}" unless f[:RestePiste]==0 && f[:Points]==a[t][:Points]
    case q
    when 1,6
      raise "Thunder missing #{q}" unless f[:FoudrePrete]==1
    when 2
      raise 'Missing crew delay' unless f[:PV3]==3 && f[:T3]>120
    when 3
      raise 'Foundry still armed' unless f.values_at(:PV2,:PV3,:PV4,:Artificier)==[4,3,0,0]
      retry_frame=a.find{|x|x[:Reprises]==3 && x[:PV2]==4}
      raise 'Lost shortcut on retry' unless retry_frame &&
        retry_frame.values_at(:Breche,:PV4,:ObjetPort,:Points)==[3,0,0,f[:Points]]
    when 4
      raise 'Rockfall missed' unless f.values_at(:PV2,:PV3)==[3,2] && f[:Coeurs]==6
    when 5
      raise 'Wrong side of gate' unless f.values_at(:PV,:PV2,:PV4)==[4,0,1]
    end
    puts "st: shortcut #{q} at tick #{j} OK"
  end
end
