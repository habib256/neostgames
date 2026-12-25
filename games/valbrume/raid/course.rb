# Mesure de la course pendant la campagne, sans les dialogues ni le lecteur A.
require 'open3'
require 'tmpdir'
require 'fileutils'
require_relative 'parcours'
Dir.chdir(File.expand_path('..',__dir__))

# Une pose tenue ou un arrêt sur coup peut donner des pixels identiques
# sur deux pages. Séparer publications, changements visibles et logique.
def cadence_action(trace,decalage)
  debut=270+decalage
  trames=trace.scan(/^probe frame=(\d+) screen=(\h+) Page=0x(\h+) HorlogeJeu=0x(\h+) SignalVbl=0x(\h+).*?PauseRecit=0x(\h+)/)
  duree=manque=serie=pire=visibles=retard=retard_recit=0
  trames.each_cons(2).with_index do |(avant,apres),i|
    n,image,page,tick,vbl,pause=apres
    next if n.to_i<debut
    ecart=(vbl.hex-tick.hex)&0xffff
    if pause.hex>0
      retard_recit=[retard_recit,ecart].max
      serie=0
      next
    end
    # La sonde peut tomber entre ADDQ #2,Page et CLR.W Page au retour
    # de la quatrième page. N'accepter ce 8 que sur une seule VBL entre
    # 6 et 0. Le zéro suivant doit compter comme une page répétée.
    if page.hex==8 && avant[2].hex==6 && avant[0].to_i==n.to_i-1 &&
       trames[i+2]&.values_at(0,2)==[(n.to_i+1).to_s,'0000']
      page=apres[2]='0000'
    end
    raise "Invalid page #{page} at #{n}" unless [0,2,4,6].include?(page.hex)
    duree+=1
    visibles+=1 if image!=avant[1]
    retard=[retard,ecart].max
    if page==avant[2]
      manque+=1
      serie+=1
      pire=[pire,serie].max
    else
      serie=0
    end
  end
  raise 'Incomplete input replay' unless duree>=8400
  cadence=50.0*(duree-manque)/duree
  printf "%d VBL, %d missed, longest run %d, %.2f pages/s, %.2f visible changes/s, lag %d (interludes %d)\n",
         duree,manque,pire,cadence,50.0*visibles/duree,retard,retard_recit
  cadence>=49 && pire<=2 && retard<=2 && retard_recit<=5
end

def essai(w,disque,machine)
  root=ENV.fetch('NEOST_ROOT')
  rom,dt=machine=='st' ? ['104',0] : ['162',500]
  fin=9270
  entrees=traverse_continent(machine).take_while{|t,_|t<=fin}.flat_map{|t,v|['--joy-at',(t+dt).to_s,'%02x'%v]}
  sondes,statut=Open3.capture2('ruby','raid/mesure.rb',w,rom,machine,(250+dt).to_s,'Secteur','Vague','Paysage','PauseRecit','RoiVie')
  raise 'VBL calibration failed' unless statut.success?
  trace,log,statut=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
    '--machine',machine,'--mem','1m','--disk',disque,'--disk-ro','--gemdos',"#{w}/c",
    '--gemdos-ro','--auto','RAID.PRG','--frames',(fin+dt).to_s,*sondes.split,*entrees)
  raise log unless statut.success? && !log.include?('halted')
  images=trace.scan(/^probe frame=(\d+) screen=(\h+)/).to_h
  parcours=trace.scan(/Secteur=0x(\h+) Vague=0x(\h+) Paysage=0x(\h+) PauseRecit=0x(\h+) RoiVie=0x(\h+)/).drop(270+dt)
  vagues=parcours.map{|s,v,p,_|[s.hex,v.hex,p.hex]}.chunk(&:itself).map(&:first)
  attendu=[1,2,0,4].each_with_index.flat_map{|p,i|(1..5).map{|v|[i+1,v,p]}}+[[4,6,4]]
  raise "Unexpected waves #{vagues.inspect}" unless vagues==attendu
  dialogues=parcours.filter_map{|s,_,_,pause|s.hex if pause.hex>0}.uniq
  raise "Unexpected interludes #{dialogues.inspect}" unless dialogues==[2,3,4]
  vie=parcours.map{|ligne|ligne.last.hex}
  raise 'King not defeated' unless vie.max==20 && vie.last==0
  puts "#{machine}: 20 waves, three interludes and king OK"
  cadence_visible(images,dt)
  cadence_action(trace,dt)
end

def cadence_visible(images,dt)
  # Compter les changements effectivement visibles à la sortie du Shifter.
  [['Fields fight',600,100],['Fields sprint',540,45],['Forest fight',2789,90],
   ['Forest sprint',2580,40],['Bridge fight',5382,200],['Bridge sprint',4586,40],
   ['Town fight',7096,110],['Town sprint',7243,45]].each do |nom,t,n|
    t+=dt
    vues=(t-1...t+n).map{|i|images.fetch(i.to_s)}
    cadence=vues.each_cons(2).count{|a,b|a!=b}*50.0/n
    printf "%s (%d..%d): %.1f fps\n",nom,t,t+n-1,cadence
    raise "Slow scene: #{nom}" if cadence<30
  end
end

# Avec le lecteur A, seul l'écran est observé. Décaler les mêmes gestes
# selon le démarrage du TOS et la lecture de VAL.PAK après le prologue.
def sur_disquette(w,machine)
  root=ENV.fetch('NEOST_ROOT')
  rom,feu,dt=machine=='st' ? ['104',3600,4060] : ['162',4100,4900]
  fin=dt+9500
  prefix="#{w}/#{machine}"
  gestes=traverse_continent.take_while{|t,_|t<=9264}.flat_map{|t,v|['--joy-at',(t+dt).to_s,'%02x'%v]}
  trace,log,ok=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos#{rom}uk.img",
    '--machine',machine,'--mem','1m','--disk','out/Continent.st','--disk-ro',
    '--frames',fin.to_s,'--shot-from',fin.to_s,'--shot-every','1',prefix,
    '--probe-every','1','--probe','v=70:4','--joy-at',feu.to_s,'80','--joy-at',(feu+8).to_s,'00',*gestes)
  raise log unless ok.success? && !log.include?('halted')
  # Retrouver le bandeau de victoire dans les plans ST, quelle que soit
  # l'intensité exacte des couleurs à la sortie du Shifter.
  image=File.binread(format('%s%05d.ppm',prefix,fin)).split("\n",4).last
  pixels=16.times.flat_map do |y|
    image.byteslice(((38+y)*416+48+80)*3,480).bytes.each_slice(3).map{|r,g,b|r+g+b>350}
  end
  palette=File.binread('out/route.pal').unpack('n*')
  victoire=File.binread('out/raid-hud.dat',1280,3456).unpack('n*').each_slice(4).flat_map do |plans|
    15.downto(0).map do |bit|
      c=palette[4.times.sum{|p|plans[p][bit]<<p}]
      ((c>>8)+(c>>4&7)+(c&7))*34>350
    end
  end
  raise "#{machine}: missing victory on disk I" unless pixels==victoire
  puts "#{machine}: disk I victory OK"
  cadence_visible(trace.scan(/^probe frame=(\d+) screen=(\h+)/).to_h,dt)
end

Dir.mktmpdir('valbrume-course-') do |w|
  if ENV['DISQUETTE']=='1'
    %w[st ste].each{|machine|sur_disquette(w,machine)}
    next
  end
  disque="#{w}/empty.st"
  File.open(disque,'wb'){|f|f.truncate(720*1024)}
  system('mformat','-i',disque,'-a','-t','80','-h','2','-s','9','::',exception:true)
  Dir.mkdir("#{w}/c")
  FileUtils.cp(%w[RAID.PRG VAL.PAK PORT.PAK MER.PAK MINES.PAK].map{|f|"out/#{f}"},"#{w}/c")
  # Publier les deux mesures même si une machine manque la cible.
  lentes=%w[st ste].reject{|machine|essai(w,disque,machine)}
  raise "Frame pacing regression: #{lentes.join(', ')}" unless lentes.empty?
end
