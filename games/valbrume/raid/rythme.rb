# Les bancs 22 à 27 chargent les vrais quartiers et commencent à la
# patrouille choisie, après le déplacement de 32 pixels vers la droite.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

# Démo jouée : seize séquences dans les quatre décors de la vallée, une
# course puis trois vagues chacune, conduites par le pilote automatique.
LIEUX_DEMO=[1,1,2,2,3,3,4,4,1,2,3,4,1,2,3,4].freeze
def demo(s)
  hz=s.zone=='us' ? 60 : 50
  a=s.parcours(31000,{},%i[Exhibition PhaseDemo RenvoiBombe Secteur Hauteur Etat X Coeurs Mode Rebond ForceSort
                           Tempete Generique Record NiveauMax PieceLibre CameraX Bilan],
               clavier:{55=>0x20},maintien:10)
  debut=a.index{|f|f[:Exhibition]==1}
  fin=a.index{|f|f[:Generique]==1}
  raise "Wrong demo length #{debut}..#{fin}" unless debut && fin && (fin-debut).between?(14000,30000)
  jeu=a[debut...fin]
  suite=jeu.map{|f|f[:Exhibition]}.chunk(&:itself).map(&:first)
  raise "Wrong demo sequence #{suite}" unless suite==(1..16).to_a
  jeu.chunk{|f|f[:Exhibition]}.each do |n,trames|
    course=trames.take_while{|f|f[:PhaseDemo]==0}
    combat=trames.drop(course.size)
    raise "Wrong place in sequence #{n}" unless trames.last[:Secteur]==LIEUX_DEMO[n-1]
    # La course reprend l'écran titre : Bram à l'abscisse 109, un pixel
    # de sol par top, puis les deux coureurs s'affolent et sortent.
    raise "No run before fight #{n}" unless course.size.between?(370,400) &&
      # La toute première trame peut encore porter la caméra du titre.
      (course.last[:CameraX]-course[5][:CameraX])%73728>=340 &&
      course.drop(5).all?{|f|f[:X]==109}
    raise "No fight in sequence #{n}" unless combat.size>=200 && combat.all?{|f|f[:PhaseDemo]==1}
  end
  raise 'Bram fell during the demo' if jeu.any?{|f|f[:Coeurs]==0 || f[:Bilan]==2}
  # Toutes les techniques de Bram doivent passer à l'écran.
  {27=>'Neutral combo',29=>'Thrust',19=>'Uppercut',18=>'Low kick',20=>'Charged blow',
   31=>'Backhand',6=>'Shield'}.each do |etat,nom|
    raise "#{nom} missing" unless jeu.any?{|f|f[:Etat]==etat}
  end
  raise 'Dive missing' unless jeu.any?{|f|f[:Etat]==30 && f[:Hauteur]>=19}
  raise 'Leap missing' unless jeu.any?{|f|f[:Rebond]!=0 && f[:Hauteur]>=12}
  raise 'Enemy guard missing' unless jeu.any?{|f|f[:Mode]==7}
  raise 'Bomb return missing' unless jeu.any?{|f|f[:RenvoiBombe]>0}
  raise 'Storm missing' unless jeu.any?{|f|f[:ForceSort]==3 && f[:Tempete]>0}
  raise 'Demo affected profile' unless a[fin].values_at(:Generique,:Record,:NiveauMax)==[1,0,1]
  raise 'Stray coin in combat demo' if jeu.any?{|f|f[:PieceLibre]!=0}
  puts "#{s.machine} #{hz} Hz: sixteen runs and fights in #{fin-debut} ticks, twelve techniques OK"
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
