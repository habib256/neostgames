# Rangs, total de la partie et reprise. MACHINES=st ou ste. CAPTURES=dossier
# garde les vues du menu, du bilan et des retrouvailles.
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

class Reprises < Parcours
  POINTS=[300,200,100,50]
  def pose(nom,n) = envoie("poke #{(@base+SYM.fetch(nom)).to_s(16)} #{format('%04x',n)}")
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

  def joue
    envoie('run 10')
    vue('menu-vide')
    droite(4)
    verifie('Choix',2)
    # Entrer dans les mines : nouvelle partie, aucun or.
    pose('Pieces',150)
    touche('04')
    salle(10)
    verifie('RangTotal',0)
    # Quitter puis reprendre au même endroit, au joystick.
    echap
    verifie('Reprise',11)
    vue('menu-repos')
    droite(4)
    verifie('Choix',3)
    vue('menu-choix')
    envoie('play F*6 .*2')
    traverse(10)
    verifie('RangSalle',0)
    verifie('RangTotal',300)
    salle(11)
    envoie('run 4')
    vue('bilan')
    raise 'Missing room summary' unless mot('RangMontre')!=0
    # Le total reste après Échap et la salle quittée ne se paie pas deux fois.
    echap
    droite(3)
    envoie('play F*6 .*2')
    # Deux chocs font un B. Un contre en rachète un, plafonds compris.
    traverse(11){pose('RangChocs',2); pose('RangContres',1); pose('RangPrime',100)}
    verifie('RangSalle',1)
    verifie('RangTotal',300+200+10+100)
    # Une salle lente mais propre reste payée.
    traverse(12){pose('RangTemps',3500)}
    verifie('RangSalle',3)
    verifie('RangTotal',660)
    salle(13)
    envoie('run 170')
    verifie('RangMontre',0)
    vue('bande-rendue')
    puts 'Mine shortcut, Escape, Continue, S, A and C ranks OK'
    # La dernière salle ferme la partie et garde le meilleur total.
    pose('RangTotal',9900)
    pose('Suite',19)
    traverse(19)
    verifie('RangTotal',9999)
    verifie('RangMeilleur',9999)
    verifie('Reprise',0)
    attend{mot('Etat')==6 && mot('FinPlage')>=60}
    vue('fin')
    # Deux trames par image, avec le bandeau redessiné à chaque fois.
    pages=40.times.map{envoie('run 1'); mot('Face',2)}
    durees=pages.chunk_while{|a,b|a==b}.map(&:size)[1..-2]
    raise "Ending pacing #{durees}" unless durees.all?{|d|d==2}
    envoie('play F*6 .*6')
    attend{mot('Etat')==0 && mot('EauEcrasee')==0}
    droite(3)
    verifie('Choix',2)
    puts 'Total cap, session best, ending pace and empty Continue OK'
    # Crique : le raccourci remet le total à zéro, Continue le garde.
    touche('03')
    attend{mot('Etat')==4 && mot('Etape')==0 && mot('Accoste')==0}
    verifie('RangTotal',0)
    pose('RangTotal',777)
    echap
    droite(3)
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
    verifie('RangTotal',1077)
    verifie('Reprise',11)
    attend{mot('Etat')==5 && mot('FinPlage')>=20}
    vue('col')
    touche('04')
    salle(10)
    verifie('RangTotal',1077)
    # Arrivée par la mer. Placer la fin du trajet et 150 pièces.
    echap
    envoie('play F*6 .*2')
    attend{mot('Etat')==1 && mot('Chrono')>10}
    pose('Pieces',150)
    pose('Arrivee',mot('Temps'))
    pose('Etat',2)
    envoie('run 90')
    attend{mot('Etat')==4 && mot('Etape')==0}
    verifie('RangTotal',750)
    puts 'Cove Continue, single hit and sea gold OK'
  ensure
    @io.close
  end
end

def lance(cmd,fin,*options)
  trace,log,rc=Open3.capture3(*cmd,'--frames',fin.to_s,'--probe-every','1','--probe','v=70:4',*options)
  raise log unless rc.success? && !log.include?('halted')
  trace.lines.grep(/^probe frame=/).last[/v=0x(\h+)/,1].hex
end

Dir.mktmpdir('rang') do |dir|
  image=File.join(dir,'game.st')
  FileUtils.cp('out/Beyond.st',image)
  ENV.fetch('MACHINES','st ste').split.map do |m|
    Thread.new do
      cmd=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? '104' : '162'}uk.img",
           '--machine',m,'--mem','1m','--disk',image,'--disk-ro']
      etat=File.join(dir,"#{m}.state")
      vbl=lance(cmd,m=='st' ? 3800 : 4300,'--save-state',etat)
      Reprises.new(cmd,vbl-SYM.fetch('Vertical'),etat).joue
      puts "#{m.upcase} ranks OK"
    end
  end.each(&:join)
end
