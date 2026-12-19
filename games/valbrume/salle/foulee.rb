require_relative '../mouvements/catalogue'

# Les poses paires restent celles du catalogue. Pour les impaires, les
# membres sont redessinés après interpolation des articulations. Les bras
# et le marteau suivent leur arc à la demi-trame.
class DemiPas < Forgeron
  def milieu(table,k)
    (table[k]+table[(k+1)%table.length]+1).div(2)
  end

  def semelle(k)
    cycle=@vite ? COURSE : MARCHE
    x,h=cycle[k]
    u,v=cycle[(k+1)%16]
    # Arrondir la hauteur vers le haut préserve les instants de contact.
    [(x+u+1).div(2),(h+v+1).div(2)]
  end

  def jambe(k,loin)
    pas=(k+(loin ? 8 : 0))%16
    dx,h=semelle(pas)
    x=@bassin+dx;y=43-h
    # Le contact roule du talon vers la pointe sans déplacer la semelle.
    # En l'air la cheville se replie avant le retour du genou vers l'avant.
    pente=milieu(@vite ? [-2,0,0,0,2,4,6,7,7,6,5,4,2,0,-2,-3] :
                   [-2,-1,0,0,0,0,1,2,4,5,5,4,3,1,-1,-2],pas)
    cheville=y-3-[0,pente].max+(pente*3/8.0).round
    genou=@bassin+milieu(@vite ? [8,8,7,5,2,-1,-4,-6,-5,-2,2,6,10,12,12,10] :
                            [6,6,6,5,4,3,1,-1,-2,-2,0,3,6,8,8,7],pas)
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
  def intermediaire(rang,k)
    @vite=rang==2
    @bassin=29
    # Amortissement à la réception, puis extension avant le prochain appui.
    t=k%8
    a=(k+0.5)*Math::PI/8
    @by=milieu(@vite ? [29,31,32,31,29,27,26,27] : [31,32,32,31,30,29,29,30],t)
    sx=@bassin+milieu(@vite ? [5,6,7,7,6,5,4,4] : [1,2,2,2,1,1,0,0],t)
    sy=milieu(@vite ? [19,21,23,23,22,20,18,18] : [21,22,23,23,22,21,20,20],t)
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
    tete=milieu(@vite ? [18,20,22,23,22,21,19,18] : [21,21,22,23,23,22,21,20],t)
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

FOULEE=[1,2].map do |rang|
  NAIN[rang].each_with_index.flat_map do |pose,k|
    [pose,DemiPas.new.intermediaire(rang,k)]
  end
end
