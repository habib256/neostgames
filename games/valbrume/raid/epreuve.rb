# Parcours des Mines au joystick 1, de l'écran titre à la chute du Gardien.
# Après raid/build.sh, lancer ruby raid/epreuve.rb depuis le dossier de la démo.
require 'tmpdir'
require 'fileutils'
require 'open3'
Dir.chdir(File.expand_path('..',__dir__))

require_relative 'parcours'

# Comparer les lignes du récit avec le plan de texte de chaque banque.
# Le cadre reste affiché jusqu'à Feu, sans interrompre la musique.
def verifie_recit(rep)
  [3200,6800,9600].zip(%w[out out/port out/mines]).each do |n,dossier|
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
  FileUtils.cp(%w[out/RAID.PRG out/PORT.PAK out/MER.PAK out/MINES.PAK],"#{w}/c")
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
         '--frames',(7200+dt).to_s,*sondes.split]
    %w[Vague Bilan TirMine GenreTir RoiVie Points Paysage Traversee FilmMer Secteur PauseRecit].each do |nom|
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
    corps=royal.call(duel(m=='ste' ? 249 : 250),780)
    raise 'No melee victory' unless corps.last.values_at('Bilan','Coeurs','RoiVie')==[1,8,0] && corps.all?{|h|h['Orbe']==0}
    raise 'Guard never broke' unless corps.any?{|h|h['RoiPhase']==5 && h['GardeFer']==0}
    # Se placer aussi à portée de la botte, puis ajuster la hauteur
    # pendant les armés du roi, sans jamais relâcher Feu.
    garde=royal.call({260=>8,282=>0,284=>128,290=>132,297=>129,
                      390=>130,480=>129,575=>128,665=>130,
                      755=>128,850=>129,1190=>130},1220)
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
        trames=parcours.call(choix+campagne,9800,rep,[0,1,3,4,5])
        films=trames.select{|h|h['Traversee'].between?(270,319)}.map{|h|h['FilmMer']}.uniq
        raise "Missing voyage #{films}" unless films==[1,2,3]
        bilans=trames.select{|h|h['Bilan']==1}.map{|h|h['Points']}.uniq
        raise "#{nom} campaign scores #{bilans}" unless bilans==[10550,19900,28050]
        raise "#{nom} parry" unless trames.map{|h|h['Contre']}.max==parade
        actes=trames.chunk{|h|h['Vague']>0}.select(&:first).map(&:last)
        raise "#{nom} transitions" unless actes.size==4
        sequence=actes.map{|a|a.select{|t|t['Vague'].between?(1,5)}.map{|t|t['Paysage']}.chunk(&:itself).map(&:first)}
        raise "Unexpected scenery #{sequence}" unless sequence==[[1,2,0,4],[0],[0,5],[6,7,8,0]]
        raise 'Kraken at the quay' if actes[1].any?{|h|h['RoiVie']>0}
        raise 'No Kraken at sea' unless actes[2].any?{|h|h['RoiVie']==20}
        actes.each_with_index do |acte,i|
          raise "#{nom} protection" unless acte.map{|h|h['Protection']}.max==repit
          next if i==1
          raise "#{nom} boss health" unless acte.find{|h|h['RoiVie']==20}.fetch('Coeurs')==vie
        end
        verifie_recit(rep)
        puts "ST #{nom} campaign, adaptive music and story OK: #{bilans.join(' / ')}"
      end
      # Gagner des points pendant le duel, perdre puis réclamer une revanche.
      approche=campagne.take_while{|t,_|t<2271}
      defaite=[[1681,8],[1728,0],[1777,128],[1805,0],[1809,8],[2460,0],[2490,128],[2495,0]].map{|t,b|[t+600,b]}
      essai=parcours.call(facile+approche+defaite,3120)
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
      ligne.scan(/(\w+)=0x(\h+)/).to_h.transform_values(&:hex).merge('Image'=>ligne[/screen=(\h+)/,1])
    end
    # La nouvelle banque insulaire peut encore être en cours de lecture.
    partie=partie.compact.drop_while{|p|p['Vague'].zero?}
    vagues=partie.map{|p|p.values_at('Secteur','Vague','Paysage')}.chunk(&:itself).map(&:first)
    attendu=[6,7,8,0].each_with_index.flat_map{|decor,i|(1..5).map{|v|[i+1,v,decor]}}+[[4,6,0]]
    raise "Island waves #{vagues.inspect}" unless vagues==attendu
    dialogues=partie.filter_map{|p|p['Secteur'] if p['PauseRecit']>0}.uniq
    raise "Island interludes #{dialogues.inspect}" unless dialogues==[2,3,4]
    bombes=partie.filter_map{|p|p['Secteur'] if p['TirMine']>0 && p['GenreTir']==0}.uniq
    raise "Bomb returns #{bombes.inspect}" unless bombes==[1,2,3,4]
    raise 'Guardian' unless partie.any?{|p|p['RoiVie']==20} && partie.last['RoiVie']==0
    raise 'Victory' unless partie.last['Bilan']==1
    score=partie.last['Points']
    partie=partie.take_while{|p|p['Bilan']==0}
    action=partie.each_cons(2).reject{|_,b|b['PauseRecit']>0}
    pages=action.count{|a,b|a['Page']!=b['Page']}
    images=action.count{|a,b|a['Image']!=b['Image']}
    retard=action.map{|_,p|(p['SignalVbl']-p['HorlogeJeu'])&0xffff}.max
    cadence=50.0*pages/action.size
    visibles=50.0*images/action.size
    printf "%s mines OK, 20 waves, 4 bomb returns, %d VBL, %d missed, %.2f pages/s, %.2f visible changes/s, max_lag=%d score=%d\n",
           m,action.size,action.size-pages,cadence,visibles,retard,score
    raise 'Island frame pacing regression' if cadence<48 || visibles<42 || retard>2
    if m=='st' && ENV['FILM']
      system('ffmpeg','-loglevel','error','-y','-framerate','50','-start_number','400','-i',"#{w}/vue%05d.ppm",
             '-ss','7.98','-i',"#{w}/son.wav",'-vf','crop=320:200:48:38,scale=1280:800:flags=neighbor',
             '-c:v','libx264','-preset','veryfast','-crf','15','-pix_fmt','yuv420p','-shortest',ENV.fetch('FILM'),exception:true)
    end
  end
end
