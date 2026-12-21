# Le phare, le beffroi et la traversée. Une palette de crépuscule commune
# aux quatre plans pour conserver les couleurs du nain et de la nef.
require_relative 'depart'
require_relative '../../../../sdk/tools/pack'

class Phare < Toile
  def initialize
    super(320,200,0)
    @rng=Random.new(912)
  end

  def titre(y,s,c=14,z=1)
    x=160-(s.size*6-1)*z/2
    texte(l,x+1,y+1,s,z,0)
    texte(l,x,y,s,z,c)
  end

  def mer(lune=82)
    [[16,1],[52,2],[77,3],[91,4],[101,5],[109,13],[115,12],[119,11],[122,2],[136,7],[156,1]].each{|y,c|r(0,y,320,190-y,c)}
    62.times do
      x=@rng.rand(320);y=@rng.rand(17..80)
      p(x,y,5)
      if y%9==0
        fil(x-1,y,x+1,y,6);fil(x,y-2,x,y+2,6)
      end
    end
    [24,22,20].zip([3,5,14]).each{|a,c|disque(lune,68,a,c)}
    [[15,84,66],[74,79,31],[98,90,52],[144,72,48],[233,86,67],[255,56,52]].each do |x,y,w|
      7.times{|i|r(x+i*3,y+@rng.rand(6),@rng.rand(9..w),1,i.even? ? 4 : 5)}
    end
    320.times do |x|
      h=(18*Math.cos(x*0.037)+5*Math.sin(x*0.125)).to_i
      r(x,122-h,1,h,3) if h>0
      r(x,123-h/2,1,h/2,1) if h>1
    end
    94.times{|i|r(@rng.rand(303),@rng.rand(124..188),@rng.rand(3..17),1,i%4==0 ? 3 : 8)}
    60.times do |i|
      a=i/3+4
      r(lune+@rng.rand(-a..a)-4,123+i,4+i%9,1,[5,13,14,4,3][i%5]) unless i%4==0
    end
    [123,154].each{|x|fil(x-4,56,x,58,0);fil(x,58,x+4,55,0)}
    self
  end

  def pierre(x,y,w,h,c)
    r(x,y,w,h,0)
    r(x+1,y+1,w-2,h-2,c)
    r(x+2,y+1,w-4,1,c+1)
    r(x+2,y+h-2,w-3,1,1)
  end

  def entree
    mer
    # Tour conique en appareil décalé, salle vitrée et galerie de fer.
    13.times do |j|
      a=35+j*2
      6.times do |k|
        x=235-a+k*a/3
        pierre(x,54+j*10,a/3+1,10,[3,3,2,2,1,1][k])
      end
    end
    3.times do |i|
      x=235+i*2;y=67+i*16
      r(x-3,y,7,12,0);r(x-2,y+2,3,8,12);r(x-2,y+2,1,6,14)
    end
    14.times{|i|r(233-2*i,16+i,5+4*i,1,1);p(233-2*i,16+i,5)}
    r(204,30,63,18,0)
    6.times{|i|r(206+i*10,31,8,16,12);r(207+i*10,32,6,13,13)}
    disque(235,39,9,14);disque(235,39,5,6)
    13.times{|i|r(188+i*8,42,2,12,0)}
    [42,48,53,55].each{|y|r(187,y,99,2,0)}
    r(189,53,94,1,5)
    2.times do |i|
      x=197+i*76
      r(x-1,122,4,19,0);disque(x,124,7,11);disque(x,123,4,13);disque(x,122,2,14)
    end
    [34,31,26,23,20].zip([0,4,1,11,13]).each{|a,c|disque(235,144,a,c);r(235-a,144,2*a+1,40,c)}
    9.times{|i|a=i*Math::PI/8;fil(235+(24*Math.cos(a)).round,144-(24*Math.sin(a)).round,235+(34*Math.cos(a)).round,144-(34*Math.sin(a)).round,0)}
    r(232,122,6,61,14)
    [0,1,2,3].each{|i|r(207+i*2,174+i*3,56-i*4,2,12)}
    6.times{|i|x=i*32;r(x,156,5,27,0);r(x,155,6,2,4)}
    [160,169].each{|y|r(0,y,176,2,1);r(0,y,176,1,4)}
    16.times{|i|pierre(i*20,183,20,9,2)}
    titre(3,'THE LIGHTHOUSE')
    self
  end

  def beffroi
    mer
    # Une grande arcade ouverte sur la pleine mer.
    15.times do |i|
      [0,1].each do |k|
        3.times{|j|pierre(k*254+j*22,16+i*11,22,11,1+(j==1 ? 1 : 0))}
      end
    end
    50.times do |i|
      a=Math.sqrt(10000-(100-i)**2).to_i
      r(56,i+16,104-a,1,1);r(160+a,i+16,104-a,1,1)
    end
    [57,249].each do |x|
      r(x,22,14,159,0);r(x+1,22,10,159,10);r(x+8,22,3,159,12)
      [63,155].each{|y|r(x-3,y,20,6,1);r(x-2,y,18,2,4)}
    end
    r(35,25,249,16,0);r(36,26,247,11,10);r(38,27,244,2,12)
    12.times{|i|r(46+20*i,31,3,3,4)}
    [165,195].each{|x|r(x,37,8,21,0);r(x+1,38,3,19,12);r(x+2,38,1,19,14)}
    8.times{|i|r(i*40,181,39,9,10);r(i*40,181,39,2,13);r(i*40+2,186,32,1,11)}
    r(0,190,320,10,0)
    [0,1].each{|i|pierre(85+i*33,170,33,12,2)}
    self
  end

  def self.cloche
    t=Toile.new(112,112)
    t.disque(56,12,12,0);t.disque(56,12,10,13);t.disque(56,12,6,10)
    86.times do |j|
      a=(j<20 ? 8+Math.sqrt(400-(20-j)**2) : 28+((j-20)/15.0)**2).round
      (-a..a).each do |i|
        v=(i+a)*32/(2*a)
        c=[0,10,11,12,13,14,14,13,13,12,12,12,12,12,12,11,11,11,11,11,11,10,10,10,10,10,11,11,12,13,12,10,0][v]
        c=[0,14,13,11,10,0][j%6] if j.between?(24,29)||j.between?(78,83)
        t.p(56+i,12+j,i.abs==a ? 0 : c)
      end
    end
    t.disque(56,100,10,0);t.disque(56,100,8,11);t.disque(53,97,4,13)
    [19,17,15].zip([10,13,11]).each{|a,c|t.disque(56,62,a,c)}
    t.r(54,58,4,15,13);t.r(46,53,20,8,13);t.r(47,54,18,2,14)
    t
  end

  def adieu
    mer(180)
    r(0,0,320,37,0)
    titre(5,'VALBRUME II',14,3)
    r(42,32,236,1,11);disque(160,32,3,13)
    # La voile blanche suit celle des ravisseurs.
    [[depart(:bram){|t|t},35,53,122],[depart(:eira){|t|t},234,76,77]].each do |t,x,y,w|
      (104*w/160).times{|v|w.times{|u|c=t.l[v*160/w][u*160/w];p(x+u,y+v,c) if c>=0}}
    end
    r(0,148,320,52,0)
    titre(154,'BRAM WILL CROSS THE SEA',14)
    titre(166,'TO FIND HIS BELOVED EIRA.',6)
    titre(186,'VALBRUME   -   THE END',13)
    self
  end

  def self.plans
    [new.entree,new.beffroi,new.mer,new.adieu].each_with_index.map do |fond,k|
      f=StringIO.new(''.b)
      fond.export(f)
      cloche.export(f,true) if k==1
      code=RaidPack.compresse(f.string,lazy:true)
      puts "Lighthouse #{k}: #{f.size} -> #{code.size}"
      code
    end
  end

  # Le bracelet se trouve à (53,79). Seize tailles de voile conduisent
  # le regard du premier plan jusqu'à la ligne de fuite.
  def self.fuite
    t=depart(:eira){|image|image}
    f=StringIO.new(''.b)
    poses=[112,100,88,76,64,56,48,42,36,32,28,24,20,16,12,8].each_with_index.map do |w,i|
      h=(73*w+56)/112
      b=Toile.new((w+15)/16*16,h)
      h.times{|y|w.times{|x|b.p(x,y,t.l[31+y*73/h][x*112/w])}}
      # La référence verticale suit le bracelet, même dans le roulis.
      entree=[f.size+16*8,(53*w/112),b.w/16,h-1]
      b.export(f,true)
      entree
    end
    brut=poses.flatten.pack('n*')+f.string
    # Rotation autour de l'attache, sans déplacement de la poutre.
    cl=cloche
    [0.06,0.13].each do |angle|
      v=Toile.new(112,112)
      112.times do |y|
        112.times do |x|
          u=((x-56)*Math.cos(angle)-y*Math.sin(angle)+56).round
          j=((x-56)*Math.sin(angle)+y*Math.cos(angle)).round
          v.p(x,y,cl.l[j][u]) if u.between?(0,111) && j.between?(0,111)
        end
      end
      v.export(StringIO.new(brut,'ab'),true)
    end
    brut
  end

  def self.banque
    cale=fuite
    parts=plans+[RaidPack.compresse(cale,lazy:true)]
    pos=20
    index=parts.map{|s|debut=pos;pos+=s.size;[debut,s.size]}
    data=index.flatten.pack('n*')+parts.join
    data << "\0"*(-data.size%512)
    raise 'Finale offset out of range' if index.any?{|offset,n|offset>=32768 || n>=65536}
    raise 'Finale exceeds actor memory'  if data.size>File.size('out/horde.dat') || cale.size>File.size('out/horde.blc')
    somme=data.each_byte.reduce(0){|s,b|(((s<<1)|(s>>31))+b)&0xffffffff}
    File.write('out/phare.i',"TaillePhare equ #{data.size}\nSommePhare equ $#{somme.to_s(16)}\nTailleFuite equ #{cale.size}\nCloches equ Motifs+#{cale.size-2*7840}\n")
    data
  end
end
