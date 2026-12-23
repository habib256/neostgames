# Le bateau de Bram quitte les quais à la lueur de la lune.
require_relative '../../mouvements/poses'
require_relative '../../../../assets/valbrume/lettres'
require 'stringio'

require_relative 'recit'
require_relative '../../mouvements/gobelin'

# Une seule phase sur la disquette. Garder la première et la dernière
# colonne utiles à chaque rang, y compris les 14 pixels de retenue.
# L'en-tête donne le retrait en octets écran et le compteur de DBRA.
def silhouette(coque,limite)
  image=StringIO.new(''.b)
  coque.export(image,true)
  blocs=''.b
  coque.l.each_with_index do |ligne,y|
    x=ligne.index{|c|c>=0}
    unless x
      blocs << "\x00\xff".b
      next
    end
    a=x/16
    b=(ligne.rindex{|c|c>=0}+14)/16
    raise 'Clipped ship' if b>=10
    blocs << [a*8,b-a].pack('CC') << image.string[y*100+10*a,10*(b-a+1)]
  end
  raise "Ship exceeds cache: #{blocs.size}/#{limite}" if blocs.size>limite
  blocs.ljust(limite,"\0")
end

# Deux éclats indépendants de la grande voile. Le groupe de droite
# recueille la retenue. Les huit décalages tiennent dans son ciel vide.
def reflet_bracelet(flux)
  [3,5].each do |r|
    8.times do |phase|
      t=Toile.new(32,16)
      x=5+2*phase;y=8
      t.disque(x,y,r==3 ? 3 : 1,13)
      [-1,1].each do |s|
        t.fil(x,y,x+s*r,y,14)
        t.fil(x,y,x,y+s*(r+2),14)
        [-1,1].each{|d|t.p(x+d*(r-1),y+s*(r-1),13)}
      end
      t.disque(x,y,1,6)
      t.export(flux,true)
    end
  end
end

def depart(scene=:bram)
  t=Toile.new(160,104)
  # Haubans, vergue, grand-voile bombée et foc.
  [[6,81],[121,79],[137,76]].each{|x,y|t.fil(52,12,x,y,0)}
  t.r(49,4,6,79,0);t.r(50,5,4,74,11);t.r(51,5,1,73,13)
  t.disque(52,5,3,10);t.disque(52,4,2,14)
  27.times do |x|
    y=4+(Math.sin(x*0.25)*2).round
    t.r(23+x,y,1,8,11);t.r(23+x,y,1,5,15)
    t.p(23+x,y,13)
  end
  44.times do |j|
    v=18+j
    u=23-(Math.sin(j*Math::PI/44)*8).round
    63.times do |i|
      k=i%13
      c=[3,4,5,5,5,6,6,6,6,6,5,5,4][k]
      c=14 if k==1 && j<38
      t.p(u+i,v+(Math.sin(i*0.05)*3).round,c)
    end
    w=j*37/44
    t.r(87,v,w,1,3)
    t.r(88,v,w-2,1,j%12==0 ? 4 : 5) if w>2
    t.fil(88,v,88+j/7,v,6) if j>3
  end
  t.r(16,14,76,4,10);t.r(17,15,74,1,13)
  6.times{|i|t.r(25+11*i,15,2,5,1)}
  # Emblème de la forge sur la toile.
  t.disque(46,41,16,4);t.disque(46,41,15,12);t.disque(46,41,13,11)
  t.r(44,37,4,15,10);t.r(44,37,2,15,13)
  t.r(36,33,20,9,1);t.r(37,34,18,6,4);t.r(37,34,18,2,6)
  [38,51].each{|x|t.r(x,33,3,8,5);t.r(x,34,2,6,14)}
  # Le voyageur à la proue, le marteau sur l'épaule.
  encres=[0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14]
  if scene==:eira
    # Voiles rouges et tête de gobelin sur fond noir. Les poignets
    # attachés, Eira renvoie le signal du moulin vers le quai.
    t.l.each{|l|l.map!{|c|{6=>15,14=>13,5=>11,4=>10}.fetch(c,c)}}
    t.disque(46,41,14,0)
    t.disque(46,39,9,12);t.disque(46,38,8,13)
    t.r(40,42,13,6,12);t.r(42,47,9,4,13)
    [-1,1].each do |s|
      6.times{|i|t.fil(46+s*7,37+i,46+s*14,33,13-i/3)}
      4.times{|i|t.fil(46+s*2,39+i,46+s*7,36+i,0)}
      t.fil(46+s*3,40,46+s*5,39,15)
      t.p(46+s*4,39,14)
      t.fil(46+s,42,46+s*2,44,0)
      t.fil(46+s*5,46,46+s*5,49,6)
      t.fil(46+s*4,46,46+s*5,49,14)
      t.fil(46+s*2,47,46+s*2,50,0)
    end
    t.r(43,46,7,1,0)
    vert=[0,1,2,3,5,6,10,11,12,13,14,15,7,8,9,14]
    [16,104].each do |dx|
      Gobelin.new.pose(6,4).l.each_with_index do |row,y|
        row.each_with_index{|c,x|t.p(dx+x-22,y+41,vert[c]) if c>=0}
      end
    end
  else
    Forgeron.new.pose(1,4).l.each_with_index do |row,y|
      row.each_with_index{|c,x|t.p(x+76,y+42,encres.fetch(c)) if c>=0}
    end
  end
  if scene==:eira
    # Drakkar des gobelins, d'après la nef de la seconde aventure : coque à
    # clins relevée aux deux bouts, volute de poupe, dragon de proue. La
    # carène plonge sous une ligne d'écume au lieu de poser sur l'eau.
    haut=->(x){81-(18*((x-72).abs/68.0)**5).round}
    bas=->(x){96-(13*((x-72)/68.0)**4).round}
    clins=[14,13,12,11,1,12,11,10,1,11,10,10,1,10,10,1]
    (4..140).each do |x|
      h=haut[x];f=bas[x]
      t.p(x,h-1,0)
      (h..f).each{|y|t.p(x,y,y==f ? 0 : clins.fetch(y-h,10))}
    end
    8.times do |i|
      x=27+i*13;y=haut[x]+6
      t.disque(x,y,4,0);t.disque(x,y,3,12);t.disque(x,y,2,2);t.p(x-1,y-1,14)
    end
    # Poupe en volute.
    [[5,61],[4,56],[5,51],[8,47]].each{|x,y|t.disque(x,y,3,0)}
    [[5,61],[4,56],[5,51],[8,47]].each{|x,y|t.disque(x,y,2,11);t.p(x-1,y,12)}
    t.disque(11,47,4,0);t.disque(11,47,3,13);t.disque(11,47,1,10)
    # Cou et tête du dragon, gueule vers le large.
    cou=[[139,64],[140,60],[140,56]]
    cou.each{|x,y|t.disque(x,y,4,0)}
    cou.each{|x,y|t.disque(x,y,3,15);t.p(x-1,y,13);t.p(x+2,y+1,10)}
    t.disque(140,52,5,0);t.r(140,49,6,7,0)
    t.disque(140,52,4,15);t.r(140,50,5,3,15);t.r(141,54,4,1,13)
    t.p(141,50,14);t.p(142,50,0);t.r(141,53,5,1,0);t.p(144,54,6)
    [[137,48,134,44],[139,47,138,43]].each{|a,b,c,d|t.fil(a,b,c,d,0);t.fil(a+1,b,c+1,d,13)}
    # Ligne de flottaison : crête blanche, eau, puis la mer du décor.
    146.times do |x|
      y=91+(1.6*Math.sin(x*0.33)).round
      next unless x.between?(2,143)
      [6,5,4,9,9].each_with_index{|c,i|t.p(x,y+i,i==0 && x%5==3 ? 5 : c)}
      (y+5..103).each{|v|t.l[v][x]=-1}
    end
    [0,1,144,145].each{|x|(88..103).each{|v|t.l[v][x]=-1}}
    # Vague d'étrave et sillage.
    [[133,89,3],[138,87,2],[127,91,2],[9,90,2],[3,91,1]].each{|x,y,r|t.disque(x,y,r,5);t.disque(x,y-1,r-1,6) if r>1}
  else
    15.times do |j|
      x=6+j
      w=129-j*2
      t.r(x,81+j,w,1,[0,13,12,11,10,1,12,11,11,10,1,11,10,1,0][j])
    end
    8.times do |i|
      x=27+i*13
      t.disque(x,88,4,0);t.disque(x,88,3,12);t.disque(x,88,2,2);t.p(x-1,87,14)
    end
    [10,132].each do |x|
      s=x==10 ? -1 : 1
      6.times{|i|t.fil(x-s*16,82+i,x+s*5,69+i,10+i%4)}
      t.disque(x+s*4,71,5,10);t.disque(x+s*4,71,4,13);t.disque(x+s*4,71,2,11)
    end
    44.times do |i|
      x=(i*37)%136
      t.r(x,96+i%5,[3,6,8][i%3],1,[3,4,5,6][i%4])
    end
  end
  # PhaseCoque décale l'image de 0 à 14 pixels sans reboucler.
  raise 'Clipped ship' if t.l.any?{|row|row.drop(146).any?{|c|c>=0}}
  quai=Toile.new(80,40)
  [10,52,71].each do |x|
    quai.r(x-3,6,7,32,0);quai.r(x-2,6,4,30,11);quai.r(x-1,6,1,30,12)
    quai.r(x-4,5,9,3,10);quai.r(x-4,5,9,1,5)
  end
  [13,12,11,10,1,11,10,0].each_with_index{|c,y|quai.r(0,15+y,79,1,c)}
  quai.r(28,0,3,16,10);quai.disque(29,6,6,1);quai.disque(29,6,4,12)
  quai.r(27,3,5,7,14);quai.r(28,4,2,4,6)
  titre=Toile.new(320,16,0)
  gauche,droite=case scene
  when :eira then ['EIRA!','THREE TAPS FROM THE GOBLIN SHIP']
  when :mer then ['ON THE OPEN SEA','A GENTLE BREEZE']
  else ['VALBRUME HARBOR','HOLD ON, EIRA. I AM COMING!']
  end
  texte(titre.l,8,4,gauche,1,14)
  texte(titre.l,312-droite.size*6,4,droite,1,5)
  if scene==:eira
    loin=Toile.new(160,104)
    73.times{|y|112.times{|x|loin.p(x,y+31,t.l[y*104/73][x*160/112])}}
    Eira.sur_le_pont(loin)
    t=loin
    quai=Toile.new(80,56)
    Forgeron.new.pose(1,0).l.each_with_index do |row,y|
      row.each_with_index{|c,x|quai.p(x+6,y+3,encres.fetch(c)) if c>=0}
    end
    [13,12,11,10,1,11,10,0].each_with_index{|c,y|quai.r(0,47+y,79,1,c)}
    [5,71].each{|x|quai.r(x,36,5,20,10);quai.r(x,35,5,2,12)}
  end
  return yield(t) if block_given?
  flux=StringIO.new(''.b)
  if scene==:mer
    t.export(flux,true)
  else
    flux.write(silhouette(t,scene==:eira ? 4608 : 7744))
    reflet_bracelet(flux) if scene==:eira
    # Le voilier laisse 16 rangs de 320 pixels pour le cache de la rade.
    raise 'Ship slot overflow' if flux.size+(scene==:bram ? 2560 : 0)>10400
    flux.write("\0"*(10400-flux.size))
  end
  quai.export(flux,true)
  titre.export(flux)
  raise 'Unexpected ship size' unless flux.size==(scene==:eira ? 15760 : 14960)
  flux.string
end
