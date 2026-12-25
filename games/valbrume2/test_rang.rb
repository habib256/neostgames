# Rangs, total de la partie et reprise. MACHINES=st ou ste. CAPTURES=dossier
# garde les vues du menu, du bilan et des retrouvailles.
require 'open3'
require_relative 'test_parcours'
Dir.chdir(__dir__)

class Reprises < Parcours
  def verifie(nom,voulu)
    return if mot(nom)==voulu
    etat=%w[Etape Suite RangTemps RangChocs RangContres RangPrime RangTotal Reprise].map{|k|[k,mot(k)]}.to_h
    raise "#{nom}: #{mot(nom)}, expected #{voulu} #{etat}"
  end
  def touche(code)
    envoie("key make #{code}"); envoie('run 6'); envoie("key break #{code}")
  end
  def vue(nom)
    dossier=ENV['CAPTURES'] or return
    envoie("shot #{File.join(dossier,"#{nom}.ppm")}")
  end
  def salle(n)
    attend{mot('Etat')==4 && mot('Etape')==n && mot('Suite')==0 && mot('TempsPlage')>0}
  end
  # Poser Bram sous l'arche, trésors en poche. Les compteurs restent
  # ceux du jeu, et le test ne dépend pas du détail des salles.
  def traverse(n)
    salle(n)
    envoie('run 100')
    yield if block_given?
    x,y=mot('PorteX'),mot('PorteY')
    attend do
      {Verrou:0,Protection:60,Levee:32,Butin:7,BramX:x,BramY:y,Chute:0}.each{|k,v|pose(k.to_s,v)} if mot('Suite')==0
      mot('Suite')!=0
    end
  end
  def echap
    touche('01')
    attend{mot('Etat')==0 && mot('EauEcrasee')==0}
    envoie('run 6')
  end
  def droite(fois)
    fois.times{envoie('play R*6 .*6')}
  end

  def code(nombre)
    touche('2e')
    envoie('run 4')
    nombre.digits.reverse.each do |chiffre|
      touche('%02x'%(chiffre==0 ? 11 : chiffre+1))
      envoie('run 4')
    end
  end
  def pause
    touche('19')
    envoie('run 6')
    raise 'Pause not entered' if mot('Suspendu')==0
    temps=mot('Temps')
    envoie('run 60')
    verifie('Temps',temps)
    vue('pause')
  end
  # Vallee comprend le fond, les calques du coffre et les dessins
  # dépliés des archers et gardiens. Comparer avant/après la vraie touche R.
  def paysage
    n=SYM.fetch('TempsPlage')-SYM.fetch('Vallee')
    debut=@base+SYM.fetch('Vallee')
    (0...n).step(4096).map{|d|envoie("peek #{(debut+d).to_s(16)} #{[4096,n-d].min}")}
  end

  def relances
    delais=20.times.map do |n|
      n==0 ? pose('DepartCrique',1) : pose('Suite',n)
      salle(n)
      envoie('run 24')
      avant=paysage
      touche('19')
      attend{mot('Suspendu')!=0}
      touche('13')
      # Depuis le relâchement de R jusqu'au premier pas de la reprise.
      delai=(1..16).find do
        envoie('run 1')
        mot('Suspendu')==0 && mot('TempsPlage').between?(1,16)
      end
      raise "Slow retry in room #{n}" unless delai
      verifie('Etape',n)
      verifie('Butin',0)
      raise "Stale graphics in room #{n}" unless paysage==avant
      delai
    end
    puts "20 room retries in #{delais.min} to #{delais.max} frames, graphics OK"
  end

  # CADENCE=1 ajoute 384 trames PAL par salle. Course dans les deux
  # sens, sauts, attaques et garde sollicitent les deux tracés de Bram.
  def cadence_salles
    ordres=%w[00 08 09 08 00 04 05 04 00 80 00 84 00 88 00 81 00 82 00 01 00 08 04 00]
    nombre=20.times.sum do |n|
      n==0 ? pose('DepartCrique',1) : pose('Suite',n)
      salle(n)
      attend{mot('TempsPlage')>10}
      pages=ordres.flat_map do |code|
        envoie("joy #{code}")
        Array.new(16){envoie('run 1'); mot('Face',2)}
      end
      verifie('Etape',n)
      verifie('Etat',4)
      verifie('Suite',0)
      # Les deux pages sont distantes de 32 000 octets. Ignorer les
      # deux images éventuellement tronquées aux limites de la mesure.
      durees=pages.chunk_while{|a,b|a==b}.map(&:size)[1...-1]
      raise "Room #{n} frame pacing: #{durees.tally}" unless durees.size>=190 && durees.all?{|d|d==2}
      durees.size
    end
    puts "20 rooms, #{nombre} frames at 25 fps"
  end

  def confort
    code(1111)
    envoie('run 55')
    verifie('Etat',0)
    [[1357,0,8000],[2648,5,6750],[3719,10,5500]].each do |nombre,etape,plafond|
      code(nombre)
      salle(etape)
      verifie('Maximum',plafond)
      verifie('RangTotal',0)
      echap
    end
    code(4826)
    salle(15)
    verifie('Maximum',4250)
    envoie('run 325')
    raise 'Lava not rising' unless mot('Lave')<182
    pause
    texte=(0...40).step(2).map{|i|mot('EnteteDefi',i)}.pack('n*')
    raise "Missing room goal #{texte.inspect}" unless texte.start_with?(' ROOM 16   TIME ') && texte.include?('*GOAL 0018S50')
    raise 'Wrong chapter code' unless [mot('CodeSalle'),mot('CodeSalle',2)].pack('n*')=='4826'
    vue('room-pause')
    touche('19')
    envoie('run 60')
    verifie('RangChocs',1)
    verifie('Lave',182)
    pause
    touche('13')
    envoie('run 45')
    salle(15)
    verifie('RangChocs',0)
    verifie('Lave',182)
    verifie('RangTotal',0)
    echap
    droite(2)
    envoie('play F*6 .*6')
    salle(10)
    verifie('Maximum',5500)
    # L'échelle arrive sur le palier fixe, séparé du tapis.
    pose('BramX',279*16)
    pose('BramY',176*16)
    pose('Sol',176*16)
    envoie('play U*48 .*12')
    x=mot('BramX')
    raise 'Exposed ladder' unless mot('Abri')>0 && mot('Sol')==135*16
    envoie('play .*40')
    verifie('BramX',x)
    verifie('RangChocs',0)
    envoie('play L*6')
    verifie('Abri',0)
    echap
    partage=(mot('Partage')<<16)+mot('Partage',2)
    code(5963)
    attend{envoie('peek 70 4').split.last.hex>=0xe00000}
    raise 'Tower code failed' unless envoie("peek #{partage.to_s(16)} 2").split.last.hex==1 &&
      envoie("peek #{(partage+8).to_s(16)} 2").split.last.hex==3000
    puts 'Five codes, lava, pause, retry, mine entry and sheltered landing OK'
  end
  def joue
    envoie('save 2')
    if ENV['CADENCE']=='1'
      cadence_salles
      envoie('load 2')
    end
    relances
    envoie('load 2')
    confort
    envoie('load 2')
    envoie('run 10')
    vue('menu-vide')
    droite(5)
    verifie('Choix',4)
    # Entrer dans les mines : nouvelle partie, aucun or.
    pose('Pieces',150)
    touche('04')
    salle(10)
    verifie('RangTotal',0)
    # Quitter puis reprendre au même endroit, au joystick.
    echap
    verifie('Reprise',11)
    vue('menu-repos')
    droite(5)
    verifie('Choix',5)
    vue('menu-choix')
    envoie('play F*6 .*2')
    traverse(10)
    verifie('RangSalle',0)
    verifie('RangTotal',250)
    salle(11)
    envoie('run 4')
    vue('bilan')
    raise 'Missing room summary' unless mot('RangMontre')!=0
    # Le total reste après Échap et la salle quittée ne se paie pas deux fois.
    echap
    droite(5)
    envoie('play F*6 .*2')
    # Deux chocs font un B. Un contre en rachète un, plafonds compris.
    traverse(11){pose('RangChocs',2); pose('RangContres',1); pose('RangPrime',100)}
    verifie('RangSalle',1)
    verifie('RangTotal',250+155+10+50)
    # Une salle lente mais propre reste payée.
    traverse(12){pose('RangTemps',3500)}
    verifie('RangSalle',3)
    verifie('RangTotal',510)
    salle(13)
    envoie('run 170')
    verifie('RangMontre',0)
    vue('bande-rendue')
    puts 'Mine shortcut, Escape, Continue, S, A and C ranks OK'
    # La dernière salle ferme la partie et garde le meilleur total.
    pose('RangTotal',9900)
    pose('Suite',19)
    partage=(mot('Partage')<<16)+mot('Partage',2)
    traverse(19)
    # Le lanceur reçoit la demande, le total plafonné et la reprise.
    attend{envoie('peek 70 4').split.last.hex>=0xe00000}
    legs=envoie("peek #{partage.to_s(16)} 8").split.last.scan(/..../).map(&:hex)
    raise "Bad handover #{legs}" unless legs==[1,10000,0,22]
    puts 'Total cap and handover to the climb OK'
    envoie('load 2')
    # Crique : le raccourci remet le total à zéro, Continue le garde.
    touche('03')
    attend{mot('Etat')==4 && mot('Etape')==0 && mot('Accoste')==0}
    verifie('RangTotal',0)
    pose('RangTotal',777)
    echap
    droite(5)
    envoie('play F*6 .*2')
    attend{mot('Etat')==4 && mot('Etape')==0 && mot('Accoste')==0}
    verifie('RangTotal',777)
    # Heurter le premier crabe : un seul choc, malgré le retour au palier.
    pose('RangChocs',0)
    envoie('play R*60')
    attend{mot('Protection')>0}
    envoie('joy 00')
    verifie('RangChocs',1)
    # Au col, la touche 3 poursuit la partie. Kingsgate ne compte qu'une fois.
    pose('RangTotal',777)
    pose('Suite',9)
    traverse(9)
    verifie('RangTotal',1027)
    verifie('Reprise',11)
    attend{mot('Etat')==5 && mot('FinPlage')>=20}
    vue('col')
    touche('04')
    salle(10)
    verifie('RangTotal',1027)
    # Arrivée par la mer. Placer la fin du trajet et 150 pièces.
    echap
    envoie('play F*6 .*2')
    attend{mot('Etat')==1 && mot('Chrono')>10}
    pose('Pieces',150)
    pause
    touche('19')
    envoie('run 20')
    verifie('Suspendu',0)
    verifie('Etat',1)
    pose('Chrono',9200)
    pose('Surfs',30)
    pose('EssaisSurf',40)
    pose('Heurts',2)
    pose('RecordRoute',12)
    pose('Arrivee',mot('Temps'))
    pose('Etat',2)
    envoie('run 100')
    verifie('Etat',2)
    bilan=' SURF 075 PCT  HITS 002  BEST RUN 12'
    lu=(0...bilan.size).step(2).map{|i|mot('RangTexte',i)}.pack('n*')
    raise "Sea recap #{lu.inspect}" unless lu==bilan
    vue('recap')
    envoie('run 110')
    attend{mot('Etat')==4 && mot('Etape')==0}
    verifie('RangTotal',150+300+(10000-mot('Chrono'))/4)
    puts 'Cove Continue, single hit and sea gold OK'
  ensure
    @io.close
  end
end

ENV.fetch('MACHINES','st ste').split.map do |m|
  Thread.new do
    SondeMer.demarrage(m){|cmd,base,etat|Reprises.new(cmd,base,etat).joue}
    puts "#{m.upcase} ranks OK"
  end
end.each(&:join)
