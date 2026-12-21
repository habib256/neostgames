require_relative 'gobelin'

# Même grenade dans le gant et sur le chemin. Les valeurs sont les encres
# des gobelins. La couronne tourne autour du reflet fixe de la fonte.
module Boulet
  COQUE=[
    '    00000    ',
    '  004433300  ',
    ' 04554333210 ',
    ' 04543322210 ',
    '0443322221110',
    '0433222211110',
    '0322222111110',
    '0322221111160',
    '0222111111670',
    ' 02111111670 ',
    ' 01111116780 ',
    '  001667800  ',
    '    00000    '
  ].freeze

  def boulet(x,y,phase,meche=nil,clair=false)
    COQUE.each_with_index do |ligne,j|
      ligne.each_char.with_index do |c,i|
        next if c==' '
        n=c.hex
        n=[0,11,8,9,10,5,8,9,10][n] if clair
        p(x+i-6,y+j-6,n)
      end
    end
    # Deux rivets diamétralement opposés rendent la rotation visible.
    a=phase*Math::PI/4
    dx=(5*Math.cos(a)).round
    dy=(5*Math.sin(a)).round
    disque(x-dx,y-dy,1,7)
    p(x-dx,y-dy,10)
    p(x+dx,y+dy,9)
    p(x+dx,y+dy+1,7)
    return unless meche
    r(x-2,y-7,5,2,0)
    r(x-1,y-7,3,2,8)
    p(x-1,y-7,10)
    u=x
    meche.times do |i|
      u=x+((i+1)/2)
      v=y-8-i
      r(u-1,v,3,1,0)
      p(u,v,i.even? ? 9 : 8)
    end
    v=y-7-meche
    disque(u,v,2,11)
    if phase.even?
      fil(u-3,v,u+3,v,9)
      fil(u,v-3,u,v+2,9)
    else
      fil(u-2,v-2,u+2,v+2,9)
      fil(u+2,v-2,u-2,v+2,9)
    end
    disque(u,v,1,10)
    p(u,v,5)
    if meche<=2
      # Les gerbes s'élargissent quand l'étincelle rejoint le col.
      s=phase.even? ? -1 : 1
      fil(u+3*s,v-2,u+5*s,v-4,9)
      p(u+5*s,v-4,5)
      p(u-4*s,v-3,11)
      p(u-4*s,v-4,10)
    end
  end
end

# Pirouet, artificier de la troupe. Profil gauche dans la banque.
# Bassin Y, épaule X/Y, coude X/Y, poignet X/Y, autre main X/Y,
# centre du boulet X/Y. La main libre vise, puis équilibre le lancer.
class Artificier < Gobelin
  include Boulet
  GESTES=[
    [30,34,22,42,29,34,31,20,27, nil],        # 0 sac fermé
    [32,34,24,44,28,47,20,22,26, 48,17],     # 1 puise dans la hotte
    [31,34,23,37,32,28,30,19,25, 23,26],     # 2 allume
    [30,34,22,43,28,51,21,17,23, 54,17],     # 3 arme derrière l'oreille
    [30,34,22,45,21,48,13,16,21, 51,9],
    [30,34,22,41,16,36, 9,15,20, 32,6],     # 5 passe au-dessus du crâne
    [30,28,22,27,14,18,11,18,25, 14,9],
    [31,28,23,20,18,11,16,24,29, nil],       # 7 lâcher haut
    [33,28,25,20,26,13,31,31,32, nil],
    [30,34,22,34,31,26,32,21,27, nil],       # 9 retour
    [33,34,26,41,30,50,27,17,27, 54,25],     # 10 bras en balancier
    [35,34,29,41,33,45,38,16,26, 48,37],
    [36,28,30,34,36,26,39,16,25, 22,37],
    [36,28,30,23,37,16,39,26,23, 12,37],
    [35,28,29,19,33,11,36,32,24, nil],       # 14 lâcher au ras du sol
    [32,28,26,21,29,14,26,32,31, nil]
  ].freeze

  def bras_artificier(cote,x,y,u,v,a,b,plan_z)
    plan(:"#{cote}Elbow",u,v,plan_z)
    pivot(:"#{cote}Hand",a,b,plan_z+0.5)
    [[3,0],[2,12]].each do |epaisseur,c|
      membre(x,y,u,v,epaisseur,c)
      membre(u,v,a,b,epaisseur,c)
    end
    fil(x,y-2,u,v-2,14)
    fil(u,v-2,a,b-2,13)
    disque(u,v,2,7)
    r(u-1,v-1,3,1,9)
    p(u-1,v-1,10)
    gant(a,b)
  end

  def gant(x,y)
    disque(x,y,3,0)
    disque(x,y,2,7)
    r(x-2,y-1,4,2,8)
    r(x-1,y-2,3,1,10)
    p(x,y+1,6)
  end

  def equipement(x,y)
    # Baril de lattes cerclé de bronze, cartouches et bretelle.
    plan(:barrel,x,y,-8)
    [0,4].each do |dx|
      membre(x-1+dx,y-2,x+1+dx,y-9,2,0)
      membre(x-1+dx,y-2,x+1+dx,y-9,1,7)
      fil(x+dx+1,y-7,x+dx+2,y-10,11)
      r(x+dx,y-10,3,1,10)
      fil(x+dx+2,y-11,x+dx+3,y-13,8)
    end
    r(x-4,y-4,14,18,0)
    [6,7,8,7,6,7,8,8,7,6,7,6].each_with_index{|c,i|r(x-3+i,y-3,1,15,c)}
    [y-4,y+2,y+9].each do |v|
      r(x-5,v,16,4,0)
      r(x-4,v+1,14,2,3)
      r(x-3,v+1,10,1,4)
      p(x+3,v+1,5)
      p(x+8,v+2,9)
    end
  end

  def lunettes(x,y)
    plan(:visor,x,y,1)
    # Casque cuivré et gros verres fumés à reflet croisé.
    fil(x-6,y-5,x+9,y-5,0)
    fil(x-6,y-6,x+8,y-6,9)
    r(x-4,y-7,10,2,8)
    r(x-2,y-8,6,2,9)
    r(x-1,y-8,3,1,10)
    fil(x-1,y-7,x+4,y-6,7)
    p(x-3,y-7,5)
    p(x+5,y-6,10)
    r(x+3,y-3,7,3,0)
    r(x+3,y-2,7,1,8)
    p(x+8,y-2,10)
    [[x-7,2],[x,4]].each do |u,rayon|
      disque(u,y-1,rayon,0)
      disque(u,y-1,rayon-1,9)
      disque(u,y-1,rayon-2,1)
      p(u,y-2,5)
    end
    fil(x-1,y-1,x,y-2,5)
    p(x+1,y,4)
    p(x+1,y+1,3)
    p(x-2,y+1,8)
    p(x-3,y-2,10)
    r(x-5,y+4,4,1,0)
    p(x-5,y+4,10)
    p(x-2,y+4,10)
    p(x-2,y+5,9)
  end

  def prepare(k,pas=nil)
    v,sx,sy,ex,ey,x,y,ax,ay,bx,by=GESTES.fetch(k)
    b=34
    equipement(sx+9,sy-3)
    [true,false].each do |loin|
      dx,dy=pas ? PAS[(pas+(loin ? 8 : 0))%16] : [loin ? 10 : -10,0]
      jambe(b,v,b+dx,43-dy,loin)
    end
    bras_artificier(:left,sx-4,sy,((sx-4+ax)/2)-2,ay+2,ax,ay,-4)
    plan(:hip,b,v,-2)
    membre(b,v-2,sx,sy,7,0)
    membre(b,v-2,sx,sy,6,6)
    3.times{|n|fil(b-5+n,v-2,sx+3+n,sy-2,[7,9,8][n])}
    r(b-7,v-1,15,3,0)
    r(b-6,v,13,1,3)
    r(b-5,v-1,4,3,9)
    p(b-4,v,0)
    tete(sx-3,sy-9,0,false,0,1,0)
    lunettes(sx-3,sy-9)
    plan(:scarf,sx,sy,1)
    r(sx-5,sy-1,10,2,11)
    fil(sx-3,sy,sx-6,sy+5,11)
    fil(sx-4,sy,sx-6,sy+3,9)
    bras_artificier(:right,sx+3,sy+1,ex,ey,x,y,2)
    plan(:pad,sx+3,sy+1,3)
    fil(sx+1,sy+1,sx+5,sy,7)
    fil(sx,sy+2,sx+5,sy+1,9)
    p(sx+2,sy+1,10)
    if bx
      plan(:powder,bx,by,4)
      boulet(bx,by,2,k==1 || by<15 ? nil : 4)
      if by<15
        # En haut du cercle, la mèche file sur le côté.
        fil(bx+5,by,bx+9,by-3,8)
        disque(bx+10,by-3,2,11)
        fil(bx+8,by-3,bx+12,by-3,10)
        fil(bx+10,by-5,bx+10,by-1,10)
        p(bx+10,by-3,5)
      end
      plan(:thumb,x,y,5)
      gant(x,y)
    end
    self
  end

  # Quand le dernier de la patrouille lâche son équipement, ses mains
  # remontent de chaque côté du visage. Les deux appuis restent au sol
  # jusqu'à la fin du sursaut. La course réutilise les bottes d'entrée.
  def deroute(k)
    depart=k<2
    pas=depart ? 0 : (k-2)*2
    [true,false].each do |loin|
      dx,dy=PAS[(pas+(loin ? 8 : 0))%16]
      jambe(34,30,34+dx,43-dy,loin)
    end
    sx=depart ? 33 : 29
    sy=depart ? 26+k : 22-(pas/4)%2
    balancier=depart ? 0 : (8*Math.sin(pas*Math::PI/8)).round
    bras_artificier(:left,sx-4,sy,sx-13,sy-1,sx-17,sy-10+balancier,-4)
    plan(:hip,34,30,-2)
    membre(34,28,sx,sy,7,0)
    membre(34,28,sx,sy,6,6)
    fil(sx-5,sy+4,sx+3,sy-3,8)
    r(27,29,15,3,0)
    r(28,30,13,1,7)
    r(29,29,4,3,9)
    tete(sx-3,sy-9,0,false,0,-1,0)
    plan(:alarm,sx,sy,1)
    disque(sx-6,sy-10,3,0)
    disque(sx-6,sy-10,2,5)
    p(sx-7,sy-10,0)
    r(sx-10,sy-5,7,3,0)
    r(sx-8,sy-3,4,1,11)
    p(sx-9,sy-5,10)
    p(sx-5,sy-5,10)
    if depart
      # Sur fond clair comme sur fond de forêt, le filet reste noir.
      r(sx-4,0,6,7,0)
      r(sx-3,1,4,4,11)
      r(sx-2,1,2,5,10)
      r(sx-3,7,4,4,0)
      r(sx-2,8,2,2,10)
    else
      3.times do |i|
        x=sx+15+i*4+(pas/2)%3
        y=sy-13-i*3
        fil(x,y,x+2,y-1,4)
        p(x+2,y-1,5)
      end
    end
    bras_artificier(:right,sx+3,sy+1,sx+12,sy+1,sx+16,sy-9-balancier,2)
    self
  end
end
