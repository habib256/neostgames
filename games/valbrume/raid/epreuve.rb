# Parcours des Mines au joystick 1, de l'écran titre à la chute du Gardien.
# Après raid/build.sh, lancer ruby raid/epreuve.rb depuis le dossier de la démo.
require 'tmpdir'
require 'fileutils'
require 'open3'
Dir.chdir(File.expand_path('..',__dir__))

def entrees
  gestes={260=>0x84,266=>0}
  frappe=lambda do |t,n,pas,bouton,duree=4,repos=0|
    n.times do |i|
      gestes[t+i*pas]=bouton
      gestes[t+i*pas+duree]=repos
    end
  end
  marche=lambda{|t,duree,dir=8|frappe.call(t,1,0,dir,duree)}
  frappe.call(422,3,35,0x82)
  marche.call(530,95)
  frappe.call(650,1,0,0x81)
  frappe.call(694,2,31,0x82)
  marche.call(785,54)
  frappe.call(840,1,0,0x80,15)
  marche.call(893,91,4)
  frappe.call(985,4,31,0x82)
  marche.call(1120,89)
  frappe.call(1214,11,15,0x80)
  frappe.call(1390,6,17,0x80)
  marche.call(1530,60)
  frappe.call(1596,2,36,0x81)
  frappe.call(1744,1,0,0x80,20)
  marche.call(1818,29)
  frappe.call(1847,14,15,0x88,4,8)
  gestes[2060]=0
  gestes.sort
end

# Les trois actes sans raccourci. Feu seul après chaque bilan.
def campagne
  gestes={}
  [[260,5,1730,1755,2680],[2885,6,4641,4666,5330]].each do |debut,tours,recul,tir,suite|
    tours.times do |n|
      t=debut+n*300
      dernier=n==tours-1
      (dernier ? 15 : 14).times do |i|
        gestes[t+i*15]=0x80
        gestes[t+i*15+4]=0
      end
      unless dernier
        gestes[t+205]=8
        gestes[t+295]=0
      end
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
         '--frames',(2200+dt).to_s,*sondes.split]
    %w[Vague Bilan TirMine GenreTir RoiVie Points].each do |nom|
      cmd+=['--probe',"#{nom}=#{(base+sym.fetch(nom)).to_s(16)}:2"]
    end
    if m=='st' && ENV['CAMPAGNE']
      long=cmd.dup
      long[long.index('--frames')+1]='7370'
      campagne.each{|t,b|long+=['--joy-at',t.to_s,'%02x'%b]}
      trace,log,statut=Open3.capture3(*long)
      raise log unless statut.success? && !log.include?('halted')
      bilans=trace.lines.grep(/Bilan=0x0001 /).map{|l|l[/Points=0x(\h+)/,1].hex}.uniq
      raise "Campaign scores #{bilans}" unless bilans==[9450,18200,26350]
      puts "ST campaign OK: #{bilans.join(' / ')}"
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
