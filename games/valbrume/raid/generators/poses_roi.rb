require_relative '../../../../assets/valbrume/nain'
require_relative '../../animations/hybrid/boss'

# Pièces du souverain dans les coordonnées de l'écran. Chaque rangée de
# seize pixels vides disparaît à l'export, même au milieu d'une pièce.
class Roi < Toile
  def initialize
    super(320,200)
  end

  def pointe(x,y,u,v,a)
    n=[(x-u).abs,(y-v).abs].max
    n.times do |i|
      j=a*(n-i)/n
      b=x+(u-x)*i/n
      h=y+(v-y)*i/n
      disque(b,h,j+1,0)
      disque(b,h,j,3)
      fil(b-j,h,b,h,5)
      p(b-j,h,6)
    end
  end

  def relief(x,y,a,metal=false)
    gamme=metal ? [0,1,2,3,5,6] : [0,10,11,12,13,14]
    gamme.each_with_index{|c,i|disque(x-i/2,y-i/2,a-i*a/5,c)}
  end

  def bas
    # Cape festonnée, jambières et rivets.
    34.times do |j|
      x=235+j/2
      r(x,143+j,276+j/2-x,1,0)
      r(x,143+j,271+j/2-x,1,10)
      [0,9,17].each do |i|
        r(252+i+j/2,143+j,5,1,11)
        p(256+i+j/2,143+j,12)
      end
      p(274+j/2,143+j,13)
    end
    [217,261].each_with_index do |x,i|
      membre(x,171,x+(1-i*2)*10,149,10,0)
      membre(x,171,x+(1-i*2)*10,149,8,2)
      relief(x-2,163,9,true)
      relief(x-4,164,5)
      r(x-8,168,17,14,0)
      [13,12,10,3,2,1].each_with_index{|c,j|r(x-7,169+j,14,1,c)}
      membre(x-13,178,x+4,178,5,0)
      membre(x-13,178,x+3,178,4,2)
      fil(x-14,175,x-4,175,5)
      r(x-17,180,25,3,0)
      r(x-16,180,23,1,12)
      [-10,-6,4].each{|d|r(x+d,174,2,6,1);p(x+d,175,14)}
    end
  end

  def corps
    membre(227,135,259,135,17,0)
    membre(227,135,259,135,15,11)
    membre(261,130,264,151,11,0)
    membre(261,130,264,151,9,8)
    relief(263,152,10,true)
    4.times do |i|
      x=255+i*4
      r(x,152,5,9,0)
      r(x+1,153,3,6,2)
      r(x+1,153,2,2,5)
    end
    relief(237,139,23)
    # La cape sort sous la plaque de l'épaule, en dégradé de cuivre.
    [0,10,11,13,12,10].each_with_index{|c,i|fil(263+i,130,270+i,147,c)}
    5.times do |j|
      y=134+j*4
      w=21-j
      [0,10,12,13].each_with_index do |c,i|
        fil(236-w,y-i,232,y+4-i,c)
        fil(232,y+4-i,236+w,y-i,c)
      end
    end
    r(218,150,37,8,0)
    r(219,151,34,5,10)
    [221,243,250].each{|x|relief(x,153,2)}
    relief(232,154,8)
    disque(232,154,5,0)
    disque(232,154,3,15)
    p(231,153,6)
    # Épaulière hérissée.
    [[253,112],[268,109],[279,119],[283,132]].each{|x,y|pointe(260,131,x,y,5)}
    relief(259,131,15,true)
    relief(258,130,12)
    disque(257,128,6,10)
    relief(257,128,5,true)
    # Rubis enchâssé dans la tête du rivet.
    4.times do |i|
      r(254+i,128-i,7-2*i,1,15)
      r(254+i,128+i,7-2*i,1,11) if i>0
    end
    r(256,126,2,2,6)
    [0,11,13,12,10,0].each_with_index do |c,i|
      fil(245,133+i,273,130+i,c)
    end
    # Filet d'acier du plastron et attaches de la cuirasse.
    [224,228,232,236,240,244,248].each do |u|
      v=146-(u-232).abs/4
      fil(u-1,v,u,v+1,1);fil(u,v+1,u+1,v,5)
    end
    r(250,123,2,2,6)
    fil(255,118,261,118,6)
    [248,255,262,269].each{|x|relief(x,135-(x-245)/8,2)}
  end

  def tete(nue=false)
    # Contour du profil, oreilles déchirées et menton massif.
    disque(228,117,16,0)
    disque(227,117,14,8)
    disque(223,115,10,9)
    17.times do |i|
      x=237+i
      y=113-i*7/10
      n=14-i*13/16
      r(x,y,1,n+2,0)
      r(x,y+1,1,n,8)
      r(x,y+1,1,2,9)
      r(x,y+4,1,[n-6,0].max,11)
    end
    disque(244,120,4,13)
    disque(244,120,2,0)
    p(242,118,6)
    membre(214,129,226,129,8,0)
    membre(214,129,225,129,6,8)
    membre(213,128,222,128,4,9)
    membre(211,125,226,124,3,0)
    fil(215,126,222,126,15)
    [213,218,222].each{|x|r(x,123,2,2,5)}
    [210,226].each do |x|
      fil(x,119,x+1,127,0)
      7.times{|i|r(x-i/3,120+i,1+i/3,1,14)}
    end
    # Arcade en surplomb, prunelle rouge et nez aquilin.
    membre(217,116,227,113,4,0)
    membre(218,116,223,115,2,14)
    r(217,115,6,3,15)
    r(219,114,2,5,0)
    fil(219,111,225,109,14)
    fil(225,109,230,110,12)
    p(218,115,6)
    fil(214,112,220,114,0)
    fil(219,114,228,110,8)
    fil(225,118,232,115,9)
    membre(214,115,202,122,4,0)
    membre(213,116,201,122,2,8)
    membre(212,115,201,121,1,9)
    fil(202,120,206,118,14)
    r(205,122,3,1,0)
    fil(230,122,233,126,7)
    fil(231,122,234,126,9)
    # Pommette et rides, crocs irréguliers sur une mâchoire en saillie.
    fil(226,117,233,114,0)
    fil(227,118,233,115,8)
    fil(228,119,234,116,14)
    fil(228,120,233,118,9)
    fil(230,122,235,118,8)
    fil(232,123,238,116,0)
    fil(233,124,239,117,9)
    fil(235,114,236,117,0)
    fil(236,113,249,107,14)
    fil(239,115,246,111,12)
    fil(237,116,243,113,7)
    p(232,120,0);p(234,120,0)
    fil(215,130,220,130,8)
    fil(212,131,217,131,14)
    fil(221,132,226,130,8)
    fil(218,134,225,132,7)
    fil(211,133,216,135,7)
    fil(223,134,228,131,0)
    fil(216,112,222,113,9)
    fil(218,118,222,118,7)
    fil(220,119,224,117,0)
    fil(219,120,224,118,8)
    r(218,115,2,2,6)
    p(220,117,15)
    p(210,119,14);p(207,121,8)
    # Anneau de nez et boucle au pavillon déchiré.
    disque(204,124,3,0);disque(204,124,2,12);disque(204,124,1,0)
    p(202,123,14);p(203,122,6)
    if nue
      fil(219,105,227,103,9)
      fil(218,115,223,115,0)
      r(218,116,3,3,8)
      fil(218,116,224,116,0)
      return
    end
    diademe
  end

  def diademe
    # Cinq fleurons d'or, pierres serties et doublure grenat.
    disque(227,104,13,0)
    disque(227,104,11,11)
    [211,218,226,235,243].each_with_index do |x,i|
      h=[95,92,89,93,96][i]
      (h..107).each do |y|
        a=(y-h)/4
        r(x-a-1,y,2*a+3,1,0)
        r(x-a,y,2*a+1,1,12)
        p(x-a,y,14)
      end
      relief(x,h,3)
    end
    [0,14,13,12,11,13,0].each_with_index{|c,j|r(210,104+j,35,1,c)}
    [213,220,228,235,242].each{|x|relief(x,107,2)}
    relief(220,105,5)
    disque(220,105,3,10)
    disque(220,105,2,15)
    p(219,104,6)
  end

  def masse
    8.times do |i|
      t=i*Math::PI/4
      pointe(168,167,168+(15*Math.cos(t)).round,167+(15*Math.sin(t)).round,5)
    end
    relief(168,167,11,true)
    disque(168,167,8,2)
    relief(168,167,7)
    relief(168,167,4,true)
    [162,174].each{|x|[161,173].each{|y|relief(x,y,2)}}
  end

  def gant(x,y)
    relief(x,y,9,true)
    4.times do |i|
      k=x+i*3-6
      r(k,y-4,4,9,0)
      r(k+1,y-3,2,7,12)
      r(k+1,y-3,2,2,14)
      p(k+1,y-3,6)
      r(k+1,y+1,2,1,10)
      p(k+1,y+2,13)
    end
  end
end

def poses_roi
  pieces={}
  [:bas,:corps,:tete,:masse].each{|nom|pieces[nom]=Roi.new.tap{|t|t.send(nom)}}
  # Pivots successifs du poignet et du fléau.
  arcs=[[202,119,200,104],[197,130,184,111],[196,140,168,127],[195,147,168,148],[195,150,168,167]]
  arcs.each_with_index{|a,i|pieces[i]=Roi.new.tap{|t|t.gant(*a.first(2))}}
  pieces[:vide]=Roi.new
  pieces[:vaincu]=Roi.new.tap{|t|t.tete(true)}
  pieces[:or]=Roi.new.tap(&:diademe)
  rigs=pieces.keys.map { |id| id.is_a?(Integer) ? arcs.fetch(id) : id }
  BossLayers.paint('king', pieces.values, rigs)
  # La main reste crispée sur le manche après l'impact. Partager le
  # décalage entre masse et avant-bras libère une piste pour la couronne.
  pieces[:choc]=Roi.new
  [ [3,0], [:masse,-19] ].each do |nom,dy|
    pieces[nom].l.each_with_index do |ligne,y|
      ligne.each_with_index{|c,x|pieces[:choc].p(x,y+dy,c) if c>=0}
    end
  end

  # Chaque posture indique la pièce et le décalage sur le fond.
  poses=[]
  5.times do |phase|
    16.times do |k|
      b=[0,0,1,1,2,2,2,2,1,1,0,0,-1,-1,-1,0][k]
      h=b+(k<8 ? 1 : 0)
      a=2
      m=b
      case phase
      when 1
        a=[2,2,2,1,1,1,0,0,0,0,0,0,0,0,0,0][k]
        b=m=-(k/4)
        h=-(k/5)
      when 2
        a=[0,0,1,2,3,3,4,4,4,4,4,4,3,3,2,2][k]
        b=[-3,-2,-1,1,3,5,6,6,5,5,4,3,2,2,1,0][k]
        h=b+1
        m=a==4 ? 0 : b
      when 3
        b=m=[-2,-3,-4,-4,-4,-3,-3,-2,-1,-1,0,0,0,0,0,0][k]
        h=b-1
        a=1
      when 4
        # Choc, dernier redressement puis effondrement sur les genoux.
        # Le fléau cogne le sol avant la cuirasse, la couronne poursuit
        # sa course par-dessus l'épaule et rebondit une dernière fois.
        b=[0,-3,-5,-4,-1,4,11,21,17,15,18,21,19,20,21,21][k]
        h=[0,-2,-2,-1,2,8,18,32,28,27,34,41,38,40,42,42][k]
        m=[0,-4,-3,0,8,19,13,16,19,17,19,19,19,19,19,19][k]
        a=[2,1,1,2,3][k]
        if k>=5
          dx=[0,16,32,48,48,48,48,48,48,48,48][k-5]
          dy=[1,3,10,21,36,55,69,60,62,69,69][k-5]
          poses << [[:bas,0,0],[:corps,0,b],[:choc,0,m],[k>=7 ? :vide : :vaincu,0,h],[:or,dx,dy]]
          next
        end
      end
      u,v=arcs[a].last(2)
      poses << [[:bas,0,0],[:corps,0,b],[a,0,m],[:masse,u-168,v-167+m],[:tete,0,[h,-2].max]]
    end
  end
  [pieces,poses]
end
