require_relative '../mouvements/catalogue'

# Même convention que le balayage du forgeron : bassin, épaule, mains,
# fer. Chaque attaque part de la garde commune et y revient en douceur.
class FrappeSalle < Forgeron
  ARCS=[
    # Tibia. Bassin, épaule, genou, pointe de la botte. Le genou se
    # replie puis la semelle descend vers la cheville aux phases 8 à 11.
    [
      [27,31,28,22,35,34,41,42],[26,32,27,23,35,33,40,41],
      [25,33,25,24,34,32,39,39],[24,33,24,23,34,32,38,38],
      [24,32,23,22,35,31,38,37],[25,31,23,21,36,30,39,36],
      [26,30,23,20,37,29,41,35],[28,30,24,20,39,31,46,35],
      [31,31,26,21,41,35,49,38],[33,32,27,22,42,36,52,38],
      [33,32,27,22,42,36,52,37],[32,32,26,22,41,34,52,33],
      [30,31,25,21,40,32,47,34],[28,31,26,22,37,32,42,36],
      [27,32,27,23,35,32,40,39],[27,31,28,22,35,34,41,42]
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

  def coup_bas(k)
    bx,by,sx,sy,u,v,x,y=ARCS[0][k]
    # Appui arrière planté au sol. La masse reste derrière la tête.
    membre(bx,by,24,35,3,0);membre(24,35,18,40,3,0)
    membre(bx,by,24,35,2,3);membre(24,35,18,40,2,6)
    soleret(18,43)
    marteau(bx-5,by-5,bx-14,by-18)
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    piece(:buckle,bx-7,by-3)
    visage(sx,sy,false,ARCS[0][k-1][2]-sx,false)
    membre(sx-3,sy,sx-8,sy+6,3,0)
    membre(sx-8,sy+6,sx+3,sy+4,3,0)
    membre(sx-8,sy+6,sx+3,sy+4,2,7)
    piece(:fist,sx,sy+1)
    epauliere(sx-3,sy)
    # La protection de tibia et la semelle utilisent la même extrémité
    # que la table de contact lue par le 68000.
    membre(bx,by,u,v,4,0);membre(u,v,x-5,y-2,3,0)
    membre(bx,by,u,v,2,3);membre(u,v,x-5,y-2,2,6)
    # Le bord du cuissard et la genouillère séparent la jambe de la barbe.
    fil(bx+1,by-1,u,v-2,4)
    fil(bx+1,by+2,u,v+2,2)
    fil(u,v,x-5,y-2,7)
    fil(u+1,v,x-4,y-2,8)
    disque(u,v,3,1);disque(u,v,2,3)
    r(u-1,v-2,3,1,5);r(u-2,v-1,2,2,4)
    p(u-1,v-1,10);p(u+2,v,7)
    # Botte cloutée, bout ferré et semelle sombre.
    %w[000000.. 0889700. 07221000 07213450 06113560 07777700 0000000.].each_with_index do |row,j|
      row.chars.each_with_index{|c,i|p(x-6+i,y-4+j,c.to_i) unless c=='.'}
    end
    p(x,y,10)
    self
  end

  def dessine(type,k,cle=nil,arc: ARCS.fetch(type))
    return combat(3,0) if k.zero?
    return coup_bas(k) if type.zero?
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
      soleret(x,sol,pivot,i.zero?)
      r(u-2,v-1,5,2,3);p(u+1,v-1,5)
    end
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    piece(:buckle,bx-7,by-3)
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
    epauliere(sx-3,sy)
    [0,4].each do |i|
      u=gx+(co*i).round;v=gy+(si*i).round
      piece(:grip,u-2,v-2)
    end
    self
  end
end

FERS=FrappeSalle::ARCS.map{|arc|arc.map{|pose|pose[6,2]}}
COUPS=3.times.map{|type|16.times.map{|k|FrappeSalle.new.dessine(type,k)}}
