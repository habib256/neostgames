# Le poids de la masse comprime les jambes et fait rentrer la tête.
# Deux appuis alternent au maintien. Le talon se lève juste avant la détente.
class FrappeSalle
  # Le bras prend son élan derrière le casque. Au relâchement les
  # jambes poussent, puis le buste avance pendant que la masse descend.
  ELAN=[
    GARDE[0],[26,31,27,22,32,25,40,15],
    [25,31,26,21,31,21,36,9],[24,30,24,20,29,18,29,5],
    [23,31,21,21,21,15,14,5],[22,33,19,23,15,15,6,8],
    [21,34,18,24,14,16,5,9],[25,30,23,20,28,12,23,5],
    [29,30,29,21,41,17],[31,33,32,25,44,26],
    [32,35,34,27,43,32],[32,36,35,28,42,34],
    [31,35,34,27,41,31,51,30],[30,34,32,26,39,30,49,27],
    [28,32,30,24,35,28,46,24],[27,31,28,22,33,27,43,20]
  ]
  # Une seule trajectoire de collision pour les deux frappes verticales.
  (8..11).each{|k|ELAN[k].concat(FERS[2][k])}

  def charge(k)
    a=ELAN[k]
    dessine(2,k,arc: ELAN) do |sx,sy,gx,gy,hx,hy|
      # Le coude rejoint la ligne épaule-poing juste avant l'impact.
      ux=sx-3
      ex=(ux+gx)/2
      ey=(sy+gy)/2+[0,5,4,3,2,1,1,2,0,0,0,0,1,2,4,5][k]
      membre(ux,sy,ex,ey,3,0);membre(ex,ey,gx,gy,3,0)
      membre(ux,sy,ex,ey,2,3);membre(ex,ey,gx,gy,2,7)
      fil(ex,ey-2,gx,gy-2,9)
      disque(ux,sy,5,0);disque(ux,sy,4,3)
      r(ux-2,sy-3,5,1,5);r(ux-4,sy+1,9,2,2);p(ux,sy,9)
      co,si=marteau(gx,gy,hx,hy)
      [-1,3].each do |i|
        u=gx+(co*i).round;v=gy+(si*i).round
        disque(u,v,2,0);r(u-1,v-1,3,2,8);p(u+1,v-1,9)
      end
    end
    # Reflets sur les biseaux, arc de lumière et poussière aux pieds.
    x,y=a[6,2]
    if k.between?(4,9)
      fil(x-2,y-2,x+2,y-2,10)
      [[-6,1],[3,-4],[6,3]].each_with_index{|(dx,dy),i|p(x+dx,y+dy+k%2,9) if x+dx<58 && y+dy>0 && i!=k%3}
    end
    if k.between?(8,10)
      # Les deux filets sont tangents à l'arc du marteau.
      [[23,5],[32,3],[41,5],[48,9],[51,14],[53,21],[53,29]].each_cons(2).with_index do |(u,v),i|
        next unless i.between?((k-8)*2,(k-8)*2+2)
        fil(*u,*v,9)
        fil(u[0]-1,u[1]+2,v[0]-1,v[1]+2,10) if i.odd?
      end
    end
    if k.between?(10,14)
      age=k-10
      [[18,-2],[42,2],[36,-1]].each_with_index do |(u,d),i|
        px=u+d*(age+1)
        py=42-[0,2,4,3,1][age]-i
        r(px-1,py,3,1,age<2 ? 9 : 4)
        p(px-d,py-2,5)
      end
    end
    self
  end
end
LOURD=16.times.map{|k|FrappeSalle.new.charge(k)}
