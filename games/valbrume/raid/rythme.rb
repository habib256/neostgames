# Les bancs 22 à 27 chargent les vrais quartiers et commencent à la
# patrouille choisie, après le déplacement de 32 pixels vers la droite.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine) do |s|
    a=s.parcours(185,{},%i[Bilan PlanDemo PieceLibre],clavier:{55=>0x20},maintien:10)
    raise 'Demo not running' unless a.last[:PlanDemo]>0
    raise 'Stray coin on title or demo' if a.drop(8).any?{|f|f[:PieceLibre]!=0}
  end
  SondeValbrume.essai(machine,'uk',21) do |s|
    a=s.parcours(145,{8=>128,60=>0},%i[Mode A PV PV2 Gel SonActif])
    raise 'Missing heavy impact' unless a.any?{|f|f[:SonActif]==27 && f[:Gel]>0}
    raise 'Missing knockback' unless a.any?{|f|f[:Mode]==11 && f[:A]>230}
    raise 'Missing collision' unless a.any?{|f|f[:Mode]==12 && f[:PV2]==2}
    raise 'Duplicate collision' unless a.last.values_at(:Mode,:PV,:PV2)==[0,0,2]
    puts "#{machine}: title, demo and charged knockback OK"
  end
  [3,4,1,2,4,4].each_with_index do |v,i|
    SondeValbrume.essai(machine,'uk',22+i) do |s|
      n=5*i+v
      piste=Pistes::PASSAGES[n].first.split
      g=RouteValbrume.marche(6,n).transform_keys{|t| t==6 ? t : t-34}
      a=s.parcours(piste.empty? ? 130 : g.keys.max+60,piste.empty? ? {} : g,
                   %i[Quartier Vague ObjetPort RestePiste Coeurs PV PV2 PV3 PV4 Capitaine])
      raise "Wrong patrol #{n}" unless a.last.values_at(:Quartier,:Vague)==[i+1,v+1]
      raise "Unexpected path #{n}" unless a.drop(3).map{|f|f[:RestePiste]}.uniq==piste.size.downto(0).to_a
      f=a.drop(3).find{|z|z[:ObjetPort]==0 && z[:PV]>0}
      raise "Missing crew #{n}" unless f && f.values_at(:PV,:PV2,:PV3,:PV4)==Pistes::PASSAGES[n].values_at(1,3,5,7).map(&:abs)
      raise 'Missing captain' if i==5 && f[:Capitaine]!=1
      raise "Unavoidable hit #{n}" unless f[:Coeurs]==8
      puts "#{machine}: district #{i+1}, patrol #{v+1}, #{piste.size} objects OK"
    end
  end
end
