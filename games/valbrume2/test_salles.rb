# Complément de test_scarabee.rb. Partager un démarrage et le même
# contrôle de cadence. Les entrées au menu se font entièrement au manche.
require_relative 'test_parcours'

class Scarabee
  include Duel
  def commande_duel(j,n=2) = envoie("play #{j}*#{n}")
  def lieu(x,y)
    attend('boundary'){mot('Trames')==0}
    {BramX:x*16,BramY:y*16,Sol:y*16,Chute:0,Elan:0,Protection:0,Abri:0}.each{|k,v|pose(k.to_s,v)}
  end

  def seul(n)
    salle(n)
    pose('Archer',0)
    pose('Archer',0,8)
    pose('Crabes',0,8)
    pose('Crabes',0,20)
    pose('FlecheX',0)
    @pages.clear
  end

  def suspendu? = envoie("peek #{adresse('Echelle')} 4").hex!=0

  # Lire les huit lettres centrales sur la page présentée, sans le manche.
  def centre_frise
    page=envoie("peek #{adresse('Face')} 4").hex
    (190..196).map{|y|envoie("peek #{(page+160*y+64).to_s(16)} 32")}
  end

  # Lire les deux pages une fois le bandeau stabilisé.
  def icones(x,y,lignes,octets)
    pages=%w[Face Dos].map do |nom|
      page=envoie("peek #{adresse(nom)} 4").hex
      lignes.times.map{|i|envoie("peek #{(page+160*(y+i)+x/2).to_s(16)} #{octets}")}
    end
    verifie("icon pages at #{x}",pages.first==pages.last)
    pages.first
  end

  # Deux sauts de suite sur la troisième échelle de la crique. La caméra
  # ne doit jamais laisser le casque franchir la limite du bandeau.
  def escalade_crique
    lieu(74,126)
    @pages.clear
    coup('01',56)
    avance(6)
    verifie('scrolling climb',mot('SauveY')==74*16 && mot('Camera')==38)
    cadence('scrolling ladder')
    lieu(176,74)
    coup('01',6)
    coup('80',6)
    attend('first apex',20){signe('Chute')>0}
    coup('01',6)
    verifie('midair grab',suspendu? && mot('SauveY')==74*16)
    coup('80',4)
    sommet=178
    36.times do
      avance
      y=signe('BramY').div(16)+mot('Camera')
      sommet=[sommet,y].min
      verifie("camera bound #{y}",y.between?(58,178) && mot('Camera')<=88)
    end
    verifie('land above ladder',mot('Sol')==22*16 && mot('SauveY')==74*16 && sommet<82)
    cadence('double ladder jump')
    puts "#{@machine}: scrolling ladder, second jump and camera bounds OK"
  end

  def barreaux
    seul(1)
    lieu(257,176)
    envoie('save 0')
    # Tolérance supplémentaire seulement si l'élan va vers l'échelle.
    [[244,24,true],[270,-24,true],[244,0,false],[270,24,false]].each do |x,v,prise|
      envoie('load 0')
      pose('BramX',x*16)
      pose('Elan',v)
      coup('01')
      verifie("ladder approach #{x} #{v}",suspendu? == prise && mot('Sol')==0)
      verifie('missed ladder still jumps',signe('Chute')<0) unless prise
    end
    envoie('load 0')
    @pages.clear
    coup('01',10)
    avance(6)
    y=mot('BramY')
    verifie('on rung',suspendu? && y.between?(163*16,169*16) && mot('ManetteAide')==4)
    vue('on-ladder')
    # Remplacer l'aide fixe sur les deux pages, puis la retrouver intacte.
    initiale=centre_frise
    envoie('key make 23')
    avance(8)
    verifie('direction on ladder',mot('ManetteAide')==0 && centre_frise!=initiale)
    envoie('key break 23')
    avance(8)
    2.times do
      verifie('ladder hint restored',centre_frise==initiale && mot('BramY')==y)
      avance(2)
    end
    cadence('climbing')
    envoie('save 1')
    # Feu à gauche et Espace à droite, sans appui au sol ni nouveau palier.
    [-1,1].each do |sens|
      envoie('load 1')
      envoie('key make 39') if sens==1
      coup(sens==1 ? '08' : '84',8)
      envoie('key break 39') if sens==1
      verifie("ladder jump #{sens}",!suspendu? && (mot('BramX')-257*16)*sens>0 &&
        mot('BramY')<y && signe('Chute')<0 && mot('Geste')==0 && mot('SauveY')==176*16)
      cadence('jump from rung')
    end
    # Garder haut pendant le saut ne reprend jamais l'échelle.
    envoie('load 1')
    coup('81',24)
    avance(4)
    verifie('no automatic grab',!suspendu? && signe('Chute')>0)
    coup('01',4)
    avance(4)
    verifie('catch on descent',suspendu? && mot('Chute')==0 && mot('SauveY')==176*16)
    vue('caught')
    envoie('joy 01')
    attend('top rung',40){mot('Sol')==130*16}
    envoie('joy 00')
    avance(6)
    verifie('saved only at top',mot('SauveY')==130*16 && mot('Abri')>0 && mot('RestaureAide')!=0)
    vue('checkpoint')
    cadence('catch and checkpoint')
    envoie('joy 02')
    avance(8)
    verifie('slide cue',suspendu? && mot('ManetteAide')==6)
    vue('slide')
    y=mot('BramY')
    coup('82',6)
    avance(4)
    bas=mot('BramY')
    avance(6)
    verifie('brake on rung',(bas-y).between?(14*16,22*16) && suspendu? && mot('BramY')==bas)
    coup('82',12)
    avance(4)
    verifie('end of slide',!suspendu? && mot('Sol')==176*16 && mot('SauveY')==130*16 && mot('Geste')==0)
    cadence('ladder slide')
    # Tout près du sol, le saut mémorisé garde la priorité.
    envoie('load 0')
    pose('Sol',0)
    pose('BordSaut',0)
    pose('BramY',169*16)
    pose('Chute',18)
    coup('01',2)
    attend('jump before landing',10){signe('Chute')<0}
    verifie('no grab at landing',!suspendu? && mot('Demande')==0)
    puts "#{@machine}: ladder approach, rung jumps, catch, checkpoint, slide and buffered jump OK"
  end

  def pas_prudent
    seul(1)
    envoie('save 0')
    # Les appuis de la passerelle s'étendent de 121 à 205 pixels.
    [[132,'06','05',121],[194,'0a','09',205]].each do |x,bas,haut,bord|
      envoie('load 0')
      @pages.clear
      lieu(x,176)
      envoie("joy #{bas}")
      avance(36)
      verifie("crouch at #{bord}",mot('Sol')==176*16 && (mot('BramX')-bord*16).abs<16 &&
        mot('Accroupi')!=0 && mot('Elan')==0 && mot('RangChocs')==0)
      vue("edge-#{bord}")
      coup(haut)
      verifie("jump from #{bord}",mot('Sol')==0 && signe('Chute')<0 && mot('Accroupi')==0)
      cadence('crouch at edge')
    end
    puts "#{@machine}: safe crouch and jump from both edges OK"
  end

  def reperage
    seul(5)
    avance(112)
    verifie('automatic direction',mot('Repos')>=100 && texte('CapTexte',16)=='SHELL LEFT' && mot('RestaureAide')!=0)
    cadence('automatic direction')
    vue('idle')
    coup('04')
    avance(6)
    verifie('hint cleared on both pages',mot('RestaureAide')==0)
    seul(4)
    lieu(48,135)
    envoie('key make 23')
    avance(8)
    verifie('high shell first',texte('CapTexte',16)=='SHELL UP RIGHT')
    pose('Butin',1)
    lieu(68,135)
    pose('Regard',0)
    avance(8)
    verifie('face the lock',texte('CapTexte',16)=='FACE LEFT   FIRE')
    vue('chest')
    pose('Regard',1)
    avance(8)
    verifie('open the chest',texte('CapTexte',16)=='FIRE TO OPEN')
    pose('Butin',7)
    avance(8)
    verifie('gate direction',texte('CapTexte',16)=='GATE  DOWN RIGHT')
    seul(11)
    avance(10)
    verifie('gems before key',texte('CapTexte',16)=='CHEST UP LEFT')
    pose('Butin',3)
    avance(10)
    verifie('key direction',texte('CapTexte',16)=='KEY   LEFT')
    vue('key')
    envoie('key break 23')
    # Revenir à la crique en quittant l'énigme. La troisième case doit
    # redevenir un coquillage, y compris si la clé était encore au sol.
    envoie('key make 01')
    avance(6)
    envoie('key break 01')
    attend('leave puzzle',400){mot('Etat')==0}
    avance(30)
    envoie('key make 03')
    avance(6)
    envoie('key break 03')
    attend('cove after puzzle',500){mot('Etat')==4 && mot('TempsPlage')>55}
    verifie('clean cove',mot('Etape')==0 && envoie("peek #{adresse('Enigme')} 4").hex==0 && mot('PorteCle')==0)
    vue('cove-again')
    escalade_crique
    # Même palier et même caméra qu'en haut de la troisième échelle.
    lieu(192,22)
    pose('Camera',88)
    pose('Butin',3)
    pose('CoffreOuvert',1)
    envoie('play [UR]*6 R*28 .*10')
    verifie('third shell',mot('Butin')==7 && mot('Levee')>0)
    vue('third-shell')
    puts "#{@machine}: manual and idle hints, chest, gate, key and cove reset OK"
  end

  def retablissement
    seul(1)
    # Marcher dans le vide en gardant la direction enfoncée.
    envoie('joy 08')
    attend('fall',100){mot('Protection')>0}
    avance(12)
    verifie('held direction',mot('Geste')==208 && mot('BramX')==mot('SauveX') && mot('RangChocs')==1)
    envoie('joy 00')
    avance(4)
    envoie('save 1')
    avance(18)
    verifie('natural recovery',mot('Geste')==0 && mot('BramX')==mot('SauveX'))
    envoie('load 1')
    coup('01',4)
    verifie('jump recovery',mot('Geste')==0 && signe('Chute')<0 && mot('Sol')==0 && mot('Protection')>0 && mot('RangChocs')==1)
    envoie('load 1')
    coup('08',6)
    verifie('walk recovery',mot('Geste')==0 && mot('BramX')>mot('SauveX') && mot('Protection')>0)
    salle(2)
    coeurs=icones(176,3,8,16)
    lieu(138,176)
    pose('Crabes',144*16)
    attend('ordinary hit',12){mot('Geste')==208}
    verifie('short stun',mot('FinGeste')==16 && mot('Blessures')==1)
    attend('buffer window',14){mot('TempsGeste')>=10}
    verifie('lost heart shown',icones(176,3,8,16)!=coeurs)
    coup('01',2)
    attend('buffered jump',8){signe('Chute')<0}
    verifie('recovery cost',mot('RangChocs')==1 && mot('Blessures')==1)
    puts "#{@machine}: fall, held input, jump and walk recovery, buffered jump after hit OK"
  end

  def renvoi_roi
    seul(9)
    lieu(252,92)
    pose('Regard',0)
    pose('Butin',7)
    attend('first wave'){mot('RoiOnde').between?(278,290)}
    verifie('closed heart during shot',mot('RoiOuvert')==0)
    envoie('key make 2a')
    attend('wave reflected',25){mot('RoiRetour')!=0}
    envoie('key break 2a')
    avance(2)
    vue('reflected')
    attend('reflected shot hit',25){mot('RoiVie')==2}
    verifie('safe parry',mot('RangChocs')==0 && mot('RoiOnde')==0)
    puts "#{@machine}: precise guard returns a guardian shot OK"
  end

  def pieges
    renvoi_roi
    [2,8].each do |n|
      seul(n)
      y=n==2 ? 176 : 92
      lieu(148,y)
      avance(36)
      vue("cracks-#{n}")
      verifie("bridge warning #{n}",mot('TempsPiege')>100 && mot('Sol')==16*y)
      attend("falling #{n}",50){mot('TempsPiege').between?(1,99) && mot('Sol')==0}
      avance(106)
      verifie("bridge restored #{n}",mot('TempsPiege')==0 && mot('PontCasse',2)==0)
      cadence("bridge #{n}")
    end
    seul(3)
    lieu(152,156)
    avance(18)
    vue('waterfall')
    verifie('waterfall current',mot('BramX')<149*16)
    salle(4)
    verifie('barricade',mot('TempsPiege')==0)
    attend('crab broke the barricade'){mot('TempsPiege')!=0}
    seul(7)
    def planche
      page=envoie("peek #{adresse('Face')} 4").hex
      (135..142).map{|y|envoie("peek #{(page+160*y+80).to_s(16)} 4")}
    end
    avance(14)
    nuit=planche
    vue('night')
    avance(128)
    verifie('light returns',planche!=nuit)
    vue('light')
    cadence('night')
    seul(13)
    lieu(280,176)
    pose('Regard',1)
    verifie('flood',mot('Lave')==158)
    coup('80')
    avance(75)
    verifie('sluice',mot('Lave')==182 && mot('VanneBasse')!=0)
    vue('sluice')
    coup('80')
    avance(75)
    verifie('flood again',mot('Lave')==158)
    cadence('sluice')
    seul(14)
    lieu(153,105)
    avance(22)
    verifie('waking',mot('TempsPiege')>52 && mot('Blessures')==0)
    vue('statue')
    avance(42)
    verifie('statue strike',mot('Blessures')==1)
    cadence('statue')
    seul(17)
    lieu(119,176)
    pose('TempsMeca',174)
    avance(16)
    verifie('press warning',mot('Blessures')==0)
    vue('press')
    avance(24)
    verifie('press strike',mot('Blessures')==1)
    cadence('press')
    seul(18)
    lieu(96,133)
    pose('TempsPlage',170)
    avance(10)
    envoie('save 1')
    avance(48)
    verifie('breath',mot('Blessures')==1)
    vue('flame')
    cadence('dragon')
    envoie('load 1')
    coup('02',78)
    verifie('duck the flame',mot('Blessures')==0)
    puts "#{@machine}: bridges, current, barricade, light, sluice, statue, presses and dragon OK"
  end

  def choix(j)
    envoie("play #{j}*6 .*12")
  end
  def menu
    envoie('key make 32')
    avance(6)
    envoie('key break 32')
    avance(12)
    verifie('mode menu',mot('Suspendu')!=0)
  end
  def sort_defi
    envoie('key make 01')
    avance(8)
    envoie('key break 01')
    attend('menu restored',400){mot('Etat')==0 && mot('Defi')==0}
    avance(30)
    verifie('original progress',[mot('Reprise'),mot('RangTotal')]==[5,900])
  end
  def texte(nom,taille=40)
    [envoie("peek #{adresse(nom)} #{taille}")].pack('H*').split("\0").first.to_s.rstrip
  end

  def franchit(temps)
    lieu(282,130)
    pose('Butin',7)
    pose('Levee',32)
    pose('RangTemps',temps-1)
    attend('results'){mot('Suspendu')!=0}
    avance(10)
    verifie("finish at #{temps}",mot('TempsDuel')==temps)
  end

  def rejoue(mode,etape)
    choix('F')
    attend('retry',500){mot('Suite')==0 && mot('Etape')==etape && mot('TempsPlage')>20 && mot('Suspendu')==0 && mot('TempsDuel')==0}
    verifie('fresh attempt',mot('Defi')==mode && mot('RangTotal')==0 && mot('Butin')==0 && mot('RangChocs')==0)
  end

  # Les quatre chiffres des secondes occupent les colonnes 1 à 4
  # du bandeau de six cases. Relire le plan 1 sur les deux pages.
  def pendule(secondes)
    glyphes=File.binread('out/temps.bin',70).bytes.each_slice(7).to_a
    modele=('%4d'%secondes).chars.map{|c|c==' ' ? [0]*7 : glyphes[c.to_i]}
    %w[Face Dos].each do |nom|
      debut=envoie("peek #{adresse(nom)} 4").hex+3*160+104
      lu=7.times.map do |y|
        ligne=[envoie("peek #{(debut+y*160).to_s(16)} 24")].pack('H*')
        ligne.bytes.values_at(3,10,11,18)
      end
      verifie("clock #{secondes} on #{nom}",lu.transpose==modele)
    end
  end

  def defis
    envoie('save 2')
    menu
    vue('locked')
    choix('F')
    verifie('locked',mot('Defi')==0 && mot('Etat')==0)
    partage=envoie("peek #{adresse('Partage')} 4").hex
    envoie("poke #{(partage+342).to_s(16)} 0001")
    pose('Reprise',5)
    pose('RangTotal',900)
    menu
    choix('D')
    verifie('room',mot('Numero')==1)
    choix('F')
    attend('practice',450){mot('Etape')==1 && mot('TempsPlage')>20}
    verifie('practice',mot('Defi')==1)
    avance(12)
    verifie('stick lesson',mot('ManetteAide')==1)
    vue('stick')
    envoie('key make 23')
    avance(8)
    verifie('manual direction',texte('CapTexte',16)=='SHELL RIGHT' && mot('ManetteAide')==0)
    vue('hint')
    envoie('key break 23')
    avance(6)
    verifie('lesson resumed',mot('ManetteAide')==1)
    franchit(550)
    verifie('practice goal',texte('LigneChoix').include?('*TIME    GOAL 0011S00'))
    verifie('practice kept separate',envoie("peek #{(partage+366).to_s(16)} 2").hex==0)
    vue('practice')
    choix('D')
    verifie('back to modes',mot('Suspendu')!=0 && mot('Defi')==0 && mot('Numero')==1)
    choix('R')
    verifie('time target',texte('EnteteDefi').include?('*TIME 0011S00') && texte('LigneChoix').include?('NO RECORD'))
    choix('F')
    attend('time trial',450){mot('Etape')==1 && mot('TempsPlage')>30 && mot('Suite')==0}
    verifie('trial',mot('Defi')==2)
    record=-> {envoie("peek #{(partage+366).to_s(16)} 2").hex}
    envoie('joy 80')
    franchit(550)
    vue('medals')
    verifie('held fire',mot('Suspendu')!=0)
    envoie('joy 00')
    avance(8)
    verifie('first record',record.call==550 && texte('EnteteDefi').include?('0011S00   NEW BEST'))
    verifie('exact goal',mot('Insignes')==7)
    rejoue(2,1)
    # La pendule ne doit ni se figer ni lire au-delà des dix chiffres.
    [5000,50_000,60_000].each do |pas|
      pose('RangTemps',pas)
      avance(10)
      pendule(pas/50)
      vue("clock-#{pas}")
    end
    franchit(551)
    verifie('missed by one tick',record.call==550 && mot('Insignes')==3 && texte('EnteteDefi').include?('LATE 0000S02'))
    verifie('stars accumulate',envoie("peek #{(partage+345).to_s(16)} 1").hex==7)
    vue('late')
    rejoue(2,1)
    franchit(550)
    verifie('tie',record.call==550 && texte('EnteteDefi').include?('BEST TIED'))
    rejoue(2,1)
    franchit(517)
    verifie('improvement',record.call==517 && texte('EnteteDefi').include?('0010S34   NEW BEST'))
    sort_defi
    menu
    vue('challenges')
    verifie('best at menu',texte('LigneChoix').include?('0010S34'))
    choix('R')
    choix('F')
    [9,19].each do |n|
      attend("boss rush #{n}",450){mot('Etape')==n && mot('RoiVie')>0}
      verifie('rush',mot('Defi')==3)
      duel
      envoie('play R*50 .*4')
    end
    attend('rush result',300){mot('Suspendu')!=0}
    verifie('rush best',envoie("peek #{(partage+404).to_s(16)} 2").hex>0)
    avance(12)
    vue('rush')
    verifie('individual times',mot('TempsPremier')+mot('RangTemps')==mot('TempsDuel') && texte('LigneChoix').include?('THRONE'))
    choix('D')
    choix('R')
    choix('F')
    attend('expert',500){mot('Etat')==4 && mot('Etape')==0 && mot('TempsPlage')>30}
    verifie('expert',mot('Defi')==4 && mot('Etape')==0)
    salle(1)
    verifie('expert speed',signe('Crabes',2).abs==10)
    seul(19)
    pose('RoiVie',0)
    pose('VagueNo',3)
    pose('Verrou',0)
    pose('RangTotal',4200)
    lieu(282,92)
    pose('Butin',7)
    pose('Levee',32)
    attend('expert results'){mot('Suspendu')!=0}
    avance(10)
    vue('expert')
    verifie('expert best',texte('EnteteDefi').include?('4450 PTS  NEW BEST') && envoie("peek #{(partage+406).to_s(16)} 2").hex==4450)
    rejoue(4,0)
    sort_defi
    envoie('load 2')
    puts "#{@machine}: lock, practice, stars, times, both duels, expert route and original progress OK"
  end
end
