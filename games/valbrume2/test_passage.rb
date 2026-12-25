# Suit la vraie disquette d'un programme à l'autre : Deep Throne, montée,
# retrouvailles, menu, reprise et bureau. CAPTURES=dossier photographie.
require 'tmpdir'
require 'fileutils'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
class Passage
  Programme=Struct.new(:sym,:vertical)
  def self.lit(prg,lst)
    t=File.binread(prg,8,2).unpack('N2')
    s=File.read(lst).scan(/^(\w+) +0([012]):(\h{8})$/).to_h{|n,k,a|[n,a.hex+t.take(k.to_i).sum]}
    Programme.new(s,s.fetch('Vertical'))
  end
  MER=lit('out/MER.PRG','out/mer.lst')
  TOUR=lit('montee/out/CLIMB.PRG','montee/out/montee.lst')
  BRAM=%w[bram lignes motifs masques].map{|n|File.binread("out/#{n}.bin")}.join
  MIROIR=File.binread('out/miroir.bin')
  MOTIFSG=File.binread('out/motifs.bin').bytes.map{|n|MIROIR.getbyte(n)}.pack('C*')
  def initialize(m,dir)
    @m=m
    image="#{dir}/#{m}.st"
    if ENV['HDD']=='1'
      # Sous TOS 1.62 le retour au bureau échoue avec le nom long
      # dans le DESKTOP.INF du démarrage automatique.
      raise 'Mismatched HDD launchers' unless FileUtils.compare_file('out/HDD/VALBRUM2.PRG','out/HDD/VAL2.PRG')
      disque=['--gemdos',File.expand_path('out/HDD'),'--gemdos-ro','--no-disk','--auto','VAL2.PRG']
    else
      FileUtils.cp('out/Beyond.st',image)
      disque=['--disk',image,'--disk-ro']
    end
    @io=IO.popen(["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",'--machine',m,'--mem',ENV['HDD']=='1' ? '2m' : '1m',
      *disque,'--server'],'r+',err:File::NULL)
  end
  def envoie(o)
    @io.puts(o);r=@io.gets
    raise "#{@m} #{o}: #{r}" unless r&.start_with?('ok')
    r
  end
  def vbl = envoie('peek 70 4').split.last.hex
  def lit(n,taille=2) = envoie("peek #{(@base+@p.sym.fetch(n)).to_s(16)} #{taille}").split.last.hex
  def pose(n,v) = envoie("poke #{(@base+@p.sym.fetch(n)).to_s(16)} #{'%04x'%v}")
  def attend(t,max=3000,pas=2)
    (max/pas).times{|i|return i*pas if yield;envoie("run #{pas}")}
    raise "#{@m}: waited for #{t}"
  end
  # Une copie partielle peut laisser le premier dessin correct et gâter
  # une animation bien plus tard. Comparer toute la banque à chaque passage.
  def banque(nom,reference)
    adr=@base+@p.sym.fetch(nom)
    (0...reference.bytesize).step(4096) do |debut|
      voulu=reference.byteslice(debut,4096)
      lu=envoie("peek #{(adr+debut).to_s(16)} #{voulu.size}").split.last
      raise "#{@m}: #{nom} mismatch at block #{debut}" unless [lu].pack('H*')==voulu
    end
  end
  # Le programme rend ses vecteurs, puis le suivant prend les siens.
  def entre(p,t)
    n=0
    until vbl.between?(0x8000,0xdfffff)
      envoie('run 25');n+=25
      raise "#{@m}: #{t} did not start" if n>6000
    end
    @p=p;@base=vbl-p.vertical
    envoie('run 60')
    banque('Images',BRAM)
    banque('MotifsG',MOTIFSG) if p==TOUR
    n
  end
  def sort = attend('exit',600){vbl>=0xe00000}
  def vue(n) = (envoie("shot #{ENV['CAPTURES']}/#{n}-#{@m}.ppm") if ENV['CAPTURES'])
  def touche(k) = (envoie("key make #{k}");envoie('run 6');envoie("key break #{k}"))
  def verifie(t,lu,voulu) = (raise "#{@m}: #{t} #{lu}, expected #{voulu}" unless lu==voulu)
  def recommence
    pose('Butin',3);pose('Chutes',2)
    touche('01');envoie('run 10')
    verifie('local menu for restart',lit('Suspendu')!=0,true)
    touche('31')
    n=6+attend('local restart',1500){lit('Suspendu')==0 && lit('Butin')==0}
    verifie('tower resident',vbl,@base+TOUR.vertical)
    verifie('back at the base',%w[SauveCote Chutes Niveau].map{|k|lit(k)},[0,0,1])
    verifie('no pending snow',lit('PasseSuite',4),0)
    banque('Pilier',File.binread('montee/out/pilier1.bin'))
    banque('Dalles',File.binread('montee/out/dalles.bin'))
    banque('MotifsG',MOTIFSG)
    n
  end
  def joue
    demarrage=entre(MER,'sea')
    # Sortir de Deep Throne avec 5 200 points et un ancien record.
    pose('Maximum',10000);pose('RangTotal',5200);pose('RangMeilleur',5300);pose('Suite',19)
    attend('Deep Throne'){lit('Etat')==4 && lit('Etape')==19 && lit('Suite')==0 && lit('TempsPlage')>60}
    x,y=lit('PorteX'),lit('PorteY')
    attend('gate') do
      {Verrou:0,Protection:60,Levee:32,Butin:7,BramX:x,BramY:y,Chute:0}.each{|k,v|pose(k.to_s,v)} if lit('Suite')==0
      lit('Suite')!=0
    end
    sort
    envoie('run 60');vue('chargement')
    montee=60+entre(TOUR,'climb');vue('montee')
    partage=lit('Partage',4)
    total=envoie("peek #{(partage+2).to_s(16)} 2").split.last.hex
    raise "#{@m}: total lost #{total}" unless total>5200
    # Traverser la porte libre du neuvième étage. Vérifier la pause
    # avant de rendre la main au lanceur, puis la neige à la reprise.
    pose('Angle',9*1024);pose('Cote',9*384);pose('Appui0',9*384)
    pose('Butin',2)
    envoie('play U*6 .*6')
    attend('door'){lit('SauveCote')==9*384 && lit('Porte')==0}
    point=%w[SauveCote SauveAngle Niveau Butin].map{|k|lit(k)}
    verifie('frost',lit('Niveau'),3)
    touche('19');envoie('run 6')
    temps=lit('Chrono',4)
    envoie('run 60')
    verifie('paused climb',lit('Chrono',4),temps)
    touche('19');envoie('run 8')
    touche('01'); envoie('run 10')
    verifie('local menu',lit('Suspendu')!=0,true)
    vue('local')
    touche('39');envoie('run 12')
    verifie('resume without disk',lit('Suspendu'),0)
    touche('01');envoie('run 10');touche('13');envoie('run 12')
    verifie('local retry',lit('Chutes'),1)
    verifie('same checkpoint',lit('SauveCote'),point[0])
    touche('01');envoie('run 10');touche('01');sort
    retour=entre(MER,'menu')
    verifie('resume',lit('Reprise'),22);verifie('kept total',lit('RangTotal'),total)
    5.times{envoie('play R*6 .*6')}
    verifie('Continue',lit('Choix'),5)
    envoie('play F*6 .*2');sort;reprise=entre(TOUR,'climb again')
    verifie('checkpoint',%w[Cote Angle Niveau Butin].map{|k|lit(k)},point)
    vue('seuil')
    # Six gemmes et un rappel en route : 2 475 points et un nouveau record.
    pose('Butin',6);pose('Etat',0xffff)
    attend('reunion'){lit('FinPas')>=250}
    vue('aube')
    verifie('final total',lit('Total'),total+2475)
    verifie('climb record',lit('RecordTour'),total+2475)
    verifie('full route',lit('Plafond'),10000)
    pages=30.times.map{envoie('run 1');lit('Face',4)}
    durees=pages.chunk_while{|a,b|a==b}.map(&:size)[1..-2]
    raise "#{@m}: ending pace #{durees}" unless durees.all?{|d|d==2}
    envoie('play F*6 .*2');sort;entre(MER,'menu after the end')
    vue('menu')
    verifie('modes unlocked',envoie("peek #{(lit('Partage',4)+342).to_s(16)} 2").split.last.hex!=0,true)
    verifie('best',lit('RangMeilleur'),total+2475);verifie('no resume',lit('Reprise'),0)
    # La montée se lance aussi du menu, au manche, avec un total neuf.
    3.times{envoie('play R*6 .*6')}
    verifie('Climb entry',lit('Choix'),3)
    envoie('play F*6 .*2');sort;entre(TOUR,'climb from the menu')
    verifie('fresh climb',lit('SauveCote'),0)
    verifie('new total',envoie("peek #{(lit('Partage',4)+2).to_s(16)} 2").split.last.hex,0)
    neuf=recommence
    raise "#{@m}: unnecessary rebuild in #{neuf} frames" if neuf>12
    # Franchir une vraie porte et recommencer pendant la chute de neige.
    envoie('run 8')
    pose('Angle',9*1024);pose('Cote',9*384);pose('Appui0',9*384)
    envoie('play U*6 .*6')
    attend('snowy door'){lit('SauveCote')==9*384 && lit('Porte')==0}
    verifie('frost before restart',lit('Niveau'),3)
    neige=recommence
    touche('01');envoie('run 10');touche('01');sort;entre(MER,'last menu')
    touche('01');sort
    envoie('run 600');vue('bureau')
    raise "#{@m}: no desktop" unless vbl>=0xe00000 && envoie('regs')!~/halted=1/
    puts "#{@m}: title #{demarrage/50.0} s, climb #{montee/50.0} s, menu #{retour/50.0} s, " \
         "continue #{reprise/50.0} s, restart #{neuf/50.0} s, snowy restart #{neige/50.0} s, " \
         "graphics, reunion, best total and desktop OK"
  ensure
    @io.close
  end
end
Dir.mktmpdir('passage') do |dir|
  ENV.fetch('MACHINES','st ste').split.map{|m|fork{Passage.new(m,dir).joue}}
    .map{|p|Process.wait2(p)[1].success?}.all? or abort 'Handover test failed'
end
