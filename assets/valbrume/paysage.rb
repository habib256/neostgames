# Valbrume. Encres 0–6 pour l’ardoise et l’étain, 7–9 pour les sapins,
# 10–14 pour le bois et l’or, 15 pour les fanions et les braises.
PALETTE=%w[001 112 223 335 546 665 777 012 133 354 211 422 642 753 775 712]
srand(704)
require_relative '../../sdk/tools/toile'
class Toile
  def colle(t,x,y)
    t.l.each_with_index{|ligne,j|ligne.each_with_index{|c,i|p(x+i,y+j,c) if c>=0}}
  end
  def foret(x,y,taille,ombre,lumiere)
    r(x,y-taille,1,taille+1,ombre)
    (2..taille).each do |j|
      a=(j*(j%5+5)/36.0).round
      t=y-taille+j
      r(x-a,t,2*a+1,1,ombre)
      r(x+1,t,a,1,lumiere) if j%5>1
      p(x+a+1,t,lumiere) if rand(4)==0
    end
  end
  def mur(x,y,a,b,jour=4,base=3,nuit=2)
    r(x,y,a,b,nuit)
    (0...b).step(4) do |j|
      (0...a).each do |i|
        t=(i+4*(j/4%2))%8
        next if t==7
        c=i<a/4 ? nuit : i<a*3/4 ? base : jour
        p(x+i,y+j,t==0 ? nuit : c)
        [1,2].each{|u|p(x+i,y+j+u,c) if j+u<b}
        p(x+i,y+j,jour) if rand(10)==0
      end
    end
  end
  def fenetre(x,y,a,b)
    r(x-1,y,a+2,b+1,0);r(x,y-1,a,1,0)
    r(x,y,a,b,12);r(x,y,a,b/2,14)
    r(x-1,y+b+1,a+2,1,4)
    r(x+a/2,y,1,b,10) if a>2
  end
  def fanion(x,y)
    r(x,y,1,10,0);p(x,y,14)
    [11,9,7,5].each_with_index{|a,j|r(x+1,y+1+j,a,1,j==0 ? 13 : 15)}
    fil(x+4,y+2,x+7,y+3,11)
  end
  def tour(x,y,a,bas,toit)
    b=bas-y
    r(x,y,a,b,0)
    mur(x+1,y+1,a-2,b-1)
    r(x+1,y+1,2,b-1,1);r(x+a-2,y+1,1,b-1,5)
    (y+8..bas-8).step(11){|j|fenetre(x+a/2-1,j,2,4)}
    [0,2,4,5].each_with_index{|c,j|r(x-1,y+3-j,a+2,1,c)}
    (x..x+a-2).step(4){|i|r(i,y+2,2,3,1)}
    if toit>0
      (0...toit).each do |j|
        u=(a/2+2)*(j+1)/toit
        v=y-toit+j;cx=x+a/2
        r(cx-u,v,2*u+1,1,0)
        r(cx-u+1,v,2*u-1,1,j%4==3 ? 1 : 2)
        r(cx,v,u,1,j%4==3 ? 2 : 3)
        p(cx+u-1,v,j%4==3 ? 3 : 5)
      end
      r(x+a/2,y-toit-2,1,3,13)
    else
      (x...x+a).step(5){|i|r(i,y-4,3,4,2);r(i,y-4,3,1,5);r(i+2,y-3,1,3,4)}
    end
  end
end

ciel=Toile.new(320,52,2)
ciel.instance_eval do
  [[0,2],[9,3],[21,4],[33,11],[37,12],[44,13]].each do |y,c|
    r(0,y,320,52-y,c)
    next if y==0
    4.times do |j|
      (0...320).each{|x|p(x,y+j,l[y-1][x]) if (x+y+j)%2==0 && (j<2 || x%4<2)}
    end
  end
  86.times{p(rand(320),rand(22),[4,5,6].sample)}
  [30,164,293].each{|x|y=rand(4..15);r(x-1,y,3,1,5);r(x,y-1,1,3,5);p(x,y,6)}
  disque(238,30,22,12);disque(238,30,21,13);disque(238,30,19,14)
  disque(238,30,17,6)
  22.times do
    x=rand(320);y=rand(22..51)
    r(x,y,rand(6..48),1,y<34 ? 4 : 13)
  end
end

monts=Toile.new(512,28,13)
monts.instance_eval do
  [4,3].each_with_index do |c,k|
    pics=Array.new(16){rand(0..10)+k*10}
    512.times do |x|
      i=x/32;t=x%32
      y= t<16 ? pics[i]+t*2/3 : pics[(i+1)%16]+(32-t)*2/3
      y+=rand(-1..1)+(3*Math.sin(x*0.093)+2*Math.sin(x*0.31)).round
      y=[y,0].max
      r(x,y,1,28-y,c)
      if t<16
        r(x,y,1,rand(2..7),k==0 ? 14 : 4)
      else
        r(x,y,1,rand(2..9),c-1)
      end
    end
  end
  140.times{foret(rand(w),27,rand(2..10),2,3)}
end
bois=Toile.new(512,20,2)
bois.instance_eval do
  146.times{foret(rand(w),19,rand(4..19),7,8)}
  60.times{foret(rand(w),19,rand(4..11),0,7)}
end

fort=Toile.new(112,92)
fort.instance_eval do
  # Éperon rocheux, courtines et donjon en retrait.
  # À-pics entaillés, strates à l’ombre et faces éclairées à droite.
  112.times do |x|
    haut=53+(x-56).abs/3+rand(-2..2)
    (haut...92).each do |y|
      u=x+(y-55)/5+rand(2)
      v=(u+3*Math.sin(u*0.23)).floor%13
      c=[0,0,1,1,1,2,2,2,3,3,4,2,0][v]
      c=[c-1,0].max if (x+y/3)%31<7 || y>86
      p(x,y,c)
    end
    r(x,haut,1,rand(1..4),8)
  end
  tour(27,30,11,62,18)
  tour(77,29,11,61,17)
  tour(45,21,23,58,0)
  fanion(56,7)
  r(47,30,19,1,2)
  [49,55,61].each{|x|fenetre(x,31,3,6)}
  tour(39,24,9,58,16);tour(65,24,9,58,16)
  mur(19,47,75,14)
  (19..91).step(5){|x|r(x,44,3,4,3);r(x,44,3,1,5);r(x+2,45,1,3,4)}
  tour(12,40,13,64,0);tour(87,39,13,64,0)
  tour(34,44,13,63,18);tour(66,44,13,63,18)
  mur(47,43,19,20)
  disque(56,54,6,5);r(50,54,13,10,5)
  disque(56,54,5,1);r(51,54,11,10,1)
  r(53,54,7,10,0);r(54,58,5,5,12);r(55,59,3,4,14)
  [48,64].each{|x|r(x,47,2,8,15);p(x,47,13)}
  28.times do |j|
    x=51-(j/2)+((j-10).abs-10)
    r(x-1,64+j,12+j/2,1,0)
    r(x,64+j,10+j/2,1,j.even? ? 3 : 1)
    p(x+9+j/2,64+j,5)
  end
  27.times{|i|foret(i*4+3,91,rand(5..14),0,7)}
  [8,17,28,84,95,103].each{|x|foret(x,91,rand(12..23),0,7)}
end

nuage=Toile.new(64,12)
nuage.instance_eval do
  18.times do
    x=rand(8..53);y=rand(4..8)
    disque(x,y,rand(2..5),3)
  end
  r(1,9,62,1,3);r(9,10,46,1,4);r(29,11,22,1,13)
  5.times{|i|r(8+i*9,8,rand(4..12),1,2)}
end
vol=3.times.map do |phase|
  t=Toile.new(32,12)
  [[4,4],[15,8],[26,3]].each_with_index do |(x,y),i|
    a=[-3,0,2][(phase+i)%3]
    [-1,1].each do |sens|
      t.fil(x,y,x+sens*2,y+a,0)
      t.fil(x+sens*2,y+a,x+sens*4,y+a+1,0)
    end
    t.r(x-1,y,3,1,0)
  end
  t
end
ruine=Toile.new(64,54)
ruine.instance_eval do
  64.times do |x|
    y=28+(x-30).abs*2/3+rand(-2..2)
    r(x,y,1,54-y,[1,2,2,7].sample)
    r(x,y,1,rand(1..5),8)
  end
  tour(13,11,17,40,0)
  r(11,4,8,7,-1);r(18,6,6,4,-1)
  mur(30,18,18,22)
  disque(37,27,5,-1);r(32,27,11,10,-1)
  mur(44,12,6,27)
  [15,25,30,44,47].each do |x|
    y=x<30 ? 11 : x<44 ? 18 : 12
    rand(6..15).times{|i|r(x+rand(-1..1),y+i,2,1,i%3==0 ? 9 : 8)}
  end
  [7,11,27,46,54,57].each{|x|foret(x,53,rand(10..24),0,7)}
end
bourg=Toile.new(256,40)
bourg.instance_eval do
  # Laisser le ciel et les pentes traverser tout l’espace entre les toits.
  # Les talus montent en diagonale derrière les maisons et recouvrent
  # progressivement la base du rocher. Les trouées gardent leur masque.
  w.times do |x|
    y=14+(4*Math.sin(x*2*Math::PI/83)).round+rand(-2..1)
    r(x,y,1,40-y,7)
    r(x,y,1,rand(1..4),8)
    p(x,y,9) if rand(4)==0
  end
  42.times{foret(rand(w),37,rand(7..23),0,8)}
  [85,92,115,132,215,221,242,249].each{|x|foret(x,26,rand(15..24),0,7)}
  [3,4].each{|i|foret(32*i+10,29,rand(22..28),0,8)}
  8.times do |i|
    next if i==3 || i==7
    x=32*i+rand(0..4);y=[16,23,17,0,21,14,19][i]
    if i%5==2
      tour(x+5,16,19,40,14)
      next
    end
    # Façades à colombages et lucarnes éclairées.
    r(x-1,y,31,40-y,0);r(x,y,27,40-y,[5,4,12,3,5][i%5])
    r(x+20,y,8,40-y,11)
    r(x+3,y-11,4,10,10);r(x+3,y-11,4,1,4)
    [0,10,19,26].each{|j|r(x+j,y,2,40-y,10)}
    [y+8,y+18].each{|v|r(x,v,28,2,10)}
    fil(x+2,y+7,x+8,y,11);fil(x+12,y,x+18,y+7,11)
    fil(x+20,y+16,x+25,y+10,10)
    [4,14].each{|k|fenetre(x+k,y+2,3,4);fenetre(x+k,y+12,3,5)}
    fenetre(x+22,y+3,2,4)
    if i.odd?
      r(x+2,y+2,17,6,11)
      fil(x+2,y+7,x+10,y+2,13);fil(x+10,y+2,x+18,y+7,13)
      fenetre(x+9,y+3,3,4)
    end
    a,b,c,d=[[10,11,12,13],[0,2,3,5],[1,7,8,9],[10,12,13,14]][i%4]
    12.times do |j|
      v=y-12+j;u=x+10-j
      r(u-1,v,2*j+10,1,a)
      r(u,v,2*j+7,1,j%3==2 ? a : b)
      r(x+11,v,j+6,1,j%3==2 ? b : c)
      (0..j).step(4){|k|p(x+11+k,v,b)}
      p(x+16+j,v,d)
    end
    r(x-3,y,34,2,0);r(x-2,y,31,1,10)
    unless i%3==1
      r(x+8,y-7,5,6,0);fenetre(x+9,y-6,3,3)
    end
    if i%4==1
      r(x+24,y+3,1,11,10);r(x+24,y+3,7,1,10)
      r(x+26,y+4,4,7,15);r(x+26,y+8,4,1,13)
    end
  end
  r(0,38,512,2,1)
end
pont=Toile.new(128,28,2)
pont.instance_eval do
  # Intrados sombre, claveaux biseautés et contreforts en saillie.
  2.times do |i|
    x=64*i
    64.times do |j|
      u=j-32
      v=28-Math.sqrt([0,24**2-u*u].max).round
      (v...28).each do |y|
        c=y<12 ? 4 : y<18 ? 3 : y<22 ? 2 : 7
        c=1 if y<v+3 || u< -19
        p(x+j,y,c)
      end
      (1..5).each{|k|p(x+j,v-k,[0,0,3,4,3,1][k]) if u.abs<25}
      p(x+j,v-2,5) if u>0 && u<24
    end
    13.times do |k|
      a=Math::PI*k/12
      fil(x+32+(24*Math.cos(a)).round,28-(24*Math.sin(a)).round,
          x+32+(29*Math.cos(a)).round,28-(29*Math.sin(a)).round,1)
    end
    mur(x-7,1,15,27,3,2,1)
    mur(x-5,6,11,22,4,2,0)
    [0,1,3,5].each_with_index{|c,k|r(x-7,7-k,15,1,c)}
    [0,1,3,4].each_with_index{|c,k|r(x-8,27-k,17,1,c)}
    if i==0
      [0,12,10,13,11].each_with_index{|c,k|disque(x,13,5-k,c)}
      p(x+1,12,14)
    else
      10.times do
        u=x+rand(-6..5)
        rand(5..18).times{|y|p(u,y,[7,8,8,9].sample)}
      end
    end
  end
  [5,3,1].each_with_index{|c,j|r(0,j,w,1,c)}
  8.times{|i|p(16*i,0,2)}
end
rive=Toile.new(512,13,7)
rive.instance_eval do
  512.times{|x|r(x,0,1,rand(1..5),1)}
  110.times do
    x=rand(w);y=rand(6..14)
    disque(x,y,rand(3..6),0)
    disque(x,y,rand(2..4),8)
    3.times{r(x+rand(-2..2),y-rand(1..4),2,1,9)}
    p(x,y,13) if rand(4)==0
  end
end
pierre=Toile.new(512,17,0)
pierre.instance_eval do
  [5,4,2,1,0,3,2,2,2,2,2,2,1,0,1,2,1].each_with_index{|c,y|r(0,y,512,1,c)}
  16.times do |i|
    x=i*32
    fil(x,0,x-2,3,0);fil(x+1,0,x-1,3,2)
    r(x+14,5,1,8,0);r(x+15,5,1,7,4)
    8.times{|j|p(x+rand(32),rand(6..11),[1,3].sample)}
    next unless i.even?
    # Cabochon et agrafes de bronze.
    [0,12,10,13,11].each_with_index{|c,j|disque(x,8,7-j,c)}
    disque(x,8,2,i%4==0 ? 7 : 11);p(x+1,7,14)
  end
end
vasque=Toile.new(16,30)
vasque.instance_eval do
  r(4,17,8,26,0)
  [2,3,5,2,1,12].each_with_index{|c,x|r(5+x,19,1,21,c)}
  [19,23,35,39].each{|y|r(2,y,12,4,0);r(3,y+1,10,2,11);r(4,y+1,5,1,13)}
  7.times{|i|r(i,12+i,16-2*i,1,0);r(i+1,12+i,12-2*i,1,i.even? ? 11 : 10)}
  r(0,12,16,1,13)
  [8,7,7,6,5,5,6,6,7,6,5,5].each_with_index do |x,y|
    a=[1,2,2,4,5,6,7,8,8,8,7,6][y]
    r(x,y,a,1,15);r(x+1,y,a-2,1,13);r(7,y,3,1,14) if y>7
  end
  r(0,27,16,3,0);r(1,27,14,1,4)
end
nef=Toile.new(32,18)
nef.instance_eval do
  r(15,0,1,15,10);r(15,0,8,1,15)
  11.times{|j|r(14-j,2+j,j+1,1,j%4==0 ? 13 : 5);r(17,4+j,1+j,1,11) if j<9}
  5.times{|j|r(j,13+j,32-2*j,1,[13,10,11,10,0][j])}
  5.times{|j|p(6+5*j,15,14)}
end

if ARGV.first=='--route'
  require_relative 'decors'
  route(ciel,monts,bois,fort,nuage,bourg,pont,rive,pierre,vasque)
  exit
end

# Les vingt lignes des toits conservent leur masque sur le fond mobile.
File.open('out/toits.bin','wb') do |f|
  16.times do |phase|
    t=Toile.new(560,20)
    20.times{|y|t.l[y]=(bourg.l[y].rotate(phase)*3).take(560)}
    t.export(f,true)
  end
end
File.open('out/arches.bin','wb') do |f|
  16.times do |phase|
    t=Toile.new(128,28)
    28.times{|y|t.l[y]=pont.l[y].rotate(phase)}
    t.export(f)
  end
end
bas=Toile.new(512,20)
20.times{|y|bas.l[y]=bourg.l[y+20]*2}
File.open('out/valbrume.dat','wb') do |f|
  ciel.export(f)
  [monts,bois,bas,rive,pierre].each{|t|t.export(f)}
end
File.open('out/valbrume.i','w') do |asm|
  asm.puts "Palette dc.w "+PALETTE.map{|m|'$'+m}.join(',')
  {Fort:fort,Ruines:ruine,Nuage:nuage,Nef:nef,Vasque:vasque,VolA:vol[0],VolB:vol[1],VolC:vol[2]}.each do |nom,t|
    chemin="out/vb#{nom}.bin"
    File.open(chemin,'wb'){|f|t.decalages(f)}
    asm.puts "#{nom} incbin \"#{chemin}\""
  end
end
# Huit origines possibles dans une travée de 128 pixels.
File.open('out/travees.i','w') do |f|
  f.puts 'Travees dc.w '+8.times.map{|i|"Portee#{i}-Travees"}.join(',')
  8.times do |i|
    f.puts "Portee#{i}"
    20.times do |j|
      offset=((i+j)%8)*8
      f.puts "    move.l #{offset}(a1),(a0)+","    move.l #{offset+4}(a1),(a0)+"
    end
    f.puts '    lea 64(a1),a1',"    dbra d7,Portee#{i}",'    bra Riviere'
  end
end
