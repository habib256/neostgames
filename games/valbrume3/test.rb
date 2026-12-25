# Parcours joués depuis la disquette. Un état enregistré au titre évite de
# relire la disquette pour chaque essai ; les essais tournent ensemble.
require 'open3'
require_relative 'paysages'
require_relative 'encres'
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/SNOW.PRG',12)[2,8].unpack('N2')
SYM=File.read('out/glisse.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,s,a|
  [nom,a.hex+TAILLES.take(s.to_i).sum]
end
EQU=File.read('out/glisse.lst').scan(/^(\w+) +E:(\h{8})$/).to_h{|n,v|[n,v.hex]}
LONGS=%w[Metres PivotX PivotY Avalanche Altitude Noeud Score CordeP+96 CordeP+100 Voulu]
MOTS=%w[Etat Images Mesure Temps Runes Saltos Culbutes Monture Chute Appui Tour Elan AxeX AxeY Front Sens Figure Combo Schuss CordeN SurCorde CordeTemps Niveau Vol Zone ButRunes Dir Tenu PoseVue Plante Cap Vie Deferle Souffles Super]
MOTS.concat(%w[Course PasNiveau SignalSaut Allure Fenetre Reprises Lueur Reussis Accalmie Voile Epargne])
# Les quatre palettes partagent le même ciel. Vérifier aussi la jonction
# du dernier éclairage au premier, avec un cran au plus par composante ST.
raise 'Invalid lighting clock' unless EQU.fetch('FIN_PISTE')==PAS_PISTE &&
  PAS_PISTE%PAS_LUMIERE==0 && PAS_PISTE/PAS_LUMIERE<NB_LUMIERES
cycles=File.binread('out/lumieres.bin').unpack('n*').each_slice(32).each_slice(NB_LUMIERES).to_a
ciels=cycles.map{|cycle|cycle.map{|palette|palette[16,15]}}.uniq
raise 'Inconsistent skies' unless cycles.size==4 && ciels.size==1 && ciels.first.uniq.size==NB_LUMIERES
cycles.each do |cycle|
  (cycle+[cycle.first]).each_cons(2) do |a,b|
    raise 'Abrupt lighting change' unless a.zip(b).all?{|u,v|
      [8,4,0].all?{|bit|(((u>>bit)&7)-((v>>bit)&7)).abs<=1}
    }
  end
end
# Après la première VBL du titre avec le lecteur accéléré,
# avant le point de synchronisation Temps=150 utilisé par controles.
DEPART={'st'=>1195,'ste'=>1695}
TRAMES=1800
# Toutes les fautes d'une série sont relevées avant de conclure.
FAUTES=Queue.new
Thread.report_on_exception=false
def commande(m)
  rom=m=='ste' ? 'tos162uk.img' : 'tos104uk.img'
  ["#{ROOT}/build/neost-headless","#{ROOT}/roms/#{rom}",'--machine',m,'--mem','1m',
   '--fastfdc','--disk',DISQUE,'--disk-ro']
end
def neost(m,*args)
  out,log,rc=Open3.capture3(*commande(m),*args.map(&:to_s))
  raise "#{m}: #{log.lines.last(3).join}" unless rc.success? && log.include?('@ 50 Hz') && !log.include?('halted')
  out
end
# Rejouer le même départ pour isoler les seuils. Les descentes complètes
# vérifient le gain des charges sans aucune écriture en mémoire.
def controles(m,etat,base)
  IO.popen([*commande(m),'--load-state',etat,'--server'],'r+',err:File::NULL) do |io|
    ordre=lambda do |s|
      io.puts s
      rep=io.gets
      raise "#{m}: #{s} failed: #{rep}" unless rep&.start_with?('ok')
      rep
    end
    lire=->(n,t=%w[Metres RecordMetres DerniereChute].include?(n) ? 4 : 2,d=0){ordre.("peek #{(base+SYM.fetch(n)+d).to_s(16)} #{t}").split.last.hex}
    total=->(nom){lire.('Compteurs',2,2*EQU.fetch("C_#{nom}"))}
    objet=lambda do |type,x,y|
      # Le premier emplacement est libre à ce stade de l'élan.
      dx=lire.('PivotX',4)/256+x
      dy=lire.('PivotY',4)/256+y
      hex=[dx,dy,EQU.fetch("T_#{type}"),0].pack('N2n2').unpack1('H*')
      ordre.("poke #{(base+SYM.fetch('Objets')).to_s(16)} #{hex}")
    end
    poser=->(n,v,t=2){ordre.("poke #{(base+SYM.fetch(n)).to_s(16)} #{format("%0#{t*2}x",v)}")}
    jeu=->(j,t){ordre.("joy #{j}");ordre.("run #{t}")}
    # Le délai de démarrage depuis la disquette diffère entre ST et STE.
    # Partir à la même image du titre et pousser jusqu'à la première
    # rangée de runes pour les essais de réception. Les descentes
    # longues restent indépendantes de ce calage.
    jeu.('00',1)
    160.times do
      # Aligner aussi la phase vidéo : le titre se prépare désormais
      # plus vite et une commande peut sinon arriver une image plus tard.
      break if lire.('Temps')>=150 && lire.('Trames')==0
      ordre.('run 1')
    end
    raise "#{m}: invalid title timing #{lire.('Temps')}" unless lire.('Temps')==150
    ordre.('save 5')
    if ENV['CYCLES']=='1'
      mesure_cycles(m,etat,base,ordre,jeu)
      ordre.('load 5')
    end
    if ENV['ENDURANCE']=='1'
      endurance(m,base,ordre,lire,jeu)
      ordre.('load 5')
    end
    if ENV['LONG']=='1'
      apprentissage(m,lire,jeu,total)
      ordre.('load 5')
    end
    panoramas(m,base,ordre,lire,jeu)
    ordre.('load 5')
    ski_libre(m,ordre,lire,jeu,poser)
    ordre.('load 5')
    balade(m,ordre,lire,jeu,poser)
    ordre.('load 5')
    jeu.('80',4)
    jeu.('00',36)
    jeu.('08',120)
    jeu.('00',10)
    ordre.('save 0')
    commandes(m,ordre,lire,jeu,poser)
    relief(m,base,ordre,lire,jeu,poser)
    geants(m,base,ordre,lire,jeu,poser,objet,total)
    puts "#{m}  campaign tested through level #{EQU.fetch('NbNiveaux')}"
    # En l'air, le temps, la position, les jauges et la lecture du son
    # restent immobiles. Garder P enfoncé ne referme pas le panneau.
    jeu.('80',25)
    ordre.('key make 19')
    ordre.('run 26')
    fige=-> { %w[Temps Course PasNiveau Vol Fenetre Selle Souffles].map{|k|lire.(k)}+
      %w[PivotX PivotY Avalanche Score LitAir].map{|k|lire.(k,4)} }
    avant=fige.()
    FAUTES << "#{m}: pause panel" unless lire.('EnPause')==1 && lire.('PanHaut')==77 && lire.('Vol')>0
    ordre.('run 15')
    ordre.('key break 19')
    jeu.('00',10)
    FAUTES << "#{m}: pause drift" unless fige.()==avant
    ordre.('save 6')
    jeu.('80',6)
    FAUTES << "#{m}: fire resume jumped" unless lire.('EnPause')==0 && lire.('Demande')==0 && fige.()!=avant
    ordre.('load 6')
    ordre.('key make 19')
    ordre.('run 8')
    FAUTES << "#{m}: P did not resume" unless lire.('EnPause')==0 && fige.()!=avant
    ordre.('load 0')
    # Une seule pression et deux pressions trop espacées restent un schuss.
    poser.('Souffles',3)
    jeu.('02',6)
    jeu.('00',21)
    jeu.('02',6)
    FAUTES << "#{m}: accidental boost" unless lire.('Souffles')==3 && lire.('Super')==0
    ordre.('load 0')
    poser.('Souffles',3)
    jeu.('02',6)
    jeu.('00',6)
    jeu.('02',6)
    FAUTES << "#{m}: double down failed" unless lire.('Souffles')==0 && lire.('Super')>280
    # Une direction tenue sur la neige ne devient pas une rotation au
    # décollage. Un nouvel appui dans le même vol prend bien la main.
    ordre.('load 0')
    jeu.('08',9)
    jeu.('88',9)
    jeu.('08',21)
    FAUTES << "#{m}: ground push spins" unless lire.('Vol')>0 && lire.('Tourne')==0
    jeu.('00',6)
    jeu.('08',9)
    FAUTES << "#{m}: manual spin lost" unless lire.('Tourne')==1 && lire.('Manuel')==8
    # L'étoile signale aussi le redressement d'une rotation libre.
    %w[04 08].each do |sens|
      ordre.('load 0')
      jeu.('80',8)
      etoile=false
      angles=[]
      36.times do
        jeu.(sens,1)
        etoile ||= lire.('Lueur')>0 && lire.('Manuel')>0 && lire.('Assiste')==0
        # Après la première VBL, la pose est calculée, même si le
        # dessin déborde sur la trame suivante. La semelle parcourt
        # un cercle, la caméra doit suivre le barycentre des trois masses.
        next unless lire.('Trames')==1 && lire.('Tourne')>0 && lire.('Chute')==0
        x=2*lire.('MilieuX',4)+lire.('Points',4,EQU.fetch('PH'))
        y=2*lire.('MilieuY',4)+lire.('Points',4,EQU.fetch('PH')+4)
        angles << lire.('PoseVue')
        FAUTES << "#{m}: spin centre moved #{sens}" unless
          (lire.('VueX',4)+EQU.fetch('BRAM_X')-x/(9*256)).abs<=1 &&
          (3*lire.('AncreY',4)-y-28*256).abs<=4
      end
      FAUTES << "#{m}: missing manual spin cue #{sens}" unless etoile
      FAUTES << "#{m}: unstable spin poses #{sens} #{angles}" unless angles.uniq.size>=6 &&
        angles.all?{|a|a.between?(EQU.fetch('PoseVrille'),EQU.fetch('PoseChute')-1)}
    end
    figures(m,base,ordre,lire,jeu,total,poser)
    # Même consigne de réception pour les trois poses hautes.
    3.times do |rang|
      ordre.('load 0')
      poser.('RangHaut',rang)
      jeu.('80',8)
      jeu.('00',13)
      jeu.('01',21)
      FAUTES << "#{m}: wrong high pose #{rang}" unless lire.('Figure')==4+rang && lire.('Voulu',4)==base+SYM.fetch('BanLache')
      ordre.('save 2')
      jeu.('01',41)
      FAUTES << "#{m}: high pose #{rang} held to landing" unless lire.('Culbutes')==1
      FAUTES << "#{m}: missing landing feedback" unless lire.('Cause')==1 && lire.('Voulu',4)==base+SYM.fetch('BanChute')
      ordre.('load 2')
      jeu.('00',41)
      FAUTES << "#{m}: high pose #{rang} released" unless lire.('Culbutes')==0
    end
    ordre.('load 0')
    # Même entrée, même terrain. Un sapin ou sa variante régionale
    # ne doit changer ni les trois points Verlet, ni l'élan ni le bilan.
    glisse=lambda do
      jeu.('00',15)
      [ordre.("peek #{(base+SYM.fetch('Points')).to_s(16)} 48").split.last,
       lire.('PivotX',4),lire.('Elan'),lire.('Allure'),lire.('Vie'),lire.('Chute'),lire.('InfoVie',4)]
    end
    reference=glisse.()
    libre=reference[1]
    %w[ARBRE MORT SAPIN GIVRE].each do |type|
      ordre.('load 0')
      objet.(type,48,14)
      FAUTES << "#{m}: scenery affects skiing: #{type}" unless glisse.()==reference
    end
    ordre.('load 0')
    objet.('ROCHER',48,14)
    jeu.('00',15)
    FAUTES << "#{m}: rock contact" unless lire.('Vie')==4 && lire.('Chute')>0 && lire.('PivotX',4)<libre-5*256
    FAUTES << "#{m}: missing obstacle feedback" unless lire.('Cause')==2 && lire.('Voulu',4)==base+SYM.fetch('BanObstacle')
    verifie_coeurs(m,ordre,lire)
    secours(m,base,ordre,lire,jeu,poser,objet)
    ordre.('load 0')
    objet.('ROCHER',214,72)
    jeu.('00',12)
    FAUTES << "#{m}: jump cue missing" unless lire.('SignalSaut')>0 && lire.('Voulu',4)==base+SYM.fetch('BanSaute')
    jeu.('80',8)
    FAUTES << "#{m}: jump cue in flight" unless lire.('SignalSaut')==0 && lire.('Voulu',4)!=base+SYM.fetch('BanSaute')
    ordre.('load 0')
    poser.('Repit',50)
    objet.('ROCHER',214,72)
    jeu.('00',12)
    FAUTES << "#{m}: jump cue while shielded" unless lire.('SignalSaut')==0
    # Les deux lignes, puis le choc du bélier et le verrou de changement.
    ordre.('load 0')
    poser.('Vie',4)
    objet.('ABRI',55,18)
    jeu.('02',15)
    FAUTES << "#{m}: low line" unless total.('COFFRES')==1 && lire.('Vie')==6 && lire.('Abri')>0
    FAUTES << "#{m}: healing feedback" unless lire.('InfoVie',4)==base+SYM.fetch('GainCoeur')
    verifie_coeurs(m,ordre,lire)
    ordre.('load 0')
    objet.('BELIER',32,0)
    jeu.('00',12)
    objet.('LOUP',32,0)
    jeu.('00',12)
    FAUTES << "#{m}: mount swapped too early" unless lire.('Monture')==1 && lire.('Compagnons')==1 && lire.('Protection')>150
    objet.('MUR',38,12)
    jeu.('00',12)
    FAUTES << "#{m}: ice wall" unless total.('FRACAS')==1 && lire.('Vie')==6
    poser.('Protection',0)
    objet.('LOUP',32,0)
    jeu.('00',12)
    FAUTES << "#{m}: mount change blocked" unless lire.('Monture')==4 && lire.('Compagnons')==2
    ordre.('load 0')
    jeu.('80',8)
    jeu.('00',21)
    ordre.('save 4')
    objet.('OR',31,0)
    jeu.('00',9)
    FAUTES << "#{m}: high line" unless total.('SOMMETS')==1 && lire.('Combo')==1
    # Décaler le même rocher d'un pas à la fois pour balayer les deux
    # parités du contrôle. Un franchissement ne paie qu'une fois.
    [17,22,27,32].each do |dx|
      ordre.('load 4')
      poser.('Combo',8)
      poser.('Fenetre',100)
      # Le saut redescend d'environ un pixel pour trois parcourus.
      # Garder la même hauteur de passage quelle que soit l'abscisse.
      objet.('ROCHER',dx,50+dx/3)
      jeu.('00',12)
      FAUTES << "#{m}: close call at #{dx}" unless total.('FROLES')==1 && lire.('Combo')==9 && lire.('Culbutes')==0
    end
    # L'élan supplémentaire se gagne dans les 240 ms avant l'appui.
    # Le même saut avec une saisie anticipée ne doit pas l'offrir.
    ordre.('load 0')
    jeu.('80',42)
    ordre.('save 7')
    # Après le même salto, une deuxième pression trop tôt doit expirer.
    # Dans la fenêtre, vérifier le vrai décollage et pas seulement Demande.
    [6,18].each do |attente|
      ordre.('load 7')
      jeu.('00',attente)
      jeu.('80',6)
      jeu.('00',32-attente)
      reparti=lire.('SautVoulu')==1 && lire.('Vol')>=6 && lire.('Touche')==0
      FAUTES << "#{m}: queued jump after #{attente} frames" unless reparti==(attente==18)
    end
    ordre.('load 7')
    jeu.('02',36)
    FAUTES << "#{m}: early grab gave a push" unless lire.('Relances')==0
    ordre.('load 7')
    jeu.('80',36)
    sans=lire.('PivotX',4)
    ordre.('load 7')
    jeu.('80',15)
    jeu.('02',21)
    FAUTES << "#{m}: timed push missed" unless lire.('Relances')==1 && lire.('PivotX',4)>sans && lire.('Voulu',4)==base+SYM.fetch('BanRelance')
    # Même saut tenu au-delà d'un tour, avec puis sans le front sous Bram.
    ordre.('load 0')
    jeu.('80',60)
    ordre.('save 1')
    ordre.('run 15')
    FAUTES << "#{m}: assisted landing failed" unless lire.('Saltos')==1 && lire.('Culbutes')==0 && lire.('Sauvetages')==0
    # Même réception, seul le geste précédent ou l'assistance varie.
    [[3,7,1,3],[3,2,1,4],[6,2,1,6],[6,7,0,7]].each do |combo,geste,aide,but|
      ordre.('load 1')
      poser.('Combo',combo)
      poser.('Fenetre',80)
      poser.('DernierGeste',geste)
      poser.('Assiste',aide)
      ordre.('run 15')
      FAUTES << "#{m}: combo #{combo} step to #{but} failed" unless lire.('Combo')==but
    end
    ordre.('load 1')
    poser.('Avalanche',lire.('PivotX',4)-30*256,4)
    ordre.('run 15')
    ecart=(lire.('PivotX',4)-lire.('Avalanche',4))/256
    FAUTES << "#{m}: perfect save failed" unless lire.('Sauvetages')==1 && ecart>250 && lire.('Reussis')==2
    # Les nœuds 158 à 189 sont présents dans l'anneau aux deux passages.
    pentes=-> {ordre.("peek #{(base+SYM.fetch('Pentes')+60).to_s(16)} 64").split.last}
    profil=pentes.()
    # Fin forcée pour vérifier le panneau et les deux types de reprise.
    ordre.('joy 00')
    objectifs=lire.('ListeDefis',4)
    poser.('Vie',0)
    poser.('Deferle',1)
    poser.('Poussee',3100)
    poser.('Avalanche',lire.('PivotX',4),4)
    ordre.('run 80')
    FAUTES << "#{m}: missing results" unless lire.('Etat')==2 && lire.('PanHaut')==95 && lire.('Record',4)==lire.('Score',4)
    graine=lire.('DepartGraine')
    record=lire.('Metres')
    ordre.('save 3')
    # La distance totale doit franchir la limite des 65 535 mètres.
    poser.('PivotX',(1600+70000*8)*256,4)
    jeu.('00',9)
    FAUTES << "#{m}: campaign distance truncated" unless lire.('Metres')==70000
    ordre.('load 3')
    jeu.('84',6)
    jeu.('00',54)
    FAUTES << "#{m}: wrong replay" unless lire.('Etat')==1 && lire.('ListeDefis',4)==objectifs && lire.('DepartGraine')==graine && lire.('Reussis')==0 && lire.('Metres')<record
    jeu.('08',120)
    jeu.('00',90)
    FAUTES << "#{m}: replay changed terrain" unless profil==pentes.()
    FAUTES << "#{m}: distance flag misplaced" unless lire.('FanionRecord',4)==1600+record*8 && lire.('RecordMetres')==record
    ordre.('load 3')
    FAUTES << "#{m}: first lost life" unless lire.('Vies')==2
    [2,1].each do |vies|
      jeu.('80',10)
      jeu.('00',12)
      FAUTES << "#{m}: continue #{vies}" unless lire.('Etat')==1 && lire.('Vie')==6 && lire.('Vies')==vies &&
        lire.('Niveau')==1 && lire.('DepartGraine')==graine && lire.('Metres')<record && lire.('Repit')>0
      poser.('Vie',2)
      poser.('Repit',0)
      objet.('MUR',17,3)
      jeu.('00',110)
      FAUTES << "#{m}: fatal ice wall" unless lire.('Etat')==2 && lire.('Vie')==0 && lire.('Vies')==vies-1 && lire.('Cause')==2
    end
    jeu.('80',10)
    FAUTES << "#{m}: same seed on new track" if lire.('DepartGraine')==graine
    FAUTES << "#{m}: goals not renewed" unless lire.('Etat')==1 && lire.('ListeDefis',4)!=objectifs && lire.('Reussis')==0 && lire.('Combo')==0
    ordre.('load 3')
    jeu.('88',18)
    FAUTES << "#{m}: results menu" unless lire.('Etat')==0 && lire.('Choix')==0 && lire.('RecordMetres')==record
    ordre.('load 5')
    ecole(m,ordre,lire,jeu)
    ordre.('key make 01')
    ordre.('run 45')
    FAUTES << "#{m}: VBL not restored" if ordre.('peek 70 4').split.last.hex==base+SYM.fetch('Vbl')
    io.puts 'quit'
  end
end
# Compter les cycles de 24 images complètes, interruptions comprises,
# entre la lecture des commandes et l'attente de la trame d'affichage.
def mesure_cycles(m,etat,base,ordre,jeu)
  debut=base+SYM.fetch('Boucle')
  fin=base+SYM.fetch('FinCalcul')
  instant=etat+'.cycles'
  mesure=lambda do |nom|
    ordre.('save 9')
    ordre.("export 9 #{instant}")
    depart=nil
    durees=[]
    cmd=[*commande(m),'--load-state',instant,'--frames','75','--trace','-']
    IO.popen({'NEOST_TRACE_CYC'=>'1'},cmd,err:File::NULL) do |io|
      io.each_line do |ligne|
        next unless ligne.start_with?('cyc=')
        espace=ligne.index(' ')
        pc=ligne[espace+1,8].hex
        if pc==debut
          depart=ligne[4...espace].to_i
        elsif pc==fin && depart
          durees << ligne[4...espace].to_i-depart
          depart=nil
        end
      end
    end
    raise "#{m}: incomplete cycle trace" unless $?.success? && durees.size>=24
    durees=durees.take(24)
    puts "#{m}  #{nom} cycles per picture, mean #{durees.sum/24}, peak #{durees.max}"
  end
  jeu.('80',4)
  jeu.('00',36)
  jeu.('08',120)
  jeu.('00',10)
  mesure.('ski')
  jeu.('80',12)
  mesure.('jump')
  ordre.('load 5')
  ordre.('key make 20')
  jeu.('00',18)
  ordre.('key break 20')
  jeu.('00',195)
  mesure.('demo')
end
# Les quatre premières descentes à la suite, sans intervention en mémoire.
# Le joueur regarde le signal toutes les 120 ms et réagit en 240 ms.
def apprentissage(m,lire,jeu,total)
  jeu.('80',4)
  jeu.('00',36)
  dernier_signal=false
  1.upto(4) do |niveau|
    avant=total.('SAUTS')
    1000.times do
      break if lire.('Etat')!=1 || lire.('Niveau')!=niveau
      signal=lire.('SignalSaut')>0
      if signal && !dernier_signal
        jeu.('00',12)
        jeu.('80',6)
      else
        jeu.('00',6)
      end
      dernier_signal=signal
    end
    sauts=total.('SAUTS')-avant
    puts "#{m}  level #{niveau}, #{sauts} jumps, #{lire.('Culbutes')} crashes so far"
    FAUTES << "#{m}: beginner course #{niveau}" unless lire.('Etat')==1 && lire.('Niveau')==niveau+1 &&
      sauts==niveau+2 && total.('MONTURES')==niveau-1 && lire.('Culbutes')==0 && lire.('Vies')==3
  end
end
# Deux heures PAL, sans écrire en mémoire ni charger un état en route.
# Comme à l'écran, repérer les obstacles devant la planche et envoyer
# une impulsion au joystick. Après le bilan, reprendre avec le même bouton.
def endurance(m,base,ordre,lire,jeu)
  lecture=->(nom,n){[ordre.("peek #{(base+SYM.fetch(nom)).to_s(16)} #{n}").split.last].pack('H*')}
  taille=EQU.fetch('NbObjets')*EQU.fetch('OTaille')
  mur=EQU.fetch('T_MUR')
  solides=lecture.('Solides',mur).bytes
  obstacles=solides.each_index.select{|i|solides[i]>0}
  obstacles << mur
  images=trames=retard=max_retard=departs=sommets=pertes=maximum=0
  precedent=nil
  attente=0
  (360_000/6).times do |i|
    etat=lire.('Etat')
    feu=false
    if etat==1
      niveau=lire.('Niveau')
      maximum=[maximum,niveau].max
      raise "#{m}: invalid endurance state" unless niveau<=EQU.fetch('NbNiveaux') && lire.('Vie')<=6 && lire.('Vies').between?(1,3)
      compteur=lire.('Images')
      course=lire.('Course')
      if precedent
        # Compteurs 16 bits, plusieurs tours pendant une session.
        images+=(compteur-precedent[0])&65535
        trames+=6
        retard+=6-((course-precedent[1])&65535)
        max_retard=[max_retard,retard.abs].max
      end
      precedent=[compteur,course]
      if attente<=0 && lire.('Appui')>0 && lire.('Chute')==0 && ![1,3].include?(lire.('Monture'))
        x=lire.('PivotX',4)>>8
        seuil=[42,24*lire.('Allure')].max
        feu=lecture.('Objets',taille).unpack('N*').each_slice(3).any? do |ox,_,type|
          (ox-x).between?(1,seuil) && obstacles.include?(type>>16)
        end
        attente=24 if feu
      end
    else
      if precedent
        if lire.('Victoire')>0
          sommets+=1
        else
          pertes+=1
        end
      end
      precedent=nil
      retard=0
      if attente<=0 && (etat==0 || etat==2 && lire.('Attente')==0)
        departs+=1
        feu=true
        attente=12
      end
    end
    jeu.(feu ? '80' : '00',6)
    attente-=6
    next unless (i+1)%5000==0
    puts format('%s endurance %d min, level %d, highest %d, %d starts, %d lives lost, %d wins, %.2f fps, max drift %d steps',
      m,(i+1)/500,lire.('Niveau'),maximum,departs,pertes,sommets,images*50.0/[trames,1].max,max_retard)
    $stdout.flush
  end
  FAUTES << "#{m}: endurance stalled" if trames<350_000 || images*20<trames*9 || max_retard>6
end
# Le serveur accepte au plus 4 Kio par lecture. Ne pas avancer la
# machine entre les morceaux du même tampon.
def octets(ordre,adresse,taille)
  donnees=''.b
  while donnees.bytesize<taille
    debut=adresse+donnees.bytesize
    n=[4096,taille-donnees.bytesize].min
    hex=ordre.("peek #{debut.to_s(16)} #{n}").split.last
    raise 'Short read from NeoST' unless hex.size==2*n
    donnees << [hex].pack('H*')
  end
  donnees
end
# Lire la vraie banque et le premier tampon entièrement préparé. Chacun
# des quatre plans avance d'un pixel, y compris au raccord des deux bords.
def panoramas(m,base,ordre,lire,jeu)
  pas=EQU.fetch('PAS_FOND')
  ciel=EQU.fetch('HAUT')+EQU.fetch('CIEL_VIDE')
  origine=base+SYM.fetch('Fond')
  fond=-> {lire.('PhaseFond',4)+ciel*pas}
  FAUTES << "#{m}: title landscape" unless fond.call==origine && lire.('PanHaut')==23 &&
    %w[Face Dos].all?{|page|octets(ordre,lire.(page,4),pas*6).bytes.all?(&:zero?)}
  ordre.('key make 23')
  jeu.('00',15)
  FAUTES << "#{m}: missing keyboard help" unless lire.('PanHaut')==41
  ordre.('key break 23')
  jeu.('00',15)
  FAUTES << "#{m}: help still open" unless lire.('PanHaut')==23
  jeu.('80',8)
  80.times do
    jeu.('00',3)
    break if fond.call!=origine
  end
  tampon=fond.call
  FAUTES << "#{m}: stalled panorama" unless tampon==origine+EQU.fetch('TAILLE_VUE')
  [12,35,59,86,EQU.fetch('H_PAYS')-1].each do |y|
    mots=File.binread('out/sommets.bin',pas,y*pas).unpack('n*')
    attendus=mots.each_with_index.map{|v,i|((v<<1)&65535)|mots[(i+4)%mots.size][15]}
    FAUTES << "#{m}: panorama row #{y}" unless octets(ordre,tampon+y*pas,pas)==attendus.pack('n*')
  end
end

def relief(m,base,ordre,lire,jeu,poser)
  # Seule l'inclinaison de la neige devant Bram change. La tangente
  # reste continue sous ses deux pieds et les tiges gardent leur élan.
  x=lire.('PivotX',4)>>12
  n=x+3
  h=lire.('Hauts',4,(n%128)*4)
  distances=[-640,0,1800].map do |pente|
    ordre.('load 0')
    28.times do |i|
      idx=(n+i)%128
      ordre.("poke #{(base+SYM.fetch('Pentes')+2*idx).to_s(16)} #{[pente].pack('s>').unpack1('H*')}")
      ordre.("poke #{(base+SYM.fetch('Hauts')+4*((idx+1)%128)).to_s(16)} #{[h+pente*(i+1)].pack('N').unpack1('H*')}")
    end
    jeu.('00',60)
    lire.('PivotX',4)/256
  end
  puts "#{m}  position after 60 steps uphill, flat, downhill #{distances.inspect}"
  FAUTES << "#{m}: gravity did not follow slope" unless distances.each_cons(2).all?{|a,b|b-a>15}
  ordre.('load 0')
  # Rejoindre les fondus de chaque niveau de la campagne. Les
  # parcours sans écriture mémoire vérifient ensuite la durée réelle.
  intervalle=nil
  # Une seule lecture complète par dessin. L'adresse de la réserve
  # change au fil des échanges avec les deux tampons de défilement.
  verifies={}
  reserve=lambda do |i|
    next false unless lire.('VueReserve')==i && lire.('BandesVue')==0
    verifies[i] ||= octets(ordre,lire.('ReserveFond',4),EQU.fetch('TAILLE_VUE'))==
      File.binread("out/#{PAYSAGES.fetch(i).first}.bin")
  end
  # Contrôler le pointeur réellement lu en VBL, hors du fondu. Le jeu
  # actualise la lumière tous les trois pas, l'atlas à l'instant demandé.
  lumiere=lambda do |rang,vue|
    pas=lire.('PasNiveau')
    bloc=PAYSAGES.fetch(vue)[2]*NB_LUMIERES
    adresse=lire.('Lumiere',4)-base-SYM.fetch('Lumieres')
    FAUTES << "#{m}: lighting at level #{rang+1}, step #{pas}" unless (0..2).any?{|retard|
      adresse==64*(bloc+heure_vue(rang,pas-retard))
    }
  end
  EQU.fetch('NbNiveaux').times do |rang|
    versant,vallee,col=ITINERAIRES.fetch(rang)
    lumiere.(rang,versant)
    FAUTES << "#{m}: landscape #{rang+1}" unless lire.('DecorActif')==versant &&
      lire.('PrepReste').between?(0,EQU.fetch('H_PAYS'))
    avant=intervalle
    intervalle=lire.('Intervalle')
    cible=[1400,1050,800,650,600][rang]
    cible=100 if rang==49
    FAUTES << "#{m}: obstacle spacing at level #{rang+1}" if (cible && intervalle!=cible) ||
      (avant && intervalle>avant)
    # Ne sauter que l'attente, jamais le chargement, le fondu ni le dessin.
    # Chaque vue doit être prête avant le passage au blanc. Le skieur
    # conserve ses collisions et ne reçoit aucun répit au milieu.
    poser.('Repit',400)
    poser.('PasNiveau',2360)
    jeu.('00',35)
    FAUTES << "#{m}: valley not ready #{rang+1}" unless reserve.(vallee) && lire.('DecorActif')==versant
    jeu.('00',28)
    FAUTES << "#{m}: valley fade #{rang+1}" unless lire.('Brume')>0 && lire.('Voile')==0 && lire.('DecorActif')==versant
    jeu.('00',116)
    FAUTES << "#{m}: wrong valley #{rang+1}" unless lire.('DecorActif')==vallee && lire.('Brume')==0 &&
      lire.('Voile')==0 && lire.('Zone')==rang%3 && lire.('Accalmie')==0 &&
      reserve.(col)
    lumiere.(rang,vallee)
    poser.('PasNiveau',4770)
    jeu.('00',15)
    FAUTES << "#{m}: premature pass #{rang+1}" unless lire.('Zone')==rang%3 && lire.('Voile')==0 && lire.('Niveau')==rang+1
    jeu.('00',75)
    FAUTES << "#{m}: pass #{rang+1}" unless lire.('Zone')==3 && lire.('DecorActif')==col && lire.('Niveau')==rang+1
    if rang==2
      # Depuis le col, une vie de réserve ramène au début du niveau 3.
      ordre.('save 8')
      poser.('Avalanche',lire.('PivotX',4),4)
      poser.('Chute',12)
      jeu.('00',90)
      FAUTES << "#{m}: pass checkpoint not prepared" unless lire.('Etat')==2 && lire.('Vies')==2 &&
        lire.('Zone')==3 && lire.('DecorActif')==col && reserve.(versant)
      jeu.('80',6)
      jeu.('00',154)
      FAUTES << "#{m}: slow pass checkpoint" unless lire.('Etat')==1 && lire.('Niveau')==3 &&
        lire.('PasNiveau').between?(154,164) && lire.('Vies')==2 && lire.('Vie')==6 && lire.('Zone')==2 && lire.('DecorActif')==versant
      ordre.('load 8')
    end
    jeu.('00',30)
    lumiere.(rang,col)
    poser.('PasNiveau',5385)
    jeu.('00',90)
    if rang==49
      FAUTES << "#{m}: no summit" unless lire.('Etat')==2 && lire.('Victoire')==1 && lire.('Vies')==3 && lire.('Niveau')==50
      break
    end
    FAUTES << "#{m}: wrong level after #{rang+1}" unless lire.('PasNiveau')<100 && lire.('Niveau')==rang+2 &&
      lire.('Zone')==(rang+1)%3 && lire.('DecorActif')==ITINERAIRES.fetch(rang+1).first && lire.('Famille').between?(0,7) &&
      lire.('LimiteFront')==650+11*(rang+1) && lire.('Vies')==3
    if rang==1
      # Après la dernière vie au lac, revenir aux sommets sans attente.
      ordre.('save 8')
      poser.('Vies',1)
      poser.('Avalanche',lire.('PivotX',4),4)
      jeu.('00',90)
      FAUTES << "#{m}: missing game over" unless lire.('Etat')==2 && lire.('Vies')==0 && lire.('Zone')==2 && reserve.(0)
      jeu.('80',6)
      jeu.('00',154)
      FAUTES << "#{m}: slow peaks restart" unless lire.('Niveau')==1 && lire.('Course').between?(154,160) &&
        lire.('Zone')==0 && lire.('DecorActif')==0 && lire.('Vies')==3
      verifie_coeurs(m,ordre,lire)
      ordre.('load 8')
    end
    if rang==8
      ordre.('save 8')
      score=lire.('Score',4)
      avant_reprise=lire.('PasFond',4)
      poser.('Avalanche',lire.('PivotX',4),4)
      jeu.('00',90)
      FAUTES << "#{m}: avalanche did not cost a life" unless lire.('Etat')==2 && lire.('Vies')==2 && lire.('Deferle')==0
      jeu.('80',12)
      FAUTES << "#{m}: checkpoint lost" unless lire.('Etat')==1 && lire.('Niveau')==10 && lire.('Vies')==2 &&
        lire.('Vie')==6 && lire.('Score',4)<=score && lire.('Zone')==0 && lire.('PasNiveau')<30
      FAUTES << "#{m}: stale camera after retry" unless lire.('PasFond',4)<avant_reprise &&
        lire.('DecorActif')==ITINERAIRES[9].first
      ordre.('load 8')
    end
  end
  FAUTES << "#{m}: incomplete panorama bank" unless verifies.values.count(true)==PAYSAGES.size
  ordre.('load 0')
end
# Même avec le clignotement du dernier cœur, le plan 2 doit toujours
# correspondre au nombre de demi-cœurs. Contrôler aussi la page cachée.
def verifie_coeurs(m,ordre,lire)
  vie=lire.('Vie')
  motif=File.binread('out/coeurs.bin',28,28*vie)
  %w[Face Dos].each do |page|
    debut=lire.(page,4)+3*160+EQU.fetch('COEURS_X')/2
    image=[ordre.("peek #{debut.to_s(16)} 976").split.last].pack('H*')
    dessin=7.times.map{|y|image[160*y+4,2]+image[160*y+12,2]}.join
    FAUTES << "#{m}: stale hearts on #{page}, expected #{vie}" unless dessin==motif
  end
end

def commandes(m,ordre,lire,jeu,poser)
  # Même partie au clavier et sur chacune des deux prises IKBD. Mesurer
  # aussi la distance, le saut et la posture après le décodage.
  distances={}
  %w[neutre J L K].zip([0,4,8,2],%w[00 24 26 25]).each do |nom,masque,code|
    %w[clavier port1 port0].each do |source|
      ordre.('load 0')
      if source=='clavier'
        ordre.("key make #{code}") if masque!=0
        ordre.('run 33')
      else
        jeu.(source=='port1' ? "0#{masque}" : "00 0#{masque}",33)
      end
      x=lire.('PivotX',4)
      distances[nom] ||= x
      FAUTES << "#{m}: #{source} #{nom}" unless (distances[nom]-x).abs<8*256 &&
        lire.('Dir')==masque && lire.('Entrees',1)==masque && lire.('Schuss')==(nom=='K' ? 1 : 0)
    end
  end
  puts "#{m}  control check at 660 ms in world pixels #{distances.transform_values{|x|x/256}}"
  FAUTES << "#{m}: brake or push ineffective" unless distances['J']<distances['neutre']-30*256 &&
    distances['L']>distances['neutre']+8*256 && distances['K']>distances['neutre']+8*256
  %w[17 10 11 1e 1f 2c 2d 1c].each do |code|
    ordre.('load 0')
    ordre.("key make #{code}")
    ordre.('run 1')
    ordre.("key break #{code}")
    ordre.('run 10')
    FAUTES << "#{m}: short key #{code} lost" unless lire.('SautVoulu')==1 && lire.('Vol')>0
  end
  %w[80 01].each do |v|
    ordre.('load 5')
    jeu.("00 #{v}",12)
    FAUTES << "#{m}: port 0 start #{v}" unless lire.('Etat')==1
  end
  # Une seule trame PAL à trois instants successifs, pour les deux prises.
  3.times do |phase|
    ['00 80','80 00'].each_with_index do |bouton,port|
      ordre.('load 0')
      ordre.("run #{phase}") if phase>0
      jeu.(bouton,1)
      jeu.('00 00',6)
      FAUTES << "#{m}: port #{port} tap lost at phase #{phase}" unless lire.('Vol')>0 && lire.('Tenu',1)==0
    end
    %w[19 39].each do |code|
      ordre.('load 0')
      poser.('Souffles',3)
      ordre.("run #{phase}") if phase>0
      ordre.("key make #{code}")
      ordre.('run 1')
      ordre.("key break #{code}")
      ordre.('run 6')
      ok=code=='19' ? lire.('EnPause')==1 : lire.('Super')>280
      FAUTES << "#{m}: key #{code} tap lost at phase #{phase}" unless ok
    end
  end
  ordre.('load 5')
  jeu.('88',1)
  jeu.('00',10)
  FAUTES << "#{m}: short joystick press lost" unless lire.('Etat')==1 && lire.('Choix')==0
  ordre.('load 0')
end
# Rejouer le même choc avec une pression précoce, dans la zone dorée,
# tardive et sans pression. Le feu qui relève ne doit pas faire sauter.
def secours(m,base,ordre,lire,jeu,poser,objet)
  info=->(nom){lire.('InfoVie',4)==base+SYM.fetch(nom)}
  ecart=-> {(lire.('PivotX',4)-lire.('Avalanche',4))/256}
  FAUTES << "#{m}: damage feedback" unless lire.('Vie')==4 && lire.('DureeVie')>0 && lire.('InfoVie',4)==base+SYM.fetch('Pertes')+12
  ordre.('save 8')
  jeu.('80',6)
  FAUTES << "#{m}: early recovery" unless lire.('Chute')>0 && lire.('Chute')<55 && lire.('ReprisesVives')==0
  ordre.('load 8')
  jeu.('00',21)
  poser.('Avalanche',lire.('PivotX',4)-68*256,4)
  jeu.('80',9)
  FAUTES << "#{m}: quick rise" unless lire.('Chute')==0 && lire.('ReprisesVives')==1 && lire.('Elan')>0 &&
    lire.('Abri')>80 && ecart.()>=300 && lire.('Vie')==4 && lire.('Demande')==0 && lire.('SautVoulu')==0 && info.('RepriseVive')
  ordre.('load 8')
  jeu.('00',39)
  jeu.('80',6)
  FAUTES << "#{m}: late recovery" unless lire.('ReprisesVives')==0 && lire.('Chute')>0
  ordre.('load 8')
  jeu.('00',57)
  poser.('Avalanche',lire.('PivotX',4)-68*256,4)
  jeu.('00',21)
  FAUTES << "#{m}: normal recovery" unless lire.('Chute')==0 && lire.('Abri')>20 && lire.('ReprisesVives')==0 && ecart.()>=140
  # Un coup encaissé par le compagnon, puis par le loup seul.
  [0,1].each do |amis|
    ordre.('load 0')
    objet.('LOUP',32,0)
    jeu.('00',12)
    poser.('Combo',4)
    poser.('Fenetre',115)
    poser.('Compagnons',amis)
    objet.('ROCHER',48,14)
    jeu.('00',15)
    FAUTES << "#{m}: mount protection #{amis}" unless lire.('Monture')==4*amis && lire.('Compagnons')==0 &&
      lire.('Combo')==4 && lire.('DerniereChute')==0 && lire.('Vie')==6 && info.(amis==1 ? 'AmiSauve' : 'BetePerdue')
  end
  ordre.('load 0')
  poser.('Vie',2)
  objet.('ROCHER',48,14)
  jeu.('00',33)
  jeu.('80',9)
  FAUTES << "#{m}: recovery after last heart" unless lire.('Deferle')==1 && lire.('ReprisesVives')==0
end
# Deux poses dans le même saut. La dernière pose validée fixe le geste
# à varier au saut suivant. Les deux ordres doivent donc se distinguer.
def figures(m,base,ordre,lire,jeu,total,poser)
  retour=-> {ordre.("peek #{(base+SYM.fetch('TexteGain')+2).to_s(16)} 16").split.last.then{|s|[s].pack('H*')}}
  [%w[01 02],%w[02 01],%w[02 02]].each do |a,b|
    ordre.('load 0')
    jeu.('80',9)
    jeu.(a,15)
    jeu.('00',6)
    jeu.(b,15)
    lien=a!=b
    FAUTES << "#{m}: trick sequence #{a}/#{b}" unless lire.('NbPrises')==2 && (lire.('Familles')==3)==lien
    FAUTES << "#{m}: early link payout" unless total.('LIENS')==0 && lire.('GainSaut',4)==0
    ordre.('save 8')
    jeu.('00',30)
    dernier=b=='01' ? 4 : lien ? 1 : 2
    FAUTES << "#{m}: trick order #{a}/#{b}" unless lire.('DernierGeste')==dernier && lire.('NbPrises')==0
    FAUTES << "#{m}: link reward #{a}/#{b}" unless total.('LIENS')==(lien ? 1 : 0) && lire.('Combo')==(lien ? 3 : 2)
    gain=lire.('GainSaut',4)
    texte=retour.()
    FAUTES << "#{m}: landing feedback #{texte.inspect}" unless gain>0 && texte.start_with?(lien ? 'LINK' : 'TRICK') && texte.end_with?("&#{gain}")
    next unless b=='01'
    ordre.('load 8')
    jeu.('01',34)
    FAUTES << "#{m}: dropped link scored" unless lire.('Culbutes')==1 && lire.('Familles')==0 && total.('LIENS')==0 && lire.('DureeGain')==0
  end
  # Une pose très courte reste blanche. Une pose validée maintient une
  # série qui expirerait en plein vol, sans payer avant l'atterrissage.
  ordre.('load 0')
  jeu.('80',9)
  jeu.('01',6)
  FAUTES << "#{m}: premature release warning" unless lire.('NbPrises')==0 && lire.('Voulu',4)!=base+SYM.fetch('BanLache')
  jeu.('01',12)
  FAUTES << "#{m}: trick not marked ready" unless lire.('NbPrises')==1 && retour.().include?('+')
  poser.('Combo',5)
  poser.('Fenetre',3)
  jeu.('00',9)
  FAUTES << "#{m}: midair combo timeout" unless lire.('Combo')==5 && lire.('Fenetre')==3
  jeu.('00',42)
  FAUTES << "#{m}: landing did not renew combo" unless lire.('Combo')==6 && lire.('Fenetre')>100
end
# Traverser le glacier puis le col en balade sans alimenter les records.
def balade(m,ordre,lire,jeu,poser)
  tap=->(v){jeu.(v,10);jeu.('00',10)}
  pause=-> {ordre.('key make 19');jeu.('00',24);ordre.('key break 19');jeu.('00',8)}
  tap.('02')
  tap.('08')
  jeu.('00',80)
  ordre.('save 1')
  jeu.('01',34)
  FAUTES << "#{m}: scenic start" unless lire.('Balade')==1 && lire.('Niveau')==2 &&
    lire.('Vol')==0 && lire.('SautVoulu')==0 && lire.('Demande')==0
  jeu.('00',140)
  jeu.('80',12)
  jeu.('00',12)
  FAUTES << "#{m}: scenic jump" unless lire.('Vol')>0
  jeu.('00',65)
  # Forcer le front au contact et passer par le rendez-vous du premier géant.
  poser.('PasNiveau',1297)
  poser.('Avalanche',lire.('PivotX',4),4)
  jeu.('00',86)
  FAUTES << "#{m}: scenic danger" unless lire.('Visiteur')==0 && lire.('Monture')==0 &&
    lire.('Vie')==6 && lire.('Vies')==3 && lire.('Etat')==1 && lire.('Front')==(-200 & 0xffff)
  poser.('PasNiveau',2396)
  jeu.('00',179)
  naturels=%w[ARBRE MORT SAPIN GIVRE].map{|n|EQU.fetch("T_#{n}")}+[0]
  FAUTES << "#{m}: scenic objects" unless EQU.fetch('NbObjets').times.all?{|i|
    naturels.include?(lire.('Objets',2,EQU.fetch('OTaille')*i+EQU.fetch('OT')))
  }
  hauteur=EQU.fetch('HAUT')*160
  FAUTES << "#{m}: scenic overlay" unless lire.('Voulu',4)==0 && lire.('Score',4)==0 &&
    lire.('Runes')==0 && lire.('DecorActif')==ITINERAIRES[1][1] &&
    %w[Face Dos].all?{|page|ordre.("peek #{lire.(page,4).to_s(16)} #{hauteur}").split.last=='00'*hauteur}
  pause.()
  instant=lire.('PasNiveau')
  jeu.('00',10)
  FAUTES << "#{m}: scenic pause" unless lire.('EnPause')==1 && lire.('PanHaut')==32 &&
    lire.('PasNiveau')==instant
  tap.('80')
  poser.('PasNiveau',4794)
  jeu.('00',150)
  FAUTES << "#{m}: scenic pass" unless lire.('DecorActif')==ITINERAIRES[1][2]
  poser.('PasNiveau',5390)
  jeu.('00',124)
  FAUTES << "#{m}: scenic next level" unless lire.('Niveau')==3 && lire.('Balade')==1 &&
    lire.('DecorActif')==ITINERAIRES[2][0] && lire.('Score',4)==0
  pause.()
  tap.('84')
  FAUTES << "#{m}: scenic menu" unless lire.('Etat')==0 && lire.('DepartLibre')==0 && lire.('Balade')==0
  # Départ clavier depuis la dernière piste, retour au sélecteur puis course normale.
  ordre.('load 1')
  2.times{tap.('04')}
  ordre.('key make 17')
  jeu.('00',24)
  ordre.('key break 17')
  jeu.('00',100)
  FAUTES << "#{m}: scenic keyboard" unless lire.('Niveau')==50 && lire.('Balade')==1
  poser.('PasNiveau',5395)
  jeu.('00',120)
  FAUTES << "#{m}: scenic finish" unless lire.('Etat')==0 && lire.('Balade')==0 &&
    lire.('DepartLibre')==50 && lire.('RecordsLibres',4,49*8+4)==0 && lire.('RecordMetres',4)==0
  tap.('80')
  jeu.('00',100)
  FAUTES << "#{m}: scenic leaked into race" unless lire.('Etat')==1 && lire.('Balade')==0 &&
    lire.('Niveau')==50 && lire.('Score',4)>0
  puts "#{m}  scenic skiing, transitions, pause and return to competition tested"
end

# Sélection au clavier et au manche, puis départ depuis le sommet.
# Seules l'arrivée de l'avalanche et la fin de piste sont accélérées.
def ski_libre(m,ordre,lire,jeu,poser)
  tap=->(v){jeu.(v,10);jeu.('00',10)}
  ordre.('key make 25')
  ordre.('run 26')
  ordre.('key break 25')
  jeu.('00',10)
  FAUTES << "#{m}: K did not open free ski" unless lire.('DepartLibre')==1 && lire.('PanHaut')==41
  tap.('04')
  FAUTES << "#{m}: previous level" unless lire.('DepartLibre')==50
  jeu.('00',75)
  FAUTES << "#{m}: preview of last level" unless lire.('DecorActif')==ITINERAIRES.last.first && lire.('Etat')==0
  apercu=lire.('Lumiere',4)
  tap.('08')
  FAUTES << "#{m}: next level" unless lire.('DepartLibre')==1
  jeu.('08',55)
  jeu.('00',10)
  FAUTES << "#{m}: free ski repeat" unless lire.('DepartLibre').between?(3,12)
  tap.('02')
  FAUTES << "#{m}: free ski back" unless lire.('DepartLibre')==0 && lire.('Etat')==0
  tap.('02')
  tap.('04')
  tap.('80')
  FAUTES << "#{m}: free ski preview lighting" unless lire.('Lumiere',4)==apercu
  jeu.('00',150)
  FAUTES << "#{m}: last slope start" unless lire.('Niveau')==50 && lire.('Famille')==7 && lire.('Etat')==1 &&
    lire.('Zone')==1 && lire.('DecorActif')==ITINERAIRES.last.first && lire.('Vies')==3 &&
    lire.('Vie')==6 && lire.('Exercice',4)==0 && lire.('LimiteFront')==1189
  ordre.('save 8')
  poser.('Avalanche',lire.('PivotX',4),4)
  jeu.('00',90)
  FAUTES << "#{m}: free ski records" unless lire.('Etat')==2 && lire.('Vies')==2 &&
    lire.('RecordsLibres',4,49*8)==lire.('Score',4) && lire.('RecordsLibres',4,49*8+4)==lire.('Metres') &&
    lire.('Metres')>0 && lire.('Record',4)==0 && lire.('RecordMetres')==0
  tap.('80')
  FAUTES << "#{m}: free ski checkpoint" unless lire.('Niveau')==50 && lire.('Vies')==2 && lire.('Etat')==1
  FAUTES << "#{m}: checkpoint lighting" unless lire.('Lumiere',4)==apercu
  ordre.('load 8')
  poser.('PasNiveau',5385)
  jeu.('00',95)
  FAUTES << "#{m}: free ski finish" unless lire.('Etat')==2 && lire.('Victoire')==1 && lire.('Record',4)==0
  tap.('88')
  tap.('02')
  FAUTES << "#{m}: last level forgotten" unless lire.('DepartLibre')==50
  tap.('04')
  tap.('80')
  FAUTES << "#{m}: penultimate slope start" unless lire.('Niveau')==49 && lire.('Zone')==0 && lire.('Repere',4)==0
  ordre.('key make 19')
  ordre.('run 26')
  ordre.('key break 19')
  FAUTES << "#{m}: free ski pause" unless lire.('EnPause')==1 && lire.('PanHaut')==77
  tap.('84')
  FAUTES << "#{m}: free ski menu" unless lire.('EnPause')==0 && lire.('Etat')==0 && lire.('DepartLibre')==0
  tap.('80')
  FAUTES << "#{m}: free ski leaked into campaign" unless lire.('Niveau')==1 && lire.('Vies')==3 &&
    lire.('Record',4)==0 && lire.('RecordMetres')==0 && lire.('Repere',4)==0
  puts "#{m}  free ski, level selection, records and checkpoint tested"
end
# Avancer seulement l'horloge du niveau. Le visiteur, la commande,
# la prise en selle et le retour au bouclier suivent le jeu normal.
def geants(m,base,ordre,lire,jeu,poser,objet,total)
  visite=lambda do |seconde,dir='00'|
    ordre.('load 0')
    poser.('PasNiveau',seconde*50-4)
    jeu.(dir,100)
  end
  visite.(26,'02')
  FAUTES << "#{m}: automatic boarding in tuck" unless lire.('Visiteur')==EQU.fetch('M_OURS') && lire.('Monture')==0
  jeu.('00',268)
  FAUTES << "#{m}: visitor stayed behind" unless lire.('Visiteur')==0 && lire.('Monture')==0
  [[26,'Ours'],[60,'Dragon']].each do |temps,nom|
    visite.(temps)
    type=EQU.fetch("M_#{nom.upcase}")
    FAUTES << "#{m}: missing visitor #{nom}" unless lire.('Visiteur')==type &&
      lire.('Voulu',4)==base+SYM.fetch("BanAppel#{nom}")
    jeu.('02',9)
    FAUTES << "#{m}: mount #{nom}" unless lire.('Monture')==type && lire.('Visiteur')==0 &&
      lire.('Selle').between?(735,750) && lire.('DelaiBas')==0
    if nom=='Ours'
      brises=total.('FRACAS')
      objet.('MUR',38,12)
      jeu.('00',15)
      FAUTES << "#{m}: bear at ice wall" unless total.('FRACAS')>brises && lire.('Monture')==type && lire.('Vie')==6
    else
      jeu.('01',120)
      FAUTES << "#{m}: climb using Up" unless total.('AILE')==1
      poser.('Selle',105)
      jeu.('80',120)
      FAUTES << "#{m}: dragon dismount" unless lire.('Monture')==0 && lire.('Appui')>0 && lire.('Vie')==6
    end
  end
  ordre.('load 0')
end
# Dix passages complets, sans modifier la mémoire. Réagir aux signaux
# du jeu avec un retard de 240 à 360 ms, comme au joystick.
def ecole(m,ordre,lire,jeu)
  attendre=lambda do |nom,valeur|
    450.times do
      break if lire.('Etat')!=1 || lire.(nom)>=valeur
      jeu.('00',3)
    end
  end
  jeu.('04',18)
  FAUTES << "#{m}: practice wrap" unless lire.('Choix')==EQU.fetch('NbExercices')
  jeu.('00',10)
  2.times{jeu.('08',18);jeu.('00',10)}
  jeu.('80',8)
  jeu.('00',12)
  scores=[]
  (1..EQU.fetch('NbExercices')).each do |i|
    FAUTES << "#{m}: practice start #{i}" unless lire.('Etat')==1 && lire.('Choix')==i && lire.('Exercice',4)>0
    case i
    when 1
      attendre.('Course',36)
      jeu.('80',75)
      attendre.('Course',162)
      jeu.('80',75)
    when 2
      jeu.('02',470)
    when 3,4,6
      (i==3 ? 2 : 1).times do
        attendre.('SignalSaut',1)
        FAUTES << "#{m}: practice jump cue #{i}" if lire.('SignalSaut')==0
        jeu.('00',i==3 ? 12 : 18)
        jeu.('80',6)
        jeu.('00',9)
        jeu.('80',6) if i==6
      end
    when 5
      attendre.('Monture',2)
      jeu.('00',33)
      jeu.('80',18)
    when 7
      attendre.('Course',36)
      jeu.('80',9)
      jeu.('01',18)
      jeu.('02',18)
    when 8
      FAUTES << "#{m}: missing bear" unless lire.('Monture')==EQU.fetch('M_OURS')
    when 9
      attendre.('Course',36)
      3.times{jeu.('80',6);jeu.('00',12)}
      FAUTES << "#{m}: missing third hop" unless lire.('Double')==2
    when 10
      jeu.('80',120)
      haut=lire.('Altitude',4)
      jeu.('00',54)
      plane=lire.('Altitude',4)
      jeu.('02',54)
      bas=lire.('Altitude',4)
      bas-=1<<32 if bas>=1<<31 # Le contact peut tasser la neige d'une fraction de pixel.
      puts "#{m}  dragon climb, glide, dive #{[haut,plane,bas].map{|a|a/256}}"
      FAUTES << "#{m}: dragon flight" unless lire.('Monture')==EQU.fetch('M_DRAGON') &&
        haut.between?(100*256,220*256) && plane.between?(20*256,100*256) && bas.abs<20*256
    end
    attendre.('Metres',400)
    jeu.('00',30)
    scores << lire.('RecordsEcole',4,4*(i-1))
    FAUTES << "#{m}: practice finish #{i}" unless lire.('Etat')==2 && lire.('Metres')==400 && lire.('PanHaut')==95
    FAUTES << "#{m}: practice goal #{i}" unless lire.('Reussis')==1 && lire.('Progres')==([1,2,3,8].include?(i) ? 2 : 1) && scores.last==lire.('Score',4)
    if i==3
      # Refaire le parcours sans sauter. On doit pouvoir aller jusqu'au
      # bout, sans empocher la réussite ni réécrire le record.
      jeu.('80',8)
      jeu.('00',980)
      FAUTES << "#{m}: practice retry" unless lire.('Etat')==2 && lire.('Choix')==3 && lire.('Culbutes')==2 &&
        lire.('Vie')==6 && lire.('Reussis')==0 && lire.('RecordsEcole',4,8)==scores.last
    end
    jeu.('88',8)
    jeu.('00',12)
  end
  puts "#{m}  practice best scores #{scores.inspect}"
  FAUTES << "#{m}: practice changed run records" unless lire.('Record',4)==0 && lire.('RecordMetres')==0 && lire.('SerieDefis')==0
  ordre.('key make 19')
  ordre.('run 26')
  ordre.('key break 19')
  FAUTES << "#{m}: practice pause" unless lire.('Choix')==1 && lire.('EnPause')==1 && lire.('PanHaut')==77
  jeu.('84',18)
  FAUTES << "#{m}: practice menu" unless lire.('Etat')==0 && lire.('Choix')==0 && lire.('Exercice',4)==0 && lire.('EnPause')==0
  jeu.('00',10)
  jeu.('80',12)
  FAUTES << "#{m}: practice mode leaked" unless lire.('Etat')==1 && lire.('Exercice',4)==0 && lire.('RecordsEcole',4)==scores.first
end
def joue(m,etat,base,trames,entrees,poke=[],touches=[])
  sondes=(LONGS.map{|n|[n,4]}+MOTS.map{|n|[n,2]}).flat_map{|n,t|['--probe',format('%s=%x:%d',n.tr('+','_'),base+SYM.fetch(n[/\w+/])+n[/\+(\d+)/,1].to_i,t)]}
  out=neost(m,'--load-state',etat,'--frames',trames,'--probe-every',1,*sondes,
    *entrees.flat_map{|t,v|['--joy-at',t,v]},*poke,*touches)
  out.lines.grep(/^probe frame=/).map do |l|
    l.scan(/(\w+)=0x(\h+)/).to_h{|n,h|v=h.hex;bits=h.size*4;[n,v>=1<<(bits-1) ? v-(1<<bits) : v]}
  end
end
# Un essai lit l'état, sans connaître le terrain : sauter, garder le feu
# FEU trames, relâcher. La même entrée donne toujours la même descente.
def rythme(periode,feu,debut=60,fin=TRAMES-120,cote=nil)
  [[20,'80'],[24,'00']]+debut.step(fin,periode).flat_map{|t|[[t,'80'],*([[t+8,cote]] if cote),[t+feu,'00']]}
end
# Joueur tiré au sort, reproductible : sauts, saltos des deux côtés, figures
# hautes et basses, schuss entre deux.
def fantaisie(graine)
  h=Random.new(graine)
  t=40
  e=[[20,'80'],[24,'00'],[30,'02']]
  while t<TRAMES-200
    e << [t,'80'] << [t+4,'00']
    e << [t+14,%w[04 08 80 04][h.rand(4)]] << [t+44+h.rand(20),'00'] if h.rand<0.55
    e << [t+66,%w[01 02][h.rand(2)]] << [t+82+h.rand(8),'00'] if h.rand<0.7
    e << [t+94,'02']
    t+=110+h.rand(60)
  end
  e
end
Dir.mktmpdir('valbrume3') do |dir|
  DISQUE="#{dir}/Descent.st"
  FileUtils.cp('out/Descent.st',DISQUE)
  machines=(ENV['MACHINES']||'st ste').split
  machines.map do |m|
    Thread.new do
      etat="#{dir}/#{m}"
      # Le TOS tient l'adresse du programme dans _run ; la VBL la confirme.
      vbl=neost(m,'--frames',DEPART[m],'--save-state',etat,'--probe-every',DEPART[m],'--probe','v=70:4')[/.*v=0x(\h+)/m,1].hex
      base=vbl-SYM.fetch('Vbl')
      raise "#{m}: game not started" unless base.between?(0x8000,0x20000)
      # Les contrôles pas à pas et les descentes partent du même
      # instantané en lecture seule, dans des émulateurs distincts.
      verifications=Thread.new{controles(m,etat,base)}
      essais={titre: [],calme: [[20,'80'],[24,'00']],sauts: rythme(90,8),saltos: rythme(150,44,60,TRAMES-120,'84'),
        lou: fantaisie(1),bor: fantaisie(2),eira: fantaisie(3),skadi: fantaisie(4)}
      # Un seul doigt : garder le feu en l'air, sans jamais diriger.
      essais[:doigt]=rythme(150,60)
      essais[:debout]=[[20,'80'],[24,'00']]
      essais[:baisse]=[[20,'80'],[24,'00'],[30,'02']]
      essais[:demo]=[]
      essais[:schuss]=[[20,'80'],[24,'00'],[32,'0a'],[5450,'04']]
      durees={demo: 3200,debout: 200,baisse: 200,calme: 6200,schuss: 6020}
      r=essais.map do |n,e|
        Thread.new do
          touches=n==:demo ? ['--key-down',12,'d','--key-up',30,'d'] : []
          [n,joue(m,etat,base,durees.fetch(n,TRAMES),e,[],touches)]
        end
      end.to_h(&:value)
      FAUTES << "#{m}: automatic start" unless r[:titre].all?{|f|f['Etat']==0 && f['Course']==0 && f['Metres']==0}
      %i[calme schuss].each do |n|
        descente=r[n].drop_while{|f|f['Etat']!=1}
        dehors=descente.take_while{|f|f['Zone']==0}
        premier=descente.take_while{|f|f['Niveau']<2}
        puts "#{m}  #{n} first slope #{dehors.size/50.0} s, next level #{premier.size/50.0} s"
        # La première image contient déjà jusqu'à trois pas. Mesurer
        # le seuil sur l'horloge du jeu et les 90 secondes en trames PAL.
        suivant=descente[premier.size]
        FAUTES << "#{m}: short first slope #{n}" unless dehors.size>=4500 && dehors.last['Course']>=4800 &&
          suivant && suivant['Course']>=5400 && premier.any?{|f|f['Zone']==3} && descente.any?{|f|f['Niveau']==2 && f['Zone']==1}
      end
      FAUTES << "#{m}: fast start" unless r[:calme][120]['Metres'].between?(3,12)
      FAUTES << "#{m}: no downhill momentum" unless r[:calme][270,200].any?{|f|f['Allure']>=4}
      # Clavier commun aux Valbrume : le bloc AZQSWX fait feu, IJKL dirige,
      # Touches désignées par leur place sur un clavier QWERTY.
      clavier=lambda do |c|
        joue(m,etat,base,60,[],[],['--key-down',10,c,'--key-up',30,c])
      end
      feu=%w[a z q s w x].map{|c|Thread.new{[c,clavier.(c).any?{|f|f['Etat']==1}]}}.map(&:value)
      feu.each{|c,ok|FAUTES << "#{m}: key #{c} does not fire" unless ok}
      FAUTES << "#{m}: Space start lost" unless clavier.(' ').any?{|f|f['Etat']==1}
      {'i'=>1,'k'=>2,'j'=>4,'l'=>8}.map{|c,b|Thread.new{[c,b,joue(m,etat,base,90,[[20,'80'],[24,'00']],[],['--key-down',45,c,'--key-up',80,c])]}}.map(&:value).each do |c,b,v|
        FAUTES << "#{m}: key #{c} does not steer" unless v.any?{|f|f['Dir']==b}
      end
      # Même terrain, même départ : se baisser doit nettement lancer Bram.
      course=%i[debout baisse].map{|n|v=r.delete(n);v[120]['PivotX']-v[60]['PivotX']}
      puts format('%-3s tuck gains %d%% in the first two seconds',m,course[1]*100/course[0]-100)
      FAUTES << "#{m}: tucking does not speed up #{course}" if course[1]*100<course[0]*112
      # Un doigt suffit : le salto part sans direction.
      doigt=r[:doigt]
      puts format('%-3s one button: %d flips',m,doigt.map{|f|f['Saltos']}.max)
      FAUTES << "#{m}: holding fire does not flip" unless doigt.any?{|f|f['Saltos']>0}
      FAUTES << "#{m}: no release cue" unless doigt.any?{|f|f['Etat']==1 && f['Lueur']>0}
      # Le nom de la piste disparaît avant une seconde. Pas de défilement
      # des objectifs, puis une seule explication du coffre et de la couronne.
      depart=r[:calme].select{|f|f['Etat']==1 && f['Course'].between?(12,160)}
      titres=depart.chunk{|f|f['Voulu']}.map(&:first)
      FAUTES << "#{m}: opening banners" unless titres==[base+SYM.fetch('BanNiv1'),0] &&
        depart.all?{|f|f['Course']<50 || f['Voulu']==0}
      choix=r[:calme].select{|f|f['Niveau']==1 && f['Voulu']==base+SYM.fetch('BanChoix')}
      FAUTES << "#{m}: fork introduction" if choix.empty? || choix.last['Course']-choix.first['Course']>75
      FAUTES << "#{m}: first flip hidden" unless doigt.any?{|f|f['Etat']==1 && f['Voulu']==base+SYM.fetch('BanSalto')}
      FAUTES << "#{m}: tap starts a spin" if r[:sauts][40,120].any?{|f|f['Lueur']>0 || f['Saltos']>0}
      # Aucun de ces parcours ne demande de boost. Vérifier ensuite Espace.
      sans=r.reject{|n,_|%i[titre demo].include?(n)}
      FAUTES << "#{m}: unrequested boost" if sans.any?{|_,v|v.any?{|f|f['Etat']==1 && f['Super']>0}}
      FAUTES << "#{m}: charges without flips" if sans.any?{|_,v|v.each_cons(2).any?{|a,b|b['Etat']==1 && b['Souffles']>a['Souffles'] && b['Saltos']<=a['Saltos']}}
      FAUTES << "#{m}: demo without super speed" unless r[:demo].any?{|f|f['Super']>0}
      nom,i=sans.filter_map{|n,v|k=(40...v.size-40).find{|k|v[k]['Souffles']==3 && v[k,35].all?{|f|f['Chute']==0 && f['Etat']==1}};[n,k] if k}.first
      if nom
        v=joue(m,etat,base,i+35,essais[nom].select{|t,_|t<i+35},[],['--key-down',i,' ','--key-up',i+8,' '])
        gagne=(v[i+30]['PivotX']-r[nom][i+30]['PivotX'])/256
        puts format('%-3s boost: %d px ahead after 30 frames in %s',m,gagne,nom)
        FAUTES << "#{m}: Space does not boost, #{gagne} px" unless v[i+20]['Souffles']==0 && v[i+20]['Super']>200 && gagne>20
      else
        FAUTES << "#{m}: no run lands three flips"
      end
      libre=r[:calme]
      FAUTES << "#{m}: passive combo" if libre.any?{|f|f['Etat']==1 && f['Niveau']<3 && f['Combo']>0}
      FAUTES << "#{m}: first ram missing" unless libre.any?{|f|f['Niveau']==2 && f['Monture']==1}
      FAUTES << "#{m}: clean distance not counted" unless libre.any?{|f|f['Reussis'].odd?}
      FAUTES << "#{m}: no repeat penalty" unless doigt.any?{|f|f['Reprises']>0}
      FAUTES << "#{m}: no combo refill" unless doigt.each_cons(2).any?{|a,b|b['Combo']>0 && b['Combo']==a['Combo'] && b['Runes']>a['Runes'] && b['Fenetre']>a['Fenetre']}
      FAUTES << "#{m}: obstacle during transition" if libre.each_cons(2).any?{|a,b|b['Culbutes']>a['Culbutes'] && b['Voile']+b['Accalmie']>0}
      # Progression : on part au niveau 1, on ne saute aucun niveau, et le
      # premier propose trois obstacles après l'élan.
      # Une nouvelle partie remet le score à zéro : chacune se juge à part.
      parties=r.reject{|n,_|%i[titre demo].include?(n)}.flat_map do |n,v|
        v.select{|f|[1,2].include?(f['Etat']) && f['Vie']+f['Deferle']>0}.slice_when{|a,b|a['Etat']==2 && b['Etat']==1}.map{|g|[n,g]}
      end
      premiere=libre.select{|f|f['Niveau']==1}
      chocs=premiere.each_cons(2).filter_map{|a,b|[b['PasNiveau'],a['Vie']-b['Vie']] if b['Culbutes']>a['Culbutes']}
      puts "#{m}  beginner impacts (step, half hearts) #{chocs.inspect}"
      FAUTES << "#{m}: obstacle during warmup" if premiere.any?{|f|f['PasNiveau']<750 && f['Culbutes']>0}
      FAUTES << "#{m}: beginner obstacles" unless premiere.any?{|f|f['SignalSaut']>0} &&
        chocs.map(&:last)==[1,1,2] && chocs.each_cons(2).all?{|a,b|b.first-a.first>20*50}
      parties.each do |n,v|
        niveaux=v.map{|f|f['Niveau']}.reject(&:zero?).chunk_while{|a,b|a==b}.map(&:first)
        FAUTES << "#{m} #{n}: levels out of order #{niveaux}" unless niveaux==[*1..niveaux.size]
        # À bout de vie, l'avalanche se décroche, ni plus tôt ni plus tard.
        FAUTES << "#{m} #{n}: avalanche rule broken" unless v.all?{|f|(f['Deferle']>0)==(f['Vie']==0) && f['Vie']<=6}
        f=v.find{|x|x['Etat']==2}
        FAUTES << "#{m} #{n}: level 1 lost with #{f['Vie']} half hearts left" if f && f['Niveau']==1 && f['Vie']>0
      end
      # Dégâts gradués, et soins : la vie baisse par coups et remonte.
      ecarts=parties.flat_map{|_,v|v.each_cons(2).map{|a,b|b['Vie']-a['Vie']}}.reject(&:zero?).tally.sort
      puts format('%-3s hearts: changes %s, lowest %d',m,ecarts.inspect,parties.map{|_,v|v.map{|f|f['Vie']}.min}.min)
      FAUTES << "#{m}: damage is not graded #{ecarts}" if ecarts.count{|d,_|d<0}<2 || ecarts.none?{|d,_|d>0}
      # Sans commande, Bram reste stable : la pose suit la planche d'un cran à la
      # fois, sans aller-retour, et la planche ne se retourne jamais seule.
      libre=r[:calme].drop(40).chunk_while{|a,b|a['Images']==b['Images']}.map(&:first).select{|f|f['Etat']==1 && f['Chute']==0 && f['Monture']==0}
      suite=libre.slice_when{|a,b|b['Images']!=a['Images']+1}.to_a
      # Un aller-retour : la même pose revient dans les six images.
      gratuit=suite.sum do |g|
        poses=g.chunk_while{|a,b|a['PoseVue']==b['PoseVue']}.map{|q|[q[0]['PoseVue'],q.size]}
        poses.each_cons(3).count{|a,b,c|a[0]==c[0] && b[1]<=6}
      end
      penche=libre.map{|f|(f['Cap']>>8).abs}.max
      puts format('%-3s surf: %d pose flickers in %d frames, board tilts up to %d',m,gratuit,libre.size,penche)
      FAUTES << "#{m}: unstable stance, #{gratuit} flickers, tilt #{penche}" if gratuit*20>libre.size || penche>64
      # La démo se lance par D depuis le titre et dure au plus une
      # minute. L'avalanche peut la conclure, mais pas avant 48 secondes.
      # Couper aux remises à zéro : seule la première descente compte.
      r[:demo]=r[:demo].drop_while{|f|f['Etat']!=3 || f['Score']>0 || f['Metres']>70}.take_while{|f|f['Etat']==3}
      r[:demo]=r[:demo].slice_when{|a,b|b['Score']<a['Score']}.first||[]
      FAUTES << "#{m}: demo missing or cut short, #{r[:demo].size} frames" if r[:demo].size<2400
      r.each do |nom,v|
        FAUTES << "#{m} #{nom}: stale playfield" unless v.all?{|f|[0,30].include?(f['Epargne'])}
        v=v.drop(40) unless nom==:demo
        images=v.each_cons(2).count{|a,b|a['Images']!=b['Images']}
        # Le bilan se compose une seule fois, à l'arrivée de l'avalanche.
        blocs=v.chunk_while{|a,b|a['Images']==b['Images']}.to_a[1...-1].reject{|g|nom!=:titre && ![1,3].include?(g[0]['Etat']) || g.any?{|f|f['Etat']==2}}
        lentes=blocs.map(&:size).tally
        arrets=blocs.select{|g|g.size>4}
        fin=v.index{|f|f['Etat']==2}
        allure=v.take(fin||v.size).each_cons(50).map{|g|(g.last['PivotX']-g.first['PivotX'])/256.0/49}
        pli=v.each_cons(2).select{|a,b|b['SurCorde']>0 && a['CordeN']==b['CordeN'] && b['CordeN']>14}.map{|a,b|(b['CordeP_96']-a['CordeP_96']).abs/256.0}.max
        puts format('%-3s %-7s %5d m, %6d pts, %3d runes, %d flips, %d crashes, mounts %s, tricks %s, combo %d, rope %.1f, level %d, %.1f px/step max %.1f, end %s, frames %s',
          m,nom,v[(fin||0)-1]['Metres'],v.last['Score'],v.last['Runes'],v.last['Saltos'],v.last['Culbutes'],v.map{|f|f['Monture']}.uniq.sort.join,
          v.map{|f|f['Figure']}.uniq.sort.join,v.map{|f|f['Combo']}.max,pli||0,v.map{|f|f['Niveau']}.max,
          allure.sum/allure.size,allure.max,fin||'-',lentes.sort.inspect)
        # Une rampe suivie d'un ravin donne jusqu'à 540 pixels du monde de vide,
        # soit 180 à l'écran. Un choc enfonce la planche d'une dizaine d'écran.
        bas,haut=v.map{|f|f['Altitude']/256}.minmax
        FAUTES << "#{m} #{nom}: Bram left the slope #{bas}..#{haut}" unless bas> -36 && haut<560
        # Tiges rigides : la planche garde sa longueur, à un choc d'un pas près.
        # Les axes sont nuls pendant la remise à zéro d'une descente.
        l=v.reject{|f|f['AxeX']==0 && f['AxeY']==0}.map{|f|Math.hypot(f['AxeX'],f['AxeY'])/7168}
        FAUTES << format('%s %s: board stretched %.2f..%.2f',m,nom,l.min,l.max) unless l.all?{|x|x.between?(0.80,1.20)}
        # Deux trames par image en descente, trois en cas de surcharge.
        # Mesurer aussi la dérive de la physique sur l'horloge PAL.
        glisse=v.chunk_while{|a,b|a['Images']==b['Images']}.to_a[1...-1].select do |g|
          f=g[0]
          [1,3].include?(f['Etat'])
        end
        if glisse.size>100
          lourdes=glisse.count{|g|g.size>2}
          FAUTES << "#{m} #{nom}: slow frames #{lourdes}/#{glisse.size}" if lourdes*20>glisse.size
          FAUTES << "#{m} #{nom}: frame too short" if glisse.any?{|g|g.size<2}
          # Après le départ, un pas de physique par trame, à une image
          # près pour les deux extrémités de l'intervalle de mesure.
          piste=v.drop_while{|f|![1,3].include?(f['Etat']) || f['Metres']<30}.take_while{|f|[1,3].include?(f['Etat'])}
          if piste.size>100
            ecart=piste.last['Course']-piste.first['Course']-(piste.size-1)
            FAUTES << "#{m} #{nom}: physics drift by #{ecart} steps" if ecart.abs>3
          end
        end
        FAUTES << "#{m} #{nom}: stalled frames #{lentes}" if arrets.any?{|g|g.size>30 || g[0]['Metres']>30}
      end
      d=r[:demo]
      FAUTES << "#{m}: demo crashes" if d.last['Culbutes']>0
      FAUTES << "#{m}: demo without all mounts" unless d.map{|f|f['Monture']}.uniq.sort==[0,1,2,3,4]
      FAUTES << "#{m}: demo without all tricks" unless d.map{|f|f['Figure']}.uniq.sort==[*0..6]
      FAUTES << "#{m}: demo without flips or rope" if d.last['Saltos']<3 || d.map{|f|f['CordeTemps']}.max<12
      FAUTES << "#{m}: demo without pass or rune goal" unless d.any?{|f|f['Zone']==3} && d.map{|f|f['ButRunes']}.max>30
      FAUTES << "#{m}: ropes never bend" unless r.values.any?{|v|v.each_cons(2).any?{|a,b|b['SurCorde']>0 && a['CordeN']==b['CordeN'] && (b['CordeP_96']-a['CordeP_96']).abs>512}}
      FAUTES << "#{m}: no backflip" unless r.values.any?{|v|v.last['Saltos']>0}
      FAUTES << "#{m}: no crash" unless r.values.any?{|v|v.last['Culbutes']>0}
      FAUTES << "#{m}: never stuck in the snow" unless r.values.any?{|v|v.any?{|f|f['Plante']>0}}
      FAUTES << "#{m}: no mount" unless r.values.any?{|v|v.any?{|f|f['Monture']>0}}
      FAUTES << "#{m}: the avalanche never wins" unless r.values.any?{|v|v.any?{|f|f['Etat']==2}}
      verifications.join
    end
  end.each(&:join)
end
abort FAUTES.size.times.map{FAUTES.pop}.join("\n") unless FAUTES.empty?
puts "Descent, #{PAYSAGES.size} panoramas, free ski, ten practice courses, trick links, aerial feedback, pause, controls, queued jumps, jump cues, timed push, forks, combo tiers, close calls, ropes, mounts, giants, #{ITINERAIRES.size} levels, checkpoints, lives, hearts, both boosts, rescue, goals, replay, record, demo and exit OK"
