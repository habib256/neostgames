# Forteresse des Marées. L'horizon est fixe, la flotte, la houle,
# les chaînes d'amarrage et le plancher ont chacun leur défilement.
require_relative '../../../../assets/valbrume/nain'
require 'fileutils'
Dir.chdir(File.expand_path('../..',__dir__))
FileUtils.mkdir_p('out/port')
srand(8748)

class Port < Toile
  def bande(x,y,couleurs,h)
    couleurs.each_with_index{|c,i|r(x+i,y,1,h,c)}
  end

  def degrade(y,largeur,encres)
    encres.each_with_index{|c,i|r(0,y+i,largeur,1,c)}
  end

  def ciel
    [0,1,7,3,4,5].each_with_index do |c,i|
      y=[0,24,36,47,56,62][i]
      r(0,y,w,h-y,c)
      next if i.zero?
      w.times{|x|p(x,y+(x%2)-2,c) if x.even?;p(x,y-1,c) if x.odd?}
    end
    93.times{p(rand(w),rand(16..46),[2,3,4,5].sample)}
    # La lune soulève un liseré d'écume au-dessus des récifs.
    disque(206,46,26,3)
    disque(206,46,23,4)
    disque(206,46,21,5)
    disque(206,46,20,6)
    [[194,42,4],[210,32,3],[205,34,2],[199,55,5],[193,49,2],[215,43,1]].each do |x,y,b|
      disque(x,y,b,5);disque(x+1,y,b-1,6)
    end
    [[6,35,51],[66,51,65],[230,38,28],[270,45,54],[174,55,30],[239,58,50],[286,27,42]].each do |x,y,d|
      d.times do |i|
        z=(Math.sin(i*3.14/d)*4+Math.sin(i*0.34)*2+Math.cos(i*0.6)+rand(2)).round
        next if z<0
        r(x+i,y-z,1,z+1,1);p(x+i,y+1,3)
      end
      6.times{|k|r(x+rand(d)-9,y+rand(-2..3),rand(4..23),1,k<4 ? 1 : 4)}
    end
    [[231,47],[239,42],[249,48],[58,57],[68,53]].each do |x,y|
      fil(x-3,y-1,x,y+1,0);fil(x,y+1,x+3,y-1,0)
    end
    w.times do |x|
      y=69+(Math.sin(x*0.14)*3).floor+rand(3)
      r(x,y,1,20,3)
      r(x,y+3,1,20,7)
      r(x,77,1,7,0)
    end
  end

  def recif(x,y,d)
    d.times do |i|
      k=x+i-d/2
      v=y+((i-d/2)**2*40/d**2)+rand(3)
      r(k,v,1,42,0)
      r(k,v,1,rand(1..10),[1,2,7,3,1,7][i%6])
      p(k,v,4) if i.even?
    end
  end

  def tour(x,y,d,phare=false)
    r(x-d,y,d*2+1,80-y,0)
    r(x-d+1,y+1,d,76-y,1)
    r(x+1,y+1,d-1,76-y,2)
    r(x+d-2,y+2,2,76-y,3)
    r(x+d,y+2,1,76-y,4)
    (y+5).step(71,5) do |v|
      r(x-d+1,v,2*d-1,1,1)
      p(x+d-1,v-1,4)
      (-d+3).step(d-2,4){|k|r(x+k,v-3,1,3,rand(3)==0 ? 15 : 0)}
    end
    r(x-d-2,y,d*2+5,4,0)
    r(x-d-1,y+1,d*2+3,1,4)
    r(x-d-1,y+2,d*2+2,1,2)
    if phare
      r(x-d+1,y-6,2*d-1,6,0)
      r(x-d+2,y-5,2*d-3,4,15)
      r(x,y-5,1,4,14)
      r(x-d+1,y+7,2*d-1,3,11)
      r(x+1,y+7,d-1,3,12)
      y-=6
    end
    (0..d+1).each do |a|
      r(x-a,y-2*(d+1-a),a*2+1,2,0)
      r(x+1,y-2*(d+1-a),a,2,7)
      p(x+a,y-2*(d+1-a),3)
    end
    v=y-2*d-2
    r(x,v-6,1,7,0);p(x,v-6,14)
    r(x-7,v-5,7,2,11);r(x-4,v-5,4,1,13)
  end

  def citadelle
    ciel
    # Viaduc en dos d'âne et cascades sous les portes d'écluse.
    11.times do |i|
      x=6+28*i
      y=60+((x-150).abs/24)
      r(x,y,28,5,0);r(x,y,28,1,4);r(x,y+2,28,1,2)
      4.times{|k|r(x+7*k,y-2,3,2,1)}
      28.times do |j|
        a=(Math.sqrt([121-(j-14)**2,0].max)).round
        r(x+j,y+4,1,a.zero? ? 20 : 11-a,0)
        p(x+j,y+14-a,3) if a>0
      end
    end
    [90,174].each do |x|
      14.times do |j|
        r(x+j,64,1,20,[3,4,3,7,4][j%5])
        r(x+j,64+rand(11),1,rand(5),5)
        disque(x+j,81,rand(2..4),4)
      end
    end
    [[18,57,4],[265,55,5,true],[293,61,4],[60,54,4],
     [97,51,5],[152,43,6],[129,38,7],[114,48,5],[167,53,4],[139,53,5]].each{|a|tour(*a)}
    [[20,71,48],[265,72,49],[296,73,30],[56,69,34],[130,63,82]].each{|a|recif(*a)}
    r(119,56,23,14,0);r(120,58,20,2,3)
    6.times{|i|r(119+4*i,54,3,4,2)}
    [4,3,2].each{|a|disque(130,65,a,[0,0,15,0,2][a]);r(130-a,65,2*a+1,5,[0,0,15,0,2][a])}
    [124,136].each{|x|bande(x,57,[1,3,2],14)}
    4.times{|i|r(123-i,70+i,15+2*i,1,2)}
    # Ressac continu au pied des falaises. La mer reprend cette teinte
    # sur la première ligne mobile, sans dépendance à la phase d'entrée.
    92.times do
      x=rand(w)
      r(x,rand(78..82),rand(2..7),1,[7,7,3].sample)
    end
    r(0,83,w,1,7)
    self
  end

  def voile(x,y,d,h,c)
    h.times do |j|
      a=(Math.sin(j*Math::PI/h)*3).round
      (-d..d).each do |i|
        v=y+j+(i*i*2/d**2)
        p(x+i-a,v,i==-d || j==h-1 ? 0 : i==d || j==0 ? c.last : c[(i+d)*(c.size-1)/(2*d)])
      end
    end
  end

  def navire(x,rouge)
    # Trois mâts, voiles gonflées vers bâbord, château arrière à lanternes.
    [-23,1,21].each_with_index do |k,i|
      u=x+k; y=[9,2,8][i]; d=[9,12,8][i]
      fil(u,y,x-45,24,1);fil(u,y,x+33,27,1)
      r(u,y,1,33-y,0);r(u-9,y,9,2,11);r(u-6,y,6,1,13)
      r(u-2,y+3,5,2,0)
      c=rouge ? [10,11,11,12,13] : [1,2,3,3,4]
      voile(u,y+5,d-3,5,c)
      voile(u,y+12,d,12-y/2,c)
      [5,12].each{|j|r(u-d-2,y+j,2*d+5,1,0)}
      if i==1
        r(u-3,y+14,2,7,14);r(u-5,y+16,6,2,14)
      end
    end
    fil(x-47,22,x-28,32,0);fil(x-46,22,x-28,31,10)
    r(x+16,23,20,7,0);r(x+18,24,17,1,12)
    5.times{|i|r(x+18+i*3,26,2,2,15)}
    r(x-34,27,15,4,0)
    8.times do |j|
      r(x-38+j,29+j,76-2*j,1,[10,13,0,1,1,10,0,0][j])
    end
    13.times{|i|r(x-29+i*5,32,2,2,0);p(x-29+i*5,32,12)}
    r(x+34,19,1,9,0);disque(x+34,21,2,10);r(x+33,20,2,3,15)
  end
  def flotte
    degrade(0,w,[7,3,7,7,3,3,3,2,3,3,3,3,3,3,3,3,3,3,3,3,3,3])
    75.times{|i|r(rand(w),rand(1..20),rand(2..9),1,[7,7,2,3,4].sample)}
    7.times do |i|
      x=i*36
      v=rand(7..12)
      fil(x,19,x+9,v,7);r(x+9,v,1,20-v,7)
      r(x+4,v+2,10,3,7);r(x+2,v+5,14,4,7)
      r(x+9,v,4,1,0)
      r(x-2,18,24,4,7)
    end
    degrade(22,w,[7,3,7,7,8,7,7,7,8,7,7,7,7,7,7,7,7,7])
    navire(40,false);navire(183,true)
    # Grue de carénage et son palan.
    x=115
    bande(x,11,[0,2,1,0],24)
    fil(x,9,x+19,19,0);fil(x,10,x-21,25,0)
    fil(x+9,26,x-23,19,0);fil(x,31,x-14,22,0)
    r(x-22,19,1,10,0);r(x-24,28,5,3,10)
    r(x-8,30,17,5,0);r(x-8,30,17,1,12)
    disque(x,19,6,0);disque(x,19,5,11);disque(x,19,4,1)
    fil(x-3,16,x+3,22,12);fil(x-3,22,x+3,16,12);p(x,19,5)
    48.times{|i|r(rand(w),37+rand(3),rand(2..7),1,[3,8,7].sample)}
    self
  end
  def houle
    46.times do |y|
      r(0,y,w,1,y<13 ? 7 : 0)
      9.times{|i|r(rand(w),y,rand(1..10),1,[7,7,2,1,7,7,3][(y+i)%7])}
      r(44+rand(-9..4),y,rand(2..12),1,[4,3,7,3,8].sample) if y<28
      r(86+rand(-4..5),y,rand(2..8),1,[11,12,10].sample) if y<22 && y.even?
    end
    6.times do |i|
      x=rand(w)
      y=rand(16..38)
      fil(x,y,x+7,y-2,3);fil(x+7,y-2,x+10,y-2,4)
      r(x+11,y-1,4,1,2)
    end
    self
  end
  def quai
    8.times do |i|
      x=i*64
      32.times do |k|
        j=k*2; y=3+(4*Math.sin(j*Math::PI/64)).round
        r(x+j,y,3,3,0);r(x+j,y,2,1,k.odd? ? 2 : 3)
        p(x+j,y+1,1) if k.even?
      end
      bande(x-4,2,[0,12,11,10,10,11,10,1,0],11)
      r(x-5,1,11,3,0);r(x-4,1,9,1,4);r(x-4,2,9,1,2)
      r(x-5,6,11,3,0);r(x-4,6,9,1,3)
      if [0,3,7].include?(i)
        n=x+12
        r(n,3,14,10,0);r(n+1,4,12,9,10)
        r(n+1,4,12,1,12)
        fil(n+1,11,n+11,4,11);fil(n+1,12,n+11,5,11)
      end
    end
    self
  end
  def bois
    degrade(0,w,[2,12,11,11,10,11,0,10,10,10,10,0,2,1,0,0,0])
    48.times{|i|r(rand(w),rand(2..5),rand(2..12),1,[10,11,11].sample)}
    4.times do |i|
      x=i*32
      r(x,1,1,6,0)
      r(x+2,2,1,2,10);p(x+2,2,4)
      x+=14
      r(x,7,3,5,0);r(x+1,7,1,4,2)
      r(x+3,7,25,1,11);r(x+3,10,25,1,1)
      3.times{|j|p(x+5+j*8,9,11)}
      disque(x+1,13,3,0);disque(x+1,13,2,11)
      r(x,11,3,1,13);r(x,12,2,1,12);p(x,12,14);p(x+1,13,10)
    end
    self
  end
end

ciel=Port.new(320,84,0).citadelle
rue=Port.new(256,40,4).flotte
mer=Port.new(128,46,7).houle
rive=Port.new(512,13,0).quai
bois=Port.new(128,17,0).bois
{'horizon'=>[ciel,1,0],'rue'=>[rue,16,0],'pont'=>[mer,1,16],
 'rive'=>[rive,16,0],'rempart'=>[bois,16,64]}.each do |nom,(t,n,raccord)|
  File.open("out/port/#{nom}.dat",'wb') do |f|
    decalage=Toile.new(t.w+raccord,t.h)
    n.times do |phase|
      t.l.each_with_index{|l,y|decalage.l[y]=(l.rotate(phase)*2).take(t.w+raccord)}
      decalage.export(f)
    end
  end
end
if ARGV[0]
  pal=%w[001 112 223 246 467 677 777 012 133 362 211 422 642 753 775 752]
  rgb=pal.map{|c|c.chars.map{|j|j.to_i*255/7}.pack('C*')}
  File.open(ARGV[0],'wb') do |f|
    f.write("P6\n320 200\n255\n")
    [ciel,rue,mer,rive,bois].each do |t|
      t.l.each{|l|f.write((l*3).take(320).map{|c|rgb.fetch(c)}.join)}
    end
  end
end

# Au large, la lune et les crêtes des vagues remplacent les tours du port.
large=Port.new(320,84,0)
large.ciel
large.r(0,77,320,7,7)
File.open('out/port/large.dat','wb'){|f|large.export(f)}
