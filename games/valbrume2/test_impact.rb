# Gel, recul et éclat des coups, depuis une copie de la disquette.
# MACHINES=st ou ste. VUES=dossier garde des captures.
# Les pokes placent la scène. Les gestes passent par le manche ou le clavier.
require 'open3'
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/MER.PRG',8,2).unpack('N2')
SYM=File.read('out/mer.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,section,adresse|
  [nom,adresse.hex+TAILLES.take(section.to_i).sum]
end

class Impact
  def initialize(cmd,base,etat,machine)
    @base,@machine,@pages=base,machine,[]
    @io=IO.popen([*cmd,'--load-state',etat,'--server'],'r+',err:File::NULL)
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
    etat=%w[TempsPlage BramX Sol Geste TempsGeste Garde Charge Gel Appuis Front Direction Protection Blessures FlecheX].to_h{|k|[k,signe(k)]}
    raise "#{@machine}: #{texte} #{etat} crabe=#{6.times.map{|i|signe('Crabes',2*i)}} recul=#{6.times.map{|i|signe('Fantomes',2*i)}}"
  end

  def avance(n=1)
    n.times{envoie('run 1');@pages << envoie("peek #{adresse('Face')} 4")}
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

  def salle(n)
    envoie('joy 00')
    pose('Suite',n)
    300.times{envoie('run 1');break if mot('Etape')==n && mot('Suite')==0 && mot('TempsPlage')>6}
    verifie("room #{n}",mot('Etape')==n)
    verifie('Leftover impact',mot('Gel')==0 && mot('Eclat',4)==0)
  end

  # Scène : Bram et un crabe immobile à droite, sur une même planche.
  def scene(x,ecart)
    attend('step boundary'){mot('Trames')==0}
    {'BramX'=>x*16,'BramY'=>176*16,'Sol'=>176*16,'Elan'=>0,'Chute'=>0,'Regard'=>0,'Protection'=>0,'Blessures'=>0}.each{|k,v|pose(k,v)}
    pose('Crabes',(x+ecart)*16)
    pose('Crabes',0,2)
    @pages.clear
  end

  def vue(nom)
    envoie("shot #{File.join(File.expand_path(ENV['VUES']),"#{@machine}-#{nom}.png")}") if ENV['VUES']
  end

  # Suivre un coup trame par trame. Rend gel, recul et trames sans simulation.
  def suit(nom,n=44)
    suite=n.times.map do |i|
      avance
      vue("#{nom}-#{i}") if [1,5,9,13].include?(i)
      [mot('Gel'),mot('Fantomes',10)==0 ? nil : signe('Fantomes'),mot('TempsPlage')]
    end
    cadence(nom)
    suite
  end

  def simple
    # Coup simple : aucun gel, le crabe est montré huit pas de recul.
    envoie('load 0')
    scene(@x,24)
    envoie('play F*6')
    envoie('joy 00')
    @pages.clear
    attend('simple hit',40){mot('Crabes',10)>0}
    depart=mot('Crabes')
    s=suit('simple')
    verifie('Simple hit froze',s.all?{|g,_,_|g==0} && s.last[2]-s.first[2]>=42)
    recul=s.filter_map{|v|v[1]}
    verifie("Recoil #{recul}",recul.max.between?(depart+4*16,depart+8*16) && recul.max<=mot('Crabes',6))
    verifie('Stunned record moved',mot('Crabes')==depart && mot('Crabes',10)>0)
    verifie('Recoil never ended',s.last[1].nil?)
  end

  # Un crabe étourdi près de sa butée ne la dépasse pas en reculant.
  def butee
    envoie('load 0')
    scene(@x,24)
    pose('Crabes',(@x+26)*16,6)
    envoie('play F*6')
    envoie('joy 00')
    @pages.clear
    attend('edge hit',40){mot('Crabes',10)>0}
    recul=suit('edge').filter_map{|v|v[1]}
    verifie("Recoil past the edge #{recul}",recul.max==(@x+26)*16)
  end

  def charge
    envoie('load 0')
    scene(@x,30)
    envoie('play F*54')
    envoie('joy 00')
    @pages.clear
    attend('charged kill',30){mot('Crabes',8)==0}
    # Une vague réécrit la fiche pendant le recul : elle doit rester intacte.
    neuve=[(@x+100)*16,0,(@x+90)*16,(@x+110)*16,176*16,0]
    neuve.each_with_index{|v,i|pose('Crabes',v,2*i)}
    s=suit('charged')
    verifie('Missing freeze',s.map(&:first).max>=2)
    verifie('Respawned record damaged',6.times.map{|i|mot('Crabes',2*i)}==neuve)
    verifie('Stuck freeze',s.last[0]==0 && s.last[1].nil?)
  end

  # Parade précise. Le bloc reçoit la main au premier pas gelé.
  def parade
    envoie('load 0')
    scene(@x,42)
    pose('Crabes',-8,2)
    attend('crab in range',80){mot('Crabes')-mot('BramX')<=23*16}
    envoie('key make 2a')
    attend('parry',16){mot('Gel')>0}
    envoie('key break 2a')
  end

  def appuis
    # Durée du gel : TempsPlage est immobile quatre pas exactement.
    parade
    fige=mot('TempsPlage')
    gele=0
    while mot('TempsPlage')==fige && gele<20
      gele+=1
      avance
    end
    verifie("Freeze lasted #{gele} frames",gele.between?(3,6))
    crabe=mot('Crabes')
    avance(20)
    verifie('Flipped crab did not slide',mot('Crabes')>=crabe+4*16 && mot('Crabes')<=mot('Crabes',6))
    cadence('parry')
    # Feu pressé puis relâché avant la fin du gel : le coup part ensuite.
    # Bram a encore l'écu levé, feu donne donc le coup d'écu, comme hors gel.
    parade
    fige=mot('TempsPlage')
    envoie('joy 80')
    avance(2)
    envoie('joy 00')
    verifie('Tap outlived the freeze',mot('TempsPlage')==fige && mot('Geste')==0)
    attend('tap during freeze',8){mot('Geste')==424}
    # Haut tapé pendant le gel : un seul saut.
    parade
    fige=mot('TempsPlage')
    envoie('joy 01')
    avance(2)
    envoie('joy 00')
    verifie('Jump tap outlived the freeze',mot('TempsPlage')==fige)
    attend('jump during freeze',8){mot('Sol')==0}
    attend('landing',60){mot('Sol')!=0}
    avance(12)
    verifie('Repeated jump',mot('Sol')!=0)
    # Direction tenue depuis le gel : Bram part, puis s'arrête au relâcher.
    parade
    envoie('joy 04')
    avance(12)
    verifie('Held direction lost',signe('Elan')<0)
    envoie('joy 00')
    avance(12)
    verifie('Release lost',mot('Elan')==0 && mot('Direction')==0)
  end

  # Fond restauré : deux images comparées avant le coup et bien après.
  def propre
    envoie('load 0')
    scene(@x,24)
    envoie('play F*6')
    envoie('joy 00')
    attend('hit',40){mot('Crabes',10)>0}
    avance(60)
    vue('propre')
    @pages.clear
    traces=8.times.map{|i|mot('TracesImpact',2*i)}
    verifie("Leftover traces #{traces}",traces.all?(&:zero?))
    # Sous le joyau des mines, les seize pixels que seul le recul a couverts égalent le paysage sur
    # les deux pages. Les reflets de Lumiere y passent : une ligne n'est sale
    # que si elle le reste une période entière.
    fond=@base+SYM.fetch('Vallee')
    groupe=(@x+24)/16+(@x<130 ? 2 : 1)
    lignes=(152..173).map{|y|y*160+groupe*8}
    modele=lignes.to_h{|d|[d,envoie("peek #{(fond+d).to_s(16)} 8")]}
    restes=%w[Face Dos].map{|p|envoie("peek #{adresse(p)} 4").hex}.product(lignes)
    40.times do
      restes.reject!{|page,d|envoie("peek #{(page+d).to_s(16)} 8")==modele[d]}
      break if restes.empty?
      avance(4)
    end
    verifie("Dirty background #{restes}",restes.empty?)
  end

  def archer
    salle(2)
    pose('Crabes',0,8)
    pose('Crabes',0,20)
    attend('step boundary'){mot('Trames')==0}
    {'BramX'=>110*16,'BramY'=>134*16,'Sol'=>134*16,'Elan'=>0,'Chute'=>0,'Regard'=>0,'Protection'=>0}.each{|k,v|pose(k,v)}
    attend('arrow',400){mot('FlecheX')!=0 && (signe('FlecheX')-signe('BramX')).abs<=38*16}
    @pages.clear
    envoie('key make 2a')
    attend('reflected',30){mot('Renvoi')!=0}
    verifie('Parry did not freeze',mot('Gel')>0 && mot('Eclat',4)>0)
    envoie('key break 2a')
    attend('archer down',120){mot('Archer',8)==0}
    verifie('Missing archer recoil',mot('Fantomes',24+10)!=0 && mot('Gel')>0)
    # Il saute, tombe, puis disparaît sous sa planche.
    s=60.times.map{avance;vue("archer-#{@pages.size}") if @pages.size%6==0;mot('Fantomes',24+10)}
    verifie('Archer still shown',s.last==0)
    verifie('Archer record altered',mot('Archer')==240*16 && mot('Archer',8)==0)
    cadence('archer')
    puts "#{@machine}: archer parry and fall OK"
  end

  def joue
    envoie('key make 03')
    envoie('run 6')
    envoie('key break 03')
    400.times{envoie('run 1');break if mot('Etat')==4 && mot('TempsPlage')>40}
    archer
    # Tests de recul sur sol fixe. Les rondins de la salle 2 cassent.
    [[1,128],[10,143]].each do |n,x|
      salle(n)
      @x=x
      pose('Archer',0)
      pose('Crabes',0,20)
      envoie('save 0')
      simple
      butee
      charge
      appuis
      propre
      puts "#{@machine}: room #{n}, recoil, freeze, buffered inputs, clean background OK"
    end
  ensure
    @io.close
  end
end

ENV.fetch('MACHINES','st ste').split.map do |m|
  fork do
    Dir.mktmpdir('impact') do |dir|
      image=File.join(dir,'game.st')
      FileUtils.cp('out/Beyond.st',image)
      cmd=["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",
           '--machine',m,'--mem','1m','--disk',image,'--disk-ro']
      etat=File.join(dir,'boot')
      trace,log,rc=Open3.capture3(*cmd,'--frames',m=='st' ? '3800' : '4300','--probe-every','100','--probe','v=70:4','--save-state',etat)
      raise log unless rc.success?
      base=trace.lines.grep(/^probe frame=/).last[/v=0x(\h+)/,1].hex-SYM.fetch('Vertical')
      raise "Boot failed on #{m}" unless base.between?(0x800,0x40000)
      Impact.new(cmd,base,etat,m).joue
    end
  end
end.each{|pid|Process.wait(pid);abort 'Impact test failed' unless $?.success?}
