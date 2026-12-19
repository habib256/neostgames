require_relative '../../../assets/valbrume/nain'

class Forgeron < Toile
  # Écarter le bord du cadre des étincelles et du marteau levé.
  def initialize
    super(64,48)
  end
  def p(x,y,c)
    super(x,y+(@hausse || 0),c) if x.between?(0,63)
  end

  # Coordonnées de la semelle par rapport au bassin et hauteur sous le pied.
  # Le déplacement de la caméra compense exactement le recul en appui.
  MARCHE=[[8,0],[6,0],[4,0],[2,0],[0,0],[-2,0],[-4,0],[-6,0],
          [-8,0],[-9,1],[-8,3],[-6,5],[-2,6],[3,5],[7,3],[9,1]]
  COURSE=[[10,0],[6,0],[2,0],[-2,0],[-6,0],[-10,0],[-13,3],[-15,6],
          [-14,9],[-12,11],[-8,12],[-3,11],[3,9],[9,7],[13,5],[13,2]]
  def jambe(k,loin)
    pas=(k+(loin ? 8 : 0))%16
    dx,h=(@vite ? COURSE : MARCHE)[pas]
    x=@bassin+dx;y=43-h
    # Le contact roule du talon vers la pointe sans déplacer la semelle.
    # En l'air la cheville se replie avant le retour du genou vers l'avant.
    pente=(@vite ? [-2,0,0,0,2,4,6,7,7,6,5,4,2,0,-2,-3] :
                   [-2,-1,0,0,0,0,1,2,4,5,5,4,3,1,-1,-2])[pas]
    cheville=y-3-[0,pente].max+(pente*3/8.0).round
    genou=@bassin+(@vite ? [8,8,7,5,2,-1,-4,-6,-5,-2,2,6,10,12,12,10] :
                            [6,6,6,5,4,3,1,-1,-2,-2,0,3,6,8,8,7])[pas]
    v=(@by+cheville)/2-(h>0 ? h/3 : 0)
    membre(@bassin,@by-1,genou,v,3,0)
    membre(genou,v,x,cheville,3,0)
    membre(@bassin,@by-1,genou,v,2,loin ? 1 : 3)
    membre(genou,v,x,cheville,2,loin ? 2 : 6)
    (-3..5).each do |i|
      j=y-[0,pente].max+(pente*(i+3)/8.0).round
      r(x+i,j-(i<2 ? 4 : 2),1,i<2 ? 5 : 3,0)
      p(x+i,j-1,loin ? 1 : 2)
      p(x+i,j-2,loin ? 2 : 4) if i.between?(2,4)
      p(x+i,j-4,loin ? 6 : 8) if i<2
    end
    r(genou-2,v-1,5,2,loin ? 2 : 3)
    p(genou+1,v-1,5) unless loin
  end
  def pose(rang,k)
    if rang==0
      @hausse=7
      nain(k,false)
      return self
    end
    @vite=rang==2
    @bassin=29
    # Amortissement à la réception, puis extension avant le prochain appui.
    t=k%8
    a=k*Math::PI/8
    @by=(@vite ? [29,31,32,31,29,27,26,27] : [31,32,32,31,30,29,29,30])[t]
    sx=@bassin+(@vite ? [5,6,7,7,6,5,4,4] : [1,2,2,2,1,1,0,0])[t]
    sy=(@vite ? [19,21,23,23,22,20,18,18] : [21,22,23,23,22,21,20,20])[t]
    # Rotation du buste et retard du marteau porté en travers de l'épaule.
    pivot=(Math.cos(a-0.32)*2).round
    gx=sx+10+pivot;gy=sy+4+(Math.sin(a*2-0.6)*2).round
    hx=sx-14+pivot;hy=sy-8+(Math.cos(2*a-1.6)*(@vite ? 3 : 2)).round
    jambe(k,true)
    jambe(k,false)
    membre(@bassin,@by-3,sx,sy,7,0)
    membre(@bassin,@by-3,sx,sy,6,2)
    r(@bassin-7,@by-3,16,4,0);r(@bassin-6,@by-2,14,1,7)
    r(@bassin+4,@by-3,3,3,9);p(@bassin+5,@by-2,6)
    membre(sx+2,sy+4,gx,gy,3,0)
    marteau(gx,gy,hx,hy)
    disque(gx,gy,3,0);r(gx-1,gy-1,4,2,8)
    # Le casque suit l'impact un temps après les hanches, la barbe encore après.
    tete=(@vite ? [18,20,22,23,22,21,19,18] : [21,21,22,23,23,22,21,20])[t]
    visage(sx,tete,false,(@vite ? -4 : -1)+(3*Math.sin(a*2-1.5)).round,false)
    # Coude et poignet passent par deux arcs décalés. La main remonte
    # à chaque extrémité et passe au plus bas à hauteur de la ceinture.
    bal=-Math.cos(a-0.15)
    poignet=-Math.cos(a-0.56)
    ex=sx-4+(bal*7).round
    ey=sy+7-(bal**2*5).round
    px=ex+(@vite ? 5 : 3)+(poignet*5).round
    py=ey+(@vite ? 1 : 4)-(poignet*(@vite ? 7 : 4)).round
    membre(sx-3,sy,ex,ey,3,0);membre(ex,ey,px,py,3,0)
    membre(ex,ey,px,py,2,7);fil(ex,ey-1,px,py-1,9)
    disque(sx-3,sy,5,0);disque(sx-3,sy,4,3)
    r(sx-5,sy-3,5,1,5);r(sx-7,sy+1,9,2,2);p(sx-3,sy,9)
    disque(px,py,3,0);r(px-1,py-1,4,3,7);r(px-1,py-1,3,1,9)
    self
  end
end
POSES=3.times.map{|r|16.times.map{|k|Forgeron.new.pose(r,k)}}
def ppm(nom,lignes)
  couleurs=PALETTE.map{|m|m.chars.map{|c|34*c.to_i}.pack('C*')}+["\xff\x00\xff".b]
  File.open(nom,'wb') do |f|
    f.write("P6\n#{lignes.first.size} #{lignes.size}\n255\n")
    lignes.each{|l|f.write(l.map{|c|couleurs[c]}.join)}
  end
end
ppm('out/nain.ppm',POSES.flat_map{|rangee|48.times.map{|j|rangee.flat_map{|t|t.l[j]}}}) if __FILE__ == $0
