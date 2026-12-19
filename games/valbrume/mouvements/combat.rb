require_relative 'poses'

class Forgeron
  # Bassin, épaule, prise et tête du marteau. Au milieu du balayage le
  # manche passe vers la caméra, sa longueur projetée diminue.
  # Le bassin entraîne l’épaule, puis le poignet et enfin la masse.
  # Le point neutre est partagé par les quatre gestes.
  GARDE=[
    [27,31,28,22,32,27,42,18],[27,31,28,22,33,27,43,19],
    [28,32,29,23,34,28,44,20],[28,33,29,24,34,29,45,22],
    [29,33,30,24,35,29,46,23],[29,33,30,24,35,30,47,24],
    [29,32,30,23,35,29,47,23],[28,32,29,23,35,28,46,21],
    [28,31,29,22,34,27,45,20],[27,31,28,22,33,26,44,18],
    [26,30,27,21,32,25,42,16],[26,30,26,21,31,25,40,15],
    [25,30,26,21,30,25,39,15],[25,30,26,21,30,26,39,16],
    [26,30,27,21,31,26,40,16],[26,31,27,22,31,27,41,17]
  ]
  BALAYAGE=[
    GARDE[0], [26,31,27,22,31,27,41,18],
    [25,32,25,22,28,26,36,16],[23,33,23,23,24,25,29,13],
    [22,34,21,24,21,24,21,11],[22,35,20,25,19,23,15,11],
    [24,34,20,24,19,22,13,12],[27,32,24,22,25,20,19,16],
    [31,31,30,20,34,20,39,18],[33,32,35,22,37,22,50,22],
    [33,34,36,24,37,25,50,26],[32,35,35,25,36,28,48,32],
    [31,34,33,25,34,30,46,35],[29,33,31,24,33,30,46,31],
    [28,32,29,23,32,29,44,25],[27,31,28,22,32,28,43,20]
  ]
  # Le bras tourne le bouclier puis cède sous le choc. Le dernier
  # paramètre est la demi-largeur apparente du disque en perspective.
  PARADE=[
    [27,31,28,22,32,27,0],[26,32,27,23,32,30,3],
    [26,33,27,24,35,29,6],[27,34,28,25,39,25,8],
    [28,34,29,24,42,21,7],[30,33,31,23,45,19,6],
    [31,33,32,23,46,18,5],[29,34,28,24,40,20,7],
    [26,35,25,26,36,23,9],[25,35,25,26,37,24,9],
    [26,34,27,25,40,22,8],[28,33,29,24,43,20,6],
    [29,32,30,23,44,21,6],[28,32,29,23,41,25,8],
    [27,32,28,23,36,29,5],[27,31,28,22,32,28,1]
  ]
  # La tête part avant le bassin. Le talon arrière cherche un nouvel
  # appui ; les genoux absorbent ensuite le poids du corps.
  RECUL=[
    GARDE[0],[28,31,29,22,33,26,43,17,18],
    [28,32,29,23,34,25,44,17,18],[27,31,23,20,30,23,41,16,18],
    [25,29,19,18,26,20,37,13,17],[23,29,17,18,23,19,33,11,15],
    [21,31,17,20,22,22,33,15,13],[20,34,18,24,22,27,34,23,12],
    [21,35,20,26,23,30,36,31,12],[22,35,22,26,25,31,37,36,12],
    [23,34,24,25,27,31,40,34,12],[24,33,25,24,29,30,42,31,12],
    [25,32,27,23,30,29,43,27,13],[26,31,28,22,31,28,43,23,15],
    [27,30,29,21,32,26,43,19,17],[27,30,28,21,32,26,42,17,18]
  ]

  def combat(numero,k)
    k%=16
    suite=[BALAYAGE,PARADE,RECUL,GARDE].fetch(numero)
    bx,by,sx,sy,gx,gy,hx,hy,talon=suite[k]
    garde=numero==1 && k.between?(1,14)
    choc=numero==2
    # La botte avant s’avance sur la détente. L’autre pivote sur sa
    # pointe, toujours en contact avec le sol.
    avance=numero==0 ? [0,0,0,0,0,0,1,3,5,5,5,5,5,4,2,0][k] : 0
    [36+avance,talon || 18].each_with_index do |x,i|
      levage=0
      levage=[0,0,0,0,1,3,2,0,0,0,0,0,1,2,1,0][k] if choc && i==1
      levage=[0,0,0,0,0,1,2,3,1,0,0,0,0,1,2,0][k] if numero==0 && i==0
      pivot=i==1 ? [[(bx-27)/2,0].max,3].min : 0
      sol=43-levage
      u=(x+bx)/2+3+(by-30)/2
      v=(by+sol)/2-2-levage/2
      membre(bx,by-1,u,v,3,0);membre(u,v,x,sol-3-pivot,3,0)
      membre(bx,by-1,u,v,2,i==0 ? 1 : 3)
      membre(u,v,x,sol-3-pivot,2,i==0 ? 2 : 6)
      (-3..5).each do |j|
        y=sol-(pivot*(5-j)/8.0).round
        h=j<3 ? 5 : 3
        r(x+j,y-h+1,1,h,0)
        p(x+j,y-1,2);p(x+j,y-2,4) if j>=2
        p(x+j,y-5,i==0 ? 6 : 8) if j<3
      end
      r(u-2,v-1,5,2,3);p(u+1,v-1,5)
    end
    if garde
      # La main éloignée reste armée derrière le bouclier.
      u=sx+4;v=sy+5
      membre(sx+1,sy,u,v,3,0)
      marteau(u,v,u+10,v-9)
    elsif numero==1
      gx,gy,hx,hy=GARDE[k][4,4]
    end
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    r(bx-7,by-3,16,4,0);r(bx-6,by-2,14,1,7)
    r(bx+4,by-3,3,3,9);p(bx+5,by-2,6)
    # L’inertie du casque et de la barbe prolonge chaque renversement.
    dx=k==0 ? 0 : suite[k-1][2]-sx
    dy=k==0 ? 0 : suite[k-1][3]-sy
    visage(sx+(dx*0.35).round,sy+(dy*0.42).round,false,dx,choc && k.between?(3,7))
    if numero==0 && k.between?(8,10)
      # Les reflets restent une pose derrière le fer.
      fil(hx-14,hy-3,hx-5,hy-4,4);fil(hx-11,hy+3,hx-5,hy+3,5)
    end
    co,si=marteau(gx,gy,hx,hy) unless garde
    # Le coude s’ouvre quand le bras s’allonge.
    tension=[gx-sx,0].max
    ex=(sx+gx)/2-4+tension/3
    ey=[(sy+gy)/2+6-tension/3,by].min
    membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,gx,gy,3,0)
    membre(ex,ey,gx,gy,2,7);fil(ex,ey-2,gx,gy-2,9)
    disque(sx-3,sy,5,0);disque(sx-3,sy,4,3)
    r(sx-5,sy-3,5,1,5);r(sx-7,sy+1,9,2,2);p(sx-3,sy,9)
    if garde
      bouclier(gx,gy,hx)
    else
      [0,4].each do |i|
        u=gx+(co*i).round;v=gy+(si*i).round
        disque(u,v,2,0);r(u-1,v-1,3,2,8);p(u+1,v-1,9)
      end
    end
    self
  end

  def bouclier(x,y,a)
    # Cercle de bronze, planches verticales et umbo en acier poli.
    (-11..11).each do |j|
      (-a..a).each do |i|
        rayon=Math.hypot(i*11.0/a,j)
        next if rayon>11
        c=if rayon>10 then 0
          elsif rayon>8 then i+j<0 ? 9 : 7
          elsif rayon>7 then 0
          else [1,6,7,6][(i*9/a)%4]
          end
        p(x+i,y+j,c)
      end
    end
    8.times do |n|
      angle=Math::PI*n/4
      p(x+(0.82*a*Math.cos(angle)).round,y+(9*Math.sin(angle)).round,10)
    end
    [0,4,3,2].each_with_index{|c,i|disque(x+1,y,4-i,c)}
    p(x,y-2,5);p(x+1,y,9)
  end
end
