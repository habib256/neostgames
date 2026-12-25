# Carapace du scarabée et signal d'Eira, depuis une copie de la disquette.
# MACHINES=st ou ste. VUES=dossier garde des captures. Les pokes ne servent
# qu'à la mise en place ; tous les coups passent par le manche.
require 'open3'
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/MER.PRG',8,2).unpack('N2')
SYM=File.read('out/mer.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,section,adresse|
  [nom,adresse.hex+TAILLES.take(section.to_i).sum]
end

class Scarabee
  Y=8
  TEMPS=10
  def initialize(cmd,base,etat,machine)
    @base,@machine=base,machine
    @io=IO.popen([*cmd,'--load-state',etat,'--server'],'r+',err:File::NULL)
    @pages=[]
  end

  def envoie(ordre)
    @io.puts(ordre)
    reponse=@io.gets
    raise "Command failed: #{ordre} #{reponse}" unless reponse&.start_with?('ok')
    reponse.split.last
  end

  def adresse(nom,d=0)=(@base+SYM.fetch(nom)+d).to_s(16)
  def mot(nom,d=0)=envoie("peek #{adresse(nom,d)} 2").hex
  def signe(nom,d=0)=mot(nom,d).then{|n|n>32767 ? n-65536 : n}
  def pose(nom,n,d=0)=envoie("poke #{adresse(nom,d)} #{'%04x'%(n&65535)}")
  def verifie(texte,vrai)
    return if vrai
    etat=%w[Etape BramX BramY Sol Geste TempsGeste Protection Blessures Indice SignalEira Levee].to_h{|k|[k,signe(k)]}
    raise "#{@machine}: #{texte} #{etat} garde=#{6.times.map{|i|signe('Crabes',2*i)}} phase=#{mot('Reactions')}"
  end

  def avance(n=1)
    n.times do
      envoie('run 1')
      @pages << envoie("peek #{adresse('Face')} 4")
    end
  end

  def attend(texte,max=200)
    max.times{return if yield; avance}
    verifie("timeout, #{texte}",false)
  end

  def cadence(texte)
    durees=@pages.chunk_while{|a,b|a==b}.map(&:size)[1..-2]
    verifie("frame pacing #{texte} #{durees.tally}",durees.all?{|d|d==2})
    @pages.clear
  end

  def vue(nom)
    envoie("shot #{File.join(File.expand_path(ENV['VUES']),"#{@machine}-#{nom}.ppm")}") if ENV['VUES']
  end

  def salle(n)
    envoie('joy 00')
    pose('Suite',n)
    300.times{envoie('run 1');break if mot('Etape')==n && mot('Suite')==0 && mot('TempsPlage')>6}
    verifie("room #{n}",mot('Etape')==n)
    @pages.clear
  end

  # Bram à X tourné vers la droite, le garde à ECART pixels, en ronde.
  def scene(x,ecart,vitesse,phase=0,reste=0)
    envoie('load 0')
    attend('step boundary'){mot('Trames')==0}
    {'BramX'=>x*16,'BramY'=>176*16,'Sol'=>176*16,'Elan'=>0,'Chute'=>0,'Regard'=>0,'Protection'=>0,'Blessures'=>0}.each{|k,v|pose(k,v)}
    pose('Crabes',(x+ecart)*16)
    pose('Crabes',vitesse,2)
    pose('Reactions',phase)
    pose('Reactions',reste,2)
    pose('Reactions',vitesse,4)
    pose('Reactions',90,6)
    @pages.clear
  end

  def coup(manche,trames=6)
    envoie("joy #{manche}")
    avance(trames)
    envoie('joy 00')
  end

  def intact? = mot('Crabes',TEMPS)==0 && mot('Crabes',Y)!=0

  # X = gauche de la planche. Mêmes gestes face au crabe et au scarabée.
  def carapace(n,x,mine)
    salle(n)
    pose('Archer',0)
    pose('Crabes',0,12+Y)
    envoie('save 0')
    {marteau:'80',remontant:'81',estoc:'88'}.each do |nom,manche|
      scene(x,34,-6)
      coup(manche)
      if mine
        attend("#{nom} deflected",40){mot('Indice')>0}
        verifie("#{nom} went through",intact? && signe('Crabes',2)>0 && mot('Eclat',4)>0)
        vue("renvoi-#{nom}") if nom==:marteau
        avance(24)
        verifie("#{nom} deflection hurt Bram",mot('Blessures')==0 && intact?)
        cadence(nom)
      else
        attend("#{nom} on a crab",40){mot('Crabes',TEMPS)>0}
        verifie('Hint on the coast',mot('Indice')==0)
      end
    end
    return puts("#{@machine}: crabs still fall to any blow") unless mine

    # Faire toucher la carapace et le corps pendant le même pas de
    # frappe. Le renvoi du marteau doit compter une seule fois.
    scene(x,46,-6)
    coup('80')
    attend('active swing',30){mot('Geste')==64 && mot('TempsGeste')>=9 && mot('Trames')==0}
    pose('Crabes',(x+12)*16)
    attend('point blank deflection',6){mot('Indice')>0}
    verifie('double contact',mot('RangChocs')==0 && mot('Blessures')==0 && signe('Crabes',2)>0 && intact?)
    scene(x,34,-6)
    coup('82')
    attend('low kick',40){mot('Crabes',TEMPS)>0}
    verifie('Kick deflected',mot('Indice')==0)
    # De dos, le même marteau passe.
    scene(x,24,6)
    coup('80')
    attend('hit from behind',40){mot('Crabes',TEMPS)>0}
    # Dressé pour l'annonce, puis à bout de souffle après la charge.
    {windup:1,winded:3}.each do |nom,phase|
      scene(x,28,-6,phase,60)
      coup('80')
      attend("hit while #{nom}",40){mot('Crabes',TEMPS)>0}
      verifie("Deflected while #{nom}",mot('Indice')==0)
    end
    # La charge s'arrête net sur la carapace frappée, sans blesser Bram.
    scene(x,50,-9,2,56*16)
    coup('80')
    attend('charge met by the hammer',40){mot('Indice')>0 || mot('Blessures')>0}
    if mot('Indice')>0
      attend('broken charge',4){mot('Reactions')==3}
      avance(24)
      verifie('Broken charge hurt',mot('Blessures')==0)
    end
    scene(x,34,-6)
    pose('Crabes',0,2)
    pose('Reactions',90,6)
    envoie('play F*54')
    envoie('joy 00')
    attend('charged smash',30){mot('Crabes',Y)==0}
    puts "#{@machine}: shell deflects front blows, kick, back, belly and smash OK"
  end

  def eira
    {9=>true,14=>true,18=>true,13=>false}.each do |n,signal|
      salle(n)
      %w[Crabes Archer].each{|k|pose(k,0,Y)}
      pose('Archer',0)
      pose('Crabes',0,12+Y)
      avance(20)
      verifie("Signal before the gate, room #{n}",mot('SignalEira')==0)
      attend('step boundary'){mot('Trames')==0}
      pose('Verrou',0) # Le combat est joué dans test_parcours.
      pose('Butin',7)
      coups=[]
      @pages.clear
      200.times do |i|
        avant=mot('Note')
        avance
        coups << i if mot('Note')==71 && mot('Duree')>=17 && (coups.empty? || i-coups.last>10)
        vue("eira-#{n}") if coups.size==2 && i==coups.last+2
        verifie('Gate held back',mot('Levee')==32) if i==60
      end
      cadence("room #{n}")
      verifie("Chimes in room #{n}: #{coups}",signal ? coups.size==3 && coups.each_cons(2).all?{|a,b|(b-a).between?(28,32)} : coups.empty?)
      verifie('Signal repeats',mot('SignalEira')==0)
    end
    puts "#{@machine}: three chimes behind three gates OK"
  end

  def joue
    defis
    envoie('key make 03')
    envoie('run 6')
    envoie('key break 03')
    400.times{envoie('run 1');break if mot('Etat')==4 && mot('TempsPlage')>40}
    carapace(2,118,false)
    carapace(10,143,true)
    eira
    pieges
    reperage
    retablissement
    barreaux
    pas_prudent
  ensure
    @io.close
  end
end

require_relative 'test_salles'
ENV.fetch('MACHINES','st ste').split.map do |m|
  fork do
    Dir.mktmpdir('scarabee') do |dir|
      image=File.join(dir,'game.st')
      FileUtils.cp('out/Beyond.st',image)
      cmd=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",
           '--machine',m,'--mem','1m','--disk',image,'--disk-ro']
      etat=File.join(dir,'boot')
      trace,log,rc=Open3.capture3(*cmd,'--frames',m=='st' ? '3800' : '4300','--probe-every','100','--probe','v=70:4','--save-state',etat)
      raise log unless rc.success?
      base=trace.lines.grep(/^probe frame=/).last[/v=0x(\h+)/,1].hex-SYM.fetch('Vertical')
      Scarabee.new(cmd,base,etat,m).joue
    end
  end
end.map{|pid|Process.wait2(pid)[1].success?}.all? or abort 'Beetle test failed'
