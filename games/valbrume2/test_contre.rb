# Parades précises, renvois et éliminations, depuis une copie de la disquette.
# MACHINES=st ou ste. VUES=dossier garde une capture de chaque retournement.
# Les pokes ne servent qu'à la mise en place : salle, position et départ du
# crabe. Tous les gestes passent par le manche ou par le clavier.
require_relative 'sonde'
Dir.chdir(__dir__)

class Contre < EssaiSalle
  Y=8
  TEMPS=10
  def verifie(texte,vrai)
    return if vrai
    etat=%w[BramX BramY Sol Geste TempsGeste Garde EcuPrecis Protection Blessures FlecheX Tension].to_h{|k|[k,signe(k)]}
    raise "#{@machine}: #{texte} #{etat} crabe=#{6.times.map{|i|signe('Crabes',2*i)}} archer=#{6.times.map{|i|signe('Archer',2*i)}}"
  end

  # Une trame à la fois, en notant la page affichée pour la cadence.
  def attend(texte,max=400,&bloc) = super(texte,max,&bloc)

  def salle(n)
    envoie('joy 00')
    envoie('key break 2a')
    pose('Suite',n)
    300.times{envoie('run 1');break if mot('Etape')==n && mot('Suite')==0 && mot('TempsPlage')>6}
    verifie("room #{n}",mot('Etape')==n)
    @pages.clear
  end

  # Un pas de jeu peut couper la pose. Attendre l'attente entre deux images.
  def place(x,y,regard=0)
    attend('step boundary'){mot('Trames')==0}
    {'BramX'=>x*16,'BramY'=>y*16,'Sol'=>y*16,'Elan'=>0,'Chute'=>0,'Regard'=>regard,'Protection'=>0,'Blessures'=>0}.each{|k,v|pose(k,v)}
  end

  def crabe(x,v)
    pose('Crabes',x*16)
    pose('Crabes',v,2)
    # La ronde s'arrête avant le bord : la prolonger de Bram au crabe.
    pose('Crabes',(x-60)*16,4)
    pose('Crabes',[signe('Crabes',6),x*16].max,6)
  end

  def leve(manche)
    case manche
    when :clavier then envoie('key make 2a')
    when :recul then envoie("joy #{mot('Regard')==0 ? '84' : '88'}")
    end
  end

  def baisse
    envoie('key break 2a')
    envoie('joy 00')
  end

  def frappe
    envoie('play F*6')
    envoie('joy 00')
    @pages.clear
  end

  def distance_trait
    (signe('FlecheX')-signe('BramX')).abs/16
  end

  def trait(x,regard,manche,ecart)
    place(x,134,regard)
    attend('arrow'){mot('FlecheX')!=0 && distance_trait<=ecart}
    leve(manche)
  end

  # Même tir, mêmes appuis de Bram. Faire face à la flèche en levant
  # l'écu, y compris si l'axe et le bouton tombent dans le même pas.
  def oriente_ecu
    [[110,0,'08','4d','2a'],[130,1,'04','4b','36']].each do |x,sens,axe,touche,maj|
      envoie('load 0')
      [0,4,6].each{|d|pose('Archer',56*16,d)} if sens==1
      place(x,134,1-sens)
      attend('incoming arrow'){mot('FlecheX')!=0 && distance_trait<=42}
      envoie('save 1')
      feu=sens==0 ? '88' : '84'
      essais={shift:["key make #{maj}","key make #{touche}"],
              stick:["joy #{feu}"], move:["joy #{axe}",'run 2',"joy #{feu}"],
              fire:['joy 80','run 2',"joy #{feu}"]}
      essais.each do |nom,commandes|
        envoie('load 1')
        commandes.each{|c|envoie(c)}
        @pages.clear
        attend("arrow parry #{nom} #{sens}",18){mot('Renvoi')!=0}
        verifie("wrong guard #{nom} #{sens}",mot('Garde')!=0 && mot('Geste')==0 &&
          (mot('Regard')==0)==(sens==0) && mot('Blessures')==0 && mot('Gel')>0)
        cadence("parry #{nom} #{sens}")
      end
    end
    # Écu tourné du mauvais côté depuis longtemps. Le maintenir tel
    # quel laisse le dos exposé. Pivoter bloque sans réarmer le renvoi.
    envoie('load 0')
    place(110,134,1)
    leve(:clavier)
    attend('guard facing away'){mot('FlecheX')!=0 && distance_trait<=44}
    envoie('save 1')
    attend('uncovered back',20){mot('Blessures')==1}
    envoie('load 1')
    appui('88',5)
    verifie('late turn',mot('Regard')==0 && mot('Garde')!=0 && mot('EcuPrecis')==0 &&
      mot('Geste')==0 && mot('TempsAide')>0 && mot('ManetteAide')==0)
    attend('block after turn',15){mot('FlecheX')==0}
    verifie('block feedback',mot('AvisParade')>0 && mot('Eclat',4)>0 && mot('Gel')==0 &&
      mot('Renvoi')==0 && mot('Blessures')==0 && mot('Archer',Y)!=0)
    avance(4)
    vue('blocked')
    baisse
    puts "#{@machine}: shield turns with Shift and stick, both arrow directions, exposed back and held block OK"
  end

  def archer
    salle(2)
    pose('Crabes',0,Y)
    pose('Crabes',0,12+Y)
    envoie('save 0')
    oriente_ecu
    # Le rebord de gauche regarde l'archer à droite, le bord de sa planche
    # le met à gauche de Bram. Les deux sens de l'écu doivent compter.
    %i[clavier recul].product([0,1]).each do |manche,regard|
      envoie('load 0')
      @pages.clear
      if regard==1
        pose('Archer',56*16)
        pose('Archer',56*16,4)
        pose('Archer',56*16,6)
      end
      trait(regard==0 ? 110 : 130,regard,manche,38)
      attend("reflected arrow #{manche} #{regard}",30){mot('Renvoi')!=0}
      baisse
      verifie('Missing parry cue',mot('AvisParade')>0)
      verifie('Shield parry hurt',mot('Blessures')==0)
      attend('archer down',120){mot('Archer',Y)==0}
      verifie('Arrow kept flying',mot('FlecheX')==0)
      avance(120)
      verifie('Archer returned',mot('Archer',Y)==0 && mot('Tension')==0 && mot('FlecheX')==0)
      cadence("arrow #{manche} #{regard}")
    end
    envoie('load 0')
    trait(110,0,:clavier,110)
    attend('late guard',60){mot('FlecheX')==0}
    verifie('Late guard must only protect',mot('Blessures')==0 && mot('Renvoi')==0 && mot('Archer',Y)!=0)
    # Archer éliminé pendant que son trait est en l'air : la courbe reste
    # celle du lâcher et la flèche blesse encore.
    envoie('load 0')
    place(110,134)
    attend('arrow'){mot('FlecheX')!=0}
    pose('Archer',0,Y)
    hauteurs=[]
    attend('orphan arrow',80){hauteurs << mot('FlecheY')/16;mot('Blessures')==1}
    verifie("Orphan arrow height #{hauteurs.minmax}",hauteurs.all?{|y|y.between?(100,112)})
    puts "#{@machine}: arrows returned both ways, late guard, orphan arrow OK"
  end

  # X de gauche de la planche du crabe, dans le port puis dans les mines.
  def crabes(n,x)
    salle(n)
    pose('Archer',0)
    pose('Crabes',0,12+Y)
    envoie('save 0')
    retourne=lambda do |manche|
      envoie('load 0')
      place(x,176)
      crabe(x+42,-8)
      attend('crab in range',80){mot('Crabes')-mot('BramX')<=(manche==:recul ? 20 : 23)*16}
      leve(manche)
      attend("flipped crab #{manche}",16){signe('Crabes',TEMPS)<0}
      baisse
      verifie('Flip hurt Bram',mot('Blessures')==0)
    end
    %i[clavier recul].each do |manche|
      retourne.call(manche)
      # Seize pas, plus les quatre du gel de la parade.
      avance(20)
      verifie('Bash finished its own flip',mot('Crabes',Y)!=0 && signe('Crabes',TEMPS)<0)
      if ENV['VUES'] && manche==:clavier
        envoie("shot #{File.join(File.expand_path(ENV['VUES']),"#{@machine}-#{n}.png")}")
      end
      frappe
      attend("counter #{manche}",40){mot('Crabes',Y)==0}
      cadence("crab #{manche}") if @pages.size>8
    end
    # Un rebond achève aussi. Sans coup, le crabe se relève et reste actif.
    retourne.call(:clavier)
    avance(8)
    pose('BramX',mot('Crabes'))
    pose('BramY',150*16)
    pose('Sol',0)
    pose('BordSaut',0)
    envoie('save 1')
    attend('finishing stomp',40){mot('Crabes',Y)==0}
    verifie('Missing bounce',signe('Chute').between?(-40,-34) && mot('Blessures')==0)
    cadence('short bounce')
    envoie('load 1')
    envoie('joy 01')
    attend('high stomp',40){mot('Crabes',Y)==0}
    verifie('Missing high bounce',signe('Chute')<=-60 && mot('Blessures')==0)
    envoie('joy 00')
    cadence('high bounce')
    retourne.call(:clavier)
    place(x,176)
    avance(90)
    verifie('Crab up too soon',signe('Crabes',TEMPS)<0)
    avance(14)
    verifie('Crab never recovered',mot('Crabes',TEMPS)==0 && mot('Crabes',Y)!=0)
    cadence('flipped crab')
    # Garde levée depuis longtemps : demi-tour, comme avant.
    envoie('load 0')
    place(x,176)
    crabe(x+50,-8)
    leve(:clavier)
    attend('late guard',120){signe('Crabes',2)>0}
    verifie('Late guard flipped',mot('Crabes',TEMPS)==0 && mot('Blessures')==0)
    baisse
    # Coup simple : étourdi 200 pas. Pleine charge : éliminé.
    envoie('load 0')
    place(x,176)
    crabe(x+24,0)
    frappe
    attend('simple hit',40){mot('Crabes',TEMPS)>0}
    verifie('Simple hit changed',mot('Crabes',TEMPS).between?(198,200) && mot('Crabes',Y)!=0)
    # Reproduire la réception de Twin Falls au dernier pas du retrait.
    # Le contact ne redevient dangereux qu'après avoir quitté la zone.
    avance(34)
    place(x+18,172)
    pose('Sol',0)
    pose('Chute',48)
    pose('Crabes',2,TEMPS)
    avance(18)
    verifie('respawn under Bram',mot('Sol')==176*16 && mot('Crabes',TEMPS)==1 &&
      mot('RangChocs')==0 && mot('Protection')==0)
    envoie('joy 08')
    attend('patrol restart',32){mot('Crabes',TEMPS)==0}
    verifie('safe clearance',mot('BramX')-mot('Crabes')>24*16 && mot('Blessures')==0)
    envoie('joy 04')
    attend('contact after restart',30){mot('Blessures')==1}
    cadence('patrol restart')
    envoie('load 0')
    place(x,176)
    crabe(x+36,0)
    envoie('play F*54')
    envoie('joy 00')
    attend('charged kill',30){mot('Crabes',Y)==0}
    # La chute ramène Bram au palier, pas l'adversaire.
    pose('BramX',x*16-20*16)
    pose('BramY',182*16)
    pose('Sol',0)
    pose('Chute',10)
    attend('fall',60){mot('Protection')>60}
    avance(60)
    verifie('Crab came back',mot('Crabes',Y)==0)
    puts "#{@machine}: room #{n}, flip, counter, stomp, recovery, charged kill OK"
  end

  # La crique défile : tout l'écran est recopié avec le crabe sur le dos.
  def defilement
    # Installer le crabe du sable sur la passerelle, à mi-hauteur.
    place(85,126)
    {0=>123*16,2=>-8,4=>98*16,6=>137*16,Y=>126*16,12+Y=>0}.each{|d,v|pose('Crabes',v,d)}
    attend('cove crab',80){mot('Crabes')-mot('BramX')<=23*16}
    leve(:clavier)
    attend('cove flip',16){signe('Crabes',TEMPS)<0}
    baisse
    avance(8)
    depart=mot('Camera')
    pose('BramX',70*16)
    pose('BramY',74*16)
    pose('Sol',74*16)
    @pages.clear
    avance(40)
    verifie("cove scroll #{depart}->#{mot('Camera')} pages #{@pages.chunk_while{|a,b|a==b}.map(&:size)}",mot('Camera')>=depart+30 && signe('Crabes',TEMPS)<0)
    cadence('cove scroll')
    puts "#{@machine}: flipped crab while the cove scrolls OK"
  end

  # La fenêtre se rouvre au plus tous les 24 pas.
  def cadence_ecu
    salle(2)
    place(20,134)
    ouvert=0
    96.times do |i|
      envoie(i%8<4 ? 'key make 2a' : 'key break 2a')
      avance
      ouvert+=1 if mot('EcuPrecis')>0
    end
    verifie("Shield tapping #{ouvert}/96",ouvert.between?(30,54))
    puts "#{@machine}: shield tapping, precise #{ouvert} frames out of 96"
  end

  def vue(nom)
    return unless ENV['VUES']
    envoie("shot #{File.join(File.expand_path(ENV['VUES']),"#{@machine}-#{nom}.png")}")
  end

  def appui(manche,pas)
    envoie("joy #{manche}")
    avance(pas)
  end

  def enchainements
    salle(1)
    pose('Crabes',0,Y)
    place(160,176)
    avance(6)
    envoie('save 0')
    # La direction du coup doit survivre au relâchement du manche.
    appui('80',4)
    envoie('joy 00')
    attend('hammer contact',30){mot('Geste')==64 && mot('TempsGeste')>=19}
    envoie('save 1')
    {'82'=>288,'81'=>304,'88'=>392,'80'=>424}.each do |j,geste|
      envoie('load 1')
      @pages.clear
      appui(j,4)
      envoie('joy 00')
      verifie("early cancel #{j}",mot('Geste')==64)
      attend("buffered move #{j}",20){mot('Geste')==geste}
      verifie("consumed once #{j}",mot('FeuRetenu')==0 && mot('Sol')!=0)
      avance(36)
      verifie("stale command #{j}",mot('Geste')==0 && mot('Charge')==0)
      cadence("chain #{j}")
    end
    # Un choc reçu dans le dos annule le geste déjà commandé.
    envoie('load 1')
    appui('82',4)
    envoie('joy 00')
    pose('Crabes',150*16)
    pose('Crabes',176*16,Y)
    attend('interrupted swing',6){mot('Geste')==208}
    verifie('stale attack after a hit',mot('FeuRetenu')==0 && mot('RangChocs')==1)
    avance(20)
    verifie('no delayed kick',mot('Geste')==0)
    envoie('load 1')
    appui('82',4)
    appui('00',4)
    appui('01',4)
    verifie('jump replaces kick',mot('Sol')==0 && mot('Geste')==0 && mot('FeuRetenu')==0)
    # La défense peut remplacer le retour mais pas le contact.
    envoie('load 1')
    envoie('key make 2a')
    avance(3)
    verifie('kept hammer contact',mot('Geste')==64 && mot('Garde')==0)
    attend('early keyboard guard',6){mot('Garde')!=0}
    verifie('guard after contact',mot('TempsGeste').between?(25,27) && mot('EcuPrecis')>0)
    envoie('key break 2a')
    envoie('load 1')
    avance(7)
    appui('84',4)
    verifie('early stick guard',mot('Garde')!=0 && mot('Geste')==0 && mot('EcuPrecis')>0 && mot('Regard')==0)
    puts "#{@machine}: buffered kick, uppercut, thrust, combo, jump and recovery guard OK"
  end

  def retrait
    # Le même recul près du centre et à deux pas de chaque bord.
    [[160,0,136],[160,1,184],[127,0,121],[199,1,205]].each do |x,sens,fin|
      envoie('load 0')
      place(x,176,sens)
      @pages.clear
      appui(sens==0 ? '84' : '88',4)
      verifie('raised guard',mot('Garde')!=0)
      appui('82',6)
      verifie('shield retreat',mot('Geste')==368 && mot('Garde')!=0 && mot('Regard')==sens)
      verifie('no free parry',mot('EcuPrecis')==0 && mot('Protection')==0)
      vue("retreat-#{sens}") if x==160
      appui('80',18)
      verifie("stop at #{fin}",mot('BramX')==fin*16 && mot('Sol')==176*16 && mot('Elan')==0)
      verifie('hold guard',mot('Geste')==0 && mot('Garde')!=0 && mot('EcuPrecis')==0)
      appui('00',8)
      verifie('no automatic bash',mot('Garde')==0 && mot('Geste')==0)
      cadence('shield retreat')
    end
    # Le bouclier reste orienté. Aucun passe-droit contre une attaque
    # dans le dos pendant le déplacement.
    [1,-1].each do |cote|
      envoie('load 0')
      appui('84',4)
      appui('82',4)
      attend('guard step'){mot('Trames')==0}
      pose('Crabes',mot('BramX')+10*16*cote)
      pose('Crabes',176*16,Y)
      pose('Crabes',-8*cote,2)
      avance(4)
      verifie("shield side #{cote}",mot('RangChocs')==(cote>0 ? 0 : 1) && mot('Protection')>0)
    end
    envoie('load 0')
    appui('82',6)
    verifie('simultaneous kick',mot('Geste')==288 && mot('Garde')==0)
    puts "#{@machine}: retreat both ways, guard, edges and kick OK"
  end

  # Utiliser les indications réellement envoyées au dessin. Laisser
  # quatre pas de réaction avant de répondre au manche.
  def avertissements
    salle(2)
    pose('Crabes',0,Y)
    pose('Crabes',0,12+Y)
    place(110,134)
    attend('archer timer',120){mot('TempsAide').between?(30,48)}
    avance(4)
    vue('incoming')
    attend('duck signal',60){mot('ManetteAide')==2 && mot('TempsAide').between?(1,18)}
    avance(4)
    vue('duck')
    appui('02',38)
    verifie('avoided arrow',mot('RangChocs')==0 && mot('TempsAide')==0)
    cadence('archer timer')
    [9,19].each do |n|
      salle(n)
      pose('Crabes',0,Y)
      pose('Crabes',0,12+Y)
      place(252,92)
      pose('VagueNo',3)
      pose('Butin',7)
      attend('guardian',20){mot('RoiVie')>0}
      if n==9
        # À 52 pixels de plus, le signal doit attendre que le projectile
        # soit en vol, puis donner le temps de sauter depuis l'autre sol.
        envoie('save 2')
        place(200,92)
        attend('distant wave',110){mot('ManetteAide')==1}
        verifie('cue adjusted for distance',mot('RoiPose')==2 && mot('RoiOnde').between?(262,268))
        avance(4)
        appui('01',6)
        envoie('joy 00')
        avance(36)
        verifie('distant jump',mot('Sol')==92*16 && mot('RangChocs')==0)
        envoie('load 2')
      else
        pose('RoiVie',1)
      end
      @pages.clear
      attend('attack announced',80){mot('TempsAide').between?(22,40)}
      avance(6)
      verifie('wait for the signal',mot('ManetteAide')==0)
      vue("warning-#{n}")
      if n==19
        attend('high bolt',60){mot('ManetteAide')==2}
        avance(4)
        appui('02',32)
        envoie('joy 00')
      end
      attend("jump signal #{n}",120){mot('ManetteAide')==1}
      verifie('action window',mot('RoiTemps').between?(6,10) && mot('TempsAide')==0)
      avance(4)
      vue("jump-#{n}")
      appui('01',6)
      envoie('joy 00')
      attend('opening',50){signe('TempsAide')<0 && mot('Sol')==92*16}
      avance(4)
      vue("opening-#{n}")
      verifie('clean dodge',mot('RangChocs')==0 && mot('RoiOuvert')!=0)
      avant=mot('RoiVie')
      appui('80',4)
      envoie('joy 00')
      attend('counter hit',20){mot('RoiVie')==avant-1}
      cadence("guardian #{n}")
    end
    puts "#{@machine}: arrow warning, timed jump, high then low, safe counters OK"
  end

  def joue
    envoie('key make 03')
    envoie('run 6')
    envoie('key break 03')
    400.times{envoie('run 1');break if mot('Etat')==4 && mot('TempsPlage')>40}
    defilement
    archer
    # La passerelle de l'épave cède pendant le test de récupération.
    crabes(1,132)
    crabes(10,143)
    cadence_ecu
    enchainements
    retrait
    avertissements
  ensure
    @io.close
  end
end

Contre.teste if $PROGRAM_NAME==__FILE__
