require_relative '../../../assets/valbrume/nain'
srand(704)
class Toile
  def clou(x,y)
    disque(x,y,2,0);disque(x,y,1,7);p(x,y-1,10);p(x-1,y,9)
  end
  def barre(x,y,a)
    [0,5,3,2,0,7].each_with_index{|c,i|r(x,y+i,a,1,c)}
  end
  def chaine(x,y,n)
    n.times do |i|
      j=y+i*10
      r(x-3,j,7,8,0);r(x-2,j+1,5,6,3);r(x-1,j+2,3,4,0)
      r(x-2,j+1,3,1,5);r(x+2,j+2,1,4,7)
      r(x-1,j+5,3,8,0);r(x,j+6,1,6,4)
    end
  end
  def tube(x,y,b)
    [0,2,3,5,4,3,2,1,7,0].each_with_index{|c,i|r(x+i,y,1,b,c)}
    (y...y+b).step(21){|j|barre(x-2,j,14)}
  end
end
grotte=Toile.new(320,100,1)
grotte.instance_eval do
  # Du lointain violet au contre-jour des hauts fourneaux.
  [1,2,3,7,8,11,9].each_with_index do |c,i|
    y=12+i*12
    r(0,y,w,100-y,c)
    1300.times{|k|p(rand(w),y+rand(5),l[y-1][0])}
  end
  53.times do
    x=rand(w);y=rand(32..87);a=rand(5..15)
    r(x,y,a,100-y,2);r(x+a-2,y,2,100-y,7)
    r(x-1,y,a+2,2,1);r(x,y-3,3,3,2)
    5.times{|j|r(x+rand(a-2),y+rand(5..42),1,3,[8,9,11].sample)}
  end
  [64,86].each do |y|
    r(0,y,w,3,1);r(0,y-3,w,1,2)
    (0...w).step(8){|x|r(x,y-3,1,4,1)}
    (0...w).step(32){|x|r(x,y,4,36,1);fil(x,y+15,x+16,y,1);fil(x+16,y,x+32,y+15,1)}
  end
  [16,133,229].each_with_index do |x,k|
    y=[33,15,41,23,10][k]
    a=[15,26,12,22,17][k]
    r(x-5,0,a+10,100,6)
    (-3...a+3).each do |i|
      u=[i,a-1-i].min
      q=rand(16)
      (y...100).each do |j|
        c= u<0 ? 7 : u<2 ? 11 : 12+((j+q)/4)%4
        c=10 if i==3 || (i==a-4 && j%20<12)
        p(x+i,j,c)
      end
    end
    r(x-3,0,a+6,y,2)
    [0,2,4,3,1,0,8].each_with_index{|c,j|r(x-7,y-7+j,a+14,1,c)}
    [x-8,x+a+2].each{|u|tube(u,0,y)}
    52.times{disque(x+rand(-7..a+7),rand(95..101),rand(1..3),[9,11,12,14].sample)}
  end
  100.times do
    x=rand(w);b=rand(2..22)
    b.times{|j|r(x+j/5,j,(b-j)/4+1,1,1)}
  end
  185.times{p(rand(w),rand(29..99),[8,9,10,12].sample)}
end
File.open('out/grotte.bin','wb'){|f|grotte.export(f)}

# L’angle progresse d’un huitième de tour par cycle de 16 pixels.
# Les biseaux gardent une source de lumière fixe en haut à gauche.
def roue(phase)
  t=Toile.new(80,100)
  t.instance_eval do
    tube(35,0,100)
    [19,60].each{|x|chaine(x,-4,4)}
    80.times do |j|
      80.times do |i|
        x=i-39.5;y=j-39.5
        a=Math.atan2(y,x)-phase*Math::PI/64
        d=Math.hypot(x,y)
        bord=(Math.cos(a*16)>0.05 ? 39 : 33)
        next if d>bord
        rayon=(Math.sin(a*4)*d/4).abs
        jour=x+y<0
        c=if d>bord-1.3 then jour ? 10 : 0
          elsif d>bord-2.6 then jour ? 9 : 6
          elsif d>=32 then jour ? 8 : 7
          elsif d>=30 then 6
          elsif d>=29 then 9
          elsif d>=26 then 8
          elsif d>=25 then jour ? 6 : 10
          elsif d>=23 then 0
          elsif rayon<4.2 then [9,8,7,6,0][rayon.floor]
          end
        p(i,j+10,c) if c
      end
    end
    8.times do |i|
      a=i*Math::PI/4+phase*Math::PI/64
      clou(40+(28*Math.cos(a)).round,50+(28*Math.sin(a)).round)
    end
    [0,9,7,6,0,5,3,2,0,8,9].each_with_index{|c,i|disque(40,50,12-i,c)}
    p(39,49,10)
  end
  t
end
File.open('out/roue.bin','wb') do |f|
  16.times do |x|
    t=Toile.new(96,100)
    roue((-x)%16).l.each_with_index{|l,y|t.l[y]=(l+[-1]*16).rotate(-x)}
    t.export(f,true)
  end
end
pilier=Toile.new(32,100)
pilier.instance_eval do
  r(4,0,24,100,0)
  [7,2,3,4,3,2,1,1,2,1].each_with_index{|c,i|r(5+i,0,1,100,c);r(26-i,0,1,100,[6,2,2,1,2,1,1,1,2,1][i])}
  [0,10,30,68,85,94].each{|y|barre(1,y,30);clou(5,y+2);clou(26,y+2)}
  # Masque du gardien, barbe de métal et casque à cornes.
  2.times do |i|
    s=i==0 ? 1 : -1
    x=i==0 ? 0 : 31
    12.times do |j|
      r(i==0 ? j/2 : 25-j/2,25+j,1+j/2,1,8)
      p(x+s*(j/2),25+j,10)
    end
    15.times do |j|
      fil(x+s*(6+j/3),48+j,x+s*15,55+j,[0,7,8,6][j%4])
    end
    9.times{|j|r(x+s*(7+j),42+j/3,1,4,0);p(x+s*(7+j),43+j/3,11) if j>1}
  end
  [0,7,9,8,6,0].each_with_index{|c,j|r(5,36+j,22,1,c)}
  r(14,37,4,15,6);r(15,38,1,13,9);clou(15,37)
end
File.open('out/gardien.bin','wb'){|f|pilier.decalages(f)}
def atelier(phase)
  srand(251)
  t=Toile.new(256,45,6)
  t.instance_eval do
    4.times do |k|
      x=k*64
      disque(x+31,31,29,1);disque(x+31,31,27,7)
      disque(x+31,31,25,6);disque(x+31,31,23,11)
      42.times do |j|
        u=x+10+j
        b=rand(7..18)+[0,8-(j-20).abs].max
        r(u,36-b,1,b,12+j%4)
        r(u,38-b/2,1,b/2,9)
      end
      if k.even?
        (x+12..x+50).step(5){|u|r(u,10,2,26,1);r(u+1,12,1,24,7)}
        [16,28].each{|y|r(x+8,y,47,2,1)}
      end
      tube(x-5,-4,40)
      [x+6,x+55].each{|u|chaine(u,-3,3)}
    end
    # Deux ouvriers face à face, décalés d’une demi-mesure.
    [64,192].each_with_index do |x,i|
      ouvrier=Toile.new(64,37)
      ouvrier.nain((phase+8*i)%16,i==1)
      ouvrier.l.each_with_index do |ligne,y|
        ligne.reverse! if i==1
        ligne.each_with_index{|c,j|p(x+j,y,c) if c>=0}
      end
    end
    barre(0,37,256)
    16.times{|i|clou(i*16+8,40)}
  end
  t
end
rail=Toile.new(128,33,1)
rail.instance_eval do
  # Coulée horizontale entre deux berges de scories.
  128.times do |x|
    y=12+(4*Math.sin(x*Math::PI/32)).round+rand(3)
    r(x,y,1,24,11)
    r(x,y+3,1,15,8)
    r(x,y,1,1,9)
  end
  55.times do
    x=rand(w);y=rand(7..18)
    disque(x,y-6,rand(2..5),6)
    r(x,y-3,rand(2..5),1,7)
  end
  95.times{r(rand(w),rand(17..27),rand(2..11),1,[7,9,10,12,13,14,15].sample)}
  2.times do |i|
    x=64*i
    16.times{|j|r(x+j,16-j,5,1,0);r(x-j,16-j,4,1,0)}
    tube(x-3,-2,29)
    chaine(x+25,-4,2)
  end
  barre(0,27,128)
end
wagon=Toile.new(48,24)
wagon.instance_eval do
  [10,37].each{|x|[0,4,2,0,8].each_with_index{|c,i|disque(x,19,4-i,c)}}
  27.times do
    x=rand(6..41);y=rand(3..8)
    disque(x,y,3,0);disque(x,y,2,[2,3,7,11].sample);p(x,y-2,9)
  end
  11.times{|j|r(j/2,8+j,48-j,1,0);r(j/2+2,8+j,44-j,1,j<4 ? 3 : 2)}
  barre(0,7,48)
  [8,23,38].each{|x|clou(x,15)}
end
File.open('out/wagon.bin','wb'){|f|wagon.decalages(f)}
sol=Toile.new(128,22,0)
sol.instance_eval do
  barre(0,0,128)
  4.times do |i|
    x=i*32
    r(x,7,31,13,2);r(x+1,7,29,1,4);r(x+1,19,29,1,1)
    [5,25].each{|j|clou(x+j,13)}
    if i.even?
      5.times{|j|fil(x+9+j*2,16,x+12+j*2,10,0)}
    else
      [0,7,9,6,2].each_with_index{|c,k|disque(x+15,13,6-k,c)}
      p(x+14,12,5)
    end
  end
end
# Les petites bandes sont précalculées et déroulées par groupes de 16 pixels.
File.open('out/galeries.i','w') do |f|
  [['Atelier',256,45],['Rail',128,33],['Sol',128,22]].each do |nom,w,h|
    File.open("out/f#{nom}.bin",'wb') do |g|
      16.times do |phase|
        t=nom=='Atelier' ? atelier(phase) : nom=='Sol' ? sol : rail
        t.l.each{|ligne|ligne.rotate!(phase)}
        t.export(g)
        t.l.each{|ligne|ligne.rotate!(-phase)}
      end
    end
    f.puts nom,"    move.l Dos,a0","    lea #{ {'Atelier'=>100,'Rail'=>145,'Sol'=>178}[nom]*160 }(a0),a0",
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
require_relative 'colosse'
