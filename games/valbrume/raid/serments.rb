# Parcours du PRG de développement sans modification de la RAM du jeu.
require 'fileutils'
require 'open3'
require 'tmpdir'
require 'zlib'
require_relative 'parcours'
Dir.chdir(File.expand_path('..',__dir__))

def endurance(machine)
  # Le rejeu des six vagues utilise le premier niveau de difficulté.
  # Depuis la RC30, partir de Normal et sélectionner Easy avant le mode.
  niveau = [[198,2],[205,0],[210,2],[216,0]]
  # Invoquer la foudre puis rejoindre la première tenaille au bord droit.
  choix = [[220,4],[230,0],[244,1],[250,0],[263,1],[270,0],[300,128],[304,0],[306,8]]
  ste = machine=='ste'
  # Départ et durée de la course, en VBL depuis le début de la série.
  # Sur STE, la troisième vague s'achève plus à gauche. Prolonger la
  # course pour appeler les renforts avant le début de la série suivante.
  courses = ste ? [[340,65],[340,65],[330,94],[340,68],[340,70]] : [[340,65]]*5
  niveau+choix+courses.each_with_index.flat_map do |(depart,duree),n|
    t = (ste ? 328 : 329)+430*n
    course = t+depart
    coups = 22.times.flat_map do |i|
      appui = ste && n.zero? && i.zero? ? 1 : 4
      [[t+15*i,128],[t+15*i+appui,0]]
    end
    coups+[[course,8],[course+4,0],[course+8,8],[course+duree,0]]
  end
end

def defi
  [[218,8],[224,0],[235,8],[241,0],[260,128],[264,0]]+
    duel(260).to_a+[[912,128],[917,0]]
end

Dir.mktmpdir('valbrume-oaths-') do |w|
  root = ENV.fetch('NEOST_ROOT')
  dir = "#{w}/c"
  Dir.mkdir(dir)
  FileUtils.cp(%w[out/RAID.PRG out/PORT.PAK out/MER.PAK out/MINES.PAK],dir)
  disk = "#{w}/empty.st"
  File.open(disk,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disk,'-a','-t','80','-h','2','-s','9','::',exception:true)
  [['st',104,0],['ste',162,500]].each do |m,rom,dt|
    info,rc = Open3.capture2('ruby','raid/mesure.rb',w,rom.to_s,m,(250+dt).to_s)
    raise 'Calibration failure' unless rc.success?
    sym = File.binread("#{w}/mesure.lst").scan(/^(\w+) +0([012]):([0-9A-F]{8})$/)
    sizes = File.binread("#{dir}/RAID.PRG",8,2).unpack('N2')
    offsets = sym.to_h{|n,b,v|[n,v.hex+sizes.take(b.to_i).sum]}
    base = info[/Page=(\h+)/,1].hex-offsets.fetch('Page')
    labels = %w[Bilan Epreuve Serment TempsVague TotalVagues Charge Suspendu Coeurs Points
                Port Couronne RoiVie EtapeSauvee Vague AvanceRaid TourSurvie Foudre Difficulte]
    probes = labels.flat_map{|k|['--probe',"#{k}=#{(base+offsets.fetch(k)).to_s(16)}:2"]}
    run = lambda do |actions,fin,keys={},save:false|
      cmd = ["#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
             '--machine',m,'--mem','1m','--disk',disk,'--disk-ro','--gemdos',dir,'--auto','RAID.PRG',
             '--frames',(fin+dt).to_s,'--probe-every','1',*probes]
      cmd << '--gemdos-ro' unless save
      actions.each{|t,v|cmd.push('--joy-at',(t+dt).to_s,'%02x'%v)}
      keys.each{|t,c|cmd.push('--scancode-at',(t+dt).to_s,c)}
      out,log,status = Open3.capture3(*cmd)
      raise log unless status.success? && !log.include?('halted')
      out.each_line.filter_map do |l|
        next unless l.start_with?('probe frame=')
        t = l[/frame=(\d+)/,1].to_i-dt
        next if t<200
        [t,l.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex)]
      end.to_h
    end
    siege = run.call([[272,128],[277,0],[282,128],[330,0]],460,{220=>'3b',230=>'bb',250=>'3c',260=>'bc',
                       360=>'19',365=>'99',420=>'19',425=>'99'})
    raise "Menu or charge #{siege.values.map{|h|h['Charge']}.max}" unless siege.values.any?{|h|h.values_at('Epreuve','Serment','Charge')==[1,1,50]}
    pause = (370..410).map{|t|siege.fetch(t)}
    raise 'Clock advanced on pause' unless pause.all?{|h|h['Suspendu']!=0} &&
      pause.map{|h|h['TempsVague']}.uniq.size==1 && siege[450]['TempsVague']<pause.first['TempsVague']
    boss = run.call(defi,1170)
    raise 'Boss relay' unless boss[1170].values_at('Epreuve','Port','Couronne','RoiVie','EtapeSauvee')==[2,1,1,20,0] &&
      boss[1170]['Points']==boss[850]['Points'] && boss[850]['Bilan']==1
    survie = run.call(endurance(m),2490)
    raise "Survival rotation #{survie[2490]}" unless survie[2490].values_at('Difficulte','Epreuve','Serment','TotalVagues','Vague','TourSurvie','Couronne')==[0,3,2,6,1,1,0] &&
      survie.values.any?{|h|h['Foudre']>0}
    puts "#{m}: siege, charge, pause, boss relay, six waves and lightning OK"
    # Écrire une vraie victoire, relancer le même binaire puis charger le port.
    # Le dernier bonus dépend du top de contact. Vérifier la copie
    # exacte du score de fin dans les deux champs puis au rechargement.
    partie = run.call(traverse_continent(m),9580,{9450=>'01'},save:true)
    score = m=='ste' ? 35200 : 34700
    chute = partie.find{|_,h|h['Bilan']==2}
    raise "#{m}: campaign lost at #{chute.inspect}" if chute
    raise "#{m}: campaign victory #{partie[9400]}" unless
      partie[9400].values_at('Bilan','Points','TotalVagues','RoiVie','EtapeSauvee','Difficulte')==[1,score,20,0,1,0]
    fichiers = Dir["#{dir}/*"].select{|f|f.upcase.end_with?('.SAV')}
    raise "#{m}: expected one checkpoint, got #{fichiers.size}" unless fichiers.one?
    fichier = File.binread(fichiers.first)
    raise "#{m}: checkpoint #{fichier.unpack('a4nnNn7N')}" unless fichier.bytesize==30 &&
      fichier.unpack('a4nnNn7N')==['VBRM',2,30,1,0,score,1,0,0,score,0,Zlib.crc32(fichier[0,26])]
    suite = run.call([[220,4],[236,0],[275,128],[280,0]],500)
    raise "#{m}: resume failed #{suite[500]}" unless suite[500].values_at('Port','Points','Bilan','EtapeSauvee','Difficulte')==[1,score,4,1,0]
    puts "#{m}: campaign victory, saved checkpoint and harbor resume OK"
    FileUtils.rm(fichiers)
  end
end
