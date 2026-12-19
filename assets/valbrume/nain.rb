# Les quatre dernières encres font circuler la lave au rythme du YM.
PALETTE=%w[000 101 112 223 345 567 210 421 632 753 776 710 730 752 764 741]
require_relative '../../sdk/tools/toile'
class Toile
  # Hanche, épaule, poignet et centre de la masse. Le poids passe sur
  # la jambe avant au choc, puis revient lentement vers le talon.
  POSES=[
    [20,28,24,21,31,21,44,21], [20,29,25,22,31,21,44,19],
    [19,28,24,21,31,19,43,14], [18,27,22,20,30,18,42,12],
    [18,26,21,19,29,18,40,11], [17,26,20,19,29,17,38,8],
    [17,25,19,18,28,16,35,5],  [16,25,18,18,27,16,31,4],
    [16,24,17,17,26,16,26,3],  [15,24,16,17,25,15,21,3],
    [15,24,15,17,24,13,16,3],  [15,25,15,18,24,11,13,4],
    [15,26,16,18,25,10,13,5],  [16,25,18,17,27,14,20,3],
    [17,25,20,17,30,16,31,3],  [19,26,23,18,32,18,42,10]
  ]
  def membre(x,y,u,v,a,c)
    n=[(x-u).abs,(y-v).abs,1].max
    (0..n).each{|i|disque(x+(u-x)*i/n,y+(v-y)*i/n,a,c)}
  end
  def nain(k,gris)
    bx,by,sx,sy,gx,gy,hx,hy=POSES[k]
    # Les bottes restent plantées sur le tablier.
    [9,26].each_with_index do |pied,i|
      j=pied+(i==0 ? 2 : 1)+(by-24)/2
      membre(bx,by,j,31,3,0);membre(j,31,pied,35,2,0)
      r(pied-3,34,8,3,0);r(pied-2,33,5,1,7);r(pied+2,35,2,1,8)
      r(j-2,30,4,2,2)
    end
    membre(bx,by-2,sx,sy,7,0)
    membre(bx-1,by-3,sx-1,sy,5,2)
    r(bx-7,by-1,15,3,0);r(bx-6,by,12,1,7);r(bx+2,by-1,3,3,9);p(bx+3,by,6)
    visage(sx,sy,gris,POSES[k-1][2]-sx,k<2)
    co,si=marteau(gx,gy,hx,hy)
    ex=(sx+gx)/2-2;ey=[(sy+gy)/2+5,by-1].min
    membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,gx,gy,3,0)
    membre(ex,ey,gx,gy,2,7);fil(ex,ey-2,gx,gy-2,9)
    disque(sx-3,sy,5,0);disque(sx-3,sy,4,3)
    r(sx-5,sy-3,5,1,5);r(sx-7,sy+1,9,2,2);p(sx-3,sy,9)
    [0,4].each do |i|
      u=gx+(co*i).round;v=gy+(si*i).round
      disque(u,v,2,0);r(u-1,v-1,3,2,8);p(u+1,v-1,9)
    end
    # Enclume fixe et billette portée au blanc.
    r(35,26,20,3,0);r(40,28,8,7,0);r(37,34,14,3,0)
    r(36,27,18,1,4);r(41,29,2,5,3);r(38,35,11,1,3)
    r(38,25,14,1,k<4 ? 10 : 9)
    return if k>5
    # Paraboles issues d’un même point d’impact.
    15.times do |n|
      vx=(n*7%15-7)*0.63
      vy=2+(n*11%13)*0.46
      u=44+(vx*(k+1)).round
      v=24-(vy*(k+1)-0.84*k*k).round
      next unless u.between?(1,62) && v<26
      p(u,v,k<3 ? 10 : 9);p(u-(vx<=>0),v+1,11)
    end
    if k==0
      r(37,24,15,1,10);r(44,20,1,7,10)
      fil(39,20,47,26,10);fil(48,20,41,26,10)
    end
  end
  def visage(sx,sy,gris,retard,cligne)
    # Mèches et moustache suivent la tête avec un léger retard.
    x=sx+2;y=sy-6
    disque(x,y,6,0)
    ombre,barbe,reflet=gris ? [3,4,5] : [6,7,9]
    9.times do |j|
      u=x-1+j/3+retard*j/9
      r(u-1,y+2+j,11-j/2,1,0)
      r(u,y+2+j,9-j/2,1,ombre)
      [1,4,6].each{|a|p(u+a,y+2+j,a==6 ? reflet : barbe) if a<9-j/2}
    end
    r(x+3,y,4,3,8);p(x+6,y,10);r(x+1,y+3,8,1,reflet)
    p(x+3,y-1,10);p(x+4,y-1,9)
    # Casque bombé, nasal et rivets.
    disque(x-1,y-3,5,0);disque(x-1,y-3,4,3)
    r(x-4,y-6,5,1,4);r(x-3,y-6,2,1,5)
    r(x-7,y-3,14,3,0);r(x-6,y-3,13,1,8)
    r(x,y-7,2,7,7);r(x,y-7,1,5,9);p(x+1,y-3,10)
    r(x+2,y-1,2,1,cligne ? 8 : 10)
  end
  def marteau(gx,gy,hx,hy)
    # Une masse à deux mains. Le fer tourne perpendiculairement au manche.
    angle=Math.atan2(hy-gy,hx-gx)
    co=Math.cos(angle);si=Math.sin(angle)
    tx=gx-(co*5).round;ty=gy-(si*5).round
    membre(tx,ty,hx,hy,1,0);fil(tx,ty,hx,hy,8)
    (-5..5).each do |j|
      (-5..5).each do |i|
        a=(i*co+j*si).round.abs;b=(-i*si+j*co).round.abs
        next if a>3 || b>4
        c=a==3 || b==4 ? 0 : b==3 ? 5 : i+j<0 ? 3 : 2
        p(hx+i,hy+j,c)
      end
    end
    p(hx,hy,9)
    [co,si]
  end
end
