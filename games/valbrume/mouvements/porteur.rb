require_relative 'gobelin'

# Les deux soldats lâchent leurs armes pour saisir Eira. Les mains sont
# placées d'abord à hauteur de la taille, puis sous les épaules et les
# genoux. Une fois la charge levée, les deux porteurs marchent au pas.
class Porteur < Gobelin
  ROULIS=[0,1,1,0,-1,-1,0,0].freeze
  def porte(k)
    marche=k>=6
    pas=(k-6)*2
    b=34
    v=marche ? 30+ROULIS[(k-6)%8] : [30,31,34,36,33,30][k]
    [true,false].each do |loin|
      dx,dy=marche ? FUITE[(pas+(loin ? 8 : 0))%16] : [loin ? 8 : -8,0]
      jambe(b,v,b+dx,43-dy,loin)
    end
    sx=marche ? b-1 : b-4
    sy=v-10
    x,y=marche ? [39,sy-10] : [[16,21],[14,15],[16,23],[16,32],[17,22],[23,11]][k]
    plan(:hip,b,v,-2)
    membre(b,v-2,sx,sy,7,0);membre(b,v-2,sx,sy,6,6)
    fil(b-6,v-3,sx+3,sy-1,8)
    r(27,v-2,15,3,0);r(28,v-1,13,1,7);r(30,v-2,4,3,9)
    # Le visage reste du côté libre de la charge.
    tete(sx-(marche ? 7 : 3),sy-6,k%8,false,k%3-1,k%2,marche ? -2 : 1)
    ex=marche ? 43 : (x+sx)/2
    ey=(sy+y)/2+(marche ? 2 : 5)
    plan(:rightElbow,ex,ey,3)
    pivot(:rightHand,x,y,4)
    membre(sx+3,sy,ex,ey,3,0);membre(ex,ey,x,y,3,0)
    membre(sx+3,sy,ex,ey,2,13);membre(ex,ey,x,y,2,13)
    disque(sx+3,sy,5,0);disque(sx+3,sy,4,2)
    r(sx,sy-2,7,2,4);r(sx+1,sy-2,3,1,5)
    disque(x,y,4,0);disque(x,y,3,13)
    r(x-1,y-2,3,1,14);r(x-2,y+2,5,1,12)
    self
  end
end
