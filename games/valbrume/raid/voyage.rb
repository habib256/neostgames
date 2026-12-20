# Lire les cartouches de démo et le départ du navire sur le Shifter.
# VALBRUME_I=1 limite tous les accès au seul disque de la vallée.
require 'open3'
require_relative 'sonde'
require_relative 'parcours'
require_relative 'controle_attente'
require_relative 'controle_quais'
require 'tmpdir'
Dir.chdir(File.expand_path('..',__dir__))

def rendu(prefix,t)
  data=File.binread(format('%s%05d.ppm',prefix,t)).split("\n",4).last
  200.times.map{|y|data.byteslice(((38+y)*416+48)*3,320*3)}.join
end

def lance(prefix,disque,fin,*entrees)
  root=ENV.fetch('NEOST_ROOT')
  copie="#{prefix}.st"
  FileUtils.cp("out/#{disque}.st",copie)
  if disque=='Continent'
    profil="#{prefix}.sav"
    File.binwrite(profil,SondeValbrume.profil(5))
    system('mcopy','-i',copie,profil,'::VALBRM1.SAV',exception:true)
  end
  trace,log,status=Open3.capture3("#{root}/build/neost-headless","#{root}/roms/tos104uk.img",
    '--machine','st','--mem','1m','--disk',copie,'--disk-ro',
    '--probe-every','1','--probe','v=70:4','--frames',fin.to_s,'--shot-from','3000','--shot-every','50',prefix,*entrees)
  raise log unless status.success? && !log.include?('halted')
  frames=trace.scan(/^probe frame=(\d+) screen=(\h+)/).to_h
  # Écarter les rideaux et mesurer douze secondes de défilement par vue.
  debut,nombre=disque=='Continent' ? [4380,7] : [5116,4]
  nombre.times do |i|
    t=debut+i*680
    # 601 images couvrent exactement 600 intervalles PAL.
    images=(t-1...t+600).map{|j|frames.fetch(j.to_s)}
    cadence=images.each_cons(2).count{|a,b|a!=b}/12.0
    puts '%s view %d: %.1f fps'%[disque,i+1,cadence]
    raise "Slow demo view #{i+1}" if cadence<48
  end
  if disque=='Continent'
    # Quatre secondes au départ de Bram. Inclure la grande voile et
    # sa découpe à droite, avant que le navire ne sorte de l'écran.
    images=(11930..12130).map{|t|frames.fetch(t.to_s)}
    cadence=images.each_cons(2).count{|a,b|a!=b}/4.0
    puts 'Departure: %.1f fps'%cadence
    raise 'Slow departure' if cadence<30
  end
end

def visite(prefix,debut,fin,sequence)
  noms=File.binread('out/voyage.dat').scan(/.{160}/m).map{|l|l.unpack1('B*')}
  vus=(debut..fin).step(50).filter_map do |t|
    image=rendu(prefix,t)
    trame=16.times.map{|y|image.byteslice(y*960,240)}.join
    pixels=trame.scan(/.../mn).map{|rgb|rgb==trame.byteslice(0,3) ? '0' : '1'}.join
    n=noms.index(pixels)
    n+1 if n
  end.chunk(&:itself).map(&:first)
  raise "Wrong demo sequence #{vus}" unless vus.take(sequence.size)==sequence
  puts "Demo OK: #{sequence.join(' ')}"
end

# Chercher le meilleur raccord sur chaque plan en laissant passer les acteurs.
def parallaxe(prefix)
  avant,apres=[4500,4600].map{|t|rendu(prefix,t)}
  positions=[60,110,148,170,190].map do |y|
    # Le chemin a une période de 64 pixels. Retenir la période parcourue.
    (y==190 ? (48..106) : (0..100)).max_by do |d|
      190.times.count do |x|
        i=(y*320+x)*3
        avant.byteslice(i+3*d,3)==apres.byteslice(i,3)
      end
    end
  end
  # Le rideau immobilise la caméra jusqu'à la dernière copie. Mesurer
  # la distance sur le chemin, puis vérifier les rapports des autres plans.
  d=positions.last
  raise "Unexpected travel #{d}" unless d.between?(55,100)
  raise "Unexpected parallax #{positions}" unless positions.first(2)==[0,0] && positions.drop(2).zip([4,2,1]).all?{|a,b|(a-d/b).abs<=1}
  puts "Parallax OK: #{positions.join(' ')}"
end

def parcours(w)
  a="#{w}/terre"
  b="#{w}/mer"
  # Départ manuel sur le continent, automatique sur les îles.
  # Couper la scène d'Eira avec Feu à un top connu. Les gestes du quai
  # restent calés sur le combat si la taille du programme comprimé change.
  quai=campagne.select{|t,b|t.between?(3800,5200)}.flat_map do |t,b|
    ['--joy-at',(t+6593).to_s,'%02x'%b]
  end
  lance(a,'Continent',12900,'--joy-at','3600','80','--joy-at','3608','00',
    '--key-hold','10','--scancode-at','4300','20',
    '--joy-at','9200','80','--joy-at','9210','00',
    '--joy-at','9340','80','--joy-at','9348','00',
    '--joy-at','10350','80','--joy-at','10358','00',*quai,
    # La dernière frappe reste appuyée jusqu'au générique.
    '--joy-at','12600','00','--joy-at','12720','80','--joy-at','12728','00')
  parallaxe(a)
  visite(a,4350,9150,[1,2,17,3,4,18,13])
  frises=[8500,8750,9000].map{|t|ControleQuais.demo(rendu(a,t))}
  # Contrôler aussi les images où le mât et le pavillon ont déjà disparu
  # à droite. Il reste alors quelques pixels de coque et de sillage.
  fuite=[10300,10350].map{|t|ControleQuais.navire(rendu(a,t),true)}
  depart=(11900..12150).step(50).map{|t|ControleQuais.navire(rendu(a,t),false)}
  rade=ControleQuais.rade(rendu(a,10450)).first
  raise 'Frozen harbor' unless frises.uniq.size==3 && [fuite,depart].all?{|v|v.each_cons(2).all?{|x,y|x<y}}
  puts "Harbor masks OK: water and railings #{frises}, roadstead #{rade}, ship ticks #{fuite} #{depart}"
  check_preview(rendu(a,9500),'quais.dat','attente','Valbrume harbor')
  legende(rendu(a,9500),49,'VALBRUME HARBOR',96,centre:true)
  legende(rendu(a,12550),0,'VALBRUME I    THE END')
  legende(rendu(a,12550),185,'FIRE OR ESC FOR MENU')
  # La première ligne est sélectionnée. À x=48 commence le fond
  # bleuté du curseur, différent du fond extérieur au menu.
  legende(rendu(a,12850),68,'START GAME',48)
  legende(rendu(a,12850),81,'5  HARBOR',48)
  raise 'Missing ship sequence' if rendu(a,10300).byteslice(0,16*960)==rendu(a,12000).byteslice(0,16*960)
  puts 'Valbrume I: harbor load, Eira, departure, ending and return to menu OK'
  return if ENV['VALBRUME_I']=='1'
  # Vaincre le Kraken avec la seule disquette II. Le marin des quais
  # n'y existe pas. Exercer sa chute jusqu'au premier combat de l'île.
  t=9150
  duel={8300=>128,8310=>0,t=>8,t+4=>0,t+6=>8}
  26.times do |i|
    f=t+29+i*15
    duel.merge!(f=>0x88,f+4=>8)
  end
  duel.merge!(t+422=>0,t+476=>128,t+480=>0,t+576=>128,t+580=>0)
  lance(b,'Iles',10900,*duel.flat_map{|n,v|['--joy-at',n.to_s,'%02x'%v]})
  check_picture(rendu(b,3100).scan(/.../mn),RaidPack.verifie(File.binread('out/attente2.dat')),'Isles opening')
  check_preview(rendu(b,8500),'au-large.dat','attente2','open sea')
  legende(rendu(b,8500),49,'THE OPEN SEA',96)
  check_preview(rendu(b,9950),'ile.vue','attente2','island port')
  legende(rendu(b,9950),49,'ISLAND PORT',96)
  raise 'Unstable island loading image' unless rendu(b,9950)==rendu(b,10200)
  raise 'Frozen after Kraken' if rendu(b,10700)==rendu(b,10800)
  # Écarter les plaques de score à y=16..31.
  check_picture(rendu(b,10800).byteslice(36*960,44*960).scan(/.../mn),
    File.binread('out/ile.vue',44*160,20*160),'island skyline')
  # Le titre doit encore être visible à 5000, puis céder la place à la démo.
  raise "Demo timing" if rendu(b,5000).byteslice(0,16*960)==rendu(b,5150).byteslice(0,16*960)
  visite(b,5200,8250,[6,7,8,9])
  legende(rendu(b,8900),176,'GOBLINS TOOK EIRA TO THE ISLES')
  titres=[[a,10300],[a,12000],[b,8900],[b,9400]].map{|prefix,n|rendu(prefix,n).byteslice(0,16*960)}
  raise 'Missing ship sequence' unless titres.uniq.size==4
  # Le cartouche du boss occupe 64 × 16 pixels à x=160.
  # Comparer les quatre plans sans dépendre de la palette vidéo.
  motifs=File.binread('out/port/raid-hud.dat',512,7936).unpack('n*')
  couleurs={}
  16.times do |y|
    64.times do |x|
      plans=motifs.slice(y*16+(x/16)*4,4)
      indice=plans.map{|motif|motif[15-x%16]}
      rgb=titres.last.byteslice(y*960+(160+x)*3,3)
      couleurs[indice] ||= rgb
      raise 'Missing Kraken HUD' unless couleurs[indice]==rgb
    end
  end
  raise 'Blank Kraken HUD' unless couleurs.values.uniq.size>2
  puts 'Eira, departure, ending, illustrated loads, Kraken victory and island port OK'
end

def legende(image,y,texte,x=0,centre:false)
  police=File.binread('out/runes.fnt')
  8.times do |rang|
    ligne=image.byteslice((y+2+rang)*960+x*3,(320-2*x)*3)
    fond=image.byteslice(y*960+x*3,3)
    pixels=ligne.scan(/.../mn).map{|rgb|rgb==fond ? '0' : '1'}.join
    attendu=texte.bytes.map{|c|police.byteslice((c-32)*8+rang,1).unpack1('B*')}.join
    if centre
      raise "Off-center caption: #{texte}" unless pixels==attendu.center(pixels.size,'0')
    else
      raise "Missing caption: #{texte}" unless pixels.include?(attendu)
    end
  end
end

ARGV.empty? ? Dir.mktmpdir('valbrume-voyage-'){|w|parcours(w)} : parcours(ARGV.first)
