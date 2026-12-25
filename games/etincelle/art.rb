# Le ciel de cuivre. Outils de dessin hors ligne, indices de palette ST.
require_relative '../../sdk/tools/strips'
require_relative '../../sdk/tools/runs'
require 'stringio'
srand(734)
def toile(w,h,c=nil)
  @p=Array.new(h){Array.new(w,c)}
end
def pt(x,y,c)
  @p[y][x]=c if y.between?(0,@p.size-1) && x.between?(0,@p[0].size-1)
end
def rect(x,y,w,h,c)
  h.times{|j|w.times{|i|pt(x+i,y+j,c)}}
end
def disque(x,y,r,c)
  (-r..r).each{|j|n=Math.sqrt(r*r-j*j).round;rect(x-n,y+j,2*n+1,1,c)}
end
def fil(x,y,u,v,c)
  n=[(u-x).abs,(v-y).abs,1].max
  (0..n).each{|i|pt(x+(u-x)*i/n,y+(v-y)*i/n,c)}
end
def sortie(f,masque=false)
  phases=masque ? (0..15) : (0..0)
  phases.each do |dx|
    @p.each do |l|
      (Array.new(dx)+l+Array.new(masque ? 16-dx : 0)).each_slice(16) do |bloc|
        plans=4.times.map{|b|bloc.reduce(0){|v,c|2*v+(c||0)[b]}}
        plans.unshift(bloc.reduce(0){|v,c|2*v+(c ? 0 : 1)}) if masque
        f.write(plans.pack('n*'))
      end
    end
  end
end
FONT={
 'A'=>%w[2 5 7 5 5],'B'=>%w[6 5 6 5 6],'C'=>%w[3 4 4 4 3],
 'D'=>%w[6 5 5 5 6],'E'=>%w[7 4 6 4 7],'F'=>%w[7 4 6 4 4],
 'G'=>%w[3 4 5 5 3],'H'=>%w[5 5 7 5 5],'I'=>%w[7 2 2 2 7],
 'J'=>%w[7 1 1 5 2],'K'=>%w[5 5 6 5 5],'L'=>%w[4 4 4 4 7],
 'M'=>%w[5 7 7 5 5],'N'=>%w[5 7 7 7 5],'O'=>%w[2 5 5 5 2],
 'P'=>%w[6 5 6 4 4],'R'=>%w[6 5 6 5 5],'S'=>%w[3 4 2 1 6],
 'T'=>%w[7 2 2 2 2],'U'=>%w[5 5 5 5 7],'V'=>%w[5 5 5 5 2],
 'W'=>%w[5 5 7 7 5],'Y'=>%w[5 5 2 2 2],' '=>%w[0 0 0 0 0]
}
%w[75557 26227 71747 71717 55711 74717 74757 71111 75757 75717].each_with_index{|l,i|FONT[i.to_s]=l.chars}
def mot(x,y,s,c,k=2)
  s.chars.each_with_index{|a,i|FONT.fetch(a).each_with_index{|l,j|3.times{|b|rect(x+i*4*k+b*k,y+j*k,k,k,c[j]) if l.to_i[2-b]==1}}}
end
OR=[15,14,13,12,13]; GLACE=[15,8,7,6,7]
toile(320,200,0)
[2,3,4,5,11,12,13].each_with_index do |c,i|
  y=18+i*14
  rect(0,y,320,14,c)
  320.times{|x|3.times{|j|pt(x,y+j-2,c) if (x+j)%2==1}}
end
90.times{|i|pt(rand(320),rand(22..64),[7,8,14].sample)}
disque(214,80,40,13)
disque(214,80,37,14)
disque(214,80,34,15)
14.times{|i|rect(167,82+i*3,90,1,i>5 ? 13 : 14)}
24.times do
  x,y=rand(325),rand(48..108)
  c= y<70 ? 4 : 11
  8.times{|i|rect(x-rand(36),y-rand(6),rand(18..60),rand(1..3),c)}
  rect(x-30,y,60,1,13)
end
3.times do |j|
  14.times do
    x=rand(355); y=rand(60..100)+j*21
    (0..100).each do |i|
      w=i*4/5+rand(3)
      rect(x-w,y+i,2*w,1,[5,3,2][j])
      rect(x-w,y+i,w/2+rand(4),1,[11,4,3][j])
      rect(x-w,y+i,2,1,[13,11,5][j]) if i<32
    end
  end
end
# Cité en terrasses et arches au pied des pics.
(0...320).step(9) do |x|
  y=rand(123..153)
  rect(x,y,8,54,1);rect(x,y,2,44,3);rect(x-1,y,10,1,12)
  5.times{|i|rect(x+4,y+i*6+3,2,3,[4,12,13].sample)}
end
[[50,68,14],[25,88,10],[277,78,13],[294,97,8],[154,96,7]].each do |x,y,w|
  rect(x-w,y,2*w,75,1);rect(x-w,y,w,75,3)
  3.times do |i|
    h=y+i*19
    (w-1).times{|k|rect(x-k,h-w+k,2*k+1,1,2);pt(x-k,h-w+k,12)}
    rect(x-w-3,h-2,2*w+6,4,1);rect(x-w-3,h-2,2*w+6,1,13)
    (-w+3..w-3).step(4){|a|rect(x+a,h+4,2,6,0);rect(x+a,h+5,1,4,13)}
    rect(x-w+1,h+2,1,13,11)
  end
  rect(x,y-w-10,1,12,1);3.times{|i|rect(x,y-w-10+i,10-i*3,1,10)}
end
rect(0,151,320,34,2)
450.times{|i|rect(rand(320),rand(152..184),rand(2..22),1,[1,3,4,5].sample)}
120.times{|i|rect(214+rand(-23..23),rand(152..184),rand(1..11),1,[11,12,13].sample)}
[0,310,110,126].each do |x|
  y=x==110 || x==126 ? 169 : 120
  rect(x-8,y,17,75,0);rect(x-5,y,8,75,2)
  (y..184).step(12){|h|rect(x-10,h,21,4,0);rect(x-10,h,19,1,4);rect(x-10,h,6,1,12)}
  rect(x-11,y-4,23,5,0);rect(x-11,y-4,23,1,12)
end
rect(0,0,320,20,0)
[3,12,10,1].each_with_index{|c,i|rect(0,18+i,320,1,c);rect(0,183-i,320,1,c)}
mot(9,2,'ETINCELLE',OR,3)
mot(196,7,'SCORE',GLACE,1)
def bandeau(y,s,c)
  mot(161-4*s.size,y,s,c)
  [22,293].each{|x|3.times{|i|disque(x+i*5,y+4,2,10+i)}}
end
# Le titre appartient au décor des deux pages. Seules dix lignes changent.
rect(0,184,320,16,0)
bandeau(187,'FIRE TO FLY',OR)
StringIO.open(''.b) do |f|
  sortie(f)
  [['GRAB ICE   DODGE FIRE',GLACE],['GAME OVER   FIRE TO RETRY',OR]].each do |s,c|
    toile(320,10,0)
    bandeau(0,s,c)
    sortie(f)
  end
  10.times{|i|toile(16,12,0);mot(5,1,i.to_s,OR);sortie(f)}
  2.times do |k|
    toile(16,12,0)
    6.times{|i|rect(2+i,5+i,11-2*i,1,k==0 ? 2 : 9)}
    [4,10].each{|x|disque(x,4,3,k==0 ? 2 : 10);rect(x-1,2,2,1,k==0 ? 3 : 14)}
    sortie(f)
  end
  raise 'Invalid scenery geometry' unless f.size==32000+4352
  File.binwrite('out/scene.rle',NgRuns.encode(f.string))
end
File.open('out/wings','wb') do |f|
  [0,5,12,5].each do |phase|
    toile(32,24)
    # Queue, lame dorsale, ventre et museau.
    15.times{|i|x=i+1;y=11+i/2;disque(x,y,2,0);disque(x,y,1,12)}
    disque(16,16,6,0);disque(16,16,5,10);disque(18,18,3,13)
    [11,18].each{|x|rect(x,20,4,3,0);rect(x+1,20,2,2,11)}
    [17,21].each{|x|fil(x-3,4,x+2,10,0);fil(x-2,4,x+2,9,14)}
    disque(22,12,6,0);disque(22,12,5,12)
    rect(23,11,8,6,0);rect(24,12,6,3,13);pt(28,12,0)
    rect(22,9,5,3,0);rect(23,9,2,2,15);pt(25,10,8)
    rect(22,16,5,1,14);rect(26,16,1,2,15)
    12.times do |i|
      y=phase+i*(13-phase)/12
      fil(4+i,y,8+i,9+i/2,0)
      fil(4+i,y+1,8+i,8+i/2,i%5==1 ? 14 : 10)
      pt(4+i,y,0)
    end
    fil(3,phase,17,14,0);fil(4,phase,17,13,13)
    sortie(f,true)
  end
end
File.open('out/drops','wb') do |f|
  toile(16,16)
  [0,6,7,8,15].each_with_index{|c,j|(-7+j..7-j).each{|y|n=(7-j-y.abs)*3/4;rect(7-n,y+7,2*n+1,1,c)}}
  fil(7,3,4,7,15);fil(7,8,7,12,6)
  sortie(f,true)
  toile(16,16)
  [0,9,10,13,14].each_with_index{|c,i|disque(6,8,6-i,c)}
  [3,6,10].each{|y|fil(9,y+1,15,y-2,10);fil(8,y+2,14,y,12)}
  disque(5,8,2,15);sortie(f,true)
end

# Garder les phases masquées comme références pour le banc de poses.
File.open('out/strips.i','w') do |f|
  [['wings',32,24,'Dragon'],['drops',16,16,'Obus']].each do |name,w,h,label|
    stride = (w/16+1)*h*160
    data = File.binread("out/#{name}")
    frames = (data.size/stride).times.map{|i|data.byteslice(i*stride,stride)}
    packed,bytes,save = NgStrips.encode(frames,w,h,compact:true)
    f.puts "Hauteur#{label} equ #{h}"
    File.binwrite("out/#{name}.bin",packed)
    f.puts "Taille#{label} equ #{bytes}"
    f.puts "Sauve#{label} equ #{save}"
  end
end
