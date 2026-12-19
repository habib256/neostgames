# Givre, les dernières lueurs du col.
PALETTE=%w[001 112 123 235 346 457 567 677 435 646 756 764 521 742 776 777]
srand(813)
class Toile
  attr_reader :l,:w,:h
  def initialize(w,h,c=-1)
    @w,@h=w,h
    @l=Array.new(h){Array.new(w,c)}
  end
  def p(x,y,c)
    @l[y][x%w]=c if y.between?(0,h-1)
  end
  def r(x,y,a,b,c)
    b.times{|j|a.times{|i|p(x+i,y+j,c)}}
  end
  def fil(x,y,u,v,c)
    n=[(x-u).abs,(y-v).abs,1].max
    (0..n).each{|i|p(x+(u-x)*i/n,y+(v-y)*i/n,c)}
  end
  def disque(x,y,a,c)
    (-a..a).each{|j|b=Math.sqrt(a*a-j*j).floor;r(x-b,y+j,2*b+1,1,c)}
  end
  def export(f,masque=false)
    l.each do |ligne|
      ligne.each_slice(16) do |bloc|
        plans=4.times.map{|b|bloc.reduce(0){|m,c|m*2+(c<0 ? 0 : c[b])}}
        plans.unshift(bloc.reduce(0){|m,c|m*2+(c<0 ? 1 : 0)}) if masque
        f.write(plans.pack('n*'))
      end
    end
  end
  def decalages(f)
    t=Toile.new(w+16,h)
    16.times do |x|
      l.each_with_index{|ligne,j|t.l[j]=(ligne+[-1]*16).rotate(-x)}
      t.export(f,true)
    end
  end
end
class Toile
  def sapin(x,y,b,pal)
    r(x,y-b,1,b+1,pal[0])
    (2..b).each do |j|
      a=(j*(0.14+0.12*((j%6)/5.0))+rand*1.6).floor
      v=y-b+j
      r(x-a,v,2*a+1,1,pal[0])
      r(x,v,a,1,pal[1])
      next unless j%6==4 || j%6==2
      (-a..a).each{|k|p(x+k,v+(k.abs/4),pal[k<0 ? 2 : 3]) if rand(6)>0}
    end
    p(x,y-b,pal[3])
  end
  def fenetre(x,y)
    r(x-1,y-1,7,8,0);r(x,y,5,6,13);r(x,y,5,3,14)
    r(x+2,y,1,6,12);r(x,y+3,5,1,12);r(x-1,y+7,7,1,7)
  end
  def refuge(x,y,a)
    r(x-a,y,2*a,19,1)
    5.times{|j|r(x-a+2,y+2+j*3,2*a-4,2,j.odd? ? 8 : 12)}
    r(x+a-8,y-19,5,12,2);r(x+a-9,y-20,7,2,7)
    14.times do |j|
      u=a-6+j*2/3
      r(x-u,y-13+j,2*u,1,j<10 ? 6 : 5)
      r(x-u,y-13+j,3,1,7)
      r(x+u-3,y-13+j,3,1,15)
    end
    r(x-a+5,y-14,2*a-10,2,15)
    r(x-a-3,y,2*a+6,3,0);r(x-a-3,y,2*a+6,1,7)
    [-7,6].each do |i|
      r(x+i-3,y-8,7,8,2);r(x+i-2,y-6,5,4,11);r(x+i,y-6,1,4,1)
      5.times{|j|r(x+i-j,y-11+j,2*j+1,1,1);p(x+i+j,y-12+j,15);p(x+i-j,y-12+j,7)}
    end
    [-12,-2,8].each{|u|fenetre(x+u,y+5)}
    r(x-a,y+13,2*a,2,0)
    (-a...a).step(4){|i|r(x+i,y+14,1,5,0)}
    r(x-a,y+12,2*a,1,7)
  end
  def chalet(x,y,a)
    r(x-a,y,2*a+1,19,1)
    r(x-a+2,y+2,2*a-3,16,12)
    4.times{|i|r(x-a+2,y+3+i*4,2*a-3,1,8)}
    r(x+a-8,y-a/2-2,4,10,1);r(x+a-9,y-a/2-3,6,2,7)
    (-a-3..a+3).each do |u|
      v=y+(u.abs-a)*2/3
      r(x+u,v,1,y-v+3,1)
      r(x+u,v-4,1,5,u<0 ? 5 : 7)
      r(x+u,v-5,1,2,u<0 ? 7 : 15)
      r(x+u,v+1,1,rand(1..4),6) if rand(5)==0
    end
    [x-a+4,x+a-8].each{|u|fenetre(u,y+5)}
    r(x-3,y+5,7,14,1);r(x-2,y+6,5,12,2);p(x+1,y+12,11)
    r(x-2,y-5,5,4,11);r(x,y-5,1,4,1)
    r(x-a-1,y+17,a*2+3,2,7)
  end
end

ciel=Toile.new(320,124,2)
ciel.instance_eval do
  [[9,3],[22,4],[33,8],[40,9],[51,10],[61,11]].each do |y,c|
    r(0,y,w,124-y,c)
    4.times{|j|w.times{|x|p(x,y+j,l[y-1][x]) if (x+y+j)%2==0 && (j<2 || x%4<2)}}
  end
  105.times{p(rand(w),rand(35),[5,6,7].sample)}
  [19,84,180,305].each{|x|y=rand(5..25);r(x-1,y,3,1,6);r(x,y-1,1,3,6);p(x,y,15)}
  disque(241,43,20,10);disque(241,43,18,11);disque(241,43,16,14)
  32.times do
    x=rand(w);y=rand(31..63)
    r(x,y,rand(10..48),1,y<41 ? 9 : 10)
  end
  # Les faces sont découpées par des arêtes obliques. Les veines
  # d’ardoise suivent la pente au lieu de répéter une tuile.
  [[4,56,62],[62,47,63],[149,43,75],[224,63,61],[300,37,75],
   [33,54,76],[112,13,105],[190,53,60],[276,41,84]].each_with_index do |(cx,cy,largeur),i|
    fond=i<5
    veines=Array.new(180){rand(-1..1)}
    cassure=0
    (0...124-cy).each do |j|
      cassure=(cassure*0.76+rand(-2..2)).round
      gauche=(j*largeur/95.0+3*Math.sin(j/6.0)+cassure).round.abs
      droite=(j*largeur/86.0+2*Math.cos(j/4.0)-cassure).round.abs
      arete=(j*0.19+3*Math.sin(j/8.0)+cassure/2).round
      (-gauche..droite).each do |u|
        x=cx+u;y=cy+j
        dx=u-arete
        t=(dx*27.0/(j+8)+8*Math.sin(dx*0.11+j*0.04)+cassure*0.36).round
        a=veines[t%180]+veines[(t/4)%180]+(j>52 ? -1 : 0)
        a-=1 if j>21 && rand(8)==0
        a+=1 if j<9 || u.abs>j-3
        a=[[a+2,0].max,5].min
        c=if fond
          (dx<0 ? [3,4,4,5,5,6] : [4,5,6,6,10,14])[a]
        elsif dx<0
          [1,2,3,4,5,6][a]
        else
          [3,4,5,6,7,15][a]
        end
        c=[10,14,15][a%3] if !fond && j<20 && dx>=0 && a>1
        p(x,y,c)
      end
    end
  end
  320.times do |x|
    y=(90+7*Math.sin(x*2*Math::PI/160)+4*Math.cos(x*2*Math::PI/80)).round
    r(x,y,1,124-y,4)
    r(x,y,1,rand(1..4),5)
  end
  250.times{|i|x=rand(320);sapin(x,112,rand(6..18),[3,3,3,4])}
  r(0,110,w,14,2)
  90.times{|i|sapin(rand(w),123,rand(12..30),[2,3,3,4])}
  r(0,65,w,1,1)
end
File.open('out/cretes.bin','wb'){|f|ciel.export(f)}

bois=Toile.new(112,58)
bois.instance_eval do
  [12,25,37,50,62,70,91,99].each_with_index do |x,i|
    sapin(x,57,[25,42,29,56,31,20,45,24][i],[0,1,3,6])
  end
end
# Le pied des grands arbres se perd dans la brume de la vallée.
112.times do |x|
  (49..57).each do |y|
    bois.p(x,y,2) if bois.l[y][x]>=0 && (x+y)%3 < (y-49)/2
  end
end
pylone=Toile.new(32,64)
pylone.instance_eval do
  [5,23].each{|x|fil(x,63,15,4,0);fil(x+1,63,16,4,1)}
  6.times do |i|
    j=i*9+9
    fil(14-i,j,18+i,j+9,1);fil(18+i,j,14-i,j+9,1)
  end
  r(1,2,30,3,0);r(1,1,30,1,6);r(7,5,18,2,2)
  [4,11,20,27].each{|x|disque(x,5,2,0);p(x,5,4)}
end
cabine=Toile.new(32,28)
cabine.instance_eval do
  r(11,0,9,3,0);2.times{|i|fil(15+i,1,12+i,5,0);fil(12+i,5,16+i,9,0)}
  r(2,10,28,15,0);r(4,8,24,19,0)
  r(3,10,26,14,12);r(4,19,24,6,12);r(4,19,24,2,13)
  [5,12,19].each{|x|r(x,11,6,7,0);r(x+1,12,4,5,6);r(x+1,12,4,2,14)}
  r(3,8,26,2,7);r(6,7,19,1,15);r(12,15,2,10,0)
  r(23,22,4,1,14);p(6,22,11)
end
{Sapins:bois,Pylone:pylone,Cabine:cabine}.each{|nom,t|File.open("out/g#{nom}.bin",'wb'){|f|t.decalages(f)}}
village=Toile.new(256,54,2)
village.instance_eval do
  65.times{sapin(rand(w),32,rand(13..32),[1,2,3,5])}
  72.times{|i|sapin(rand(w),30,rand(14..30),[2,2,3,4])}
  256.times do |x|
    y=(31+4*Math.cos(x*Math::PI/64)).round
    r(x,y,1,54-y,6);r(x,y,1,3,7)
  end
  refuge(26,21,18);chalet(69,18,14);chalet(174,24,21);refuge(214,17,16)
  # Clocher pointu, cadran et nef.
  r(103,21,19,21,1);r(106,21,15,20,5);r(113,21,8,20,7)
  18.times{|j|r(112-j/2,4+j,j+1,1,0);r(112,4+j,j/2,1,4);p(112+j/2,4+j,15)}
  r(112,0,1,6,11);r(110,2,5,1,11)
  disque(112,26,4,1);disque(112,26,3,14);fil(112,26,112,24,0);p(113,26,0)
  chalet(136,25,14)
  [1,47,90,153,196,238,245].each{|x|sapin(x,rand(39..48),rand(26..39),[0,1,4,7])}
  80.times{|i|r(rand(w),rand(43..53),rand(2..12),1,[7,5,7,15].sample)}
end
barriere=Toile.new(128,22,6)
barriere.instance_eval do
  60.times{|i|r(rand(w),rand(22),rand(2..8),1,[5,7,15].sample)}
  [5,13].each{|y|[15,7,3,1].each_with_index{|c,i|r(0,y+i,w,1,c)}}
  4.times do |i|
    x=i*32+4
    [1,2,3,8,1,0].each_with_index{|c,k|r(x+k,3,1,17,c)}
    r(x-1,2,8,3,7);r(x,1,6,2,15);p(x+2,7,6)
    r(x-2,19,12,2,7)
  end
  18.times{|i|disque(rand(w),22,rand(2..5),[5,7].sample)}
end
# Les petites bandes sont précalculées et déroulées par groupes de 16 pixels.
File.open('out/alpages.i','w') do |f|
  [['Village',256,54],['Sol',128,22]].each do |nom,w,h|
    File.open("out/g#{nom}.bin",'wb') do |g|
      16.times do |phase|
        t=nom=='Village' ? village : barriere
        t.l.each{|ligne|ligne.rotate!(phase)}
        t.export(g)
        t.l.each{|ligne|ligne.rotate!(-phase)}
      end
    end
    f.puts nom,"    move.l Dos,a0","    lea #{ {'Village'=>124,'Sol'=>178}[nom]*160 }(a0),a0",
      "    lea Image#{nom},a1","    move.w d0,d1","    and.w #15,d1","    mulu ##{w*h/2},d1",
      "    adda.l d1,a1","    lsr.w #3,d0","    and.w ##{w/8-2},d0","    lea Table#{nom}(pc),a2",
      "    move.w 0(a2,d0.w),d0","    moveq ##{h-1},d7","    jmp 0(a2,d0.w)"
    f.puts "Table#{nom} dc.w "+(w/16).times.map{|i|"#{nom}#{i}-Table#{nom}"}.join(',')
    (w/16).times do |i|
      f.puts "#{nom}#{i}"
      # Les cinq blocs de 32 octets emploient MOVEM sauf au raccord.
      5.times do |bloc|
        offset=(i*8+bloc*32)%(w/2)
        if offset+32<=w/2
          f.puts "    movem.l #{offset}(a1),d0-d5/a2-a3","    movem.l d0-d5/a2-a3,#{bloc*32}(a0)"
        else
          8.times{|j|f.puts "    move.l #{(offset+j*4)%(w/2)}(a1),#{bloc*32+j*4}(a0)"}
        end
      end
      f.puts "    lea 160(a0),a0"
      f.puts "    lea #{w/2}(a1),a1","    dbra d7,#{nom}#{i}",'    rts'
    end
  end
end
# Une rafale de 256 trames. Le vent est périodique pour ne pas déplacer
# les flocons brutalement à la reprise de la boucle.
File.open('out/flocons.bin','wb') do |f|
  [[104,256,0,124],[44,128,124,54]].each do |nb,duree,y0,h|
    points=Array.new(nb){[rand(320),rand(duree),rand*6.28]}
    duree.times do |i|
      points.each_with_index do |(u,v,a),k|
        vitesse=[1,1,1,2,2,3][k%6]
        t=(v+i*vitesse)%duree
        y=y0+t*h/duree
        x=(u-t/5+(3*Math.sin(a+i*4*Math::PI/duree)+5*Math.sin(i*2*Math::PI/duree)).round)%320
        # Les huit plus proches tracent deux lignes contiguës.
        if k>=nb-16
          u,v,a=points[nb-16+(k/2%8)*2]
          t=(v+i*3)%duree
          y=y0+t*(h-1)/duree+k%2
          x=(u-t/4+(5*Math.sin(a+i*4*Math::PI/duree)).round)%320
          x-=1 if x%16==15
          vitesse=3
        end
        bits=(vitesse==3 ? 0xc000 : 0x8000)>>(x%16)
        f.write([y*160+(x/16)*8,bits].pack('n2'))
      end
    end
  end
end
