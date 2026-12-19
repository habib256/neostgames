# Parcours des Mines au joystick 1, de l'écran titre à la chute du Gardien.
# Après raid/build.sh, lancer ruby raid/epreuve.rb depuis le dossier de la démo.
require 'tmpdir'
require 'fileutils'
require 'open3'
Dir.chdir(File.expand_path('..',__dir__))

def entrees
  gestes={248=>0x84,254=>0}
  frappe=lambda do |t,n,pas,bouton,duree=4,repos=0|
    n.times do |i|
      gestes[t+i*pas]=bouton
      gestes[t+i*pas+duree]=repos
    end
  end
  course=lambda do |t,duree,dir=8|
    gestes.merge!(t=>dir,t+4=>0,t+6=>dir,t+duree=>0)
  end
  frappe.call(422,3,35,0x82)
  course.call(530,95)
  frappe.call(650,1,0,0x81)
  frappe.call(694,2,31,0x82)
  course.call(785,54)
  frappe.call(840,1,0,0x80,15)
  course.call(893,91,4)
  frappe.call(985,4,31,0x82)
  course.call(1120,89)
  frappe.call(1214,11,15,0x80)
  frappe.call(1390,6,17,0x80)
  course.call(1530,60)
  frappe.call(1596,2,36,0x81)
  frappe.call(1744,1,0,0x80,20)
  course.call(1818,29)
  frappe.call(1847,18,15,0x88,4,8)
  gestes[2120]=0
  gestes.sort
end

# Approche, contre juste avant la masse, armé, rupture et coup chargé
# à genoux. Même séquence en accès direct et dans la campagne.
def duel(t)
  {10=>8,57=>0,73=>2,80=>0,106=>128,134=>0,182=>128,220=>0,
   270=>128,300=>0,336=>2,342=>0,370=>128,408=>0}.transform_keys{|n|n+t}
end

# Les trois actes sans raccourci. Feu seul après chaque bilan.
def campagne
  gestes={}
  # La fente interrompt la dernière riposte dans les deux premières
  # arènes. Les cinq vagues du port passent désormais en cinq séries.
  # Avancer les départs de douze VBL pour le chargement des partitions.
  [[260,5,nil,nil,2668],[2885,5,4300,4325,5318]].each do |debut,tours,recul,tir,suite|
    tours.times do |n|
      t=debut+n*300
      dernier=n==tours-1
      (dernier ? 15 : 14).times do |i|
        gestes[t+i*15]=0x80
        gestes[t+i*15+4]=0
      end
      unless dernier
        gestes[t+205]=8
        gestes[t+209]=0
        # Le dernier combo retarde la reprise de quelques tops.
        intervalle=(n==3 ? 8 : debut==2885 && n==2 ? 7 : 6)
        gestes[t+205+intervalle]=8
        gestes[t+295]=0
      end
    end
    unless recul
      gestes.merge!(duel(1671))
      gestes[suite]=0x80
      gestes[suite+4]=0
      next
    end
    gestes[recul]=4
    gestes[recul+20]=0
    4.times do |i|
      t=tir+88*i
      gestes.merge!(t=>0x80,t+4=>0x88,t+8=>0x80,t+54=>0)
    end
    gestes[suite]=0x80
    gestes[suite+4]=0
  end
  entrees.each{|t,v|gestes[t+5070]=v if t>300}
  gestes.sort
end

# Comparer les lignes du récit avec le plan de texte de chaque banque.
# Le cadre reste affiché jusqu'à Feu, sans interrompre la musique.
def verifie_recit(rep)
  [2600,5200,7400].zip(%w[out out/port out/mines]).each do |n,dossier|
    image=File.binread(format('%s/acte%05d.ppm',rep,n)).split("\n",4).last
    texte=File.binread("#{dossier}/raid-hud.dat",1280,8448+640).unpack1('B*')
    pixels=40.times.map do |y|
      image.byteslice(((38+28+y)*416+48+48)*3,256*3).bytes.each_slice(3).map{|r,g,b|r>200 ? '1' : '0'}.join
    end.join
    raise "Missing story panel at frame #{n}" unless pixels==texte
  end
end

Dir.mktmpdir('mines-','/tmp') do |w|
  Dir.mkdir("#{w}/c")
  FileUtils.cp(%w[out/RAID.PRG out/PORT.PAK out/MINES.PAK],"#{w}/c")
  disque="#{w}/empty.st"
  File.open(disque,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
  [['st',104,0],['ste',162,500]].each do |m,rom,dt|
    sondes,statut=Open3.capture2('ruby','raid/mesure.rb',w,rom.to_s,m,(250+dt).to_s)
    raise 'Probe calibration failed' unless statut.success?
    sym=File.binread("#{w}/mesure.lst").scan(/^(\w+) +02:([0-9A-F]{8})$/).to_h.transform_values(&:hex)
    base=sondes[/Page=(\h+)/,1].hex-sym.fetch('Page')
    cmd=[File.join(ENV.fetch("NEOST_ROOT"),"build/neost-headless"),File.join(ENV.fetch("NEOST_ROOT"),"roms/tos#{rom}uk.img"),'--machine',m,'--mem','1m',
         '--disk',disque,'--disk-ro','--gemdos',"#{w}/c",'--gemdos-ro','--auto','RAID.PRG',
         '--frames',(2330+dt).to_s,*sondes.split]
    %w[Vague Bilan TirMine GenreTir RoiVie Points].each do |nom|
      cmd+=['--probe',"#{nom}=#{(base+sym.fetch(nom)).to_s(16)}:2"]
    end
    # Entrée depuis le titre sans écriture en mémoire. Le bouclier
    # doit contenir les huit gestes et la victoire n'utilise aucun orbe.
    royal=lambda do |actions,duree|
      partie=cmd.dup
      partie[partie.index('--frames')+1]=(duree+dt).to_s
      %w[GardeFer Coeurs RoiPhase RoiStyle Orbe].each do |nom|
        partie+=['--probe',"#{nom}=#{(base+sym.fetch(nom)).to_s(16)}:2"]
      end
      {250=>129,254=>0}.merge(actions).each{|t,b|partie+=['--joy-at',(t+dt).to_s,'%02x'%b]}
      trace,log,ok=Open3.capture3(*partie)
      raise log unless ok.success? && !log.include?('halted')
      trace.lines.grep(/^probe frame/).filter_map do |ligne|
        next if ligne[/frame=(\d+)/,1].to_i<260+dt
        ligne.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex)
      end
    end
    corps=royal.call(duel(250),780)
    raise 'No melee victory' unless corps.last.values_at('Bilan','Coeurs','RoiVie')==[1,8,0] && corps.all?{|h|h['Orbe']==0}
    raise 'Guard never broke' unless corps.any?{|h|h['RoiPhase']==5 && h['GardeFer']==0}
    garde=royal.call({262=>128,269=>132,280=>128},1220)
    styles=garde.select{|h|h['RoiPhase']==2}.map{|h|h['RoiStyle']}.uniq.sort
    raise "Shield failure #{styles}" unless styles==(0..7).to_a && garde.last['Coeurs']==8
    puts "#{m} king OK: eight attacks, shield, guard break and melee victory"
    if m=='st' && ENV['CAMPAGNE']
      require_relative 'controle_musique'
      parcours=lambda do |actions,fin,rep=nil,styles=nil|
        long=cmd.dup
        long[long.index('--frames')+1]=fin.to_s
        long+=['--shot-from','2600','--shot-every','200',"#{rep}/acte"] if rep
        long+=['--ym-dump',"#{w}/sortie.ym"] if styles
        %w[Coeurs Protection Contre Arrangement SonActif SousPas ReponseMusicale NoteReponse].each do |nom|
          long+=['--probe',"#{nom}=#{(base+sym.fetch(nom)).to_s(16)}:#{nom=='Contre' ? 1 : 2}"]
        end
        actions.each{|t,b|long+=['--joy-at',t.to_s,'%02x'%b]}
        trace,log,statut=Open3.capture3(*long)
        raise log unless statut.success? && !log.include?('halted')
        trames=trace.lines.grep(/^probe frame/).map{|l|l.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex)}
        controle_musique(trames,"#{w}/sortie.ym",styles) if styles
        trames
      end
      # Sans riposte, le premier gobelin déclenche le danger puis la défaite.
      parcours.call([[260,128],[264,0]],1200,nil,[0,2,6])
      difficile=[[210,2],[225,0]]
      facile=difficile+[[235,2],[245,0]]
      # Encaisser deux coups avant d'éliminer le premier gobelin.
      blessure=[[260,128],[264,0]]+14.times.flat_map{|i|[[444+i*15,128],[448+i*15,0]]}
      blessure+=[[649,8],[653,0],[655,8]]
      modes=[['Normal',[],42,6,8,1],['Hard',difficile,30,4,6,0],['Easy',facile,65,9,8,2]]
      modes.each do |nom,choix,repit,parade,vie,soin|
        test=parcours.call(choix+blessure,740)
        raise "#{nom} damage" unless test.any?{|h|h['Vague']==1 && h['Coeurs']==6}
        raise "#{nom} healing" unless test.last.values_at('Vague','Coeurs')==[2,6+soin]
        rep=File.join(w,nom)
        Dir.mkdir(rep)
        trames=parcours.call(choix+campagne,7500,rep,[0,1,3,4,5])
        bilans=trames.select{|h|h['Bilan']==1}.map{|h|h['Points']}.uniq
        raise "#{nom} campaign scores #{bilans}" unless bilans==[10450,19800,27950]
        raise "#{nom} parry" unless trames.map{|h|h['Contre']}.max==parade
        actes=trames.chunk{|h|h['Vague']>0}.select(&:first).map(&:last)
        raise "#{nom} transitions" unless actes.size==3
        actes.each do |acte|
          raise "#{nom} protection" unless acte.map{|h|h['Protection']}.max==repit
          raise "#{nom} boss health" unless acte.find{|h|h['RoiVie']==20}.fetch('Coeurs')==vie
        end
        verifie_recit(rep)
        puts "ST #{nom} campaign, adaptive music and story OK: #{bilans.join(' / ')}"
      end
      # Gagner des points pendant le duel, perdre puis réclamer une revanche.
      approche=campagne.take_while{|t,_|t<1671}
      defaite=[[1681,8],[1728,0],[1777,128],[1805,0],[1809,8],[2460,0],[2490,128],[2495,0]]
      essai=parcours.call(facile+approche+defaite,2520)
      score=essai.find{|h|h['RoiVie']==20}.fetch('Points')
      raise 'Missing defeat' unless essai.any?{|h|h['Bilan']==2 && h['Points']>score}
      raise 'Easy rematch' unless essai.last.values_at('Vague','Bilan','Coeurs','RoiVie','Points')==[6,0,8,20,score]
      puts 'ST Easy boss rematch and score OK'
    end
    entrees.each{|t,b|cmd+=['--joy-at',(t+dt).to_s,'%02x'%b]}
    if m=='st' && ENV['FILM']
      cmd+=['--shot-from','400','--shot-every','1',"#{w}/vue",'--sound-dump',"#{w}/son.wav"]
    end
    trace,log,statut=Open3.capture3(*cmd)
    raise log unless statut.success? && !log.include?('halted')
    partie=trace.lines.map do |ligne|
      next unless ligne.start_with?('probe frame=')
      next if ligne[/frame=(\d+)/,1].to_i<400+dt
      ligne.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex)
    end
    partie.compact!
    raise 'Waves' unless partie.map{|p|p['Vague']}.uniq==(1..6).to_a
    raise 'Bomb return' unless partie.any?{|p|p['TirMine']>0 && p['GenreTir']==0}
    raise 'Guardian' unless partie.any?{|p|p['RoiVie']==20} && partie.last['RoiVie']==0
    raise 'Victory' unless partie.last['Bilan']==1
    score=partie.last['Points']
    partie=partie.take_while{|p|p['Bilan']==0}
    pages=partie.each_cons(2).sum{|a,b|(b['Page']-a['Page'])%8/2}
    ticks=partie.last['HorlogeJeu']-partie.first['HorlogeJeu']
    retard=partie.map{|p|p['SignalVbl']-p['HorlogeJeu']}.max
    printf "%s mines OK, frames=%d ticks=%d fps=%.2f max_lag=%d score=%d\n",m,partie.size-1,ticks,50.0*pages/(partie.size-1),retard,score
    if m=='st' && ENV['FILM']
      system('ffmpeg','-loglevel','error','-y','-framerate','50','-start_number','400','-i',"#{w}/vue%05d.ppm",
             '-ss','7.98','-i',"#{w}/son.wav",'-vf','crop=320:200:48:38,scale=1280:800:flags=neighbor',
             '-c:v','libx264','-preset','veryfast','-crf','15','-pix_fmt','yuv420p','-shortest',ENV.fetch('FILM'),exception:true)
    end
  end
end
