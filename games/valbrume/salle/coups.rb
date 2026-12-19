require_relative '../mouvements/catalogue'

# Même convention que le balayage du forgeron : bassin, épaule, mains,
# fer. Chaque attaque part de la garde commune et y revient en douceur.
class FrappeSalle < Forgeron
  ARCS=[
    # Rasant : flexion profonde, fente, puis balayage devant les tibias.
    [
      GARDE[0],[26,32,27,23,31,28,40,19],
      [25,33,25,24,28,28,33,16],[24,34,23,25,24,28,23,15],
      [23,35,22,26,21,29,14,18],[23,36,22,27,20,30,10,22],
      [25,36,24,27,22,32,10,29],[28,36,28,28,29,34,22,37],
      [31,36,33,28,37,35,49,38],[34,36,37,28,40,35,52,38],
      [35,35,38,27,40,34,52,37],[34,35,37,26,39,32,52,33],
      [32,34,35,25,37,30,50,29],[30,33,32,24,35,29,47,25],
      [28,32,30,23,33,28,44,21],[27,31,29,22,32,27,43,19]
    ],
    # Remontant : le fer plonge, les deux jambes poussent et le poignet
    # continue de tourner après le passage devant le menton adverse.
    [
      GARDE[0],[26,32,27,23,31,28,42,21],
      [25,33,26,24,30,29,42,25],[24,34,25,26,28,31,41,31],
      [23,35,25,27,26,32,37,37],[23,36,25,28,25,33,34,38],
      [25,36,28,28,29,33,40,38],[28,35,32,26,34,31,46,35],
      [31,32,35,23,38,27,51,27],[33,29,36,20,41,23,52,16],
      [33,28,35,18,40,19,49,10],[32,28,33,18,37,18,42,6],
      [30,29,31,19,35,19,37,6],[29,30,30,20,34,22,38,10],
      [28,31,29,21,34,25,41,14],[27,31,28,22,33,27,42,17]
    ],
    # Écrasant : armé derrière le casque, suspension, chute de la masse
    # et rebond court avant que le nain ne redresse le dos.
    [
      GARDE[0],[26,31,27,22,32,25,40,15],
      [25,31,26,21,31,21,36,9],[24,30,24,20,29,18,29,5],
      [23,29,22,19,26,17,20,6],[23,29,21,19,23,15,13,7],
      [24,29,22,19,24,14,13,8],[27,29,26,19,30,16,24,6],
      [31,31,32,21,38,19,49,11],[34,34,37,25,40,25,52,22],
      [35,36,38,28,40,32,52,36],[34,36,37,28,39,34,51,38],
      [32,35,35,27,38,30,51,30],[30,34,33,26,36,29,49,27],
      [28,32,30,24,34,28,46,24],[27,31,28,22,33,27,43,20]
    ]
  ]

  def dessine(type,k,cle=nil,arc: ARCS.fetch(type))
    return combat(3,0) if k.zero?
    bx,by,sx,sy,gx,gy,hx,hy=cle || arc[k]
    # Appui avant fixe à l'impact, talon arrière pivotant sur la pointe.
    pas=[0,0,0,0,0,0,1,4,6,6,6,6,6,4,2,0][k]
    [36+pas,18].each_with_index do |x,i|
      levage=i.zero? ? [0,0,0,0,0,1,3,2,0,0,0,0,0,2,1,0][k] : 0
      pivot=i.zero? ? 0 : [[(bx-27)/2,0].max,4].min
      sol=43-levage
      u=(x+bx)/2+3+(by-30)/2
      v=(by+sol)/2-2-levage/2
      membre(bx,by-1,u,v,3,0);membre(u,v,x,sol-3-pivot,3,0)
      membre(bx,by-1,u,v,2,i.zero? ? 1 : 3)
      membre(u,v,x,sol-3-pivot,2,i.zero? ? 2 : 6)
      (-3..5).each do |j|
        y=sol-(pivot*(5-j)/8.0).round
        a=j<3 ? 5 : 3
        r(x+j,y-a+1,1,a,0);p(x+j,y-1,2)
        p(x+j,y-2,4) if j>=2
        p(x+j,y-5,i.zero? ? 6 : 8) if j<3
      end
      r(u-2,v-1,5,2,3);p(u+1,v-1,5)
    end
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    r(bx-7,by-3,16,4,0);r(bx-6,by-2,14,1,7)
    r(bx+4,by-3,3,3,9);p(bx+5,by-2,6)
    dx=arc[k-1][2]-sx;dy=arc[k-1][3]-sy
    visage(sx+(dx*0.35).round,sy+(dy*0.42).round,false,dx,false)
    if block_given?
      yield sx,sy,gx,gy,hx,hy
      return self
    end
    co,si=marteau(gx,gy,hx,hy)
    # Coude serré à la poitrine dans l’armé, puis ouvert en extension.
    tension=[gx-sx,0].max
    ex=(sx+gx)/2-4+tension/3
    ey=[(sy+gy)/2+6-tension/3,by].min
    membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,gx,gy,3,0)
    membre(ex,ey,gx,gy,2,7);fil(ex,ey-2,gx,gy-2,9)
    disque(sx-3,sy,5,0);disque(sx-3,sy,4,3)
    r(sx-5,sy-3,5,1,5);r(sx-7,sy+1,9,2,2);p(sx-3,sy,9)
    [0,4].each do |i|
      u=gx+(co*i).round;v=gy+(si*i).round
      disque(u,v,2,0);r(u-1,v-1,3,2,8);p(u+1,v-1,9)
    end
    self
  end
end

FERS=FrappeSalle::ARCS.map{|arc|arc.map{|pose|pose[6,2]}}
COUPS=3.times.map{|type|16.times.map{|k|FrappeSalle.new.dessine(type,k)}}
