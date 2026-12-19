require_relative '../mouvements/catalogue'
require_relative 'masque'
PALETTE[12,4]=%w[121 241 452 477]

class Toile
  def bande(x,y,n,*couleurs)
    couleurs.each_with_index{|c,i|r(x,y+i,n,1,c)}
  end
  def dalle(x,y,w,h,ombre=false)
    r(x,y,w,h,1)
    r(x+1,y+1,w-2,h-2,ombre ? 2 : 3)
    r(x+2,y+1,w-4,1,ombre ? 3 : 4)
    r(x+w-2,y+2,1,h-3,2)
    (w*h/18).times do
      u=x+2+rand(w-4);v=y+2+rand(h-4)
      p(u,v,rand(3)==0 ? (ombre ? 3 : 4) : 2)
    end
    p(x+1,y+1,1);p(x+w-2,y+h-2,1)
  end
  def fenetre(cx)
    # Trois crêtes dans la brume, vues à travers les voussoirs.
    (-35..35).each do |dx|
      x=cx+dx
      h=74-Math.sqrt(35**2-dx**2).round
      r(x,h,1,145-h,1)
      next if dx.abs>32
      v=74-Math.sqrt(32**2-dx**2).round
      r(x,v,1,145-v,3);p(x,v,4)
      next if dx.abs>24
      v=74-Math.sqrt(24**2-dx**2).round
      bande(x,v,1,2,1,0,0)
      r(x,v+4,1,145-v-4,13)
      r(x,73,1,67,14);r(x,84,1,56,15)
      [14,13,12].each_with_index do |c,i|
        a=(94+15*i+10*Math.sin(x*0.13+i*4)+3*Math.cos(x*0.32)+rand(3)).round
        r(x,a,1,145-a,c)
        p(x,a,5) if i==0
      end
      if dx.abs.between?(20,24)
        r(x,v,1,145-v,[14,13,12,1,0][dx.abs-20])
      end
    end
    13.times do |i|
      a=Math::PI*i/12
      [1,4].each_with_index do |c,j|
        fil(cx+(25*Math.cos(a)).round+j,74-(25*Math.sin(a)).round,
            cx+(33*Math.cos(a)).round+j,74-(33*Math.sin(a)).round,c)
      end
    end
    [-29,29].each{|d|8.times{|i|bande(cx+d-3,77+i*9,7,1,4)}}
    bande(cx-35,138,70,0,5,4,3,2,0)
  end
  def fut(x,large)
    r(x-large/2-3,0,large+6,166,0)
    large.times do |i|
      c=[2,3,4,3,3,2,2,1][i*8/large]
      r(x-large/2+i,0,1,166,c)
    end
    [15,34,124,145,156].each do |y|
      bande(x-large/2-2,y,large+4,0,4,3,2,0)
      bande(x-large/2-3,y+5,large+6,8,7,6,0)
      [-1,1].each{|s|p(x+s*(large/2-1),y+5,10)}
    end
  end
  def porte
    r(104,0,112,166,0)
    6.times{|j|4.times{|i|dalle(104+i*28,14*j,28,14,true)}}
    r(115,76,90,90,1)
    11.times do |i|
      x=116+8*i
      r(x,80,7,86,6);r(x,81,1,84,7)
      10.times{r(x+1+rand(5),85+rand(65),1,rand(10)+2,rand(2)==0 ? 7 : 1)}
    end
    [85,109,145].each do |y|
      bande(115,y,90,0,3,2,2,2,1,0)
      8.times{|i|p(120+i*11,y+2,5);p(120+i*11,y+3,1)}
    end
    9.times{|i|dalle(106+i*12,68,12,13)}
    r(158,81,4,85,0)
    [145,174].each do |x|
      [0,8,6,1].each_with_index{|c,i|disque(x,121,7-i,c)}
      bande(x-2,113,5,0,9,7,6);p(x-4,117,10)
    end
    masque_roi(160,6) if respond_to?(:masque_roi)
  end
  def flambeau(x)
    disque(x,104,7,0);disque(x,104,6,7);disque(x,104,5,6)
    r(x-2,84,5,23,0);r(x-1,86,2,18,8)
    13.times do |i|
      u=x+(Math.sin(i*0.6)*(1+i/6)).round
      disque(u,87-i,(13-i)/3,11)
      disque(u,88-i,(11-i)/3,9) if i<11
    end
    disque(x,87,3,10)
    bande(x-6,90,13,0,9,7,6,0)
  end
  def sol
    bande(0,164,320,0,4,5,3,3,2,2,1)
    20.times{|i|r(i*16,165,1,6,1);p(i*16+1,166,10)}
    2.times{|j|11.times{|i|dalle(i*32-16*j,172+10*j,32,10,j==1)}}
    bande(0,192,320,0,3,2,1,0,0,0,0)
    10.times do |i|
      x=16+i*32
      [0,7,6,1].each_with_index{|c,j|disque(x,184,6-j,c)}
      p(x,181,9);p(x,183,8)
    end
  end
  def salle
    srand(732)
    12.times{|j|11.times{|i|dalle(i*32-16*(j%2),j*14,32,14,true)}}
    [50,269].each{|x|fenetre(x)}
    porte
    [9,94,225,310].each{|x|fut(x,14)}
    [8,311].each{|x|[0,6,7,8,7,6,0].each_with_index{|c,i|r(x-3+i,44,1,79,c)}}
    [94,225].each{|x|flambeau(x)}
    [0,211].each do |x|
      bande(x,0,109,0,3,2,1,0,8,7,6,0,0)
      9.times{|i|dalle(x+i*12,10,12,12)}
      bande(x,22,109,0,4,3,2,1,0)
    end
    [27,73,246,292].each do |x|
      7.times do |i|
        y=25+5*i
        r(x-2,y,5,5,0);r(x-1,y+1,3,3,3);p(x-1,y+1,5);r(x,y+2,1,4,0)
      end
    end
    # Échelle entre la galerie et le sol de la salle.
    [46,57].each{|x|r(x,66,4,99,0);r(x+1,66,2,99,7);r(x+1,66,1,99,8)}
    12.times{|i|bande(47,70+8*i,13,9,7,0);p(48,70+8*i,10)}
    sol
    l.each{|ligne|ligne.map!{|c|c.between?(12,14) ? c-10 : c}}
    self
  end
end
