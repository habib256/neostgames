# Monter le jeu seul dans un répertoire GEMDOS de test. L'assemblage
# fournit les adresses. L'émulateur ne fait que lire les variables.
require 'fileutils'
require 'open3'
require 'tmpdir'
require 'zlib'

class SondeValbrume
  attr_reader :dossier, :origine, :machine, :zone, :saut_prologue

  def self.essai(machine,zone='uk',banc=nil,disquette:nil)
    Dir.mktmpdir('valbrume-i-') do |w|
      yield new(w,machine,zone,banc,disquette)
    end
  end

  def self.amorce(w,disque,asm)
    amorce="#{w}/AMORCE.PRG"
    system(asm,'-m68000','-Ftos','-nosym','-no-opt','-o',amorce,'raid/amorce.s',out:File::NULL,exception:true)
    system('mmd','-i',disque,'::AUTO',exception:true)
    system('mcopy','-i',disque,amorce,'::AUTO/',exception:true)
  end

  def initialize(w,machine,zone,banc,disquette=nil)
    @dossier="#{w}/c"
    @machine=machine
    @zone=zone
    Dir.mkdir(dossier)
    disque="#{w}/empty.st"
    File.open(disque,'wb'){|f|f.truncate(720*1024)}
    system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
    programme="#{dossier}/RAID.PRG"
    listing="#{w}/raid.lst"
    asm=ENV.fetch('VASM','../../tools/bin/vasmm68k_mot')
    asm='vasmm68k_mot' unless File.executable?(asm)
    # Lancer le programme depuis AUTO, avant le bureau, comme le fait la
    # disquette du jeu. Le bureau GEM occupe environ 28 Ko : lancé après
    # lui, le programme d'essai butait sur un plafond que la vraie
    # disquette ne connaît pas.
    self.class.amorce(w,disque,asm)
    # Les parcours rejoués sont calés sur le premier niveau de difficulté.
    options=%w[-DROUTE=1 -DRAID=1 -DCONTINENT=1 -DDifficulteDepart=0 -m68000 -Ftos -nosym -no-opt]
    options<<"-DBENCH=#{banc}" if banc
    if disquette
      options.delete('-no-opt')
      options.concat(%w[-DDISQUETTE=1 -DLANCEUR=1 -opt-size])
    end
    system(asm,*options,'-L',listing,'-o',programme,'salle/salle.s',out:File::NULL,exception:true)
    FileUtils.cp('out/PORT.PAK',dossier)
    longueurs=File.binread(programme,8,2).unpack('N2')
    @symboles=File.binread(listing).scan(/^(\w+) +0([012]):([0-9A-F]{8})$/).to_h do |nom,section,adresse|
      [nom.to_sym,adresse.hex+longueurs.take(section.to_i).sum]
    end
    # Les sondes lisent des mots. Suivre l'abscisse dans le monde
    # nécessite le mot bas du compteur long de la caméra.
    @symboles[:CameraX]=@symboles.fetch(:Camera)+2
    # Deux rangs par mot, dans l’ordre des lieux, en difficulté normale.
    6.times{|i| @symboles[:"Rangs#{i}"]=@symboles.fetch(:RecordsLieu)+2*i}
    6.times{|i| @symboles[:"Bilan#{i}"]=@symboles.fetch(:BilanRangs)+2*i}
    3.times{|i| @symboles[:"Chiffres#{i}"]=@symboles.fetch(:ScoreBilan)+2*i}
    %w[A PV Mode T Dir P Choix Style].each_with_index do |nom,i|
      4.times do |n|
        cle=n.zero? ? nom : "#{nom}#{n+1}"
        @symboles[cle.to_sym]=@symboles.fetch(:Bande)+n*16+i*2
      end
    end
    root=ENV.fetch('NEOST_ROOT')
    rom=machine=='st' ? '104' : '162'
    @cmd=["#{root}/build/neost-headless","#{root}/roms/tos#{rom}#{zone}.img",
          '--machine',machine,'--quartz','auto','--mem','1m','--disk',disque,
          '--disk-ro','--gemdos',dossier]
    # Le réveil du disque GEMDOS et l'installation de la VBL changent
    # avec le TOS. Exprimer les gestes en tops depuis cette installation.
    t=machine=='st' ? 650 : 1320
    t+=500 if banc==19 || banc==29 || (22..27).cover?(banc) || (32..36).cover?(banc) # Les deux lectures du dénouement précèdent la VBL.
    demarrage=['--gemdos-ro']
    if disquette
      @cmd=@cmd.take(@cmd.index('--disk'))+['--disk',disquette,'--disk-ro']
      @saut_prologue={['st','uk']=>3600,['ste','uk']=>4100,
                      ['st','us']=>4300,['ste','us']=>4900}.fetch([machine,zone])
      demarrage=['--joy-at',saut_prologue.to_s,'80','--joy-at',(saut_prologue+8).to_s,'00']
      t=saut_prologue+1500
    end
    trace=execute(*demarrage,'--frames',t.to_s,'--probe-every','1','--probe','v=70:4')
    vecteurs=trace.scan(/^probe frame=(\d+) screen=\h+ v=0x(\h+)/)
    vecteur=vecteurs.last.fetch(1)
    @base=vecteur.hex-@symboles.fetch(:Vertical)
    @origine=vecteurs.find{|_,v|v==vecteur}.first.to_i
    raise "Invalid VBL #{vecteur}" unless @base.between?(0x800,0xfffff) && origine>50
  end

  def execute(*args)
    trace,log,status=Open3.capture3(*@cmd,*args)
    raise log unless status.success? && !log.include?('halted')
    raise "Wrong video mode: #{log.lines.last(3)}" unless log.include?(zone=='us' ? '@ 60 Hz' : '@ 50 Hz')
    trace
  end

  def adresse(nom)
    @base+@symboles.fetch(nom)
  end

  def lectures(sondes)
    sondes.uniq.flat_map do |nom|
      ['--probe',"#{nom}=#{adresse(nom).to_s(16)}:2"]
    end
  end

  # Le pilote peut quitter vers TOS et relire le profil. Ne jamais
  # ouvrir en écriture le fichier fourni par l'appelant.
  def disque_prive
    i=@cmd.index('--disk-ro')
    raise 'Expected read-only floppy' unless i
    copie=File.join(dossier,'campagne.st')
    FileUtils.cp(@cmd[i-1],copie)
    @cmd[i-1]=copie
    @cmd.delete_at(i)
    copie
  end

  def serveur(sondes,&bloc)
    args=@cmd+['--server']+lectures(sondes)
    args<<'--gemdos-ro' if @cmd.include?('--gemdos')
    IO.popen(args,'r+',err:"#{dossier}/log",&bloc)
  end

  def parcours(fin,gestes,sondes,clavier:{},souris:{},ecriture:false,maintien:nil)
    args=lectures(sondes)
    args << '--gemdos-ro' unless ecriture
    args.push('--key-hold',maintien.to_s) if maintien
    gestes.each{|t,v|args.push('--joy-at',(origine+t).to_s,'%02x'%v)}
    souris.each{|t,v|args.push('--mouse-at',(origine+t).to_s,v)}
    clavier.each{|t,v|args.push('--scancode-at',(origine+t).to_s,'%02x'%v)}
    trace=execute(*args,'--frames',(origine+fin).to_s,'--probe-every','1')
    trames=[]
    trace.each_line do |ligne|
      next unless ligne.start_with?('probe frame=')
      t=ligne[/frame=(\d+)/,1].to_i-origine
      next if t<0
      trames[t]=ligne.scan(/(\w+)=0x(\h+)/).to_h.transform_keys(&:to_sym).transform_values(&:hex)
      trames[t][:screen]=ligne[/\bscreen=(\h+)/,1].hex if sondes.include?(:Page)
    end
    raise 'Missing frames' unless trames.size==fin+1 && trames.none?(&:nil?)
    trames
  end

  def self.profil(niveau,generation=1,score=2345,butin:0,difficulte:0,rangs:nil,medailles:[0,0,0])
    etendu=niveau>5 || score>65_535
    corps=['VBRM',etendu ? 4 : 3,etendu ? 34 : 32,generation,difficulte,score&65535,
           niveau>=5 ? 1 : 0,0,0,butin,0,niveau].pack('a4nnNn8')
    corps<<[score>>16].pack('n') if etendu
    if rangs
      corps[4,4]=[5,74].pack('nn')
      corps<<[0].pack('n') unless etendu
      corps<<rangs.pack('C*').ljust(34,"\0")<<medailles.pack('n3')
    end
    corps+[Zlib.crc32(corps)].pack('N')
  end
end
