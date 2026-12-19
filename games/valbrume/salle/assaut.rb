require_relative '../mouvements/catalogue'

# Point de contact visible des deux estocs, de la semelle, du fer
# et du bord du bouclier. La poussée culmine aux poses 4 et 5.
PORTEES=[
  [[42,27],[37,28],[33,26],[46,23],[63,17],[62,18],[51,23],[42,29]],
  [[42,29],[37,31],[34,34],[45,35],[54,35],[55,34],[46,32],[42,29]],
  [[41,42],[40,38],[39,32],[44,29],[55,24],[54,26],[44,33],[41,39]],
  [[42,18],[36,10],[25,7],[37,8],[51,21],[52,34],[48,32],[44,23]],
  [[34,27],[40,29],[42,27],[47,23],[55,21],[54,23],[47,26],[39,28]]
]

class Assaillant < Forgeron
  # Ancrages du bassin et de l’épaule. Les deux poussées du bras et la
  # charge du bouclier partagent les mêmes appuis et la même détente.
  POUSSEE=[GARDE[0],[25,32,26,23],[24,34,24,24],[28,32,30,22],
           [33,31,37,21],[34,33,37,23],[31,33,33,24],[28,31,29,22]]
  # Le couteau part de la ceinture. La pointe et le tranchant sont
  # dessinés depuis le même repère que la collision du 68000.
  ESTOC=[[27,31,28,22],[25,32,26,23],[23,33,23,23],[28,33,30,22],
         [35,34,39,23],[35,34,39,23],[31,33,33,23],[27,31,28,22]]
  PRISE=[[31,31],[24,30],[20,27],[33,25],[50,19],[49,20],[38,25],[30,31]]

  # Le second départ reprend le dernier dessin du premier estoc.
  # Le poids descend sur le genou avant et la pointe vise le tibia.
  ESTOC_BAS=[ESTOC.last,[26,33,26,24],[25,35,25,26],[28,36,29,27],
             [32,37,35,28],[33,36,36,27],[30,34,32,25],ESTOC.last]
  PRISE_BASSE=[PRISE.last,[24,31],[21,33],[32,34],[41,34],[42,33],[33,32],PRISE.last]

  def poignard(k,gx,gy,x,y)
    # Fil clair au-dessus de la gorge bleutée, quillons en bronze.
    debut=gx+4
    section('blade',x,y) do
      (debut..x).each do |i|
        j=y+((gy-y)*(x-i).to_f/(x-gx)).round
        a=[2,x-i].min
        r(i,j-a,1,2*a+1,0)
        p(i,j,a==2 ? 4 : 10)
        if a==2
          p(i,j-1,(i-debut-k)%6<3 ? 10 : 5)
          p(i,j+1,2)
        end
      end
      r(debut-1,gy-4,3,9,0)
      r(debut,gy-3,1,7,8);r(debut-1,gy-2,1,5,9)
      [-3,3].each{|d|r(debut-1,gy+d,2,1,9);p(debut,gy+d,10)}
      if k==4
        r(x-3,y-3,1,4,10)
        r(x-4,y-2,3,1,10)
      end
    end
  end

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
    soleret(x,y,0,loin)
    r(u-2,v-1,5,2,3);p(u+1,v-1,5)
  end

  def poing(x,y)
    piece(:fist,x-3,y-3)
  end

  def attaque(type,k)
    return combat(3,0) if k.zero? && type>1
    x,y=PORTEES[type][k]
    poses=[ESTOC,ESTOC_BAS,BOTTE,PLONGEE,POUSSEE][type]
    bx,by,sx,sy=poses[k]
    if type==3
      # Talons remontés derrière le corps pendant la chute.
      h=[0,5,10,12,11,8,6,4][k]
      appui(bx,by,bx+5,43-h/2,true)
      appui(bx,by,bx-11,43-h,false)
    elsif type.zero?
      # Recul sur le talon, puis grande fente sur le pied avant.
      appui(bx,by,[36,36,36,42,48,48,42,36][k],k==3 ? 41 : 43,true)
      appui(bx,by,18,43,false)
    elsif type==1
      appui(bx,by,[36,37,39,42,45,45,41,36][k],43,true)
      appui(bx,by,18,43,false)
    elsif type==2
      appui(bx,by,18,43,false)
    else
      appui(bx,by,36+[0,0,0,2,5,5,3,0][k],43,true)
      appui(bx,by,18,43,false)
    end
    # Quand la main avant est libre, l’autre retient la masse près du flanc.
    if type<2
      # Masse sanglée dans le dos, la main libre équilibre la fente.
      marteau(bx-5,by-5,bx-14,by-18)
      membre(sx+2,sy,bx+8,by,3,0)
      poing(bx+8,by)
    elsif [2,4].include?(type)
      u=sx+4;v=sy+5
      membre(sx+1,sy,u,v,3,0)
      marteau(u,v,u+10-[0,4,10,17,20,19,10,3][k],v-10)
    end
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    piece(:buckle,bx-7,by-3)
    visage(sx,sy,false,k.zero? ? 0 : poses[k-1][2]-sx,false)
    case type
    when 0
      gx,gy=PRISE[k]
    when 1
      gx,gy=PRISE_BASSE[k]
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
    if type.zero?
      ex=[24,19,15,26,43,42,30,24][k]
      ey=[30,29,27,27,21,22,28,30][k]
    elsif type==1
      ex=[24,19,17,25,36,37,26,24][k]
      ey=[30,30,31,34,32,31,31,30][k]
    end
    membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,gx,gy,3,0)
    membre(ex,ey,gx,gy,2,7);fil(ex,ey-2,gx,gy-2,9)
    epauliere(sx-3,sy)
    poing(gx,gy)
    poignard(k,gx,gy,x,y) if type<2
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
