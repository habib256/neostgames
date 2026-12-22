# Les Mines de Cendre. Le haut du décor reste au loin, derrière trois
# profondeurs mobiles. Les encres 7, 8 et 15 voyagent le long des veines.
require_relative '../../../../assets/valbrume/nain'
require 'fileutils'
srand 931
class Mines < Toile
  def bandes(x,y,n,*cs)
    cs.each_with_index{|c,i|r(x,y+i,n,1,c)}
  end

  def bronze(x,y,d,b)
    r(x,y,d,b,0)
    bandes(x+1,y+1,d-2,12,11,10)
    r(x+1,y+1,1,b-2,11)
    r(x+2,y+1,2,1,13)
    r(x+1,y+b-2,d-2,1,10)
  end

  def fusion(x,y,d,b)
    d.times do |i|
      j=0
      phase=rand(3)
      while j<b
        n=rand(3..5)
        r(x+i,y+j,1,[n,b-j].min,[7,15,8][phase%3])
        j+=n
        phase+=1
      end
      r(x+i,y,1,rand(1..5),i.even? ? 11 : 10)
      p(x+i,y+b-rand(1..3),13)
    end
  end

  def effigie(x)
    # Taille en facettes. Les pans tournés vers le four reçoivent le
    # cuivre de la lumière réfléchie. Socle, épaulières et longues tresses.
    [-1,1].each do |s|
      u=(x<160 ? s : -s)>0
      a,b,c=u ? [11,12,13] : [2,3,4]
      ligne=lambda{|i,j,d,e,k|fil(x+s*i,j,x+s*d,e,k)}
      plat=lambda{|i,j,d,e,k|r(x+(s>0 ? i : 1-i-d),j,d,e,k)}
      12.times do |j|
        plat.call(0,51+j,30+j,24,0)
        plat.call(0,52+j,29+j,24,a)
        plat.call(22,52+j,6+j,24,b)
        plat.call(22,53+j,4+j,24,a)
        plat.call(25,54+j,j+1,24,1)
      end
      3.times do |j|
        ligne.call(20,54+j*5,42,66+j*5,0)
        ligne.call(20,55+j*5,41,66+j*5,b)
        ligne.call(20,56+j*5,40,67+j*5,a)
        plat.call(34,63+j*5,2,2,0)
        plat.call(34,63+j*5,1,1,c)
      end
      plat.call(0,33,23,29,0)
      plat.call(17,34,4,23,a)
      plat.call(18,33,1,24,b)
      21.times do |i|
        z=78-i*4/5
        ligne.call(i,50,i*2/3,z,0)
        ligne.call(i,51,i*2/3,z-2,[a,1,0,a,b,a,1][i%7])
      end
      5.times do |j|
        ligne.call(13,57+4*j,19,53+4*j,0)
        ligne.call(14,57+4*j,19,54+4*j,a)
        ligne.call(14,58+4*j,19,55+4*j,b)
        ligne.call(14,59+4*j,18,56+4*j,1)
      end
      plat.call(12,65,9,6,0)
      [13,11,10,12].each_with_index{|k,j|plat.call(13,66+j,7,1,k)}
      plat.call(3,40,11,11,a)
      plat.call(3,41,10,5,0)
      plat.call(4,43,6,2,7)
      plat.call(5,43,3,1,14)
      ligne.call(6,46,15,44,b)
      ligne.call(7,47,14,46,b)
      5.times do |j|
        ligne.call(0,51+j,6,52+j,1)
        ligne.call(6,52+j,15,59+j,[a,b,a,1,0][j])
      end
      ligne.call(0,51,6,51,c)
      ligne.call(6,51,14,57,b)
      plat.call(0,41,4,9,a)
      plat.call(0,47,6,4,b)
      plat.call(0,49,6,2,a)
      plat.call(0,50,5,1,0)
      plat.call(0,47,2,2,c)
      7.times do |j|
        plat.call(0,20+j*2,8+2*j,33-20-j*2,0)
        plat.call(0,21+j*2,7+2*j,33-21-j*2,a)
        plat.call(0,22+j*2,6+2*j,33-22-j*2,1)
        plat.call(6,23+j*2,2,33-23-j*2,a)
        plat.call(10,27+j,1,33-27-j,b)
      end
      8.times{|j|plat.call(0,33+j,23,1,[0,12,11,10,11,12,10,0][j])}
      5.times{|j|plat.call(j*4+1,36,2,1,13)}
      7.times do |j|
        plat.call(0,18+2*j,4,2,0)
        plat.call(0,19+2*j,3,2,11)
        plat.call(0,19+2*j,1,2,12)
        plat.call(0,31+j,8-j,1,0)
        plat.call(0,32+j,6-j,1,12)
        plat.call(0,33+j,[4-j,0].max,1,10)
      end
      plat.call(0,33,2,2,14)
      # Cornes en retour et protège-joues.
      15.times do |j|
        i=21+j
        y=36-j*j/14
        plat.call(i,y-4,1,11-j/2,0)
        plat.call(i,y-3,1,8-j/2,b)
        plat.call(i,y-2,1,7-j/2,a)
        plat.call(i,y,1,5-j/2,1)
      end
      disque(x+s*21,41,5,0)
      disque(x+s*21,41,4,a)
      disque(x+s*21,41,3,1)
      disque(x+s*21,41,2,b)
      plat.call(21,40,1,2,c)
    end
    u=x<160 ? 1 : -1
    [[14,26,10,31],[10,31,14,35],[14,35,12,38],[12,38,16,42],[13,34,19,32]].each do |a,b,c,d|
      fil(x+a*u+1,b,x+c*u+1,d,12)
      fil(x+a*u,b,x+c*u,d,0)
    end
    bronze(x-40,77,81,8)
    10.times{|i|r(x-37+i*8,81,3,1,11)}
  end

  def cite
    bandes(0,20,w,1,1,1,1,1,1,1,1)
    r(0,28,w,48,10)
    r(0,48,w,21,11)
    r(0,58,w,13,12)
    120.times{r(rand(w),rand(31..66),rand(2..13),1,[10,11].sample)}
    w.times do |x|
      z=(9*Math.cos(x*0.08)**2+5*Math.sin(x*0.2)+rand(4)).to_i
      r(x,16,1,9+z,0);r(x,25+z,1,rand(4),1)
    end
    16.times do |i|
      x=i*20+5
      y=rand(39..59)
      r(x,y,11,80,10);r(x+1,y,8,78,1)
      5.times{|j|r(x+4-j,y-10+2*j,2*j+2,2,1)}
      (y+3).step(73,5){|v|3.times{|j|r(x+2+2*j,v,1,2,[0,12,13].sample)}}
    end
    [101,211].each{|x|r(x-3,15,15,68,0);fusion(x,19,8,63)}
    # La porte du creuset et sa herse incandescente.
    15.times do |j|
      r(160-2*j,24+j,4*j+1,47,0)
      r(160-2*j,24+j,4*j+1,1,11)
      r(160-2*j,27+j,4*j+1,1,10)
    end
    bronze(126,40,69,7)
    [132,141,179,188].each do |x|
      [0,11,12,10,1,0].each_with_index{|c,j|r(x+j-3,47,1,28,c)}
      bronze(x-5,46,11,6)
    end
    [15,13,12,11].zip([11,0,12,7]).each{|d,c|disque(160,63,d,c);r(160-d,63,d*2+1,14,c)}
    fusion(150,57,21,18)
    5.times{|i|r(152+4*i,51,2,17,0)}
    6.times{|i|bandes(144-3*i,69+i*2,33+6*i,11,0)}
    [53,267].each{|x|effigie(x)}
    bandes(0,82,w,1,0)
    self
  end
  def roue(x,y,d)
    (-d..d).each do |i|
      (-d..d).each do |j|
        a=Math.atan2(j,i)
        z=Math.hypot(i,j)
        next if z>d-2 && (z>d || Math.cos(12*a)<0)
        next if z<d-6 && z>4 && Math.sin(a*4).abs*z>6
        p(x+i,y+j,z.between?(d-4,d-3) ? 0 : j>0 ? 11 : 2)
        p(x+i,y+j,12) if z.between?(d-5,d-4) && j>0
      end
    end
    [5,4,3,2,1].zip([0,11,12,10,0]).each{|b,c|disque(x,y,b,c)}
  end

  def galerie
    4.times do |i|
      x=i*64
      64.times do |k|
        y=33-Math.sqrt([0,26**2-(k-32)**2].max).round
        r(x+k,0,1,y,1);p(x+k,y,11);p(x+k,y+1,10)
        r(x+k,y-4,1,1,2)
      end
      bronze(x-7,1,15,7)
      r(x-5,8,11,34,0);r(x-4,8,2,34,2);r(x+4,8,1,34,11)
      if i.even?
        fusion(x-2,9,5,31)
      else
        roue(x,22,17)
      end
      5.times do |j|
        u=x+17+(i%2)*29
        v=j*8
        r(u,v,5,7,0);r(u+1,v+1,3,5,2);r(u+2,v+2,1,3,0)
        r(u+2,v+5,1,5,11)
      end
      26.times do |j|
        u=x+32+j-13
        v=34-(Math.sin(j/8.0)*9).to_i
        r(u,v,1,20,10);p(u,v,11)
      end
    end
    # Guetteurs gobelins dans les galeries occupées, derrière les chaînes.
    [32,101,161,217].each do |x|
      r(x-5,26,11,11,0)
      [ '   0000000   ', '  098888880  ', '0099999888800',
        '0988008800880', ' 080ee88ee00 ', '  088888880  ',
        '   0600060   ', '    08880    ' ].each_with_index do |row,j|
        row.chars.each_with_index{|c,k|p(x-6+k,21+j,c.hex) unless c==' '}
      end
      fil(x-6,32,x-10,34,9);fil(x+6,32,x+11,34,9)
      r(x+10,23,1,14,12);fil(x+10,20,x+8,25,5);fil(x+10,20,x+12,25,5)
    end
    bandes(0,37,w,10,11,10)
    self
  end

  def magma
    46.times do |y|
      r(0,y,w,1,y<14 ? 11 : 10)
      7.times{|i|r(rand(w),y,rand(2..12),1,[7,8,15,11,10,10,11].sample)}
    end
    24.times do
      x=rand(w);y=rand(7..44)
      d=rand(3..12)
      5.times{|j|r(x-j,y+j,d+2*j,1,[11,1,1,0,0][j])}
      r(x+1,y+1,d/2,1,2)
    end
    self
  end

  def parapet
    bandes(0,4,w,11,1,0)
    16.times do |i|
      x=i*32
      bronze(x-4,1,9,13)
      fil(x+5,12,x+16,6,0)
      fil(x+16,6,x+27,12,0)
    end
    self
  end

  def pont
    bandes(0,0,w,5,3,1,2,2,1,0,12,11,10,0,1,1,1,0,11,7)
    4.times do |j|
      x=j*32
      r(x,0,1,7,0)
      r(x+1,1,2,1,4)
      r(x+2,5,27,1,3)
      4.times{|i|r(x+7+i*5,11,3,3,0);r(x+7+i*5,13,3,1,11)}
      disque(x,10,5,0);disque(x,10,4,11);disque(x,10,3,10)
      r(x-2,8,5,3,12);r(x-2,8,5,1,13);p(x-1,8,14)
    end
    self
  end
end

dossier=ARGV[0] || File.expand_path('../../out/mines',__dir__)
FileUtils.mkdir_p(dossier)
plans={'horizon'=>[Mines.new(320,84,0).cite,1,0],
       'rue'=>[Mines.new(256,40,0).galerie,16,0],
       'pont'=>[Mines.new(128,46,0).magma,1,16],
       'rive'=>[Mines.new(512,13,10).parapet,16,0],
       'rempart'=>[Mines.new(128,17,0).pont,16,64]}
plans.each do |nom,(t,n,raccord)|
  File.open("#{dossier}/#{nom}.dat",'wb') do |f|
    decalage=Toile.new(t.w+raccord,t.h)
    n.times do |phase|
      t.l.each_with_index{|l,y|decalage.l[y]=(l.rotate(phase)*2).take(t.w+raccord)}
      decalage.export(f)
    end
  end
end
if ARGV[1]
  pal=%w[001 112 223 335 546 665 777 710 762 362 211 422 642 753 775 741]
  rgb=pal.map{|c|c.chars.map{|j|j.to_i*255/7}.pack('C*')}
  File.open(ARGV[1],'wb') do |f|
    f.write("P6\n320 200\n255\n")
    plans.each_value{|t,_,_|t.l.each{|l|f.write((l*3).take(320).map{|c|rgb.fetch(c)}.join)}}
  end
end
