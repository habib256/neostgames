# Les quatre mécanismes, sur ST et STE. Un démarrage par machine, puis des
# entrées directes dans chaque salle depuis un état gardé en mémoire.
# MACHINES=st ou ste limite l'essai. VUES=dossier y dépose des captures.
require 'open3'
require 'tmpdir'
require 'fileutils'
require_relative 'etapes'
Dir.chdir(__dir__)
ROOT=ENV.fetch('NEOST_ROOT')
TAILLES=File.binread('out/MER.PRG',8,2).unpack('N2')
SYM=File.read('out/mer.lst').scan(/^(\w+) +0([012]):(\h{8})$/).to_h do |nom,section,adresse|
  [nom,adresse.hex+TAILLES.take(section.to_i).sum]
end

class Essai
  attr_reader :durees
  def initialize(m,image)
    @m=m
    rom=m=='st' ? '104' : '162'
    @io=IO.popen(["#{ROOT}/build/neost-headless","#{ROOT}/roms/tos#{rom}uk.img",'--machine',m,
      '--mem','1m','--disk',image,'--disk-ro','--probe','v=70:4','--server'],'r+',err:File::NULL)
    v=envoie("run #{m=='st' ? 3800 : 4300}")[/v=0x(\h+)/,1].hex
    @base=v-SYM.fetch('Vertical')
    raise "Boot failed on #{m}" unless @base.between?(0x800,0x32400)
    envoie('key make 03'); envoie('run 6'); envoie('key break 03')
    attend{mot('Etat')==4 && mot('TempsPlage')>40}
    envoie('save 0')
  end

  def envoie(ordre)
    @io.puts(ordre)
    reponse=@io.gets
    raise "Command failed: #{ordre} #{reponse}" unless reponse&.start_with?('ok')
    reponse
  end

  def adresse(nom,d=0) = (@base+SYM.fetch(nom)+d).to_s(16)
  def mot(nom,d=0) = envoie("peek #{adresse(nom,d)} 2").split.last.hex
  def signe(nom,d=0) = [mot(nom,d)].pack('S').unpack1('s')
  def pose(nom,n,d=0) = envoie("poke #{adresse(nom,d)} #{'%04x'%(n&0xffff)}")

  def attend(n=300)
    n.times{return if yield; envoie('run 1')}
    raise "Timeout #{%w[Etat Etape Suite BramX BramY Sol Butin TempsMeca].to_h{|k|[k,mot(k)]}}"
  end

  # Entrer dans une salle comme le fait le portail précédent.
  def salle(n)
    envoie('load 0')
    envoie('joy 00')
    pose('Suite',n)
    attend{mot('Etape')==n && mot('Suite')==0 && mot('TempsPlage')>4}
  end

  def horloge(n)
    pose('TempsMeca',n)
  end

  # Poser Bram debout sur un sol, à l'arrêt.
  def debout(x,y,regard=0)
    {'BramX'=>x*16,'BramY'=>y*16,'Sol'=>y*16,'Elan'=>0,'Chute'=>0,'Regard'=>regard,'Protection'=>0}.each{|k,v|pose(k,v)}
  end

  def vue(nom)
    return unless ENV['VUES']
    envoie("shot #{ENV['VUES']}/#{@m}-#{nom}.ppm")
  end

  # Chaque page vidéo doit rester visible exactement deux trames. Relancer
  # l'attente : les poses de repos, après quatre secondes sans jouer près
  # d'un crabe, dépassaient déjà ce budget avant les mécanismes.
  def cadence(nom,n)
    pages=n.times.map{pose('Repos',0); envoie('run 1'); envoie("peek #{adresse('Face')} 4").split.last}
    suites=pages.chunk_while{|a,b|a==b}.map(&:size)[1..-2]
    raise "Frame pacing in #{nom}: #{suites.tally}" unless suites.size>n/3 && suites.all?{|d|d==2}
  end

  def treuil
    salle(12)
    hauteurs=[]
    debout(170,132)
    pose('BramY',mot('TreuilSol')); pose('Sol',mot('TreuilSol'))
    210.times do |i|
      envoie('run 1')
      y=mot('TreuilSol')/16
      hauteurs<<y
      raise 'Bram left the winch' unless [mot('Sol'),mot('BramY')]==[y*16,y*16]
      raise 'Gem left the winch' unless mot('TreuilTresor')==y-27
      vue("treuil-#{i}") if i%50==0
    end
    raise "Winch travel #{hauteurs.minmax}" unless hauteurs.minmax==[112,152]
    raise 'Winch jumped' if hauteurs.each_cons(2).any?{|a,b|(a-b).abs>1}
    cadence('The Winch',110)
    # Tomber sur le plateau qui remonte, à toutes les phases.
    envoie('save 1')
    8.times do |k|
      envoie('load 1')
      envoie("run #{3+k*13}")
      {'BramX'=>170*16,'BramY'=>(mot('TreuilSol')-20*16),'Sol'=>0,'Chute'=>0,'Elan'=>0}.each{|n,v|pose(n,v)}
      envoie('run 30')
      raise "Fell through the winch #{k}" unless mot('Sol')==mot('TreuilSol')
    end
    # À mi-course, une nouvelle entrée remet la salle en place.
    pose('Suite',12)
    attend{mot('Suite')==0 && mot('TempsPlage')<6}
    raise 'Winch not reset' unless mot('TreuilSol').between?(130*16,132*16) && mot('TreuilTresor')==mot('TreuilSol')/16-27
  end

  def forge
    salle(17)
    # Plaque de gauche, décalage nul. L'annonce dure 64 pas sans blesser.
    horloge(140)
    debout(118,176)
    envoie('run 30')
    vue('forge-annonce')
    raise 'Burned during warning' unless mot('Blessures')==0
    envoie('run 24')
    raise 'Burned too early' unless mot('Blessures')==0
    envoie('run 24')
    vue('forge-brule')
    raise 'Hot plate missed' unless mot('Blessures')==1 && mot('Protection')>0
    envoie('run 40')
    raise 'Burned twice in one cycle' unless mot('Blessures')==1
    # Sauter au moment critique, puis traverser une plaque froide.
    horloge(200)
    debout(118,176)
    pose('Blessures',0)
    envoie('play U*4 .*20')
    raise 'Burned in mid-air' unless mot('Blessures')==0 && mot('Sol')==0
    horloge(0)
    debout(100,176)
    envoie('play R*28')
    raise 'Cold plate burned' unless mot('Blessures')==0
    # Protection après un choc : aucune seconde blessure.
    horloge(215)
    debout(118,176)
    pose('Protection',60)
    envoie('run 20')
    raise 'Protection ignored' unless mot('Blessures')==0
    # Les deux plaques basses ne brûlent jamais ensemble. Mesurer un cycle.
    debout(46,176)
    pose('BramX',46*16)
    cadence('Great Forge',270)
    8.times{|i|envoie('run 32'); vue("forge-#{i}")}
  end

  # Distance d'un même bond, selon le vent.
  def bond(depart,joy)
    horloge(depart)
    debout(150,133,joy=='L' ? 1 : 0)
    pose('Crabes',0,8); pose('Crabes',0,20)
    envoie("play #{joy}*4 [U#{joy}]*4 #{joy}*18")
    raise 'No jump' unless mot('Sol')==0
    signe('BramX')
  end

  def vent
    salle(5)
    envoie('save 1')
    neutre,droite,gauche=[0,180,256+180].map{|t|envoie('load 1'); bond(t,'R')}
    raise "Gust reach #{[neutre,droite,gauche]}" unless (droite-neutre).between?(8*12,8*30) && (neutre-gauche).between?(8*12,8*30)
    # Ni la marche ni le saut vertical ne sont poussés.
    [['.*4 U*4 .*18',150*16],['.*20',150*16]].each do |script,x|
      envoie('load 1'); horloge(180); debout(150,133); envoie("play #{script}")
      raise "Pushed without a leap: #{mot('BramX')}" unless mot('BramX')==x
    end
    envoie('load 1')
    horloge(120)
    raise 'No calm' unless mot('TracesMeca')==0
    cadence('Windmills',540)
    {60=>'calme',140=>'annonce-droite',200=>'rafale-droite',396=>'annonce-gauche',470=>'rafale-gauche'}.each do |t,nom|
      horloge(t); envoie('run 14'); vue("vent-#{nom}")
    end
  end

  # Marcher vers la droite, lâcher, puis mesurer la glissade.
  def glissade(x,y,script,n=60)
    envoie('load 1')
    pose('Crabes',0,8); pose('Crabes',0,20)
    debout(x,y)
    envoie("play #{script}")
    envoie('joy 00')
    depart=mot('BramX')
    envoie("run #{n}")
    [mot('BramX')-depart,signe('Elan'),mot('Sol')/16]
  end

  def glace
    salle(8)
    envoie('save 1')
    vue('glace')
    d,e,s=glissade(30,134,'R*20')
    raise "Ice slide #{d},#{e},#{s}" unless d.between?(12*16,24*16) && e==0 && s==134
    d,=glissade(20,176,'R*20')
    raise "Beach slide #{d}" unless d<6*16
    # Lâcher la course à chaque distance du bord. La glissade seule
    # ne fait jamais tomber Bram. Sur le tronçon fragile, mesurer après
    # le freinage mais avant la rupture au bout de 52 pas (test_salles).
    20.times do |k|
      _,e,s=glissade(236+2*k,92,'R*3 .*3 R*20',60)
      raise "Pushed off the ice from #{236+2*k}" unless [e,s]==[0,92]
      _,e,s=glissade(145-k,92,'R*10',38)
      raise 'Pushed off the ledge' unless [e,s]==[0,92] && mot('TempsPiege')>100
    end
    # Demi-tour plus long que sur le sable, mais toujours obéi.
    envoie('load 1'); debout(60,134); pose('Crabes',0,8); pose('Crabes',0,20)
    envoie('play R*20 L*6')
    raise 'Ice reversal too sharp' unless signe('Elan')>0
    envoie('play L*20')
    raise 'Ice reversal ignored' unless signe('Elan')==-24
    # En vol, le même demi-tour garde la réponse habituelle.
    envoie('load 1'); debout(60,134); envoie('play R*12 [UR]*4 R*4 L*6')
    raise 'Air control changed' unless mot('Sol')==0 && signe('Elan')<0
    envoie('load 1')
    cadence('Ice Bridge',120)
  end

  def tout
    %i[treuil forge vent glace].each do |nom|
      send(nom)
      puts "#{@m.upcase} #{nom} OK"
    end
  ensure
    @io.close
  end
end

if $0==__FILE__
  Dir.mktmpdir('meca') do |dir|
    essais=ENV.fetch('MACHINES','st ste').split.map do |m|
      image=File.join(dir,"#{m}.st")
      FileUtils.cp('out/Beyond.st',image)
      Thread.new{Essai.new(m,image).tout}
    end
    essais.each(&:join)
  end
end
