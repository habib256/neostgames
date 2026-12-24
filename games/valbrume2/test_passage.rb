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
  def initialize(m,dir)
    @m=m
    image="#{dir}/#{m}.st"
    FileUtils.cp('out/Beyond.st',image)
    @io=IO.popen(["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{m=='st' ? 104 : 162}uk.img",'--machine',m,'--mem','1m',
      '--disk',image,'--disk-ro','--server'],'r+',err:File::NULL)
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
    (max/pas).times{return if yield;envoie("run #{pas}")}
    raise "#{@m}: waited for #{t}"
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
    n
  end
  def sort = attend('exit',600){vbl>=0xe00000}
  def vue(n) = (envoie("shot #{ENV['CAPTURES']}/#{n}-#{@m}.ppm") if ENV['CAPTURES'])
  def touche(k) = (envoie("key make #{k}");envoie('run 6');envoie("key break #{k}"))
  def verifie(t,lu,voulu) = (raise "#{@m}: #{t} #{lu}, expected #{voulu}" unless lu==voulu)
  def joue
    demarrage=entre(MER,'sea')
    # Sortir de Deep Throne avec 5 200 points et un ancien record.
    pose('RangTotal',5200);pose('RangMeilleur',5300);pose('Suite',19)
    attend('Deep Throne'){lit('Etat')==4 && lit('Etape')==19 && lit('Suite')==0 && lit('TempsPlage')>60}
    x,y=lit('PorteX'),lit('PorteY')
    attend('gate') do
      {Verrou:0,Protection:60,Levee:32,Butin:7,BramX:x,BramY:y,Chute:0}.each{|k,v|pose(k.to_s,v)} if lit('Suite')==0
      lit('Suite')!=0
    end
    sort
    envoie('run 60');vue('chargement')
    montee=entre(TOUR,'climb');vue('montee')
    partage=lit('Partage',4)
    total=envoie("peek #{(partage+2).to_s(16)} 2").split.last.hex
    raise "#{@m}: total lost #{total}" unless total>5200
    # Échap au pied de la tour, puis Continue.
    touche('01');sort
    retour=entre(MER,'menu')
    verifie('resume',lit('Reprise'),22);verifie('kept total',lit('RangTotal'),total)
    5.times{envoie('play R*6 .*6')}
    verifie('Continue',lit('Choix'),4)
    envoie('play F*6 .*2');sort;entre(TOUR,'climb again')
    # Six gemmes au sommet : 300 points et un nouveau record.
    pose('Butin',6);pose('Etat',0xffff)
    attend('reunion'){lit('FinPas')>=250}
    vue('aube')
    verifie('final total',lit('Total'),total+300)
    pages=30.times.map{envoie('run 1');lit('Face',4)}
    durees=pages.chunk_while{|a,b|a==b}.map(&:size)[1..-2]
    raise "#{@m}: ending pace #{durees}" unless durees.all?{|d|d==2}
    envoie('play F*6 .*2');sort;entre(MER,'menu after the end')
    vue('menu')
    verifie('best',lit('RangMeilleur'),total+300);verifie('no resume',lit('Reprise'),0)
    # La montée se lance aussi du menu, au manche, avec un total neuf.
    2.times{envoie('play R*6 .*6')}
    verifie('Climb entry',lit('Choix'),2)
    envoie('play F*6 .*2');sort;entre(TOUR,'climb from the menu')
    verifie('new total',envoie("peek #{(lit('Partage',4)+2).to_s(16)} 2").split.last.hex,0)
    touche('01');sort;entre(MER,'last menu')
    touche('01');sort
    envoie('run 600');vue('bureau')
    raise "#{@m}: no desktop" unless vbl>=0xe00000 && envoie('regs')!~/halted=1/
    puts "#{@m}: title after #{demarrage/50} s, climb after #{montee/50} s, back in #{retour/50} s, reunion, best total and desktop OK"
  ensure
    @io.close
  end
end
Dir.mktmpdir('passage') do |dir|
  ENV.fetch('MACHINES','st ste').split.map{|m|fork{Passage.new(m,dir).joue}}
    .map{|p|Process.wait2(p)[1].success?}.all? or abort 'Handover test failed'
end
