# Lire les cartouches de démo et le départ du navire sur le Shifter.
# VALBRUME_I=1 limite tous les accès au seul disque de la vallée.
require 'open3'
require_relative 'sonde'
require_relative 'route_i'
require_relative 'controle_attente'
require_relative 'controle_quais'
require 'tmpdir'
Dir.chdir(File.expand_path('..',__dir__))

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
  # Laisser le rideau et le cache de la première page se terminer.
  debut,nombre,duree,mesure=disque=='Continent' ? [4980,11,545,450] : [5116,4,680,600]
  nombre.times do |i|
    t=debut+i*duree
    images=(t..t+mesure).map{|j|frames.fetch(j.to_s)}
    cadence=images.each_cons(2).count{|x,y|x!=y}*50.0/mesure
    puts '%s view %d: %.1f fps'%[disque,i+1,cadence]
    raise "Slow demo view #{i+1}" if cadence<48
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
def controle_bandes(prefix)
  11.times do |i|
    # Rester dans la partie animée de la visite, hors rideau et chargement.
    debut=(4980+545*i+149)/50*50
    pont=i==2 || i>=5
    lignes=pont ? [60,113,145,179,192] : [60,110,150,170,192]
    mesures=(debut..debut+300).step(50).map{|t|rendu(prefix,t)}.each_cons(2).map do |a,b|
      lignes.map do |y|
        # Garder le bord gauche libre de Bram et des deux marins.
        # Les dalles et le parapet sont périodiques. Ne chercher que
        # dans la période parcourue pendant une seconde de marche.
        plage=case y
              when 192 then 40..51
              when 179 then 26..36
              else 0..30
              end
        # Les 48 premiers pixels de la forge peuvent ne contenir que
        # des barreaux espacés de 8 pixels. Départager les ex æquo sur
        # 64 pixels, sans laisser les acteurs masquer la première mesure.
        largeurs=y==179 ? [48,64] : [48]
        scores=plage.map do |d|
          largeurs.map do |largeur|
            (y==179 ? (170..182) : (y-3..y+3)).count do |j|
              pos=960*j
              a.byteslice(pos+3*d,3*largeur)==b.byteslice(pos,3*largeur)
            end
          end
        end
        plage.first+scores.index(scores.max) if scores.count(scores.max)==1
      end
    end
    mesures.each_with_index do |plans,n|
      d=plans.last
      raise "Missing ground in view #{i+1}" unless d
      # Les toits et le parapet avancent de deux pixels à la fois.
      # Énumérer les phases possibles au départ de la capture. Un
      # même décalage initial doit expliquer tous les plans à la fois.
      position=if pont
        ->(x){[0,2*(x/8),x/2,2*(x/3),x]}
      else
        ->(x){[0,0,x/4,x/2,x]}
      end
      ok=d.between?(46,50) && (0...24).any? do |x|
        position.call(x+d).zip(position.call(x)).map{|fin,debut_plan|fin-debut_plan}==plans
      end
      raise "Parallax view #{i+1} at #{debut+n*50}: #{plans}" unless ok
    end
  end
  puts 'Parallax OK: 11 views, 5 layers, 6 intervals per view'
end

def parcours(w)
  a="#{w}/terre"
  b="#{w}/mer"
  {5=>'horde.dat',6=>'horde.blc',8=>'chute.dat',9=>'chute.simple'}.each do |i,nom|
    raise "Harbor block mismatch: #{nom}" unless ControleQuais.bloc_quai(i)==File.binread("out/port/#{nom}")
  end
  # Départ par V. Laisser revenir le pont au tour suivant puis choisir
  # le port. Le voyage complet de Bram est testé par campagne_st.rb.
  lance(a,'Continent',14300,'--joy-at','3600','80','--joy-at','3608','00',
    '--key-hold','10','--scancode-at','4900','2f',
    '--joy-at','12400','80','--joy-at','12412','00',
    '--joy-at','12550','80','--joy-at','12560','00')
  controle_bandes(a)
  visite(a,4950,12050,[1,2,3,4,13,21,22,23,24,25,26])
  # Les deux lignes montent ensemble de 25 pixels par seconde.
  lignes=[11150,11250].map do |t|
    image=rendu(a,t)
    y=(28..152).find do |ligne|
      begin
        legende(image,ligne,'RESERVOIR GODS',48)
        true
      rescue RuntimeError
        false
      end
    end
    raise 'Missing Reservoir Gods credit' unless y
    legende(image,y+16,'FOR GODLIB',48)
    y
  end
  raise 'Frozen credits' unless (lignes.first-lignes.last).between?(49,51)
  legende(rendu(a,12350),2,'FIRE / MAIN MENU')
  puts 'Credits OK: Reservoir Gods, GODLIB, title'
  frises=[7150,7300,7450].map{|t|ControleQuais.demo(rendu(a,t))}
  %w[market yard forge grotto lock beacon].each_with_index do |nom,i|
    t=(4900+(5+i)*545+300)/50*50
    phases=[-100,0,100].map{|d|ControleQuais.quartier(rendu(a,t+d),nom,i)}
    raise "Frozen panorama #{nom}" unless phases.uniq.size==3
  end
  legende(rendu(a,12450),74,'PLAY',48)
  legende(rendu(a,12450),86,'HARBOR')
  check_preview(rendu(a,12950),'quais.dat','attente','Valbrume harbor')
  legende(rendu(a,12950),49,'VALBRUME HARBOR',96,centre:true)
  # Inclure la fin du sillage lorsque le mât et le pavillon ont disparu.
  # La taille comprimée influe sur la durée du chargement. Repérer le
  # bandeau tricolore du bateau avant de comparer les six images entières.
  depart=(13500..13950).step(50).find do |t|
    rendu(a,t).byteslice(3*960,10*960).scan(/.../mn).uniq.size==3
  end
  raise 'Missing harbor scene' unless depart
  fuite=6.times.map{|i|ControleQuais.navire(rendu(a,depart+i*50),true)}
  rade=ControleQuais.rade(rendu(a,depart+350)).first
  raise 'Frozen harbor' unless frises.uniq.size==3 && fuite.each_cons(2).all?{|x,y|x<y}
  puts "Harbor masks OK: water and railings #{frises}, roadstead #{rade}, ship ticks #{fuite}"
  puts 'Valbrume: 11 panoramas, return to bridges, menu, loading art and Eira OK'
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
  titres=[[a,13500],[b,8900],[b,9400]].map{|prefix,n|rendu(prefix,n).byteslice(0,16*960)}
  raise 'Missing ship sequence' unless titres.uniq.size==3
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
  puts 'Eira, illustrated loads, Kraken victory and island port OK'
end

ARGV.empty? ? Dir.mktmpdir('valbrume-voyage-'){|w|parcours(w)} : parcours(ARGV.first)
