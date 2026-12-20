require_relative '../../../assets/valbrume/nain'

require_relative '../animations/hybrid/render'
require_relative 'assauts'

# Mémoriser aussi les pixels masqués. Lors d'une rotation, le raster
# peut alors faire repasser la lame sous la visière sans trou.
module PlansGobelin
  include HybridBones
  attr_reader :plans, :joints

  def pivot(nom,x,y,z)
    (@joints ||={})[nom]={x:x,y:y,z:z}
  end

  def plan(nom,x,y,z)
    pivot(nom,x,y,z)
    @strokes=[]
    (@plans ||={})[nom]=@strokes
  end

  def p(x,y,c)
    @strokes << [x%w,y,c] if @strokes && !@drawing_bone && y.between?(0,h-1)
    super
  end
end

# Brisecroc. Le bandeau rouge et la boucle de cuivre restent visibles
# même quand la rondache protège le torse.
class Gobelin < Toile
  include PlansGobelin
  def self.hybride(poses)
    rigs=poses.map do |p|
      plans=p.plans.to_h do |name,ink|
        joint=p.joints.fetch(name)
        [name,p.local_strokes(ink,joint[:x],joint[:y])]
      end
      {plans:plans,joints:p.joints}
    end
    Hybrid.render('goblin',poses,rigs)
  end

  attr_reader :centre
  def initialize
    super(64,48)
  end

  # Profil gauche. La lumière froide vient du haut, les reflets de
  # cuivre du bas. Les chiffres sont les indices de la palette ST.
  TETE=[
    '          0000000',
    '        005a5433200        00',
    '       05a5433228210     00e0',
    '      05443322198210   00fe0',
    '      0998b777799860000fed0',
    '     009b6666b66660fed87d0',
    '    0ffeeddccccc00ed876c0',
    '    0edc0000deedcdd76cc0',
    '   0fe0aa00cfdcccdc6dc0',
    '  0fed0b000eeddccdc0c0',
    ' 0ffedcccdfeccddcdc00',
    '0feedc0ddedcca00dcc0',
    '0edc0000000009a0cc0',
    '0000a000bb0a0a9dc0',
    '   09c0bb66099edc0',
    '   0feeeeeedddcc0',
    '    0edddccddcc0',
    '     0cccccc000',
    '      000000'
  ]
  EPAULE=[
    '      00    0',
    '    00a0  090',
    '  00459000580',
    ' 05aa43332200',
    '0a54409802210',
    '044309a982110',
    '0322207601100',
    '0a98898988760',
    '097667667660',
    ' 0000000000'
  ]
  def tete(x,y,k,ko,oreille,vent,angle)
    plan(:head,x,y,-1)
    # Les deux pans de tissu passent derrière l’oreille.
    [0,6,11,7].each_with_index do |c,i|
      fil(x+4,y-6+i,x+11,y-6+i+vent/3,c)
      fil(x+11,y-6+i+vent/3,x+18,y-4+vent+i,c)
    end
    TETE.each_with_index do |l,j|
      l.chars.each_with_index do |c,i|
        next if c==' '
        pli=([i-18,0].max*oreille/10.0).round
        p(x+i-11,y+j-9+pli+((i-11)*angle/12.0).round,c.hex)
      end
    end
    r(x-4,y-1,2,2,0) if ko || k==13
    # Anneau de bronze, reflet ponctuel sous le lobe.
    r(x+8,y,3,4,0);r(x+8,y,1,3,9);p(x+9,y+3,8)
    p(x+10,y+2,7);p(x+8,y+1,10)
  end

  PAS=[[-8,0],[-6,0],[-4,0],[-2,0],[0,0],[2,0],[4,0],[6,0],
       [8,0],[9,1],[8,3],[6,5],[2,6],[-3,5],[-6,3],[-8,1]]
  def jambe(b,v,x,y,loin)
    # Deux segments de longueur constante tant que le pied reste en appui.
    dx=x-b;dy=y-3-v
    distance=[Math.hypot(dx,dy),1].max
    flexion=Math.sqrt([8.5**2-distance**2/4,0].max)
    u=((x+b)/2.0-dy*flexion/distance).round
    j=[((v+y-3)/2.0+dx*flexion/distance).round,39].min
    plan(loin ? :farKnee : :nearKnee,u,j,loin ? -6 : -4)
    pivot(loin ? :farFoot : :nearFoot,x,y,loin ? -5 : -3)
    membre(b,v,u,j,3,0);membre(u,j,x,y-3,2,0)
    membre(b,v,u,j,2,loin ? 1 : 3)
    membre(u,j,x,y-3,1,loin ? 12 : 13)
    r(u-2,j-1,5,2,loin ? 2 : 4)
    r(x-3,y-5,6,6,0);r(x-6,y-2,6,3,0)
    r(x-2,y-4,4,3,6);r(x-3,y-5,5,1,loin ? 6 : 8)
    r(x-5,y-2,3,1,loin ? 2 : 7)
    r(x-4,y-3,4,1,loin ? 3 : 4);p(x-2,y-5,9)
    p(u-1,j-1,loin ? 3 : 5);p(u+1,j,7)
  end

  # Poignée et pointe décrivent un arc, puis la lame se tend à l’horizontale.
  LAME=[[24,29,9,18],[26,29,13,16],[29,27,19,12],[32,24,28,6],
        [35,21,39,4],[36,19,44,3],[33,20,30,2],[26,22,12,10],
        [19,24,1,24],[20,25,3,31],[22,27,7,37],[25,28,11,39],
        [26,29,9,35],[26,30,8,29],[25,30,8,24],[24,29,9,20]]
  def lame(x,y,u,v)
    pivot(:tip,u,v,u>x ? -2 : 5)
    dx=u-x;dy=v-y
    membre(x,y,[u,2].max,v,1,0)
    # Dos sombre et tranchant poli du coutelas.
    fil(x,y,u,v,5)
    12.times do |i|
      a=x+dx*(i+3)/17;b=y+dy*(i+3)/17
      p(a-dy/14,b+dx/14,i.between?(6,8) ? 10 : 4)
    end
    14.times do |i|
      a=x+dx*i/17;b=y+dy*i/17
      p(a+dy/16,b-dx/16,3)
    end
    p(u,v,10)
    a=x+dx/5;b=y+dy/5
    fil(a-dy/5,b+dx/5,a+dy/5,b-dx/5,8)
    disque(x,y,3,0);disque(x,y,2,13);r(x-1,y-1,3,1,15)
  end

  def ecu(x,y,largeur)
    plan(:shield,x,y,6+largeur/3.0)
    if largeur<9
      (-9..9).each do |j|
        a=(Math.sqrt(81-j*j)*largeur/9).round
        r(x-a,y+j,2*a+1,1,0)
        r(x-a+1,y+j,2*a-1,1,3) if a>0
        p(x-a+1,y+j,9) if a>1
      end
      return
    end
    [0,8,6,0,3,2].each_with_index{|c,i|disque(x,y,9-i,c)}
    [-1,1].each do |s|
      p(x+s*8,y,10);p(x,y+s*8,10)
      fil(x,y-5,x+s*4,y,4);fil(x+s*4,y,x,y+5,1)
    end
    disque(x,y,3,0);disque(x,y,2,7);r(x-1,y-1,2,1,10)
  end

  # Fuite vers la gauche dans la banque source. Le titre la retourne.
  # Pied au sol pendant six poses de deux pixels puis suspension.
  FUITE=[[-6,0],[-4,0],[-2,0],[0,0],[2,0],[4,0],[6,1],[9,4],
         [11,7],[10,9],[7,10],[3,9],[-2,8],[-7,6],[-10,4],[-9,2]]
  def pose(rang,k)
    a=k*Math::PI/8
    b=34+Math.sin(a).round;v=30+Math.sin(a).round
    sx=b-2+Math.sin(a-0.45).round;sy=21+(1.6*Math.sin(a)).round
    x=24+(2*Math.sin(a-0.4)).round;y=29+(2*Math.sin(a-0.6)).round
    u=x-15;z=y-11+(3*Math.sin(a-0.8)).round
    angle=pas=leve=arriere=0
    retard=Math.sin(a-0.9).round
    case rang
    when 7..10
      b,v,sx,sy,ex,ey,x,y,u,z,pas,leve,angle=Assauts::COUTELAS.values.fetch(rang-7).fetch(k)
      retard=[0,1,-1,0].fetch(k)
    when 6
      # Désarmé, tête en avant, les bras lancés en opposition.
      v=[30,31,31,30,29,28,27,28][k%8]
      sx=29;sy=v-9
      x=29+(12*Math.cos(a-0.4)).round
      y=sy+4+(8*Math.sin(a)).round
      retard=Math.sin(a*2-0.5).round
      angle=-1
      plan(:support,sx,sy,-7)
      membre(sx,sy,59-x,sy*2+8-y,3,0)
      membre(sx,sy,59-x,sy*2+8-y,2,12)
      disque(59-x,sy*2+8-y,3,7)
    when 1
      v=[30,31,31,30,29,28,28,29][k%8];sy=v-9
      sx=31+(1.5*Math.sin(a)).round
      retard=Math.sin(2*a-0.7).round
      x=24+(4*Math.cos(a)).round;y=sy+8
      u=x-15;z=y-10+(3*Math.sin(a)).round
    when 2
      b+=[0,1,2,3,4,4,2,-1,-5,-5,-4,-3,-2,-1,0,0][k]
      # Armé sur la jambe arrière, puis réception de la fente sur l’avant.
      v=[30,31,32,32,31,30,29,30,32,33,33,32,31,30,30,30][k]
      sx=b-2+[0,0,1,1,1,0,-1,-2,-2,-2,-1,-1,0,0,0,0][k]
      sy=[21,22,23,22,20,19,19,21,23,25,25,24,23,22,21,21][k]
      pas=[0,0,0,0,0,-1,-3,-5,-6,-6,-6,-5,-3,-1,0,0][k]
      leve=[0,0,0,0,1,2,2,1,0,0,0,1,2,1,0,0][k]
      angle=[0,0,-1,-1,0,1,1,0,-1,-2,-2,-1,-1,0,0,0][k]
      retard=[0,0,-1,-1,0,1,2,2,1,-1,-2,-2,-1,0,0,0][k]
      x,y,u,z=LAME[k]
    when 3
      # Le sabre se replie pendant que la rondache tourne vers le spectateur.
      d=(10*Math.sin(k*Math::PI/15)).round
      b=34+d/4;v=30+d/4
      sx=32+d/5;sy=21+d/3
      x=24+(1.5*d).round;y=29-d/3
      u=x+[-15,-12,-6,2,9,13,14,14,14,14,13,9,2,-6,-12,-15][k]
      z=y- [11,14,17,18,16,12,11,11,11,11,12,16,18,17,14,11][k]
      angle=-(d/6)
      y+=1 if k.between?(7,9)
    when 4
      d=[0,2,5,8,10,11,10,9,8,7,6,5,4,3,2,1][k]
      b+=d/2;sx=32+d;sy=21-d/4
      v=30+[0,0,-1,-1,-1,0,1,2,3,3,2,2,1,1,0,0][k]
      arriere=[0,0,0,1,2,4,5,5,5,5,4,3,2,1,0,0][k]
      retard=[0,-1,-2,-2,-1,0,1,2,2,1,0,-1,-1,0,0,0][k]
      angle=d/5
      x=24+d+retard;y=sy+8+retard;u=x-15;z=y-11-d/2
    when 5
      # Le corps s’effondre en arrière avant la ronde des étoiles.
      b=[34,34,35,36,37,38,38,38][[k,7].min]
      sx=[32,35,38,40,42,44,45,46][[k,7].min]
      sy=[21,20,20,22,25,30,34,36][[k,7].min]
      v=[30,29,30,31,34,36,37,38][[k,7].min]
      x=24+[k,6].min*2;y=[sy+7,39].min
      u=x-17;z=[y-10+2*k,40].min
    end
    sx-=1
    @centre=[sx-1,sy-15]
    [1,0].each do |j|
      dx,h=rang==1 ? PAS[(k+j*8)%16] : [j==1 ? 8 : -8,0]
      dx,h=FUITE[(k+j*8)%16] if rang==6
      pied=34+dx+(j==0 ? pas : arriere)
      h+=leve if j==0
      h+=1 if j==1 && rang==4 && [3,4,5,10,11,12].include?(k)
      pied-=([k,7].min*2) if rang==5
      jambe(b,v,pied,43-h,j==1)
    end
    plan(:hip,b,v,-2)
    membre(b,v-2,sx,sy,7,0)
    membre(b,v-2,sx,sy,6,6)
    3.times{|i|fil(sx-5+i,sy+3,sx+3+i,sy-4,7)}
    r(b-7,v-2,15,3,0);r(b-6,v-1,13,1,7);r(b-5,v-2,4,3,9);p(b-3,v-1,6)
    oreille=(1.5*Math.sin(2*a-1)).round+retard
    vent=(2.5*Math.sin(a-0.5)).round+retard
    tete([sx-3+retard,43].min,[[sy-6+retard,34].min,12].max,k,[4,5].include?(rang),oreille,vent,angle)
    # Coude indépendant du poignet, replié à l’armé puis déployé à l’impact.
    ex||=(sx+x)/2+4;ey||=[(sy+y)/2+5,40].min
    if rang==2
      ex+=[0,0,1,2,3,3,2,0,-3,-3,-2,-1,0,0,0,0][k]
      ey-=[0,0,1,2,3,4,4,3,3,2,1,0,0,0,0,0][k]
    end
    plan(:elbow,ex,ey,1)
    [3,2].each do |rayon|
      c=rayon==3 ? 0 : 13
      membre(sx+1,sy+1,ex,ey,rayon,c);membre(ex,ey,x,y,rayon,c)
    end
    disque(ex,ey,2,7);r(ex-1,ey-1,3,1,9)
    plan(:shoulder,sx,sy,2)
    EPAULE.each_with_index do |ligne,j|
      ligne.chars.each_with_index{|c,i|p(sx+i-1,sy+j-6,c.hex) unless c==' '}
    end
    if rang==6
      plan(:fist,x,y,3)
      disque(x,y,4,0);disque(x,y,3,7)
      r(x-2,y-2,5,2,8);r(x-2,y-2,3,1,9)
      return self
    end
    plan(:grip,x,y,3)
    lame(x,y,u,z)
    if rang==3
      plan(:support,sx,sy+3,4)
      membre(sx,sy+3,29-d,30-d/2,2,13)
      ecu(29-d,30-d/2,[k,15-k,3].min*3) unless d==0
    elsif rang==5 && k>=6
      plan(:stars,45,19,7)
      3.times do |i|
        phase=a+i*2*Math::PI/3
        px=45+(11*Math.cos(phase)).round;py=19+(3*Math.sin(phase)).round
        r(px-1,py,3,1,9);r(px,py-1,1,3,9);p(px,py,10)
      end
    end
    self
  end
end
