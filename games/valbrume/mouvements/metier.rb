# Les trois métiers partagent les mêmes appuis, le même équipement et
# le visage du forgeron. Toutes les cotes sont données depuis le haut du cadre.
class Forgeron
  def metier(numero,k)
    case numero
    when 0 then mineur(k)
    when 1 then porteur(k)
    when 2 then taverne(k)
    else raise ArgumentError, 'Unknown animation'
    end
    self
  end

  private

  def appuis(bx,by,sx,sy,retard,cligne)
    [29,15].each do |x|
      u=x+(by-29)/2+1
      v=(by+40)/2
      membre(bx,by-1,u,v,3,0);membre(u,v,x,40,3,0)
      membre(bx,by-1,u,v,2,2);membre(u,v,x,40,2,6)
      r(u-2,v-1,5,2,3);p(u+1,v-1,5)
      r(x-3,39,6,5,0);r(x-3,41,9,3,0);r(x-3,38,6,1,7)
      r(x-2,42,7,1,2);r(x+2,41,3,1,4)
    end
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    r(bx-7,by-3,16,4,0);r(bx-6,by-2,14,1,7)
    r(bx+4,by-3,3,3,9);p(bx+5,by-2,6)
    visage(sx,sy,false,retard,cligne)
  end

  def poing(x,y)
    disque(x,y,3,0);r(x-1,y-1,4,3,7);r(x-1,y-1,3,1,9)
  end

  def bras(sx,sy,ex,ey,x,y)
    membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,x,y,3,0)
    membre(ex,ey,x,y,2,7);fil(ex,ey-1,x,y-1,9)
    disque(sx-3,sy,5,0);disque(sx-3,sy,4,3)
    r(sx-5,sy-3,5,1,5);r(sx-7,sy+1,9,2,2);p(sx-3,sy,9)
    poing(x,y)
  end

  # Bassin, épaule, prise et œil de la pioche. La pointe arrive au
  # niveau du filon à la première pose. L'outil repart dans l'autre sens.
  PIOCHE=[
    [24,36,29,29,36,27,48,29],[25,37,30,30,37,28,49,28],
    [24,36,29,28,36,25,48,23],[23,35,27,27,35,24,46,19],
    [22,34,25,26,34,24,44,17],[21,33,23,25,32,23,40,14],
    [21,32,22,24,31,22,37,11],[20,31,21,23,30,21,33,9],
    [20,31,20,23,29,20,29,8],[19,31,19,23,28,19,24,7],
    [18,32,18,24,27,17,20,7],[18,33,17,25,26,16,17,8],
    [18,34,18,26,26,15,16,8],[19,32,20,24,29,18,23,7],
    [21,31,24,23,33,20,35,8],[23,33,27,25,36,23,46,16]
  ]

  def mineur(k)
    bx,by,sx,sy,gx,gy,hx,hy=PIOCHE[k]
    appuis(bx,by,sx,sy,PIOCHE[k-1][2]-sx,k<2)
    # Rocher facetté à veine de cuivre.
    9.times do |j|
      a=[j,4].min
      r(41-a,35+j,8+a*2,1,0)
      r(42-a,35+j,5+a*2,1,j<2 ? 5 : j<5 ? 3 : 2)
      r(46+j/2,36+j,2,1,4) if j<7
    end
    fil(40,40,45,36,8);fil(42,40,46,37,9)
    a=Math.atan2(hy-gy,hx-gx);c=Math.cos(a);s=Math.sin(a)
    membre(gx-(c*5).round,gy-(s*5).round,hx,hy,1,0)
    fil(gx-(c*5).round,gy-(s*5).round,hx,hy,8)
    # Fer en croissant, nervure éclairée et pointes effilées.
    (-7..7).each do |i|
      u=hx-(s*i+c*i*i/15).round
      v=hy+(c*i-s*i*i/15).round
      disque(u,v,i.abs<6 ? 2 : 1,0)
    end
    (-7..7).each do |i|
      u=hx-(s*i+c*i*i/15).round
      v=hy+(c*i-s*i*i/15).round
      disque(u,v,i.abs<5 ? 1 : 0,4);p(u,v-1,5)
    end
    disque(hx,hy,2,2);p(hx,hy,9)
    poing(gx+(c*5).round,gy+(s*5).round)
    bras(sx,sy,(sx+gx)/2-2,(sy+gy)/2+5,gx,gy)
    return if k>5
    9.times do |i|
      t=k+1
      x=45+((i-4)*0.86*t).round
      y=35+((0.79*t-3.5-i%4)*t).round
      next unless x.between?(34,53) && y<42
      disque(x,y,1,2) if i.even?
      p(x,y,i.even? ? 5 : k<3 ? 10 : 9)
    end
    if k==0
      fil(40,34,48,34,10);fil(44,30,44,37,10)
    end
  end

  # Flexion, prise à deux mains, extension des jambes et dépose amortie.
  # La caisse reste immobile au sol jusqu'à la prise et après la dépose.
  CAISSE=[
    [22,31,23,22,37,29],[22,33,25,24,37,29],
    [22,35,28,27,37,29],[21,37,30,30,37,29],
    [21,36,30,29,37,28],[22,34,28,26,36,25],
    [22,32,25,23,34,21],[21,30,22,21,32,17],
    [20,29,20,20,30,14],[20,30,19,21,29,13],
    [21,30,20,21,30,15],[22,31,23,22,32,18],
    [23,34,27,25,35,23],[23,36,30,28,37,28],
    [22,37,29,29,37,29],[22,34,26,25,37,29]
  ]
  def porteur(k)
    bx,by,sx,sy,x,y=CAISSE[k]
    appuis(bx,by,sx,sy,CAISSE[k-1][2]-sx,k==4 || k==14)
    r(x,y,17,15,0);r(x+1,y+1,15,13,6)
    3.times{|j|r(x+2+j*5,y+2,4,11,7)}
    [1,12].each{|j|r(x+1,y+j,15,2,7);r(x+1,y+j,15,1,9)}
    3.times{|j|fil(x+2,y+10+j,x+14,y+2+j,[6,9,8][j])}
    [1,14].each{|i|r(x+i,y+1,2,13,3);[2,12].each{|j|p(x+i,y+j,5)}}
    # Les doigts de la main éloignée dépassent du côté opposé.
    if k.between?(3,14)
      r(x+13,y+5,5,5,0);r(x+14,y+6,4,3,8);r(x+14,y+6,3,1,9)
    end
    px,py=case k
    when 0 then [27,33]
    when 1 then [31,34]
    when 2 then [35,35]
    when 15 then [32,34]
    else [x+1,y+8]
    end
    bras(sx,sy,(sx+px)/2-3,[sy+9,py+3,36].min,px,py)
  end

  # Le bord de l'étain pivote aux lèvres. La main proche se libère
  # pour essuyer la moustache une fois la chope redescendue.
  CHOPE=[
    [25,23,37,26,0],[25,22,37,24,3],[25,22,36,21,8],
    [24,22,34,18,19],[23,21,32,18,35],[22,20,31,17,53],
    [21,19,30,16,70],[21,20,30,17,73],[22,20,31,17,55],
    [23,21,33,18,27],[24,22,36,21,8],[25,23,38,25,0],
    [26,24,39,27,0],[26,23,39,28,0],[25,23,38,28,0],[25,23,37,27,0]
  ]
  def taverne(k)
    sx,sy,x,y,deg=CHOPE[k]
    a=deg*Math::PI/180;c=Math.cos(a);s=Math.sin(a)
    gx=x+(s*6).round-2;gy=y+(c*6).round
    membre(sx+2,sy+2,gx,gy,3,0)
    poing(gx,gy)
    appuis(24,32,sx,sy,CHOPE[k-1][0]-sx,k.between?(5,7))
    # Échantillonnage inverse pour que les cercles de métal restent pleins.
    (-7..15).each do |i|
      (-13..13).each do |j|
        u=(c*i-s*j).round;v=(s*i+c*j).round
        if u.between?(0,8) && v.between?(-1,10)
          b=[0,7,8,7,6,8,9,7,0][u]
          b=0 if [-1,10].include?(v)
          b=[0,4,5,5,3,3,4,5,0][u] if [0,8,9].include?(v)
          p(x+i,y+j,b)
        elsif u.between?(9,11) && v.between?(1,7)
          p(x+i,y+j,4) if u==11 || v==1 || v==7
        elsif v.between?(-3,-2) && u.between?(0,8)
          p(x+i,y+j,10) if v==-2 || u%4!=0
        end
      end
    end
    px,py=[[24,34],[24,33],[23,32],[22,32],[21,32],[20,31],
           [20,30],[21,31],[22,31],[23,32],[26,30],[30,25],
           [35,21],[32,20],[28,23],[26,29]][k]
    bras(sx,sy,sx-4,sy+7,px,py)
  end
end
