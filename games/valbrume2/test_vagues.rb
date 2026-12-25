# Final de Deep Throne, joué par un pilote qui lit la salle en mémoire.
# La seule écriture est le saut initial vers la salle, depuis la crique.
# MACHINES=st ou ste. TRACE=1 affiche les entrées retenues par le pilote.
require 'open3'
require_relative 'test_parcours'
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/MER.PRG',8,2).unpack('N2')
SYM=File.read('out/mer.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,section,adresse|
  [nom,adresse.hex+TAILLES.take(section.to_i).sum]
end

class Trone
  include Duel
  def commande_duel(j,n=2) = joue(j,n)
  attr_reader :base
  def initialize(cmd,base,etat)
    @base,@journal,@images=base,[],[]
    @io=IO.popen([*cmd,'--load-state',etat,'--server'],'r+',err:File::NULL)
  end

  def envoie(ordre)
    @io.puts(ordre)
    reponse=@io.gets
    raise "Command failed: #{ordre} #{reponse}" unless reponse&.start_with?('ok')
    reponse.split.last
  end

  def mot(nom,i=0)
    n=envoie("peek #{(@base+SYM.fetch(nom)+i).to_s(16)} 2").hex
    n>32767 ? n-65536 : n
  end

  def poke(nom,v,i=0) = envoie("poke #{(@base+SYM.fetch(nom)+i).to_s(16)} #{'%04x'%(v&65535)}")
  def x = mot('BramX')/16
  def y = mot('BramY')/16
  def garde(i)
    nom,d=[['Crabes',0],['Crabes',12],['Archer',0]][i]
    {v:mot(nom,d+2),x:mot(nom,d)/16,y:mot(nom,d+8)/16,stun:mot(nom,d+10)}
  end

  # Une entrée tenue N trames. Les images présentées sont contrôlées :
  # exactement deux trames par rotation des deux pages.
  def joue(j,n=2)
    raise 'Even steps only' if n.odd?
    @journal << [j,n]
    (n/2).times do
      page=envoie("peek #{(@base+SYM.fetch('Face')).to_s(16)} 4")
      envoie("play #{j}*2")
      apres=envoie("peek #{(@base+SYM.fetch('Face')).to_s(16)} 4")
      raise "Slow frame at #{mot('TempsPlage')}" if page==apres && mot('Suite')==0
      arrivee if mot('VagueNo')!=@vague
      raise 'Gate moved during a wave' if mot('VagueReste')!=0 && (mot('Verrou')==0 || mot('Levee')!=0)
    end
  end

  # Au premier dessin d'une vague, personne ne peut déjà toucher Bram.
  def arrivee
    @vague=mot('VagueNo')
    3.times do |i|
      g=garde(i)
      next if g[:y]==0
      raise "Unfair arrival #{g}" unless g[:stun]>=60 && ((g[:x]-x).abs>=48 || (g[:y]-y).abs>=21)
    end
  end

  def jusque(limite,quoi)
    limite.times{return if yield}
    etat=%w[BramX BramY Sol Butin VagueNo VagueReste VagueDelai Verrou Blessures].to_h{|k|[k,mot(k)]}
    raise "Timeout: #{quoi} #{etat} #{3.times.map{|i|garde(i)}}"
  end

  def entre
    envoie('key make 03'); envoie('run 6'); envoie('key break 03')
    jusque(200,'cove'){mot('Etat')==4 && mot('TempsPlage')>=40 && mot('Suite')==0 or (envoie('run 1');false)}
    poke('Suite',19)
    jusque(300,'throne'){mot('Etat')==4 && mot('Etape')==19 && mot('Suite')==0 && mot('TempsPlage')>0 or (envoie('run 1');false)}
    n=11-mot('TempsPlage')-mot('Trames')
    envoie("run #{n}") if n>0
    @journal.clear
    @vague=0
    raise 'Guards before first gem' unless 3.times.all?{|i|garde(i)[:y]==0} && mot('Verrou')==1 && mot('VagueNo')==0
  end

  def va(cible)
    jusque(300,"walk #{cible}"){d=cible-x; d.abs<=3 or (joue(d>0 ? 'R':'L');false)}
    joue('.',10)
  end

  def saute(dir)
    joue("[U#{dir}]",6)
    jusque(80,'landing'){mot('Sol')!=0 && mot('Chute')==0 or (joue(dir);false)}
  end

  # Un garde du même étage annonce dès l'arrivée : ne pas s'attarder.
  def tombe(dir,pause=2)
    jusque(60,'edge'){mot('Sol')==0 or (joue(dir);false)}
    jusque(60,'drop'){mot('Sol')!=0 or (joue('.');false)}
    joue('.',pause)
  end

  def monte(haut)
    joue('U',4)
    jusque(80,'ladder'){mot('Sol')==haut*16 or (joue('U');false)}
    joue('.',8)
  end

  # Avant un saut, laisser l'adversaire s'éloigner du point de chute.
  # Prolonge l'aller-retour, puis vérifie la place pendant dix pas.
  def libre(i,cible,attente='.',marge=30)
    nom,o=[['Crabes',0],['Crabes',12]][i]
    jusque(300,"clear #{i}") do
      p,v,g,d=[0,2,4,6].map{|k|mot(nom,o+k)}
      places=48.times.map{p+=v; v=-v if p<g||p>d; p/16}
      ok=mot('VagueDelai')==0 && places.last(12).all?{|n|(n-cible).abs>=marge}
      joue(attente) unless ok
      ok
    end
  end

  # Attendre l'adversaire puis donner un seul coup de botte simple.
  def frappe(i)
    jusque(400,"foe #{i}") do
      g=garde(i)
      return if g[:y]==0
      d=g[:x]-x
      face=mot('Regard')==0 ? 1 : -1
      # Annonce et souffle sur place, charge à la vitesse de cette salle.
      phase=i<2 ? mot('Reactions',8*i) : 0
      v=[g[:v],0,(g[:v]<=>0)*20,0][phase]
      if mot('VagueDelai')==0 && mot('Protection')<8 && g[:y]==y && d*face>0 && ((d+v*10/16.0)*face).between?(20,34) && d.abs<44
        joue('[DF]',8); joue('.',28)
      elsif d*face<0 && d.abs<60
        joue(d>0 ? 'R':'L')
      else
        joue('.')
      end
      false
    end
  end

  def journal
    @journal.chunk_while{|a,b|a[0]==b[0]}.map{|g|"#{g[0][0]}*#{g.sum(&:last)}"}.join(' ')
  end

  def gemme(attendu)
    raise "Gem missed #{mot('Butin')}" unless mot('Butin')==attendu
  end

  def annonce(no,reste)
    jusque(40,"wave #{no}"){mot('VagueNo')==no or (joue('.');false)}
    raise "Wrong wave #{no}" unless mot('VagueNo')==no && mot('VagueReste')==reste && mot('Verrou')==1
    puts "Wave #{no}: #{3.times.map{|i|garde(i)}.reject{|g|g[:y]==0}}"
  end

  # Trajet complet, gemme après gemme. Un coup simple par adversaire.
  def victoire
    entre
    joue('R',20); saute('R'); va(156); saute('R'); va(229); gemme(1)
    annonce(1,1)
    va(238); saute('R'); va(287); monte(134)
    va(281); libre(0,226); saute('L'); frappe(0)
    raise 'First wave still open' unless mot('VagueReste')==0 && mot('VagueNo')==1
    va(198); saute('L'); va(148); joue('L',4) while mot('Regard')==0; joue('F',6); joue('.',36); va(128)
    gemme(3)
    annonce(2,3)
    va(148); libre(0,200); saute('R'); frappe(0)
    raise 'Second wave closed early' unless mot('VagueReste')==2
    # Prendre la dernière gemme d'en dessous, en pleine deuxième vague.
    # La troisième doit attendre sans s'ouvrir ni se perdre.
    va(208); joue('U',6); jusque(60,'landing'){mot('Sol')!=0 or (joue('.');false)}
    gemme(7); joue('.',60)
    raise 'Queued gem ignored' unless mot('VagueNo')==2 && mot('VagueReste')==2 && mot('Verrou')==1
    va(198); saute('L'); va(104); saute('L'); va(43); monte(92)
    va(108); libre(1,160); saute('R'); frappe(1)
    annonce(3,7)
    joue('.',10)
    capture('annonce') if ENV['TRACE']
    va(206); libre(1,222,'D',26); tombe('R'); frappe(1)
    capture('combat') if ENV['TRACE']
    raise 'Archer or first beetle lost' unless mot('VagueReste')==5
    va(198); libre(0,146); saute('L'); frappe(0); va(104); saute('L'); va(43); monte(92)
    joue('R',2); frappe(2)
    raise 'Final wave not over' unless mot('VagueReste')==0 && mot('Verrou')==1 && mot('RoiVie')==4
    va(108); saute('R'); va(205); saute('R')
    duel
    capture('victoire') if ENV['TRACE']
    jusque(80,'gate'){mot('Suite')==21 or (joue(x<280 ? 'R':'.');false)}
  rescue RuntimeError=>e
    raise "#{e.message}\n#{journal}"
  else
    puts "Three waves won with plain kicks in #{@journal.sum(&:last)/50.0} s"
    puts journal if ENV['TRACE']
  end

  # Trois contacts pendant la vague. Bram revient au palier avec ses
  # gemmes, l'adversaire l'attend et la vague peut encore être gagnée.
  def defaite
    entre
    joue('R',20); saute('R'); va(156); saute('R'); va(229)
    annonce(1,1)
    va(238); saute('R'); va(287); monte(134)
    va(281); libre(0,226); saute('L'); va(217)
    vies=[]
    jusque(900,'defeat'){vies<<mot('Blessures'); vies.last(2)==[2,0] or (joue('.');false)}
    raise 'Wave lost on defeat' unless [x,y]==[287,134] && mot('Butin')&1==1 &&
      mot('VagueNo')==1 && mot('VagueReste')==1 && mot('Verrou')==1 && garde(0)[:y]==134
    joue('.',40)
    va(281); libre(0,226); saute('L'); frappe(0)
    raise 'Wave stuck after defeat' unless mot('VagueReste')==0
    puts 'Defeat during a wave, retry and win OK'
  end

  def capture(nom) = envoie("shot #{File.expand_path("out/#{nom}.png")}")
  def ferme = @io.close
end

if __FILE__==$0
  Dir.mktmpdir('trone') do |dir|
    image=File.join(dir,'game.st')
    FileUtils.cp('out/Beyond.st',image)
    ENV.fetch('MACHINES','st ste').split.each do |m|
      cmd=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? '104' : '162'}uk.img",
           '--machine',m,'--mem','1m','--disk',image,'--disk-ro']
      etat=File.join(dir,"#{m}.state")
      trace,log,rc=Open3.capture3(*cmd,'--frames',m=='st' ? '3800':'4300','--save-state',etat,'--probe-every','100','--probe','v=70:4')
      raise log unless rc.success?
      base=trace.lines.grep(/^probe frame=/).last[/v=0x(\h+)/,1].hex-SYM.fetch('Vertical')
      t=Trone.new(cmd,base,etat); t.victoire; t.ferme
      t=Trone.new(cmd,base,etat); t.defaite; t.ferme
      puts "#{m.upcase} OK"
    end
  end
end
