require_relative '../../../../assets/valbrume/nain'
require_relative '../../animations/hybrid/boss'

# Le Kraken de Fer. Les pièces utilisent les coordonnées de l'arène,
# de sorte que leur décalage sur les plans de 16 pixels soit déjà connu.
class KrakenFer < Toile
  CUIVRE=[0,10,11,12,13,14]
  ACIER=[0,1,2,3,4,6]
  PEAU=[0,7,8,9,5]
  def initialize
    super(320,200)
  end

  def bosse(x,y,b,m=CUIVRE)
    m.each_with_index{|c,k|disque(x-k*b/(m.size*3),y-k*b/(m.size*2),b-(k*b)/(m.size-1),c)}
  end

  def tube(points,b,m=PEAU)
    m.each_with_index do |c,k|
      d=k*b/(m.size*2)
      points.each_cons(2){|(x,y),(u,v)|membre(x,y-d,u,v-d,b-k*b/(m.size-1),c)}
    end
  end

  def croc(x,y,u,v,b)
    n=[(x-u).abs,(y-v).abs].max
    n.times do |i|
      k=x+(u-x)*i/n;j=y+(v-y)*i/n;a=b*(n-i)/n
      disque(k,j,a+1,0);disque(k,j,a,2)
      fil(k-a,j,k,j,4);p(k-a,j,6)
    end
  end

  def socle
    # Une carapace de cloche de plongée, creusée par les embruns.
    [[211,107],[224,89],[246,85],[265,87],[285,103],[291,124]].each do |x,y|
      croc(248+(x-248)/2,120+(y-120)/2,x,y,8)
    end
    bosse(248,128,34,ACIER)
    bosse(247,126,31)
    [217,277].each do |x|
      bosse(x,125,11)
      bosse(x,125,8,ACIER)
      3.times{|k|r(x-4,121+k*4,9,2,0)}
      bosse(x,139,7)
      bosse(x,139,5,ACIER)
    end
    # Arêtes rayonnantes et boulons du hublot.
    (-6..6).each do |i|
      a=i*0.26
      x=245+(Math.sin(a)*31).round
      y=123-(Math.cos(a)*29).round
      fil(x,y,245,123,10);fil(x+1,y,246,123,12)
      bosse(x,y,2,ACIER)
    end
    bosse(245,119,24)
    disque(245,117,20,0)
    disque(245,117,19,1)
    disque(245,117,18,0)
    (-7..7).each do |i|
      a=i*0.4
      x=245+(Math.sin(a)*22).round
      y=119-(Math.cos(a)*22).round
      bosse(x,y,2,ACIER)
    end
    [-1,1].each do |s|
      [10,12,13,14].each_with_index{|c,i|fil(245,99-i,245+s*16,94-i,c)}
      fil(245+s*17,132,245+s*9,139,12)
      fil(245+s*17,133,245+s*9,140,13)
    end
    bosse(245,96,4);bosse(245,96,2,ACIER)
    # Les mors protègent la bouche sous l'œil.
    disque(245,152,14,0)
    disque(245,152,10,10)
    r(239,149,13,6,0)
    r(235,143,21,17,0)
    5.times do |k|
      x=235+4*k
      n=k.even? ? 8 : 5
      r(x,144,3,n-2,4);r(x,144,2,n-1,5);r(x,144,1,n,6)
      p(x+1,144,2);p(x+2,144,1)
      r(x+1,157,3,3,4);r(x+1,156,2,4,5);r(x+1,155,1,5,6)
    end
    r(236,142,18,1,13)
    r(238,161,15,1,13)
    r(240,162,11,1,12)
    3.times{|k|r(241+3*k,153,2,1,11)}
    [1,-1].each do |s|
      x=245+s*17
      tube([[x,138],[x+5*s,146],[x+4*s,158],[x-3*s,155]],5,CUIVRE)
      croc(x-3*s,155,x-8*s,150,3)
      tube([[x+7*s,143],[x+17*s,149],[x+18*s,162],[x+10*s,173],[x,176],[x-5*s,172],[x-4*s,166]],8)
      5.times{|i|bosse(x+(i*4-1)*s,181-i*i,2)}
      tube([[x+9*s,149],[x+12*s,155],[x+10*s,162],[x,167],[x-9*s,171],[x-10*s,178],[x-4*s,182]],5)
      tube([[x+10*s,153],[x+21*s,155],[x+26*s,165],[x+34*s,168],[x+36*s,163]],5)
      bosse(x+35*s,162,4)
      4.times{|i|bosse(x+(10+i*5)*s,156+i*4,2)}
    end
    # Écume au ras du ponton.
    9.times do |i|
      x=198+i*11
      r(x,185,10,1,7);r(x+3,184,6,1,3)
      r(x+2,183,3,1,4);p(x+1,182,5)
    end
    self
  end

  attr_reader :spine

  def fouet(i)
    x,y=[[185,99],[170,116],[165,132],[165,151],[165,174]].fetch(i)
    points=[[222,145],[209,143],[201,132+i*6],[x+15,y+9-i*5],[x,y]]
    @spine=points
    points[1...-1].each{|u,v|bosse(u,v+5,3)}
    bosse(x,y,13)
    bosse(x,y,10,ACIER)
    bosse(x-2,y-2,8)
    bosse(x-2,y-2,4,ACIER)
    r(x-1,y+3,4,1,13);r(x+3,y,2,3,12)
    8.times do |k|
      a=k*Math::PI/4
      bosse(x+(11*Math.cos(a)).round,y+(11*Math.sin(a)).round,2,ACIER)
    end
    self
  end

  def queue(i)
    x=272+4*i
    points=[[268,151],[287,145],[296,132],[295,111+i*4],[x+8,99+i*5],[x,101+i*5],[x-2,109+i*5]]
    @spine=points
    points.drop(2).each{|u,v|bosse(u,v+4,2)}
    bosse(x-2,109+i*5,4)
    self
  end

  def regard(i)
    disque(245,117,17,0)
    disque(245,117,16,11)
    disque(244,116,15,12)
    disque(243,115,13,15)
    disque(242,115,10,13)
    disque(242,115,8,14)
    16.times do |n|
      a=n*Math::PI/8
      fil(245+(8*Math.cos(a)).round,117+(8*Math.sin(a)).round,
          245+(13*Math.cos(a)).round,117+(13*Math.sin(a)).round,n.even? ? 12 : 14)
    end
    21.times do |j|
      a=[(10-(j-10).abs)/2,3].min
      r(241-a,105+j,2*a+1,1,0)
    end
    disque(237,110,3,6);p(239,114,6);p(249,120,6)
    (-16..16).each do |u|
      a=Math.sqrt(16**2-u**2).floor
      h=[a,[14,6,0][i]+u.abs/5].min
      h=0 if i==2
      [-1,1].each do |s|
        (h..a).each{|v|p(245+u,117+s*v,[0,10,13,12,11,10][(v-h)%6])}
      end
    end
    self
  end
end

def pieces_kraken
  pieces=[KrakenFer.new.socle]
  5.times{|i|pieces << KrakenFer.new.fouet(i)}
  3.times{|i|pieces << KrakenFer.new.queue(i)}
  3.times{|i|pieces << KrakenFer.new.regard(i)}
  BossLayers.paint('kraken',pieces,pieces.map(&:spine))
  total=pieces.sum do |t|
    t.l.each_with_index.sum do |l,y|
      l.each_with_index{|c,x|raise "Out of bounds #{x} #{y}" if c>=0 && (!x.between?(144,303) || !y.between?(84,187))}
      l.each_slice(16).count{|b|b.any?{|c|c>=0}}
    end
  end
  raise "Kraken budget exceeded: #{total}" if total>1950
  pieces
end
