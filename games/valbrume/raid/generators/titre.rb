require_relative '../../../../assets/valbrume/nain'
require_relative '../../../../assets/valbrume/lettres'

# Silhouettes des lettres taillées. Chaque contour intérieur évide le précédent.
formes={
  'V'=>[[0,0,14,0,11,4,16,24,22,4,19,0,31,0,28,5,17,37,14,40,3,5]],
  'A'=>[[0,36,3,31,12,2,16,-2,27,32,31,36,17,36,20,32,18,26,10,26,8,32,11,36],
        [11,21,14,10,17,21]],
  'L'=>[[0,0,15,0,11,4,11,31,18,31,24,24,23,36,0,36,3,32,3,4]],
  'B'=>[[0,0,21,0,26,5,26,13,22,17,27,21,27,31,22,36,0,36,3,32,3,4],
        [11,5,16,5,19,8,19,12,16,15,11,15],
        [11,20,17,20,19,22,19,29,17,31,11,31]],
  'R'=>[[0,0,22,0,27,5,27,16,21,22,26,32,31,38,21,36,14,22,11,22,11,32,14,36,0,36,3,32,3,4],
        [11,5,17,5,19,7,19,14,16,17,11,17]],
  'U'=>[[0,0,14,0,11,4,11,28,15,32,20,28,20,4,17,0,30,0,27,4,27,29,23,33,15,38,6,33,3,29,3,4]],
  'M'=>[[0,0,11,0,18,16,25,0,36,0,33,4,33,32,36,36,23,36,26,32,26,12,18,30,10,12,10,32,13,36,0,36,3,32,3,4]],
  'E'=>[[0,0,25,0,26,10,21,5,11,5,11,15,17,15,21,12,21,23,17,20,11,20,11,31,21,31,27,25,25,36,0,36,3,32,3,4]]
}

def taille(t,coords,x,y,c)
  sommets=coords.each_slice(2).to_a
  bords=(sommets+[sommets.first]).each_cons(2).to_a
  (-3..40).each do |j|
    coupe=bords.filter_map do |(u,v),(a,b)|
      u+(j-v)*(a-u).fdiv(b-v) if j>=[v,b].min && j<[v,b].max
    end.sort
    coupe.each_slice(2){|g,d|t.r(x+g.round,y+j,d.round-g.round,1,c)}
  end
end

t=Toile.new(320,64,0)
alea=Random.new(592)
64.times do |y|
  320.times do |x|
    b=((y-30).abs*2+(x-160).abs/7)
    t.p(x,y,b<47 ? (alea.rand(6)==0 ? 2 : 1) : b<57 && (x+y).even? ? 1 : 0)
  end
end
130.times do
  x=alea.rand(320);y=alea.rand(2..61)
  t.p(x,y,[10,11,2,3,12].sample(random:alea))
end

# Plumes forgées, volutes de bronze et losanges de feu.
def duo(t,x,y,c)
  t.p(x,y,c);t.p(319-x,y,c)
end
5.times do |j|
  origine=2+j*4
  y=5+7*j
  (origine..56).each do |x|
    haut=y+((x-origine)*0.46).floor
    h=[x-origine+1,8].min
    h.times{|i|duo(t,x,haut+i,[6,5,4,3,2,1,11,0][i])}
  end
end
98.times{|x|duo(t,x,54,10)}
[0,1,2].each do |j|
  (21+j*12..95-j*3).each{|x|duo(t,x,52+2*j,[12,13,11][j])}
end
[[33,31,8],[88,54,5],[74,54,3]].each do |x,y,r|
  (-r..r).each do |j|
    a=r-j.abs
    (-a..a).each do |i|
      k=i.abs+j.abs
      duo(t,x+i,y+j,k==r ? 0 : k==r-1 ? (i+j<=0 ? 14 : 11) : k==r-2 ? 10 : i+j<0 ? 13 : 15)
    end
  end
  if r==8
    # Rune du marteau incrustée sur chaque garde.
    (-2..2).each{|i|duo(t,x+i,y-2,10);duo(t,x+i,y-1,11)}
    (-1..3).each{|j|duo(t,x,y+j,10)}
    (-1..1).each{|i|duo(t,x+i,y-3,14)}
  else
    duo(t,x-1,y-1,6)
  end
end

# Biseau éclairé à gauche. Un reflet horizontal sépare ciel et sol.
masque=Toile.new(320,64,0)
'VALBRUME'.chars.zip([40,65,96,123,152,181,212,249]).each do |lettre,x|
  formes[lettre].each_with_index{|contour,i|taille(masque,contour,x,8,i.zero? ? 1 : 0)}
end
def points(m)
  m.l.each_with_index{|l,y|l.each_with_index{|v,x|yield(x,y) if v==1}}
end
[[1,4,0],[1,3,10],[1,2,11],[0,1,0]].each do |dx,dy,c|
  points(masque){|x,y|t.r(x+dx-1,y+dy-1,3,3,c)}
end
points(masque) do |x,y|
  voisins=[[-1,0],[0,-1],[1,0],[0,1]].map do |dx,dy|
    (1..3).find{|i|masque.l[y+i*dy][x+i*dx]==0} || 4
  end
  g,h,d,b=voisins
  ornement=y>=26
  ton=if h==1 || g==1
    ornement ? 14 : 6
  elsif d==1 || b==1
    ornement ? 10 : 1
  elsif h==2 || g==2
    ornement ? 13 : 4
  elsif d==2 || b==2
    ornement ? 11 : 2
  else
    [6,6,5,5,5,5,5,5,5,5,4,4,4,4,3,3,2,1,
     15,14,13,13,13,12,12,12,12,11,11,11,12,12,13,13,14,14,14,14,14,14][y-8] || 14
  end
  ton=6 if ((x+y*2)%47).between?(0,2) && y<23 && d>2 && b>2
  t.p(x,y,ton)
end

[[50,8],[106,38],[171,8],[259,28]].each do |x,y|
  (-4..4).each do |i|
    c=i.abs<2 ? 6 : i.abs==2 ? 14 : 5
    t.p(x+i,y,c);t.p(x,y+i,c)
  end
end
[['titre','THE GOBLIN RAID'],['titre2','II   THE ISLES']].each do |nom,titre|
  next if nom=='titre2' && ENV['VALBRUME_I']=='1'
  image=Toile.new(320,64)
  t.l.each_with_index{|l,y|image.l[y]=l.dup}
  # 5 pixels par lettre, 3 de chasse et 1 pour l'ombre à droite.
  # Les deux filets s'arrêtent en 97 et 222, hors du cartouche.
  largeur=(titre.size-1)*8+6
  raise 'Subtitle overlaps ornaments' unless largeur<=118
  image.r(98,50,124,10,0)
  titre.chars.each_with_index do |c,i|
    x=(320-largeur)/2+i*8
    texte(image.l,x+1,52,c,1,10)
    texte(image.l,x,51,c,1,[6,14,14,13,13,13,12])
  end
  File.open("out/#{nom}.dat",'wb'){|f|image.export(f)}
  raise 'Invalid title size' unless File.size("out/#{nom}.dat")==10240
  # Seuls les huit groupes du cartouche sont réécrits pendant la lecture.
  if nom=='titre'
    plans=File.binread('out/titre.dat')
    File.binwrite('out/cartouche.dat',(49..60).map{|y|plans.byteslice(160*y+48,64)}.join)
  end
end
