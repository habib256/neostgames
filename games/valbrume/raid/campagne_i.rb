# Traversée complète du premier disque sans accès direct, sans sondes
# d'écriture et sans instantané. Le seul périphérique utilisé est le manche.
require_relative 'sonde'
require_relative 'route_i'
Dir.chdir(File.expand_path('..',__dir__))

SondeValbrume.essai('st') do |s|
  champs=%i[Bilan Secteur Vague Port Reprises Coeurs NiveauMax Mana ForceSort
            Tempete Flacon Panneau RoiVie FilmMer Points PauseRecit Page
            FoudrePrete Foudre PrimesVague Action Etat Mode P PV PV2 PV3 PV4 Rebond
            Mode2 Mode4 ChuteFleche DureeBond TirsArcher Integrite Ruban AvanceRaid
            PasDroite Repit Artificier MecheBombe SouffleBombe RouleBombe RenvoiBombe Fuites
            Quartier ObjetPort AgeObjet RestePiste ScoreComplet Capitaine CoupsPhare EchoPhare Traversee GestesVus]
  a=s.parcours(45944,RouteValbrume.recit,champs)
  actif=a.select{|f|f[:Bilan]==0 && f[:Vague].between?(1,6) && f[:Coeurs]>0}
  niveaux=actif.map{|f|[f[:Port]==1 ? 5+f[:Quartier] : f[:Secteur],f[:Vague]]}.uniq
  trajet=(1..11).flat_map{|s| (1..(s==4 ? 6 : 5)).map{|v|[s,v]}}
  raise "Incomplete campaign #{niveaux}" unless niveaux==trajet
  # Le roi et les changements de quartier préparent le nouveau décor
  # entre la fin de la marche et l'ouverture de l'arène.
  departs=actif.each_index.select{|i|i>0 && actif[i-1][:AvanceRaid]>0 && actif[i][:AvanceRaid]==0}
  marches=departs.count do |i|
    r=actif[i-1]
    r[:PasDroite].between?(29,31) && actif[i,65].any?{|f|f[:Vague]!=r[:Vague]}
  end
  raise 'Skipped right walk' unless departs.size==54 && marches==54
  # Les trois entrées du récit doivent enseigner trois réponses distinctes.
  bois,ponts,porte=(2..4).map do |lieu|
    actif.select{|f|f.values_at(:Port,:Secteur,:Vague)==[0,lieu,1]}
  end
  raise 'Forest archer not alone' unless bois.first.values_at(:PV,:PV2,:PV3,:PV4)==[0,0,0,1] &&
    bois.all?{|f|f.values_at(:PV,:PV2,:PV3)==[0,0,0]}
  raise 'Missing staggered entry' unless ponts.any?{|f|f[:Mode]!=5 && f[:PV]>0 && f[:Mode2]==5} &&
    ponts.any?{|f|f[:Mode2]!=5 && f[:PV2]>0}
  raise 'Missing gate duel' unless porte.first.values_at(:PV,:PV2,:PV3,:PV4)==[6,0,0,0] &&
    porte.any?{|f|f[:Mode]==7}
  # Six PV, interruption et rupture, victoire et vague intacte.
  raise "Gate scoring changed" unless porte.last[:Points]-porte.first[:Points]==600+200+200+250+500
  gardes=actif.select{|f|f[:Port]==0 && f[:Artificier]==1 && f[:PV4]>0}
  raise 'Wrong grenadier patrols' unless gardes.map{|f|f.values_at(:Secteur,:Vague)}.uniq==[[2,3],[3,2],[3,4],[4,2],[4,3]]
  tireurs=actif.select{|f|f[:Port]==0 && f[:Artificier]==1 && f[:MecheBombe]>0}
  raise 'Missing throw' unless tireurs.map{|f|f[:RouleBombe]}.uniq.sort==[0,1]
  raise 'No returned bomb' unless actif.any?{|f|f[:RenvoiBombe]>0 && f[:MecheBombe]>0}
  raise 'No escape' unless actif.any?{|f|f[:Fuites]>0 && f[:Mode4]==8 && f[:MecheBombe]>0}
  raise 'Lost a retry' unless actif.map{|f|f[:Reprises]}.uniq==(3..9).to_a &&
    actif.each_cons(2).all?{|u,v|v[:Reprises]>=u[:Reprises]}
  raise 'Wrong unlock order' unless a.map{|f|f[:NiveauMax]}.uniq==(1..11).to_a
  raise 'Missing potions' unless actif.map{|f|f[:Flacon]}.uniq.sort==[0,1,2]
  raise 'Missing magic levels' unless actif.map{|f|f[:Mana]}.uniq.sort==[0,1,2,3]
  raise 'King not defeated' unless a.any?{|f|f[:Bilan]==1 && f[:RoiVie]==0 && f[:NiveauMax]==5}
  raise 'Wrong ship sequence' unless a.map{|f|f[:FilmMer]}.uniq==[0,1,2,4]
  raise 'No veteran guard' unless actif.any?{|f|f[:Mode]==7 && f[:Capitaine]==1}
  # Bram se blesse puis reprend une fiole rouge. Même avec ses huit
  # gemmes à la sortie, cette vague ne doit pas compter comme parfaite.
  rue=actif.select{|f|f.values_at(:Port,:Secteur,:Vague)==[0,4,2]}
  raise 'Lost healing scenario' unless rue.any?{|f|f[:Flacon]==1 && f[:Coeurs]<5} &&
    rue.last.values_at(:Coeurs,:Integrite,:AvanceRaid)==[5,0,1]
  raise 'Perfect after damage' if rue.any?{|f|f[:Ruban]==5}
  quai=actif.select{|f|f[:Port]==1 && f[:Quartier]==0}
  raise 'Harbor ambushes missing' unless quai.select{|f|f[:PV4]>0}.map{|f|f[:Vague]}.uniq==[4,5]
  raise 'Missing full storm' unless actif.any?{|f|f[:Tempete]>0 && f[:ForceSort]==3}
  raise 'No stored thunder' unless actif.any?{|f|f[:FoudrePrete]==1 && f[:PV2]>0}
  raise 'Lost thunder kick' unless actif.any?{|f|f[:Foudre]>0 && f[:Etat]==18 && f[:FoudrePrete]==0}
  # Les parades et les bonds contre les deux archers sont isolés dans patrouilles.rb.
  # Les obstacles doivent apparaître dans l'ordre annoncé. Deux
  # crochets consécutifs se distinguent par le compteur restant.
  # Lire au milieu de chaque intervalle car la VBL peut tomber entre
  # la décrémentation du compteur et la lecture du nouvel objet.
  quartiers=actif.select{|f|f[:Port]==1 && f[:Quartier]>0}
  paroles=quartiers.select{|f|f[:PauseRecit]>0}.group_by{|f|f[:Quartier]}
  raise 'Missing harbor dialogues' unless paroles.keys==(1..6).to_a &&
    paroles.values.all?{|l|l.size==200 && l.all?{|f|f[:Vague]==1}}
  parcours=quartiers.select{|f|f[:ObjetPort]>0}
  raise 'Early ambush' if parcours.any?{|f|f.values_at(:PV,:PV2,:PV3,:PV4,:AvanceRaid).any?(&:positive?)}
  suites=parcours.group_by{|f|[f[:Quartier],f[:Vague]]}
  Pistes::PASSAGES.each_with_index do |(piste,*_),i|
    segment=suites.fetch([i/5+1,i%5+1],[])
    objets=segment.chunk{|f|f[:RestePiste]}.map{|_,l|Pistes::OBJETS.keys.fetch(l[l.size/2][:ObjetPort]-1)}
    raise "Wrong harbor path #{i+1}: #{objets}" unless objets==piste.split.map{|v|v[0].to_sym}
  end
  raise 'Score rolled back' unless quartiers.each_cons(2).all? do |u,v|
    (u[:ScoreComplet]<<16)+u[:Points]<=(v[:ScoreComplet]<<16)+v[:Points]
  end
  raise 'No harbor grenadier' unless quartiers.any?{|f|f[:Artificier]>0 && f[:MecheBombe]>0}
  dernier,depart=a.each_cons(2).find{|r,f|r[:FilmMer]==0 && f[:FilmMer]==2}
  raise 'Missing perfect at departure' unless dernier && dernier[:Integrite]>0 &&
    depart[:Ruban]==5 && depart[:Points]-dernier[:Points]==500
  phases=actif.select{|f|f[:Capitaine]>0}.group_by{|f|f[:Capitaine]}
  raise 'Unexpected captain' unless phases.keys==[1,2] && phases.values.flatten.all?{|f|f[:Quartier]==6 && f[:Vague]==5}
  raise 'Early escort' unless phases[1].first[:PV]==5 && phases[1].all?{|f|f[:PV4]==0}
  raise 'Missing reinforcement' unless phases[2].first.values_at(:PV,:PV4,:Artificier)==[4,1,1]
  # Le second coup bas doit rebondir. Le remontant coupe le signal,
  # puis Bram doit encore finir le duel sans renfort.
  garde=phases[2].take_while{|f|f[:Mode]==7}
  raise 'Wrong captain stance' unless garde.all?{|f|f.values_at(:P,:PV,:PV4)==[14,4,1]}
  raise 'Kick not blocked' unless garde.chunk{|f|f[:Etat]}.count{|k,_|k==18}>=2
  rupture=phases[2].fetch(garde.size)
  raise 'Uppercut failed' unless rupture.values_at(:Etat,:PV,:PV4,:Artificier)==[19,2,0,0]
  raise 'Late backup' unless phases[2].drop(garde.size).all?{|f|f[:PV4]==0}
  appels=a.select{|f|f[:FilmMer]==2 && f[:Capitaine]==2}
  groupes=appels.chunk{|f|f[:CoupsPhare]}.map{|i,z|[i,z.size]}
  raise 'Signal skipped' unless groupes.map(&:first)==[0,1,2,3] && groupes[0].last>=90 &&
    groupes[1].last>=80 && groupes[2].last.between?(34,38) && groupes[3].last.between?(119,121)
  raise 'Captain failed to guard' unless phases[2].first[:Mode]==7 && phases[2].first[:PrimesVague][0]==1
  raise 'Early departure' unless appels.all?{|f|f[:Traversee]==1}
  # Le rendu peut rattraper deux tops entre deux lectures VBL.
  echo=appels.last(120).map{|f|f[:EchoPhare]}
  raise 'Missing response' unless echo.first>=119 && echo.last<=2 && echo.each_cons(2).all?{|u,v|(u-v).between?(0,2)}
  raise 'Missing obstacle mastery' unless a.last[:GestesVus]==0x7fa
  raise 'Lost score or no menu' unless a.last.values_at(:Panneau,:NiveauMax,:ScoreComplet,:Points)==[1,11,1,94650-65536]
  puts 'st: 55 waves, 97 objects, 54 right starts, king, captain, three taps, reply and menu, 94650 points OK'

  # Une nouvelle page peut contenir la même pose. Mesurer les deux
  # cadences sur les mêmes VBL, hors dialogues et changements de banque.
  paires=a.each_cons(2).select{|_,f|f[:Bilan]==0 && f[:Vague].between?(1,6) && f[:Coeurs]>0 && f[:PauseRecit]==0}
  orage,jeu=paires.partition{|_,f|f[:Tempete]>0}
  pistes,jeu=jeu.partition{|_,f|f[:ObjetPort]>0}
  repit,combat=jeu.partition{|_,f|f[:Repit]>0 || f[:AvanceRaid]>0}
  poudre=combat.select{|_,f|f[:MecheBombe]>0 || f[:SouffleBombe]>0}
  {'all'=>paires,'passage'=>pistes,'combat'=>combat,'bomb'=>poudre,'rest'=>repit,'storm'=>orage}.each do |nom,images|
    valeurs=%i[Page screen].map{|k|50.0*images.count{|r,f|r.fetch(k)!=f.fetch(k)}/images.size}
    printf "st: %s (%d VBL) %.2f pages/s, %.2f visible changes/s\n",nom,images.size,*valeurs
  end
end
