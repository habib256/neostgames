# Démarrage AUTO sur une copie de la disquette. La VBL retrouve la base du
# programme décomprimé. Aucune adresse de chargement figée dans la sonde.
require 'open3'
require 'tmpdir'
require 'fileutils'
require_relative 'test_parcours'
Dir.chdir(__dir__)

ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/MER.PRG',8,2).unpack('N2')
SYM=File.read('out/mer.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,section,adresse|
  [nom,adresse.hex+TAILLES.take(section.to_i).sum]
end

def mesure(cmd,fin,*options)
  trace,log,rc=Open3.capture3(*cmd,'--frames',fin.to_s,'--probe-every','1','--probe','v=70:4',*options)
  raise log unless rc.success? && log.include?('@ 50 Hz') && !log.include?('halted')
  trace.lines.grep(/^probe frame=/).map do |ligne|
    frame=ligne.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex)
    frame['image']=ligne[/screen=(\h+)/,1]
    frame
  end
end

def signe(n)
  n>=32768 ? n-65536 : n
end

def degagement(v)
  profondeur=v['PlanMer']==2 ? 640 : 5*256
  [%w[EauAvant Proue],%w[EauMilieu Hauteur],%w[EauArriere Poupe]].map do |eau,point|
    signe(v[eau])-signe(v[point])-profondeur
  end.min
end

# Les crêtes d'appel restent à 192. Les quatre réceptions ne sont
# plus équidistantes. Vérifier les profils indépendamment du score.
DECALAGES=File.binread('out/cretes.bin').unpack('s>*')
def verifie_profils
  raise 'Uniform wave spacing' unless DECALAGES.values_at(1,3,5,7).uniq.size==4
  %w[cote ocean].each do |nom|
    table=File.binread("out/#{nom}.bin").unpack('s>*')
    profil=table.each_cons(2).flat_map{|a,b|8.times.map{|i|a+i*((b-a)>>3)}}
    raise "Wave seam in #{nom}" unless profil.size==2368 && profil.first(320)==profil.last(320)
    4.times do |rang|
      appel=rang*512+192
      cible=appel+256+DECALAGES[2*rang+1]
      raise "Wave crest in #{nom}" unless [appel,cible].all? do |x|
        profil[x]==profil[x-48..x+48].min && profil[x+64]-profil[x]>4*256
      end
      raise "Missing launch in #{nom}" unless profil[appel]<profil[cible]
    end
  end
end
verifie_profils

def verifie_bonds(poses,nom,minimum=2,precision: false)
  # À droite de la crête suivante, la sonde avant doit voir une eau
  # plus basse. Vérifier la première touche par les trois immersions.
  reussis=serie=record=0
  precedente=nil
  poses.chunk{|v|degagement(v)>=0}.each_cons(2) do |(sec,vol),(_,eau)|
    next unless sec
    # Deux pas par image. Le départ mémorisé par le solveur donne le
    # premier pas à sec, même quand on observe le second pas du vol.
    depart=vol.first['DepartVol']
    contact=eau.first
    phase=depart%256
    apres=contact['Onde']-depart.div(256)*256-448-DECALAGES[(depart.div(256)+1)%8]
    next unless phase.between?(160,212) && apres.between?(16,96)
    next unless signe(contact['EauAvant'])>signe(contact['EauArriere'])+256
    next unless signe(contact['Hauteur'])>signe(vol.last['Hauteur'])
    next unless vol.any?{|v|(v['Onde']%256).between?(48,80) && degagement(v)>15*256}
    # Deux pas par image. Après le premier contact, un rebond d'un pas
    # peut retarder l'immersion observable de trois trames.
    next unless contact['Gerbe']>=17 && contact['Allure']>=832
    if precision
      dernier=vol.last
      next unless dernier['Vol']>=12 && contact['Vol']<=1 && contact['MessageMer']==7 &&
        contact['Surfs']==dernier['Surfs']+1 && contact['Pieces']>=dernier['Pieces']+2 &&
        contact['Survent']>=40
    end
    # Une paire comprend un tremplin puis une vague de réception.
    # Une paire manquée interrompt la série, même si on repart vite.
    tremplin=depart.div(256)
    serie=precedente==tremplin-2 ? serie+1 : 1
    precedente=tremplin
    record=[record,serie].max
    reussis+=1
  end
  raise "Downhill streak in #{nom}: #{record}, expected #{minimum}" if record<minimum
  puts "#{nom} downhill landings on the next wave: #{reussis}, best streak: #{record}"
end

# Les changements de banque gardent la dernière image visible. Vérifier
# la cadence à l'intérieur de chaque séquence jouable, chargements exclus.
def cadence(trames)
  trames.chunk{|v|v['PlanMer']}.flat_map do |plan,segment|
    next [] if plan==1 || segment.size<6
    actif=segment.each_index.select{|i|segment[i]['Trames']==1}
    actif.pop if actif.size>=2 && segment[actif.last]['Temps']==segment[actif[-2]]['Temps']
    next [] if actif.empty?
    raise 'Physics rate' unless actif.each_cons(2).all? do |u,v|
      v==u+2 && segment[v]['Temps']==segment[u]['Temps']+2
    end
    # Une transition d'image décalée de la rotation des pages trahirait
    # une trame de retard ou un dessin sur la page en cours de balayage.
    vues=segment[actif.first..actif.last]
    raise 'Late or torn screen' unless vues.each_cons(2).all? do |u,v|
      u['page']!=v['page'] || u['image']==v['image']
    end
    vues.chunk{|v|v['page']}.map{|_,g|g.size}[1...-1]
  end
end

def verifie_balises(route)
  # Tester la position effectivement transmise au dessin, y compris
  # quand les pièces de la même vague entrent ou sortent du champ.
  %w[Tonneau Obstacle].each do |nom|
    visibles=route.select{|v|v[nom+'Type']!=0}
    raise "Missing #{nom}" if visibles.empty?
    visibles.chunk{|v|v[nom+'Borne']}.each do |borne,g|
      raise 'Obstacle drift' unless g.all? do |v|
        x=signe(v[nom+'X'])
        x.between?(-24,344) && x==borne-v['Distance']/256
      end
      raise 'Obstacle jumped backwards' unless g.each_cons(2).all? do |a,b|
        (signe(a[nom+'X'])-signe(b[nom+'X'])).between?(0,12)
      end
      next if nom=='Tonneau'
      raise 'Floating reef or wreck' unless g.map{|v|v['ObstacleY']}.uniq.size==1
    end
  end
end

def verifie_chenal(trames,rapide)
  mer=trames.select{|v|v['Etat']==1}
  raise 'Missing finish' unless trames.any?{|v|v['Etat']==4}
  raise 'Camera sequence' unless mer.chunk{|v|v['PlanMer']}.map(&:first)==[0,1,2,3]
  durees=cadence(mer)
  raise "Sea frame pacing: #{durees.tally}" unless durees.size>700 && durees.all?{|d|d==2}
  vision=mer.select{|v|v['PlanMer']==1}
  raise 'Still not held' unless vision.map{|v|v['image']}.tally.values.max>=125 &&
    vision.map{|v|v['Chrono']}.uniq.size==1 && vision.size.between?(130,260)
  route=mer.select{|v|v['PlanMer']!=1 && v['Trames']==1}
  raise 'Old sea score' unless route.first.values_at('Pieces','Parfaits','Surfs','Heurts','Bris')==[0,0,0,0,0]
  raise 'Sea state reset' unless route.each_cons(2).all? do |u,v|
    u['Pieces']<=v['Pieces'] && u['Distance']<=v['Distance'] && (v['Chrono']-u['Chrono']).between?(0,2)
  end
  verifie_balises(route)
  eclairs=route.chunk{|v|v['Eclair']>0}.select{|actif,_|actif}.map(&:last)
  raise 'Storm missing or stuck' unless eclairs.map(&:size)==[2,9,9,9] && eclairs.all? do |g|
    g.first['Pluie']>=48 && g.first['Tonnerre']>g.first['Eclair']
  end
  phare,large,ile=[0,2,3].map{|plan|route.select{|v|v['PlanMer']==plan}}
  [phare,large,ile].each do |segment|
    limite=segment.first['PlanMer']==2 ? 92 : 288
    raise 'Pitch jump' unless segment.each_cons(2).all? do |u,v|
      (signe(v['PenteVue'])-signe(u['PenteVue'])).abs<=2*limite
    end
    raise 'Frozen ship' unless segment.map{|v|signe(v['PenteVue'])}.uniq.size>100
  end
  # Même pendant l'éclair, la distance reste à la limite du tronçon.
  fins=[phare.last,large.last,trames.find{|v|v['Etat']==2}]
  raise 'Cut before landing' unless eclairs.first.first['Vol']==0 && large.last['Vol']==0
  raise 'Wrong cut point' unless phare.last['Eclair']>0 && fins.each_with_index.all? do |v,k|
    v['Distance']==3072*256*(k+1)
  end
  raise 'Swell sequence' unless phare.first['Ampleur']<=110 && phare.last['Ampleur']==256 &&
    large.first['Ampleur']<120 && large.last['Ampleur']<=46 && ile.first['Pluie']<16
  sommet,creux=large.map{|v|signe(v['EauMilieu'])}.minmax
  raise 'Giant crests absent' unless creux-sommet>75*256
  glisse=large.each_cons(2).select do |u,v|
    v['Accord']>=2 && signe(v['AppuiMer'])>0 && v['Allure']>u['Allure']
  end
  raise 'Missing surf acceleration' unless glisse.size>10
  raise 'Missing drag' unless large.each_cons(2).any?{|u,v|signe(v['AppuiMer'])<0 && v['Allure']<u['Allure']}
  raise 'Drag in flight' unless large.none?{|v|v['Vol']>1 && v['AppuiMer']!=0}
  if rapide
    raise 'Missing dive on short wave' unless large.any? do |v|
      v['Vol']>0 && v['Plongee']!=0 && v['DepartVol']/256==4
    end
    [[phare,'Beacon',7],[large,'Open sea',4],[ile,'Island',7]].each do |poses,nom,minimum|
      verifie_bonds(poses,nom,minimum,precision: true)
    end
    raise 'Surf chain missing' unless route.each_cons(2).all? do |u,v|
      next true if v['Surfs']==u['Surfs']
      v['Serie']==[5,v['Surfs']].min && v['Pieces']-u['Pieces']>=1+v['Serie']
    end
    raise 'Storm flight missing' unless large.any?{|v|v['Pluie']==60 && v['Vol']>=12 && v['Vent']>=4}
    raise 'No giant launch' unless large.any?{|v|degagement(v)>44*256 && v['Vol']>12}
    raise 'No landing bonus' unless route.each_cons(2).any? do |u,v|
      u['Vol']>=12 && v['Vol']==0 && v['Survent']>=40 &&
        v['Parfaits']==u['Parfaits']+1 && v['Allure']>u['Allure']+64
    end
    raise 'Hit while jumping over hazards' unless route.last['Heurts']==0
    raise 'No barrel bonus' unless route.each_cons(2).any? do |u,v|
      v['Bris']>u['Bris'] && v['Pieces']>=u['Pieces']+3 && v['Heurts']==u['Heurts']
    end
    raise 'Missed gold arcs' unless route.last['Pieces']>=65 && large.last['Pieces']-large.first['Pieces']>=6
  else
    # Même avec l'étrave immergée de trois pixels, la coque dans
    # l'axe du versant doit pouvoir gagner de l'allure.
    raise 'A submerged bow always slows the boat' unless glisse.any? do |_,v|
      signe(v['Proue'])-signe(v['EauAvant'])>3*256
    end
    raise 'No downhill acceleration' unless glisse.any?{|_,v|v['AppuiMer']==15}
    chocs=route.each_cons(2).select{|u,v|v['Heurts']>u['Heurts']}
    raise 'Missing reef, wreck or barrel' unless ([2,3,6]-chocs.map{|_,v|v['MessageMer']}).empty?
    raise 'Collision without drag' unless chocs.all?{|u,v|v['Allure']<u['Allure'] && v['Gerbe']>0}
  end
  puts "Sea: #{route.last['Pieces']} gold, #{route.last['Parfaits']} perfect, hits #{route.last['Heurts']}, 4 lightning strikes"
end

# Dépliage des 275 lignes de la crique sur la page de travail.
CHARGE_CRIQUE=42
# Le contrôleur clavier scrute le manche à son rythme : un appui est lu une
# ou deux trames plus tard selon sa phase, donc selon la taille du programme.
# Sans pilotage fin, un choc de plus ou de moins déplace alors l'arrivée.
# La mesurer d'abord, puis exiger la même au passage complet.
TRAVERSEES=(3400..3700)

def verifie(trames,t,traversee)
  # Changement de tableau sans seconde validation. Aucun bouton appuyé
  # entre la fin de la traversée et le premier pas sur le sable.
  # L'appui peut tomber de part et d'autre de la lecture du joystick.
  # Mesurer séparément la réponse du menu et la durée de la traversée.
  attente=trames[t,4].index{|v|v['Etat']==1}
  raise 'Slow menu response' unless attente
  depart=t+attente
  s=trames.index{|v|v['Etat']==4 && v['TempsPlage']==2}
  raise "Unexpected beach arrival #{s && s-depart}" unless s && (s-depart-traversee).abs<=3
  verifie_chenal(trames[depart..s],false)
  r=t+traversee+1070
  route=[t-1,t+100,s-10,s+40,s+966,r+36].map{|i|trames[i]['Etat']}
  raise "Unexpected game state: #{route}" unless route==[0,1,2,4,4,0]
  raise 'Port 1 ignored' unless trames[t..t+100].any?{|v|v['Allure']>=640}
  raise 'Trim ignored' unless [t+480,t+900].map{|i|signe(trames[i]['Assiette'])}==[-16,16]
  raise 'Clock did not stop' unless trames[s-42]['Chrono']==trames[s+966]['Chrono']
  raise 'Slow start' unless trames[t+6]['Etat']==1 && trames[t+6]['Allure']>0
  raise 'Restart failed' unless trames[r+60]['Chrono'].between?(12,30)
  verifie_bonds(trames[r+300..r+1090].select{|v|v['Trames']==1 && v['PlanMer']==0},'Restart')
  raise "No coasting after storm jump: #{[1200,1250,1300,1350,1396].map{|i|trames[r+i].values_at('PlanMer','Allure','Vol','Distance','Eclair')}}" unless trames[r+1396]['PlanMer']==2 && trames[r+1396]['Allure']<256
  menu=r+1400
  etats=[36,80,120,240,300,940].map{|i|trames[menu+i]['Etat']}
  raise "Menu or demo failed: #{etats}" unless etats==[0,3,3,1,0,3]
  raise 'Demo not sailing' unless trames[menu+60..menu+160].any?{|v|v['Allure']>=640}
  jeu=trames[t-250..menu+950]
  suite=trames[s..r].index{|v|v['Etape']==1 && v['TempsPlage']==2}
  raise 'Second coast room missing' unless suite && suite.between?(905,1040)
  plage=trames[s...s+suite].take_while{|v|v['Suite']==0}
  raise 'Treasure carried over' unless trames[s+suite+12].values_at('Butin','Levee')==[0,0]
  raise 'Landing failed' unless plage.first['Accoste']==1 && plage[40]['Sol']==178*16
  raise 'Broken ladder' unless plage.map{|v|v['SauveY']/16}.uniq==[178,126,74,22]
  raise 'Shells missed' unless plage.map{|v|v['Butin']}.uniq==[0,1,3,7]
  coffre=plage.index{|v|v['CoffreOuvert']!=0}
  raise 'Chest must open on a hammer swing' unless coffre && plage[coffre]['Geste']==64 && plage[coffre]['Butin']==1
  raise 'Locked gate moved' if plage.any?{|v|v['Butin']!=7 && v['Levee']!=0}
  # Le dernier cran et le franchissement peuvent tomber sur le même pas.
  passage=trames[s+plage.size]
  raise 'Gate did not lift' unless plage.map{|v|v['Levee']}.uniq.size>=16 && passage['Levee']==32
  raise 'Crab hit on clean route' if plage.any?{|v|v['Protection']!=0}
  raise 'Outside play area' unless plage.all?{|v|v['BramX'].between?(32*16,287*16) && (signe(v['BramY'])+16*v['Camera']).between?(58*16,178*16)}
  raise 'Camera travel' unless plage.map{|v|v['Camera']}.minmax==[0,88]
  raise 'Missing mirror' unless plage.any?{|v|v['Regard']!=0}
  poses=plage.map{|v|v['Pose']}.uniq
  raise 'Bram pose overflow' unless poses.all?{|p|p<576}
  raise 'Incomplete walk' unless ((16..31).to_a+(240..255).to_a-poses).empty?
  raise 'Incomplete climb' unless ((224..239).to_a-poses).empty?
  raise 'Missing jump' unless poses.any?{|p|p.between?(560,571)}
  raise 'Missing crouch or guard' unless poses.include?(88) && plage.any?{|v|v['Garde']!=0}
  raise 'Missing sprint' unless plage.any?{|v|v['Course']!=0 && signe(v['Elan'])==40}
  raise 'Incomplete hammer charge' unless plage.map{|v|v['Charge']}.max>=48 && plage.any?{|v|v['Tintement']>0}
  kick=plage.select{|v|v['Geste']==288}
  raise 'Low kick contact missing' unless kick.any?{|v|v['Pose'].between?(296,299)}
  lourd=plage.select{|v|v['Geste']==336}
  raise 'Charged smash windup' unless lourd.first && lourd.first['TempsGeste'].between?(12,13) &&
    lourd.first['Puissance']>=48 && lourd.last['BramX']>lourd.first['BramX']
  [288,304,336,416].each do |geste|
    raise "Missing Bram move #{geste}" unless plage.any?{|v|v['Geste']==geste}
  end
  puts 'Bram: walk, climb, crouch, guard, kick, uppercut, charge, dive and sprint OK'
  puts 'Hammer, treasure chest and portcullis OK'
  puts "Menu response #{attente} ticks, beach after #{s-depart} ticks, 3 ladders, 3 shells, Sea Arch reached"
  # Vérifier la durée des images visibles, y compris au changement de page
  # et à l'apparition du ponton. Ne pas compter les deux bords de capture.
  # Isoler le changement de salle et la restauration des calques de mer.
  pause=jeu.select{|v|v['Suite']!=0}
  raise 'Transition timeout' unless pause.size.between?(10,70)
  # Une salle fixe peut présenter deux dessins identiques pendant
  # une pose de repos. Mesurer aussi la rotation des deux pages vidéo.
  retour=(r..r+36).find{|i|trames[i]['Etat']==0}
  raise 'Sea tiles not restored' unless retour && trames[retour]['EauEcrasee']==0
  # La première pose de Bram est construite sur la page de travail alors
  # que le ponton reste affiché. Mesurer dès la première page présentée.
  debut=plage.index{|v|v['page']!=plage.first['page']}
  raise 'Late beach display' unless debut && debut<=3
  durees=[trames[t-250...s-CHARGE_CRIQUE-4],plage.drop(debut),trames[s+suite+8...r],
          trames[retour+4..menu+950]].flat_map do |segment|
    cadence(segment)
  end
  raise "Frame pacing: #{durees.tally}" unless durees.all?{|d|d==2}
  # Le mouillage doit déjà avoir du tangage et du pilonnement.
  %w[Hauteur Pente].each do |nom|
    a,b=jeu.take(250).map{|v|signe(v[nom])}.minmax
    raise "No motion: #{nom}" unless b-a>8*256
  end
  # Mesurer après les deux passes, quand le rendu a déjà commencé.
  poses=jeu.select{|v|v['Trames']==1}
  poses.each do |v|
    ar,av,h,pente=%w[Poupe Proue Hauteur Pente].map{|k|signe(v[k])}
    raise 'Broken hull' unless ar==h-pente && av==h+pente
    longueur=Math.hypot(v['Demi'],pente)/128.0
    large=v['PlanMer']==2
    raise "Constraint drift: #{longueur}" unless (longueur-(large ? 14 : 44)).abs<0.2
    limites=large ? (-90*256..38*256) : (-68*256..24*256)
    raise 'Unstable ship' if !limites.cover?(h) || pente.abs>(large ? 6 : 15)*256
  end
  # Vérifier la séparation réelle de la coque et de la mer, indépendamment
  # du drapeau de vol. Toutes les sondes doivent sortir en même temps.
  ecart=poses.map{|v|degagement(v)}.max
  raise 'Hull still skimming the water' unless ecart>12*256
  raise 'Missing ballistic flight' unless poses.any?{|v|v['Vol']>=20}
  raise 'Missing landing splash' unless poses.any?{|v|v['Gerbe']>=18 && v['Choc']>0}
  # Le grain reste indépendant de la simulation. Les premières gouttes
  # sont déjà présentes au menu, le soleil revient à l'arrivée.
  raise 'Missing shower' unless trames[t-30]['Pluie']==20 && trames[s-4]['Pluie']==0
  large=trames[t..s].select{|v|v['Pluie']==60}
  raise 'Missing storm at sea' unless large.size>100 && large.any?{|v|v['Vent']>=4}
  raise 'Rain toggle failed' unless trames[r+150]['Pluie']==0 && trames[r+260]['Pluie']>0
  derive=trames[r+70..r+290]
  raise 'Jump while coasting' unless derive.all?{|v|v['Vol']==0 && v['Allure']<256}
  puts "Max clearance #{(ecart/256.0).round(1)} px, longest flight #{poses.map{|v|v['Vol']}.max/50.0}s"
  immersions=poses.map{|v|signe(v['Proue'])-signe(v['EauAvant'])}
  raise 'No lift or re-entry' unless immersions.min < -5*256 && immersions.max>3*256
  puts "Crossing #{trames[s-10]['Chrono']/50.0}s, #{durees.size} frames at 25 fps, buoyancy OK"
end

Dir.mktmpdir('beyond') do |dir|
  image=File.join(dir,'game.st')
  FileUtils.cp('out/Beyond.st',image)
  # MACHINES=st ou ste et PARTIES=mer, pilote ou terre : lancer les
  # morceaux en parallèle. mer démarre à froid, pilote rejoue les gestes
  # fins depuis un état, terre enchaîne les vingt salles.
  parties=ENV.fetch('PARTIES','mer pilote terre').split
  ENV.fetch('MACHINES','st ste').split.each do |m|
    rom=m=='st' ? '104' : '162'
    cmd=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{rom}uk.img",
         '--machine',m,'--mem','1m','--disk',image,'--disk-ro']
    etat=File.join(dir,"#{m}.state")
    boot=mesure(cmd,m=='st' ? 3800 : 4300,'--save-state',etat)
    vbl=boot.last['v']
    base=vbl-SYM.fetch('Vertical')
    raise "Boot failed on #{m}" unless base.between?(0x800,0x32400)
    depart=boot.index{|v|v['v']==vbl}
    sondes=%w[Temps Trames Chrono Etat Allure Assiette Hauteur Pente PenteVue Demi Poupe Proue EauAvant EauMilieu EauArriere Vol Gerbe Choc Pluie Vent TempsPlage BramX BramY Sol SauveY Butin CoffreOuvert Levee Protection Accoste Phase Pose Camera Geste Garde Charge Course Elan Regard Etape Suite Tintement Puissance TempsGeste EauEcrasee].flat_map do |nom|
      ['--probe',"#{nom}=#{(base+SYM.fetch(nom)).to_s(16)}:2"]
    end
    sondes+=%w[Pieces Parfaits Surfs Serie Plongee VoileTenue Voilure Direction Demande Conseil BarreVol DepartVol Survent Bris Heurts MessageMer Eclair Tonnerre PlanMer AppuiMer Accord Ampleur Onde].flat_map do |nom|
      ['--probe',"#{nom}=#{(base+SYM.fetch(nom)).to_s(16)}:2"]
    end
    %w[Tonneau Obstacle].each_with_index do |nom,i|
      %w[Type Borne X Y].each_with_index do |champ,j|
        adresse=base+SYM.fetch('Balises')+i*10+j*2
        sondes+=['--probe',"#{nom}#{champ}=#{adresse.to_s(16)}:2"]
      end
    end
    sondes+=['--probe',"page=#{(base+SYM.fetch('Face')).to_s(16)}:4"]
    sondes+=['--probe',"Distance=#{(base+SYM.fetch('Distance')).to_s(16)}:4"]
    # Présenter le paquet avant le premier des deux pas à Temps=302.
    t=depart+300
    # Les gestes sont exprimés relativement au débarquement prévu.
    # Les changements du temps de traversée se voient dans la sonde.
    # Partir à froid, comme le passage complet : un état rechargé n'a pas
    # la même phase de clavier et peut arriver cent trames plus tard.
    essai=mesure(cmd,t+TRAVERSEES.max+10,
      *%w[Etat TempsPlage].flat_map{|nom|['--probe',"#{nom}=#{(base+SYM.fetch(nom)).to_s(16)}:2"]},
      *{0=>'80',400=>'88',800=>'84',1664=>'80'}.flat_map{|dt,j|['--joy-at',(t+dt).to_s,j]})
    rive=essai.index{|v|v['Etat']==4 && v['TempsPlage']==2}
    # L'état 1 suit l'appui de deux à trois trames, comme dans verifie.
    lance=essai.index{|v|v['Etat']==1}
    raise "Unexpected crossing time #{rive && rive-lance}" unless rive && TRAVERSEES.cover?(rive-lance)
    traversee=rive-lance
    s=t+traversee
    r=s+1070
    mer={0=>'80',400=>'88',800=>'84',1664=>'80',traversee-CHARGE_CRIQUE-30=>'00'}
    plage={42=>'08',68=>'09',76=>'08',165=>'01',226=>'04',267=>'05',277=>'04',
           312=>'05',322=>'04',358=>'01',420=>'80',426=>'00',466=>'04',
           487=>'08',528=>'09',536=>'08',581=>'01',642=>'08',652=>'00',
           655=>'02',664=>'00',668=>'82',676=>'00',692=>'81',702=>'00',
           732=>'80',788=>'00',810=>'04',818=>'00',820=>'01',828=>'00',832=>'80',840=>'00',
           877=>'08',882=>'00',887=>'08',890=>'09',903=>'08',943=>'00'}
    # Lâcher assez tôt : un bond en cours à cet instant retarde le freinage.
    retour={300=>'81',1210=>'00'}
    menu=r+1400
    demo={30=>'08',40=>'00',50=>'08',60=>'80',70=>'00',210=>'80',220=>'00'}
    # Touche 2 au milieu de la démo. Laisser le coffre intact et courir
    # jusqu'à la herse. Revenir au menu et essayer aussi le choix joystick.
    direct=menu+960+CHARGE_CRIQUE
    sans_coffre=plage.reject{|dt,_|dt.between?(420,487)}.merge(420=>'00',512=>'08').sort.to_h
    reprise={1040=>'08',1056=>'80',1064=>'00',1140=>'08',1196=>'00'}
    gestes=[[t,mer],[s,plage],[r,retour],[menu,demo],[direct,sans_coffre],[direct,reprise]].flat_map do |origine,parcours|
      parcours.flat_map{|dt,j|['--joy-at',(origine+dt).to_s,j]}
    end
    touches={s+860=>'2a',r=>'01',r+40=>'39',r+70=>'13',r+180=>'13',menu=>'01',menu+270=>'01',
             direct-CHARGE_CRIQUE=>'03',direct+1000=>'01',direct+1270=>'01',direct+1330=>'01'}
    clavier=touches.flat_map{|trame,k|['--scancode-at',trame.to_s,k]}
    Parcours.new(cmd,base,etat).joue(plage) if parties.include?('terre')
    if parties.include?('mer')
      trames=mesure(cmd,direct+1390,*sondes,*gestes,'--key-hold','6',*clavier)
      raise "TOS exit failed on #{m}" unless trames.last['v']==boot[depart-1]['v']
      puts "#{m.upcase} AUTO, keyboard and TOS exit OK"
      verifie(trames,t,traversee)
      second=trames[direct..]
      raise 'Beach shortcut failed' unless second[10]['Etat']==4 && second[10]['Accoste']==1
      porte=second[980]
      raise 'Closed gate bypassed' unless porte['Etat']==4 && porte['Butin']==5 && porte['Levee']==0 &&
        porte['BramX']>=284*16 && porte['Sol']==22*16
      raise 'Joystick selection failed' unless second[1116]['Etat']==4 && second[1116]['Accoste']==1
      raise 'Old progress retained' unless second[1116].values_at('Butin','CoffreOuvert','Levee')==[0,0,0]
      raise 'No checkpoint after crab hit' unless second[1156..1230].any?{|v|v['Protection']>0 && v['BramX']==84*16}
      puts 'Beach shortcut, locked gate, joystick start, replay and checkpoint OK'
    end
    next unless parties.include?('pilote')
    # Pleine voile. Ajuster la proue au large. Après le grand mur,
    # six pas de piqué raccourcissent le saut vers la pente rapprochée.
    # Les temps sont exprimés en trames PAL à partir du départ.
    # Depuis la sauvegarde, poser le paquet IKBD une VBL avant
    # la lecture de la trame 386, sur ST comme sur STE.
    rapide=origine=depart+385-boot.size
    # Un octet du manche arrive parfois une trame trop tard et suffit à
    # manquer une vague. Un trajet prouve qu'un enchaînement est possible :
    # le rejouer deux puis quatre trames plus tard, sans rien assouplir.
    # Un défaut du jeu échoue aux trois départs.
    reprise=lambda do |&trajet|
      [0,2,4].each do |retard|
        rapide=origine+retard
        begin
          trajet.call
          break
        rescue StandardError=>e
          raise if retard==4
          puts "Late start +#{retard+2} after: #{e.message[0,90]}"
        end
      end
    end
    traverse=lambda do |gestes,duree|
      pilote=gestes.flat_map{|dt,j|['--joy-at',(rapide+dt).to_s,j]}
      mesure([*cmd,'--load-state',etat],rapide+duree,*sondes,*pilote)
    end
    reprise.call do
      # Huit pas sur haut suffisent pour toute la traversée. Toutes les
      # corrections se font au manche, sans repasser par la diagonale.
      barre={0=>'81',8=>'80',916=>'88',936=>'80',1068=>'88',1092=>'80',
             1228=>'82',1234=>'88',1248=>'80',1376=>'88',1386=>'80',
             1673=>'88',1683=>'80'}
      course=traverse.call(barre,2600)
      verifie_chenal(course[rapide..],true)
      raise 'Lost sail on a trim or dive' if course.any? do |v|
        v['Etat']==1 && v['PlanMer']!=1 && v['Chrono']>10 && v['Distance']<8896*256 &&
          (v['Voilure']==0 || v['VoileTenue']==0)
      end
      # Rejouer la même trajectoire sans l'appui sur bas. Le troisième
      # saut doit alors dépasser la pente, malgré la même correction à droite.
      temoin=traverse.call(barre.reject{|_,j|j=='82'},1340)
      cible=2*512+448+DECALAGES.fetch(5)
      pique,libre=[course,temoin].map do |trace|
        paire=trace.select{|v|v['PlanMer']==2 && v['Trames']==1 && v['DepartVol']/256==4}
        vol,eau=paire.each_cons(2).find{|u,v|u['Vol']>=12 && v['Vol']<=1}
        raise 'Missing third landing' unless eau
        [vol['DepartVol'],eau['Onde']-cible,eau['Surfs']-vol['Surfs']]
      end
      raise 'Third wave lost its short landing' unless pique[0]==libre[0] &&
        pique[1].between?(16,96) && libre[1]>96 && pique[2]==1 && libre[2]==0
      puts "Third landing past crest: #{pique[1]} px with dive, #{libre[1]} px at full sail"
    end
    reprise.call do
      # Deux impulsions de deux VBL. Le contrôleur clavier peut livrer un
      # octet une trame plus tard : une seule VBL passerait parfois entre deux
      # lectures. Vérifier le retour au neutre et l'inversion sans diagonale.
      manche={0=>'80',10=>'81',12=>'80',24=>'88',36=>'84',54=>'80',64=>'00',
              82=>'80',91=>'81',93=>'80',130=>'82',136=>'80'}
      essai=traverse.call(manche,160).select{|v|v['Etat']==1 && v['Trames']==1}
      raise 'Lost 40 ms sail tap' unless essai.select{|v|v['Chrono'].between?(14,62)}.all? do |v|
        v['VoileTenue']!=0 && v['Voilure']!=0
      end
      raise 'Sail stayed latched on release' unless essai.select{|v|v['Chrono'].between?(68,90)}.all? do |v|
        v['VoileTenue']==0 && v['Voilure']==0
      end
      raise 'Dive did not restore sail' unless essai.any?{|v|v['Plongee']!=0} &&
        essai.last['VoileTenue']!=0 && essai.last['Voilure']!=0 && essai.last['Plongee']==0
      barre_lue=essai.to_h{|v|[v['Chrono'],signe(v['Assiette'])]}
      # Exiger la rampe exacte : deux unités par pas vers la butée, quatre
      # pour revenir au neutre. Seul son départ varie, car le contrôleur
      # clavier peut livrer l'octet jusqu'à deux trames plus tard.
      rampe=lambda do |de,vers,pas|
        v=de
        pas.times do
          v=if v*vers<0 || vers==0 then v>0 ? [v-4,0].max : [v+4,0].min
            else vers<v ? [v-2,vers].max : [v+2,vers].min end
        end
        v
      end
      [['push',(26..34),24,0,-16],['reversal',(36..52),36,-16,16],['release',(54..62),54,16,0]].each do |nom,plage_pas,depart_pas,de,vers|
        instants=plage_pas.step(2).to_a
        lue=barre_lue.values_at(*instants)
        juste=(0..2).any?{|retard|lue==instants.map{|c|rampe.call(de,vers,[c-depart_pas-retard,0].max)}}
        raise "Slow or reversed trim, #{nom}: #{lue}" unless juste
      end
    end
    reprise.call do
      # À la crique, une brève diagonale puis un bref appui en descente.
      # Les deux sauts doivent partir et le second ne doit pas se répéter.
      pieds=mesure([*cmd,'--load-state',etat],rapide+250,*sondes,
        '--scancode-at',rapide.to_s,'03','--key-hold','6',
        '--joy-at',(rapide+100).to_s,'08','--joy-at',(rapide+113).to_s,'09',
        '--joy-at',(rapide+115).to_s,'08','--joy-at',(rapide+120).to_s,'00',
        '--joy-at',(rapide+142).to_s,'01','--joy-at',(rapide+144).to_s,'00')
      sauts=pieds.select{|v|v['Etat']==4 && v['Trames']==1 && v['Accoste']==0}
      sommets=sauts.each_cons(3).count{|a,b,c|a['BramY']>b['BramY'] && b['BramY']<=c['BramY']}
      raise 'Lost or repeated jump at the cove' unless sommets==2 && sauts.last['Sol']==178*16 &&
        sauts.any?{|v|v['Sol']==0 && v['Demande']>0}
      puts '40 ms joystick taps, trim reversal, sail release and buffered jump OK'
    end
    reprise.call do
      # Même tempête avec des gestes décalés indépendamment de quelques
      # pas. Garder les mêmes critères pour chaque réception.
      decale={0=>'81',8=>'80',915=>'88',932=>'80',1068=>'88',1091=>'80',
              1230=>'82',1236=>'88',1250=>'80',1375=>'88',1385=>'80',
              1673=>'88',1683=>'80'}
      seconde=traverse.call(decale,2320)
      verifie_chenal(seconde[rapide..],true)
      puts 'Alternate timing on all four storm jumps OK'
    end
    reprise.call do
      # Demi-tour, feu suivi de haut, puis saut demandé avant la fin
      # de la frappe. Inverser aussi en course. Le dernier saut ne doit
      # pas conserver le premier appui jusqu'à la réception.
      directs={100=>'08',120=>'04',142=>'00',158=>'80',161=>'81',165=>'00',
               190=>'09',193=>'08',214=>'00',228=>'04',250=>'00',270=>'82',278=>'00',
               310=>'08',315=>'00',320=>'08',333=>'04',339=>'00',
               358=>'05',363=>'00',401=>'04',415=>'00'}
      entrees=directs.flat_map{|dt,j|['--joy-at',(rapide+dt).to_s,j]}
      sable=mesure([*cmd,'--load-state',etat],rapide+430,*sondes,
        '--scancode-at',rapide.to_s,'03','--key-hold','6',*entrees)[rapide..]
      [120,333].each do |retour|
        i=(retour..retour+6).find{|k|sable[k]['Direction']==4 && sable[k]['Trames']==1}
        raise 'Missing reversal' unless i && signe(sable[i-2]['Elan'])>=24
        # L'appui est lu au premier ou au second pas de l'image. Un seul
        # freinage de 16 visible : le demi-tour a commencé un pas plus tard.
        elans=[-2,0,2,4].map{|k|signe(sable[i+k]['Elan'])}
        tard=elans[0]-elans[1]<=16 ? 2 : 0
        raise "Sliding after reversal #{elans} #{[-2,0,2,4,6].map{|k|sable[i+k]['BramX']}}" unless elans[2]<0 &&
          sable[i+4+tard]['BramX']<sable[i-2]['BramX']
      end
      haut=sable[158..204].select{|v|v['Geste']==304}
      raise 'Late uppercut or interrupted move' unless haut.size>=29 &&
        haut.all?{|v|v['Sol']!=0} && haut.any?{|v|v['Demande']>0}
      raise 'Lost queued jump' unless sable[201..224].any?{|v|v['BramY']<=150*16 && v['Sol']==0}
      raise 'Sprint carried across a jump' unless sable[320..334].any?{|v|v['Course']!=0} &&
        sable[365..378].any?{|v|v['Sol']==0} && sable[405..415].all?{|v|v['Sol']!=0 && v['Course']==0}
      puts 'Reversals, late uppercut, queued jump and sprint reset OK'
    end
    reprise.call do
      # Maintenir la droite depuis le haut du vol jusqu'après la gerbe,
      # sur les deux côtes comme au large. Au troisième saut dans l'orage,
      # piquer un instant puis incliner la proue vers l'avant.
      tenue={0=>'81',8=>'80',110=>'88',148=>'80',192=>'88',219=>'80',
             265=>'88',304=>'80',341=>'88',374=>'80',418=>'88',457=>'80',
             499=>'88',529=>'80',575=>'88',613=>'80',915=>'88',987=>'80',
             1069=>'88',1144=>'80',1230=>'82',1236=>'88',1286=>'80',1377=>'88',
             1442=>'80',1525=>'88',1568=>'80',1605=>'88',1644=>'80',1679=>'88',
             1717=>'80',1753=>'88',1799=>'80',1832=>'88',1874=>'80',1911=>'88',
             1951=>'80',1986=>'88',2023=>'80'}
      appui=traverse.call(tenue,2320)
      verifie_chenal(appui[rapide..],true)
      poses=appui.select{|v|v['Etat']==1 && v['PlanMer']!=1 && v['Trames']==1}
      contacts=poses.each_cons(3).select{|u,v,_|v['Surfs']>u['Surfs']}
      ecarts=contacts.map{|c|c.map{|v|[v['Chrono'],signe(v['Assiette'])]}}
      raise "Trim lost on landing: #{contacts.size} #{ecarts.reject{|c|c.all?{|_,a|a==-16}}}" unless contacts.size==18 &&
        contacts.flatten.all?{|v|signe(v['Assiette'])==-16}
      # Le troisième tremplin porte moins que le quatrième. Dans chaque
      # paire courte puis longue, on doit sentir au moins 120 ms d'écart.
      alternances=contacts.map(&:first).each_cons(2).select do |u,v|
        u['PlanMer']!=2 && u['PlanMer']==v['PlanMer'] && u['DepartVol']/256%8==4
      end
      raise 'Uniform coastal jumps' unless alternances.size>=3 &&
        alternances.all?{|u,v|v['Vol']>=u['Vol']+6}
      aides=poses.reject{|v|v['Conseil']==0}
      raise 'Late or misplaced flight cue' unless aides.all? do |v|
        (v['BarreVol']&v['Conseil'])==0 && v['Vol']>0 &&
          (v['Conseil']==8 || (v['Conseil']==2 && v['PlanMer']==2 && v['DepartVol']/256==4))
      end
      raise 'Missing flight cues' unless [[0,8],[2,8],[2,2]].all? do |plan,manche|
        aides.any?{|v|v['PlanMer']==plan && v['Conseil']==manche}
      end
      puts 'All 18 landings with sustained forward trim and flight cues OK'
    end
    reprise.call do
      # Même première crête. Enfoncer bas dix pas à l'apogée, puis
      # rendre la main. Le piqué raccourcit le vol sans heurter le récif.
      court=mesure([*cmd,'--load-state',etat],rapide+180,*sondes,
        '--joy-at',rapide.to_s,'81','--joy-at',(rapide+111).to_s,'82',
        '--joy-at',(rapide+121).to_s,'81')
      plein=traverse.call({0=>'81',8=>'80'},180)
      long,bref=[plein,court].map do |trace|
        trace[rapide,180].select{|v|v['Trames']==1}.drop_while{|v|v['Vol']==0}.take_while{|v|v['Vol']>0}
      end
      raise 'Dive failed' unless bref.size>=12 && bref.size+2<=long.size &&
        bref.first['DepartVol']==long.first['DepartVol'] && bref.any?{|v|v['Plongee']!=0} &&
        bref.last['Allure']>long.last['Allure'] && court.last['Plongee']==0 && court.last['Heurts']==0
      puts "First flight with dive: #{bref.size} frames, full sail: #{long.size}"
    end
    reprise.call do
      # Un départ décalé de douze trames place le dernier saut à cheval
      # sur la limite du phare. La caméra doit attendre la réception.
      autre=rapide+12
      fin=mesure([*cmd,'--load-state',etat],autre+760,*sondes,'--joy-at',autre.to_s,'81')
      limite=fin.select{|v|v['Etat']==1 && v['PlanMer']==0 && v['Trames']==1 && v['Distance']==3072*256}
      vol,eclair=limite.partition{|v|v['Eclair']==0}
      raise 'Interrupted jump at the beacon' unless vol.any?{|v|v['Vol']>=12} &&
        eclair.map{|v|v['Eclair']}==[9,8] && eclair.first['Vol']==0 &&
        eclair.first['Surfs']==vol.first['Surfs']+1 && fin.last['PlanMer']==1
      puts 'Landing before the first lightning strike OK'
    end
  end
end
