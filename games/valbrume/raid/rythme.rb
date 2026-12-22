# Les bancs 22 à 27 chargent les vrais quartiers et commencent à la
# patrouille choisie, après le déplacement de 32 pixels vers la droite.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

def demo(s)
  hz=s.zone=='us' ? 60 : 50
  a=s.parcours(180*hz+120,{},%i[PlanDemo RenvoiBombe Points Secteur Hauteur Etat SensFleche FlecheX X PV4 Coeurs Exhibition AttentePasse TraceVol Mode Mode2 PV2 Charge ForceSort Tempete Generique Record NiveauMax PieceLibre],
               clavier:{55=>0x20},maintien:10)
  debut=a.index{|f|f[:PlanDemo]==1}
  fin=a.index{|f|f[:Generique]==1}
  raise "Wrong demo length #{debut}..#{fin}" unless debut && fin && (fin-debut-180*hz).abs<=1
  [1,215,390,620].each do |depart|
    pause=a.select{|f|f[:Exhibition]==depart && f[:AttentePasse]>0}
    # La copie des quais et la restauration du pont consomment des VBL
    # avant le premier dessin. Vérifier le compteur et le temps visible.
    puts "#{s.machine} #{hz} Hz: fight #{depart}, #{pause.size} lead-in frames"
    raise "Wrong lead-in #{depart}" unless pause.size.between?(hz,hz*3/2+2)
    raise "Bram moved early at #{depart}" unless pause.drop(3).all?{|f|f[:X]==160 && f[:Charge]==0}
  end
  vols=a.select{|f|f[:Exhibition]>0 && f[:TraceVol]>0}.map{|f|f[:TraceVol]/160}
  raise "Unexpected flock altitude #{vols.minmax}" unless vols.minmax==[42,49]
  # Une sonde peut tomber au milieu de la copie des quais.
  sequence=a[debut...fin].filter_map do |f|
    if f[:PlanDemo]>0
      f[:PlanDemo]
    elsif f[:Exhibition]>0
      :fight
    end
  end.chunk(&:itself).map(&:first)
  raise "Wrong demo sequence #{sequence}" unless sequence==
    [1,2,:fight,3,4,13,:fight,21,22,23,:fight,24,25,26,:fight]
  puts "#{s.machine} #{hz} Hz: eleven runs and four fights in #{fin-debut} frames OK"
  raise 'Uppercut missing' unless a.any?{|f|f[:Mode]==10 && f[:PV2]==2}
  raise 'Hammer missing' unless a.any?{|f|f[:Charge]>=48} && a.any?{|f|f[:Mode2]==12 && f[:Exhibition].between?(125,214)}
  bois=a.select{|f|f[:Secteur]==2 && f[:Exhibition].between?(215,389)}
  raise 'Arrow jump missing' unless bois.any?{|f|f[:Hauteur]>28 && f[:SensFleche]!=0 && (f[:X]-f[:FlecheX]).abs<5}
  raise 'Dive missing' unless bois.any?{|f|f[:Etat]==30 && f[:Hauteur]>0} &&
    bois.any?{|f|f[:PV4]==0 && f[:Coeurs]==6 && f[:Exhibition]>310}
  raise 'Missing dive bonus' unless bois.any?{|f|f[:PV4]==0 && f[:Points]==1150}
  bombe=a.select{|f|f[:Exhibition].between?(390,619)}
  raise 'Bomb return missing' unless bombe.any?{|f|f[:RenvoiBombe]==1 && f[:Etat]==18} &&
    bombe.any?{|f|f[:PV4]==0 && f[:Points]==650}
  raise 'Demo took damage' if a.any?{|f|f[:Exhibition]>1 && f[:Coeurs]!=6}
  raise 'Storm missing' unless a.any?{|f|f[:ForceSort]==3 && f[:Tempete]>0}
  raise 'Demo affected profile' unless a.last.values_at(:Generique,:Record,:NiveauMax)==[1,0,1]
  raise 'Stray coin in combat demo' if a.any?{|f|f[:Exhibition]>0 && f[:PieceLibre]!=0}
end

ENV.fetch('MACHINES','st ste').split.each do |machine|
  SondeValbrume.essai(machine,'us'){|s|demo(s)}
  SondeValbrume.essai(machine) do |s|
    demo(s)
    a=s.parcours(185,{},%i[Bilan PlanDemo PieceLibre],clavier:{55=>0x2f},maintien:10)
    raise 'Demo not running' unless a.last[:PlanDemo]>0
    raise 'Stray coin on title or demo' if a.drop(8).any?{|f|f[:PieceLibre]!=0}
  end
  SondeValbrume.essai(machine,'uk',21) do |s|
    a=s.parcours(145,{8=>128,60=>0},%i[Mode A PV PV2 Mode2 A2 Dir2 Gel SonActif])
    raise 'Missing heavy impact' unless a.any?{|f|f[:SonActif]==27 && f[:Gel]>0}
    raise 'Missing knockback' unless a.any?{|f|f[:Mode]==11 && f[:A]>230}
    raise 'Missing collision' unless a.any?{|f|f[:Mode]==12 && f[:PV2]==2}
    raise 'Missing rebound at edge' unless a.any?{|f|f[:Mode2]==12 && f[:A2]==280 && f[:Gel]>0} &&
      a.any?{|f|f[:Mode2]==12 && f[:Dir2]==1 && f[:A2]<270}
    raise 'Duplicate collision' unless a.last.values_at(:Mode,:PV,:PV2)==[0,0,2]
    puts "#{machine}: title, demo and charged knockback OK"
  end
  SondeValbrume.essai(machine,'uk',31) do |s|
    a=s.parcours(185,{8=>128,60=>0},%i[Mode Mode2 Mode3 PV PV2 PV3 Points])
    raise 'No momentum transfer' unless a.any?{|f|f[:Mode]==12 && f[:Mode2]==13 && f[:PV3]==3}
    raise 'Incorrect chain or duplicate reward' unless
      a.last.values_at(:Mode,:Mode2,:Mode3,:PV,:PV2,:PV3,:Points)==[0,0,0,0,2,2,1550]
    puts "#{machine}: three targets, two collisions and landing OK"
  end
  [3,3,1,2,3,4].each_with_index do |v,i|
    SondeValbrume.essai(machine,'uk',22+i) do |s|
      n=5*i+v
      piste=Pistes::PASSAGES[n].first.split
      g=RouteValbrume.marche(6,n).transform_keys{|t| t==6 ? t : t-34}
      a=s.parcours(piste.empty? ? 130 : g.keys.max+60,piste.empty? ? {} : g,
                   %i[Quartier Vague ObjetPort RestePiste Coeurs PV PV2 PV3 PV4 Capitaine])
      raise "Wrong patrol #{n}" unless a.last.values_at(:Quartier,:Vague)==[i+1,v+1]
      raise "Unexpected path #{n}" unless a.drop(3).map{|f|f[:RestePiste]}.uniq==piste.size.downto(0).to_a
      f=a.drop(3).find{|z|z[:ObjetPort]==0 && z[:PV]>0}
      attendu=Pistes::PASSAGES[n].values_at(1,3,5,7).map(&:abs)
      # La pièce du chantier est prise avant la fermeture du délai.
      attendu[3]=0 if n==8
      raise "Missing crew #{n}: #{f}" unless f && f.values_at(:PV,:PV2,:PV3,:PV4)==attendu
      raise 'Missing captain' if i==5 && f[:Capitaine]!=1
      raise "Unavoidable hit #{n}" unless f[:Coeurs]==6
      puts "#{machine}: district #{i+1}, patrol #{v+1}, #{piste.size} objects OK"
    end
  end
end
