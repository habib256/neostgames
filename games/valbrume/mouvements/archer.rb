require_relative 'gobelin'

# Même crâne, mêmes genoux et articulations que Brisecroc. Le poignet
# de corde recule jusqu'à la joue. La main d'arc reste tendue au lâcher.
class ArcherGobelin < Gobelin
  # Main d'arc, encoche, coude, flexion du bois, inclinaison, appui.
  TIR=[
    [18,27,27,29,37,29,4, 6, 0],
    [17,25,43,12,48,23,4, 4, 0],
    [16,22,32,18,43,24,5, 2, 0],
    [15,20,27,20,40,23,5, 0, 0],
    [14,20,29,20,42,22,6, 0,-1],
    [13,20,31,20,44,21,7, 0,-1],
    [12,20,34,20,47,19,9, 0,-1],
    [11,20,36,20,49,18,10,0,-1],
    [10,20,40,19,49,17,3,-1,-1],
    [11,21,41,19,49,20,6, 1, 0],
    [14,23,37,22,47,23,4, 3, 0],
    [16,26,31,26,42,27,4, 5, 0]
  ].freeze

  def bande(k,pas=nil)
    x,y,n,h,ex,ey,courbure,pente,appui=TIR.fetch(k)
    b=35+appui
    if pas
      [true,false].each do |loin|
        dx,dy=PAS[(pas+(loin ? 8 : 0))%16]
        jambe(b,30,b+dx,43-dy,loin)
      end
    else
      jambe(b,30,44,43,true)
      jambe(b,30,26,43,false)
    end
    plan(:quiver,46,22,-7)
    [0,3,6].each do |i|
      fil(42+i,25,49+i,9,7)
      fil(48+i,10,50+i,6,11)
      fil(49+i,10,51+i,6,10)
    end
    membre(40,29,47,15,4,0)
    membre(40,29,47,15,3,6)
    fil(44,13,51,16,9)
    fil(43,15,50,18,7)
    plan(:hip,b,30,-2)
    membre(b,28,b-1,21,7,0)
    membre(b,28,b-1,21,6,3)
    fil(b-6,26,b+5,18,9)
    r(b-7,29,15,3,0)
    r(b-6,30,13,1,7)
    r(b-5,29,4,3,9)
    p(b-4,30,10)
    plan(:leftElbow,22,y+1,-1)
    pivot(:leftHand,x,y,-1)
    bras(31,22,22,y+1,x,y)
    tete(32+appui,13,k,false,0,k%3-1,0)
    # Bandeau d'acier bleui, plume claire et boucle d'oreille en cuivre.
    plan(:hood,32+appui,9,1)
    r(25+appui,8,16,2,2)
    r(26+appui,8,13,1,5)
    fil(41,9,46,2,0)
    fil(42,8,47,2,5)
    fil(42,7,45,2,4)
    plan(:rightElbow,ex,ey,2)
    pivot(:rightHand,n,h,3)
    bras(b+1,23,ex,ey,n,h)
    plan(:bow,x,y,4)
    [-1,1].each do |s|
      t=x+courbure+s*pente
      a=x+1+s*pente/2
      v=y+s*16
      membre(x,y,a,y+s*8,1,0)
      membre(a,y+s*8,t,v,1,0)
      fil(x,y,a,y+s*8,8)
      fil(a,y+s*8,t,v,9)
      r(t-1,v,3,2,7)
      p(t,v,10)
      corde=k.between?(3,7) ? n : x+courbure+1
      fil(t,v,corde,y,5)
    end
    if k.between?(2,7)
      plan(:shaft,n,h,5)
      t=k==2 ? h+7 : h
      fil(n-26,t,n,h,9)
      fil(n-26,t+1,n,h+1,0)
      fil(n-26,t,n-22,t-2,10)
      fil(n-26,t,n-22,t+2,5)
      r(n-5,h-1,4,2,11)
    end
    plan(:fingers,n,h,6)
    [[n,h],[x,y+1]].each do |u,v|
      disque(u,v,3,0)
      disque(u,v,2,7)
      r(u-1,v-1,3,1,9)
    end
    p(n-26,h,10) if k==7
    self
  end

  def bras(a,b,c,d,e,f)
    [[3,0],[2,13]].each do |rayon,encre|
      membre(a,b,c,d,rayon,encre)
      membre(c,d,e,f,rayon,encre)
    end
    disque(c,d,2,6)
    fil(c-1,d-1,c+1,d-1,9)
  end
end
