require_relative '../mouvements/catalogue'

# Point de contact visible du gant, de la crosse, de la semelle, du fer
# et du bord du bouclier. La poussée culmine aux poses 4 et 5.
PORTEES=[
  [[34,27],[31,27],[29,24],[40,21],[53,20],[51,22],[41,25],[35,26]],
  [[35,24],[37,25],[39,27],[45,27],[54,25],[55,26],[46,27],[38,26]],
  [[41,42],[40,38],[39,32],[44,29],[55,24],[54,26],[44,33],[41,39]],
  [[42,18],[36,10],[25,7],[37,8],[51,21],[52,34],[48,32],[44,23]],
  [[34,27],[40,29],[42,27],[47,23],[55,21],[54,23],[47,26],[39,28]]
]

class Assaillant < Forgeron
  # Ancrages du bassin et de l’épaule. Les deux poussées du bras et la
  # charge du bouclier partagent les mêmes appuis et la même détente.
  POUSSEE=[GARDE[0],[25,32,26,23],[24,34,24,24],[28,32,30,22],
           [33,31,37,21],[34,33,37,23],[31,33,33,24],[28,31,29,22]]
  BOTTE=[GARDE[0],[26,33,27,24],[25,32,24,22],[26,30,23,20],
         [29,29,24,19],[29,30,25,20],[27,32,26,23],[27,32,28,23]]
  PLONGEE=[GARDE[0],[26,30,26,20],[26,26,25,17],[28,25,29,16],
           [31,27,34,18],[32,30,36,22],[30,31,33,23],[28,31,30,22]]

  def appui(bx,by,x,y,loin)
    u=(x+bx)/2+3+(by-30)/2
    v=(by+y)/2-2
    membre(bx,by-1,u,v,3,0);membre(u,v,x,y-3,3,0)
    membre(bx,by-1,u,v,2,loin ? 1 : 3)
    membre(u,v,x,y-3,2,loin ? 2 : 6)
    r(x-3,y-4,6,5,0);r(x-3,y-2,9,3,0)
    r(x-2,y-1,7,1,2);r(x+2,y-2,3,1,4)
    r(x-3,y-5,6,1,loin ? 6 : 8)
    r(u-2,v-1,5,2,3);p(u+1,v-1,5)
  end

  def poing(x,y)
    disque(x,y,3,0);r(x-2,y-2,5,4,7)
    r(x-2,y-2,5,1,9);r(x+2,y-1,1,2,8);p(x+1,y-2,10)
  end

  def attaque(type,k)
    return combat(3,0) if k.zero?
    x,y=PORTEES[type][k]
    poses=[POUSSEE,POUSSEE,BOTTE,PLONGEE,POUSSEE][type]
    bx,by,sx,sy=poses[k]
    if type==3
      # Talons remontés derrière le corps pendant la chute.
      h=[0,5,10,12,11,8,6,4][k]
      appui(bx,by,bx+5,43-h/2,true)
      appui(bx,by,bx-11,43-h,false)
    elsif type==2
      appui(bx,by,18,43,false)
    else
      appui(bx,by,36+[0,0,0,2,5,5,3,0][k],43,true)
      appui(bx,by,18,43,false)
    end
    # Quand la main avant est libre, l’autre retient la masse près du flanc.
    if [0,2,4].include?(type)
      u=sx+4;v=sy+5
      membre(sx+1,sy,u,v,3,0)
      marteau(u,v,u+10-[0,4,10,17,20,19,10,3][k],v-10)
    end
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    r(bx-7,by-3,16,4,0);r(bx-6,by-2,14,1,7)
    r(bx+4,by-3,3,3,9);p(bx+5,by-2,6)
    visage(sx,sy,false,poses[k-1][2]-sx,false)
    case type
    when 0
      gx=x-3;gy=y
    when 1
      # Inversion de la prise, poussée de la crosse renforcée de bronze.
      gx=x-6;gy=y+1
      hx=gx-[0,-4,4,10,13,13,8,-2][k]
      hy=gy-[0,12,12,8,3,3,10,12][k]
      marteau(gx,gy,hx,hy)
      membre(gx,gy,x-1,y,1,0);fil(gx,gy,x-1,y,8)
      r(x-2,y-2,3,5,0);r(x-1,y-1,2,3,9)
    when 2
      gx=sx+[0,4,1,-3,-7,-5,0,4][k];gy=sy+6
    when 3
      gx,gy=[[32,27],[31,22],[28,19],[32,19],[38,21],[41,27],[37,25],[34,25]][k]
      marteau(gx,gy,x,y)
    when 4
      a=[0,5,8,8,6,6,8,5][k]
      gx=x-a;gy=y
    end
    ex=(sx+gx)/2-3+[gx-sx,0].max/4
    ey=[(sy+gy)/2+6-[gx-sx,0].max/3,by].min
    membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,gx,gy,3,0)
    membre(ex,ey,gx,gy,2,7);fil(ex,ey-2,gx,gy-2,9)
    disque(sx-3,sy,5,0);disque(sx-3,sy,4,3)
    r(sx-5,sy-3,5,1,5);r(sx-7,sy+1,9,2,2);p(sx-3,sy,9)
    poing(gx,gy)
    bouclier(gx,gy,a) if type==4
    if type==2
      # Le genou se lève avant que la botte se déplie.
      u=[0,34,36,38,40,40,36,33][k]
      v=[0,31,25,23,24,25,27,32][k]
      membre(bx,by,u,v,4,0);membre(u,v,x-4,y,3,0)
      membre(bx,by,u,v,2,3);membre(u,v,x-4,y,2,6)
      r(u-2,v-2,5,2,4);p(u+1,v-2,5)
      r(x-5,y-5,6,9,0);r(x-4,y-4,3,7,2)
      r(x-1,y-4,1,7,5);r(x-5,y-2,1,5,8)
    end
    self
  end
end

ASSAUT=5.times.map{|type|8.times.map{|k|Assaillant.new.attaque(type,k)}}
