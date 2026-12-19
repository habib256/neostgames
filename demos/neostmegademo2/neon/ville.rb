# Peinture en indices ST. Les cylindres font 512 pixels de tour.
class Toile
  attr_reader :pixels
  def initialize(h, fond=0)
    @pixels=Array.new(h){Array.new(512,fond)}
  end
  def p(x,y,c)
    @pixels[y][x&511]=c if y.between?(0,@pixels.size-1)
  end
  def rect(x,y,w,h,c)
    h.times{|j| w.times{|i| p(x+i,y+j,c)}}
  end
  def fil(x,y,u,v,c)
    n=[(x-u).abs,(y-v).abs,1].max
    (0..n).each{|i| p(x+(u-x)*i/n,y+(v-y)*i/n,c)}
  end
  def texte(x,y,s,c,z=1)
    lettres={'N'=>'999DBB99','E'=>'F88E888F','O'=>'69999996','I'=>'E444444E',
             'X'=>'99966999','T'=>'F2222222','S'=>'7886E11E','2'=>'6991248F',
             '4'=>'99AF2222','7'=>'F1122444','R'=>'E99EA999','A'=>'699F9999'}
    s.each_char.with_index do |l,k|
      lettres.fetch(l).chars.each_with_index do |r,j|
        4.times{|i|rect(x+(k*5+i)*z,y+j*z,z,z,c) if r.hex[3-i]==1}
      end
    end
  end
  # Le masque occupe un mot avant les quatre plans de chaque groupe.
  def export(f,masque=false)
    @pixels.each do |ligne|
      ligne.each_slice(16) do |bloc|
        plans=4.times.map{|b| bloc.reduce(0){|m,c| m*2+(c<0 ? 0 : c[b])}}
        plans.unshift(bloc.reduce(0){|m,c| m*2+(c<0 ? 1 : 0)}) if masque
        f.write(plans.pack('n*'))
      end
    end
  end
end

srand(2149)
ville=Toile.new(200)
ville.instance_eval do
  # Brume en bandes tramées et lune découpée par les nuages.
  [0,1,2,3,4,5].each_with_index do |c,i|
    y=[0,12,25,40,52,64][i]
    rect(0,y,512,102-y,c)
    next if i==0
    4.times{|j| 256.times{|x|p(2*x+j%2,y+j,c-1) if j<2 || x.even?}}
  end
  130.times{p(rand(512),16+rand(35),[3,6,12].sample)}
  [223,477].each_with_index do |x,k|
    r=k.zero? ? 32 : 18
    (-r..r).each do |j|
      l=Math.sqrt(r*r-j*j).floor
      rect(x-l,38+j,2*l+1,1,j<0 ? 15 : j<10 ? 13 : 11) unless j>3 && j%5==0
    end
  end
  64.times do
    x=rand(512);y=rand(12..60)
    rect(x,y,rand(10..58),1,@pixels[y][0])
  end
  # Pointes lointaines et tours du quartier haut.
  [4,2,1].each_with_index do |c,k|
    x=0
    while x<512
      w=rand(7..16)+k*4
      h=rand(18..49)+k*6
      h=9 if k==1 && x%97<16
      rect(x,h,w,86-h,c)
      rect(x+2,h-3,w/2,4,c)
      rect(x,h,1,84-h,3)
      if rand(3)==0
        rect(x+4,h-11,1,9,c);p(x+4,h-12,9)
      end
      (h+2...83).step(3) do |y|
        (x+2...x+w-1).step(3){|u|rect(u,y,2,1,[3,6,7,10].sample) if rand(5)==0}
      end
      if k==2
        rect(x+w-4,h,4,84-h,0)
        rect(x+1,h,w-5,1,6)
        rect(x+3,h+4,1,rand(5..18),[7,9,12].sample)
      end
      x+=w+rand(1..5)
    end
  end
  # Deux pylônes étagés, balises et antennes de la rocade supérieure.
  [62,351].each_with_index do |x,i|
    y=12+i*7
    rect(x-1,y-11,2,68,1)
    p(x,y-12,9)
    rect(x-4,y,9,55,0)
    rect(x-3,y,2,52,6)
    rect(x+2,y,1,52,4)
    3.times do |j|
      w=7+j*3;v=y+5+j*11
      rect(x-w,v,w*2+1,7,0)
      rect(x-w,v,w*2+1,1,12)
      rect(x-w+1,v+2,w*2-1,2,j==1 ? 9 : 7)
      (-w+2..w-1).step(4){|k|rect(x+k,v+2,1,2,2)}
      rect(x-w+2,v+5,w*2-3,1,3)
    end
    rect(x-8,y+39,17,30,0)
    3.times{|j|rect(x-6+j*4,y+41,2,18,j==1 ? 9 : 3)}
  end
  rect(0,81,512,5,1)
  # Les arcades et terrasses relient les deux vitesses de la ville.
  rect(0,86,512,86,1)
  32.times do |i|
    x=i*16
    rect(x,87,14,83,2)
    9.times{|j|rect(x+1,90+j*8,12,3,[3,0,6,4].sample)}
  end
  8.times do |i|
    x=i*64;y=rand(87..99)
    rect(x,y,60,172-y,0)
    rect(x+1,y+1,54,170-y,2)
    rect(x+2,y+2,46,168-y,1)
    rect(x+1,y,55,1,6)
    rect(x+5,y-4,17,4,0)
    rect(x+6,y-3,15,1,3)
    9.times do |j|
      6.times do |k|
        c=rand(3)==0 ? [6,7,9,10,13].sample : 2
        rect(x+4+k*7,y+5+j*8,5,5,c)
        rect(x+4+k*7,y+6+j*8,5,1,0)
      end
    end
    [3,6,12,3,1,0,2].each_with_index{|c,j|rect(x+50+j,y+3,1,168-y,c)}
    5.times{|j|rect(x+49,y+7+14*j,9,2,0)}
    c=i.even? ? 9 : 7
    # Les enseignes alternent typographie, chevrons et logo du métro.
    if [0,3,4,7].include?(i)
      mot={0=>'NEON',3=>'ION',4=>'NEOST',7=>'NITE'}[i]
      rect(x+4,y+3,43,15,0);rect(x+5,y+4,41,13,i.even? ? 4 : 6)
      rect(x+6,y+5,39,11,0)
      texte(x+26-5*mot.size/2,y+7,mot,c)
    elsif i==1
      3.times do |j|
        u=x+8+j*13
        rect(u-1,y+1,13,16,0)
        6.times{|k|rect(u+k,y+3+k,5,1,7);rect(u+k,y+13-k,5,1,7)}
      end
    elsif i==2 || i==6
      rect(x+10,y-2,30,22,0)
      rect(x+11,y-1,28,20,4)
      rect(x+12,y,26,18,1)
      texte(x+16,y+1,i==2 ? '24' : 'II',9,2)
    else
      3.times do |j|
        rect(x+4+15*j,y-1,12,21,0)
        rect(x+6+15*j,y+1,8,17,6)
        rect(x+7+15*j,y+2,6,9,7)
      end
    end
    rect(x+2,115,3,42,c)
    rect(x+3,117,1,37,15)
    64.times do |j|
      p(x+j,116+(j-32)**2/160,0)
      p(x+j,112+(j-32)**2/130,0)
    end
  end
  # Rail aérien, tablier métallique puis quai détrempé.
  [0,6,2,0,1,0].each_with_index{|c,i|rect(0,121+i,512,1,c)}
  32.times{|i|rect(i*16,123,3,2,3);p(i*16+1,123,12)}
  rect(0,163,512,9,0)
  64.times{|i|rect(i*8,164,6,1,6);rect(i*8,168,4,2,i%8==0 ? 13 : 3)}
  16.times do |i|
    x=i*32
    rect(x,191,32,9,0);rect(x,191,30,1,6);rect(x,193,29,2,2)
    rect(x+4,196,18,1,i%4==0 ? 9 : 3)
  end
end
rame=Toile.new(32,-1)
rame.instance_eval do
  # Les essieux roulent dans la poutre. La cabine pend sous les bogies.
  3.times do |i|
    x=24+i*87
    [12,65].each do |j|
      rect(x+j,0,9,6,0);rect(x+j+2,1,4,4,3)
    end
    rect(x,5,85,23,0)
    rect(x+1,6,83,19,3)
    rect(x+2,6,81,1,15);rect(x+1,7,83,2,12)
    rect(x+1,10,83,9,1)
    rect(x+1,19,83,2,9);rect(x+1,21,83,1,11)
    rect(x+3,24,79,1,6);rect(x+9,27,64,3,0)
    rect(x+12,27,56,1,2)
    rect(x+4,30,76,1,7)
    6.times do |j|
      u=x+3+j*13
      rect(u,11,11,6,6);rect(u,11,11,1,7)
      rect(u+1,12,8,4,14)
      fil(u+1,16,u+6,11,12)
      if rand(3)>0
        rect(u+5,13,2,2,1);rect(u+4,15,4,2,1)
      end
    end
    [16,55].each do |j|
      rect(x+j,9,12,16,2)
      [1,6].each{|u|rect(x+j+u,10,4,13,3);rect(x+j+u,11,4,6,0)}
    end
    rect(x+85,10,2,12,2) if i<2
  end
  18.times do |j|
    x=285+j;y=5+j/2
    rect(x,y,1,23-j/2,0)
    rect(x,y+1,1,2,12);rect(x,y+4,1,15-y,6) if y<15
    rect(x,20,1,2,9);rect(x,23,1,2,3)
  end
  rect(297,18,7,2,15);rect(303,18,13,1,7)
  rect(22,18,5,3,9)
end

# Le ciel met quatre boucles musicales à faire un tour. Le dernier rang
# se fond dans le bleu nuit des toits, sans frontière horizontale.
ciel=Toile.new(16)
ciel.instance_eval do
  hasard=Random.new(68000)
  14.times do
    x=hasard.rand(512);y=hasard.rand(2..12)
    9.times do
      rect(x+hasard.rand(-16..16),y+hasard.rand(-2..2),hasard.rand(8..48),1,1)
    end
    rect(x+10,y,hasard.rand(8..32),1,2)
  end
  103.times{p(hasard.rand(512),hasard.rand(15),[2,3,6,12][hasard.rand(4)])}
  [[34,10],[191,5],[301,8],[453,4]].each do |x,y|
    rect(x-2,y,5,1,6);rect(x,y-2,1,5,12);p(x,y,15)
  end
  # Feux de navigation d’un cargo orbital.
  [103,371].each do |x|
    rect(x,7,23,2,3);rect(x+4,5,12,2,2);rect(x+1,8,19,1,1)
    rect(x+5,6,8,1,6);rect(x-5,7,5,1,7);p(x+22,7,9)
    3.times{|j|p(x+6+4*j,9,13)}
  end
end
ville.pixels[0,86]=ciel.pixels+ville.pixels.take(70)

File.open('out/neon.bin','wb') do |f|
  # Fond sombre du tunnel entre deux rames, éclairé par des tubes filants.
  rame.pixels.each_with_index do |ligne,y|
    ligne.map!{|c| c<0 ? ([2,6,0,1,1,0,2,1,0,0,1,1,1,1,1,1][y%16]) : c}
  end
  ville.pixels[127,32]=rame.pixels
  ville.pixels.slice!(172,19)
  ville.export(f)
  raise 'Invalid panorama size' unless f.pos==256*181
end
# Les trois rideaux sont effacés par le dessin de leur propre bande.
# Préparer les adresses et les deux masques d'une traînée oblique.
File.open('out/pluie.bin','wb') do |f|
  [[38,48,48],[86,41,20],[127,73,64]].each do |haut,h,n|
    graines=Array.new(n){[rand(320),rand(128)]}
    32.times do |phase|
      graines.each_with_index do |(x,y),j|
        # Un ou deux passages par cycle, selon la profondeur.
        v=(y+phase*(j.even? ? 4 : 8))%128
        u=(x-v/8)%320
        ligne=haut+(h-6)*v/128
        masque=0x8000>>(u%16)
        f.write([ligne*160+u/16*8,masque,masque==0x8000 ? masque : masque*2].pack('n3'))
      end
    end
  end
end
# Les silhouettes proches ont un masque indépendant du panorama.
# Un groupe de marge absorbe le décalage, même au bord de l’écran.
class Toile
  def silhouette(f,largeur)
    8.times do |phase|
      @pixels.each do |ligne|
        ligne.rotate(-2*phase).take(largeur+16).each_slice(16) do |bloc|
          plans=4.times.map{|b| bloc.reduce(0){|m,c| m*2+(c<0 ? 0 : c[b])}}
          f.write([bloc.reduce(0){|m,c| m*2+(c<0 ? 1 : 0)},*plans].pack('n*'))
        end
      end
    end
  end
end

File.open('out/plans.bin','wb') do |f|
  2.times do |i|
    tour=Toile.new(48,-1)
    tour.instance_eval do
      x=i==0 ? 4 : 15
      rect(x+7,2,1,16,0);p(x+7,1,9)
      rect(x+4,10,9,38,1)
      rect(x+5,9,7,1,6)
      rect(x,16,17,32,0);rect(x+1,17,13,31,1)
      rect(x+2,18,1,28,6)
      if i==0
        rect(18,30,14,18,0);rect(21,27,6,3,1)
        4.times{|k|rect(20,32+4*k,9,1,3)}
        6.times{|k|rect(x+5,19+4*k,7,2,k==1 ? 9 : 3)}
      else
        rect(0,23,17,25,0)
        rect(1,24,12,22,2)
        3.times{|k|rect(2+k*4,25,2,19,k==1 ? 7 : 0)}
        rect(20,19,6,27,0)
        4.times{|k|rect(21,21+6*k,4,3,k==2 ? 10 : 4)}
      end
      rect(0,46,32,2,0)
    end
    tour.pixels.shift(18) if i==1
    tour.silhouette(f,32)
  end
  poteau=Toile.new(76,-1)
  poteau.instance_eval do
    rect(2,0,14,5,0);rect(3,1,12,1,6)
    rect(5,5,7,71,0);rect(6,5,1,70,3)
    rect(2,8,13,24,0);rect(3,9,11,22,4)
    rect(4,10,9,20,1);rect(6,12,5,16,9);rect(7,12,2,16,11)
    rect(3,36,11,3,0);rect(4,36,8,1,3)
    rect(1,62,15,14,0);rect(2,63,12,1,6)
    3.times{|k|fil(3+k*4,70,6+k*4,66,10)}
  end
  poteau.pixels.slice!(35,12)
  poteau.silhouette(f,16)
  raise 'Invalid overlay size' unless f.pos==(48+30)*30*8+64*20*8
end

# Coupé ambre et taxi fuchsia. Les patins de sustentation détachent
# la caisse du fond. Les phares sont dessinés dans le masque du véhicule.
File.open('out/volantes.bin','wb') do |f|
  2.times do |k|
    auto=Toile.new(12,-1)
    auto.instance_eval do
      c=k==0 ? 10 : 9
      clair=k==0 ? 13 : 11
      # Pavillon décentré, pare-brise en pente et aileron arrière.
      rect(9,1,8,1,0);rect(10,1,6,1,clair)
      3.times do |j|
        rect(8-j,2+j,11+3*j,1,0)
        rect(9-j,2+j,3+j,1,6)
        rect(13,2+j,4+2*j,1,j==0 ? 12 : 6)
        p(15+2*j,2+j,7)
      end
      rect(2,2,5,1,clair);rect(3,3,2,2,0)
      rect(2,4,6,1,c)
      rect(2,5,26,4,0)
      rect(3,5,20,1,clair);rect(23,5,3,1,c)
      rect(3,6,24,2,c)
      rect(7,7,17,1,k==0 ? 10 : 4)
      rect(12,6,2,1,0);rect(18,6,1,2,0)
      rect(4,8,22,2,0);rect(11,8,8,1,3)
      rect(2,6,3,1,9);rect(0,7,4,1,11)
      rect(25,6,3,1,15);rect(28,6,4,1,7)
      rect(25,8,4,1,3)
      [6,20].each do |x|
        rect(x-1,8,6,2,1);rect(x,8,4,1,3)
        rect(x-1,10,6,1,6);rect(x,10,4,1,7)
        rect(x+1,11,2,1,12)
      end
      if k==1
        rect(13,0,4,1,13)
        @pixels.each{|l|l[0,32]=l.take(32).reverse}
      end
    end
    auto.silhouette(f,32)
  end
end

# Silhouettes vues de dos. Les intervalles sont inclusifs. Les jambes
# séparées et le bord festonné du parapluie restent lisibles à contre-jour.
File.open('out/passants.bin','wb') do |f|
  2.times do |k|
    passant=Toile.new(52)
    passant.instance_eval do
      if k==0
        rect(15,0,1,24,1)
        [4,8,11,13,14,15,16].each_with_index{|l,y|rect(16-l,2+y,2*l,1,1)}
        [0,8,16,24].each{|x|rect(x,9,2,1,1);rect(x+6,9,2,1,1)}
        rect(12,11,5,6,1);rect(11,12,7,3,1)
        rect(13,16,3,4,1)
        rect(10,18,9,3,1);rect(9,20,11,4,1)
        rect(8,22,2,9,1);rect(9,30,2,3,1)
        rect(19,22,4,4,1);rect(21,17,2,7,1)
        fil(15,9,21,19,1)
        rect(11,24,7,5,1)
        10.times{|y|rect(11-y/3,29+y,7+2*(y/3),1,1)}
        rect(11,39,3,12,1);rect(16,39,3,12,1)
        rect(10,50,4,2,1);rect(16,50,5,2,1)
      else
        # Casquette, col relevé, mains dans les poches et sac en bandoulière.
        rect(13,3,6,8,1);rect(12,4,8,5,1);rect(17,6,6,1,1)
        rect(14,11,4,4,1);rect(11,12,10,3,1)
        rect(8,15,16,3,1);rect(7,17,18,8,1)
        rect(8,24,16,4,1);rect(10,28,12,6,1)
        rect(7,27,6,9,1);rect(6,29,1,5,1)
        rect(11,33,5,9,1);rect(17,33,5,9,1)
        rect(11,42,4,9,1);rect(18,42,4,9,1)
        rect(10,50,5,2,1);rect(18,50,6,2,1)
      end
    end
    # Étirer les jambes et le buste pour détacher les têtes sur les
    # fenêtres du train tout en gardant les pieds sur le quai.
    reprises=k==0 ? [4,12,16,19,23,26,29,32,35,39,43,47] : [5,8,11,15,20,23,25,30,33,39,43,47]
    reprises.reverse_each{|y|passant.pixels.insert(y,passant.pixels[y])}
    raise 'Invalid silhouette height' unless passant.pixels.size==64
    4.times do |phase|
      passant.pixels.each do |ligne|
        ligne.rotate(-4*phase).take(48).each_slice(16) do |bloc|
          masque=bloc.reduce(0){|m,c|m*2+1-c}
          f.write([masque,masque].pack('n2'))
        end
      end
    end
  end
end

# Circulation aérienne. Même format de masque que les voitures, avec
# une quatrième colonne pour la coque de l’aérostat.
File.open('out/volantes.bin','ab') do |f|
  aile=Toile.new(12,-1)
  aile.instance_eval do
    # Deux ailerons décalés et verrière noyée dans le fuselage.
    9.times do |i|
      rect(28-i*2,2+i,4,1,4);p(31-i*2,2+i,11)
      rect(16+i,1+i,4,1,9);p(16+i,1+i,15)
    end
    fil(1,7,26,4,0);fil(2,8,30,5,9);fil(1,7,28,5,11)
    rect(7,6,16,3,0);rect(9,5,11,1,7);rect(12,4,6,1,14)
    fil(10,8,27,6,9);fil(13,9,24,7,4)
    rect(24,7,8,1,7);rect(23,7,4,1,15);rect(0,7,4,1,15)
  end
  aile.silhouette(f,32)

  dirigeable=Toile.new(16,-1)
  dirigeable.instance_eval do
    # Dérives, fuseau nervuré, nacelle suspendue et trois hublots.
    6.times{|j|rect(1+j,j,4,1,10);rect(1+j,11-j,4,1,10)}
    [8,13,16,18,19,20,20,19,17,14,10].each_with_index do |r,y|
      rect(25-r,y,2*r+1,1,0)
      rect(26-r,y,2*r-1,1,[3,12,14,15,12,6,2,9,4,1,0][y])
      [15,25,35].each{|x|p(x+(x-25)*(y-5)**2/96,y,3) if y.between?(2,8)}
    end
    rect(0,5,7,2,6);rect(1,5,3,1,9);rect(43,5,4,1,15)
    [20,32].each{|x|rect(x,10,1,3,3)}
    rect(18,12,17,4,0);rect(19,12,15,1,10)
    [20,25,30].each{|x|rect(x,13,3,2,13)}
  end
  dirigeable.silhouette(f,48)
  raise 'Invalid aircraft atlas' unless f.pos==3*2880+5120
end

# Les courbes sont échantillonnées toutes les deux trames. La petite
# table de positions évite les calculs de trajectoire pendant le balayage.
vols=Array.new(768){[]}
vol=lambda do |modele,debut,duree,&courbe|
  w,h=modele==3 ? [48,16] : [32,12]
  (0...duree).step(2) do |t|
    x,y=courbe.call(t.to_f/duree)
    x=2*(x/2.0).round
    y=y.round
    bande=modele==3 ? (16...38) : (38...86)
    raise 'Flight outside skyline' unless bande.cover?(y) && bande.cover?(y+h-1) && x.between?(-w,320)
    vols[(debut+t)/2]<<[x,y*160,modele*2880,w/16+1,h]
  end
end
tau=2*Math::PI
vol.call(2,16,152){|u| [320-352*u,40+29*Math.sin(Math::PI*u)**2]}
vol.call(0,192,352){|u| [-32+352*u,66-12*Math.sin(Math::PI*u)]}
vol.call(1,768,176){|u| [320-352*u,42+6*Math.sin(Math::PI*u)]}
vol.call(0,816,176){|u| [-32+352*u,71-5*Math.sin(Math::PI*u)]}
vol.call(3,1040,416){|u| [-48+368*u,18+2*Math.sin(tau*u)]}
File.open('out/trafic.bin','wb') do |f|
  vols.each do |paire|
    raise 'Air traffic overload' if paire.size>2
    2.times{|i| f.write((paire[i] || [0,0,0,0,0]).pack('n3C2'))}
  end
end
