# Annonce, charge et souffle des crabes et des scarabées.
# MACHINES=st ou ste. VUES=dossier garde une capture de chaque phase.
# Les pokes ne servent qu'à la mise en place : salle, position et départ
# de l'adversaire. Tous les gestes passent par le manche ou le clavier.
require 'open3'
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/MER.PRG',8,2).unpack('N2')
SYM=File.read('out/mer.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,section,adresse|
  [nom,adresse.hex+TAILLES.take(section.to_i).sum]
end

class Reaction
  Y=8
  TEMPS=10
  RONDE,ANNONCE,CHARGE,SOUFFLE=0,1,2,3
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
  def phase(i=0)=mot('Reactions',8*i)
  def verifie(texte,vrai)
    return if vrai
    etat=%w[Etape BramX BramY Sol Geste Garde Protection Blessures].to_h{|k|[k,signe(k)]}
    raise "#{@machine}: #{texte} #{etat} crabes=#{12.times.map{|i|signe('Crabes',2*i)}} etats=#{8.times.map{|i|signe('Reactions',2*i)}}"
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
    envoie("shot #{File.join(File.expand_path(ENV['VUES']),"#{@machine}-#{nom}.png")}") if ENV['VUES']
  end

  def salle(n)
    envoie('joy 00')
    pose('Suite',n)
    300.times{envoie('run 1');break if mot('Etape')==n && mot('Suite')==0 && mot('TempsPlage')>6}
    verifie("room #{n}",mot('Etape')==n)
    pose('Archer',0)
    pose('Archer',0,Y)
  end

  # Bram et le premier adversaire sur la planche de celui-ci.
  def place(bram,ennemi,vitesse,regard: 0,apres: 80)
    attend('entry delay'){mot('TempsPlage')>=apres} if apres>0
    attend('step boundary'){mot('Trames')==0}
    y=mot('Crabes',Y)
    {'BramX'=>bram*16,'BramY'=>y,'Sol'=>y,'Elan'=>0,'Chute'=>0,'Regard'=>regard,'Protection'=>0,'Blessures'=>0}.each{|k,v|pose(k,v)}
    pose('Crabes',ennemi*16)
    pose('Crabes',vitesse,2)
    @pages.clear
  end

  # n = salle, g/d = butées du premier adversaire, y compris une marge.
  def sequence(n,bram,ennemi,g,d)
    salle(n)
    pose('Crabes',0,12+Y)
    vitesse=mot('Crabes',2).then{|v|v>32767 ? 65536-v : v}
    envoie('save 0')

    # Pendant l'arrivée, même à portée, la ronde continue.
    place(bram,ennemi,-vitesse,apres:0)
    30.times{avance;verifie('Charge at room entry',phase==RONDE)}

    # Annonce sur place, tournée vers Bram même s'il est derrière.
    envoie('load 0')
    place(bram,ennemi,vitesse)
    attend('windup',20){phase==ANNONCE}
    x=mot('Crabes')
    verifie('Enemy not facing Bram',signe('Crabes',2)<0)
    pas=0
    until phase!=ANNONCE
      verifie('Moved during windup',mot('Crabes')==x)
      avance
      pas+=1
      vue("#{n}-annonce") if pas==20
    end
    verifie("Windup too short #{pas}",pas>=30)
    # La charge va plus vite que la ronde, moins vite que Bram au pas.
    avant=mot('Crabes')
    avance(4)
    allure=(avant-mot('Crabes'))/4.0
    verifie("Charge speed #{allure}",allure>vitesse && allure<24)
    vue("#{n}-charge")
    attend('hurt',60){mot('Blessures')==1}
    cadence("room #{n}")

    # Un saut au départ de la charge passe au-dessus, sans blessure.
    envoie('load 0')
    place(bram,ennemi,-vitesse)
    attend('charge',60){phase==CHARGE}
    sens=signe('Reactions',4)
    attend('close',60){mot('Crabes')-mot('BramX')<=34*16}
    envoie('play [UR]*4 R*30')
    envoie('joy 00')
    verifie('Jump over charge',mot('Blessures')==0 && mot('BramX')>mot('Crabes'))
    verifie('Charge turned around',signe('Crabes',2)==sens) if phase==CHARGE
    attend('rest',60){phase==SOUFFLE}
    x=mot('Crabes')
    vue("#{n}-souffle")
    avance(20)
    verifie('Moved while winded',mot('Crabes')==x && phase==SOUFFLE)
    verifie('Crossed its bounds',mot('Crabes').between?(g*16,d*16))
    attend('patrol',70){phase==RONDE}
    verifie('Missing rest between charges',mot('Reactions',6)>60)

    # Un coup simple pendant l'annonce suffit et efface la charge.
    envoie('load 0')
    place(ennemi-30,ennemi,-vitesse)
    attend('windup',20){phase==ANNONCE}
    avance(12)
    envoie('play F*6')
    envoie('joy 00')
    attend('hit during windup',30){mot('Crabes',TEMPS)>0}
    avance(4)
    verifie('Charge survived a hit',phase==RONDE && mot('Blessures')==0)

    # Parade précise de la charge, puis coup simple : éliminé.
    envoie('load 0')
    place(bram,ennemi,-vitesse)
    attend('charge',60){phase==CHARGE}
    attend('parry range',60){mot('Crabes')-mot('BramX')<=27*16}
    envoie('key make 2a')
    attend('flipped',16){signe('Crabes',TEMPS)<0}
    envoie('key break 2a')
    avance(16)
    verifie('Parry hurt',mot('Blessures')==0 && phase==RONDE)
    envoie('play F*6')
    envoie('joy 00')
    attend('counter',40){mot('Crabes',Y)==0}

    # Garde tardive : la charge est rompue, sans retournement ni dégât.
    envoie('load 0')
    place(bram,ennemi,-vitesse)
    attend('windup',20){phase==ANNONCE}
    envoie('key make 2a')
    attend('blocked',120){phase==SOUFFLE}
    verifie('Late guard',mot('Blessures')==0 && mot('Crabes',TEMPS)==0)
    envoie('key break 2a')

    # Ni en l'air, ni à un autre étage, ni pendant Protection.
    {'Sol'=>0,'Protection'=>70}.each do |nom,valeur|
      envoie('load 0')
      place(bram,ennemi,-vitesse)
      pose('BramY',mot('BramY')-40*16) if nom=='Sol'
      pose(nom,valeur)
      8.times{avance;verifie("Charge with #{nom}",phase==RONDE)}
    end
    puts "#{@machine}: room #{n}, #{pas}-tick windup, charge #{allure.round(1)}/16 px, jump, hit, parry and counter OK"
  end

  # Deux adversaires sur la même planche : un seul prépare sa charge.
  def tour_de_role
    salle(19)
    # Les vagues vident les fiches à l'entrée. Poser la paire sur le
    # deuxième sol de la salle, avant la première gemme.
    {4=>118*16,6=>166*16,Y=>176*16,10=>0}.each{|d,n|pose('Crabes',n,d)}
    place(130,160,-9)
    12.times.each{|i|pose('Crabes',mot('Crabes',2*i),12+2*i) if i<6}
    pose('Crabes',168*16)
    pose('Crabes',166*16,6)
    pose('Crabes',168*16,6)
    pose('Crabes',160*16,12)
    vus=[]
    120.times do
      avance
      actifs=[phase(0),phase(1)].count{|p|p.between?(1,2)}
      verifie('Two charges at once',actifs<2)
      vus << actifs
    end
    verifie('No charge from the pair',vus.include?(1))
    # Une fiche vidée puis réécrite par une vague repart sans charge.
    pose('Reactions',1)
    pose('Crabes',0,Y)
    avance(2)
    verifie('Stale charge in an empty record',phase==RONDE)
    puts "#{@machine}: one charge at a time, record reset OK"
  end

  # La ronde de la crique n'a pas changé.
  def crique
    y=mot('Crabes',Y)
    {'BramX'=>150*16,'BramY'=>y,'Sol'=>y,'Protection'=>0}.each{|k,v|pose(k,v)}
    80.times{avance;verifie('Charge at the cove',phase==RONDE && signe('Crabes',2).abs==9)}
  end

  def joue
    envoie('key make 03')
    envoie('run 6')
    envoie('key break 03')
    400.times{envoie('run 1');break if mot('Etat')==4 && mot('TempsPlage')>80}
    crique
    sequence(1,136,186,141,193)
    sequence(10,146,192,144,195)
    tour_de_role
  ensure
    @io.close
  end
end

ENV.fetch('MACHINES','st ste').split.map do |m|
  fork do
    Dir.mktmpdir('reaction') do |dir|
      image=File.join(dir,'game.st')
      FileUtils.cp('out/Beyond.st',image)
      cmd=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",
           '--machine',m,'--mem','1m','--disk',image,'--disk-ro']
      etat=File.join(dir,'boot')
      trace,log,rc=Open3.capture3(*cmd,'--frames',m=='st' ? '3800' : '4300','--probe-every','100','--probe','v=70:4','--save-state',etat)
      raise log unless rc.success?
      base=trace.lines.grep(/^probe frame=/).last[/v=0x(\h+)/,1].hex-SYM.fetch('Vertical')
      Reaction.new(cmd,base,etat,m).joue
    end
  end
end.each{|pid|Process.wait(pid);abort 'Reaction test failed' unless $?.success?}
