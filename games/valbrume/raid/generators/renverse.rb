require_relative '../../mouvements/poses'

# Le héros bascule en arrière. Après le premier contact, le casque
# rebondit une fois, le genou se plie et le marteau retombe sur le chemin.
class Renverse < Forgeron
  # Centre du casque, inclinaison, bassin, genou, talon et tête de la masse.
  CHUTE = [
    [17,17,18, 30,32, 34,30, 40,43, 42,20],
    [15,23,36, 31,34, 37,27, 44,41, 46,28],
    [13,32,75, 33,36, 41,24, 50,36, 40,39],
    [14,27,43, 33,35, 40,26, 49,40, 41,36],
    [13,31,57, 33,36, 40,28, 49,42, 40,40]
  ].freeze

  # Échantillonner depuis la destination pour ne pas trouer les contours.
  def profil(x,y,angle)
    tete=Forgeron.new
    tete.piece(:casque,5,4)
    tete.r(17,16,4,2,7)
    tete.fil(17,16,20,16,0)
    tete.piece(:barbe,6,22)
    a=angle*Math::PI/180
    c=Math.cos(a);s=Math.sin(a)
    (-13..24).each do |i|
      (-17..22).each do |j|
        u=16+(i*c-j*s).round
        v=15+(i*s+j*c).round
        next unless u.between?(0,31) && v.between?(0,36)
        couleur=tete.l[v][u]
        p(x+i,y+j,couleur) if couleur>=0
      end
    end
  end

  def dessine(k)
    x,y,a,b,h,g,j,u,v,m,n=CHUTE.fetch(k)
    # Jambe allongée derrière la jambe repliée.
    pied=[44,49,55,55,55][k]
    membre(b,h,pied-2,40,4,0)
    membre(b,h,pied-2,40,3,2)
    membre(b,h-1,pied-3,39,1,3)
    [[pied,43],[u,v]].each_with_index do |(px,py),i|
      if i==1
        membre(b,h,g,j,5,0);membre(g,j,u,v-3,4,0)
        membre(b,h,g,j,4,2);membre(g,j,u,v-3,3,7)
        fil(g+1,j-2,u+1,v-5,9)
        disque(g,j,4,0);disque(g,j,3,3)
        fil(g-2,j-2,g+1,j-2,5);p(g-2,j-1,10)
        fil(g-2,j+2,g+2,j+2,1)
      end
      Armure::KIT[:boot].each_with_index do |row,dy|
        row.each_char.with_index do |ch,dx|
          p(px+dy-3,py-dx,ch.hex) unless ch==' '
        end
      end
    end
    membre(x+7,y+3,b,h,7,0);membre(x+7,y+3,b,h,6,3)
    membre(x+7,y+5,b,h+2,4,2)
    r(b-2,h-7,5,13,0);r(b-1,h-6,3,11,7)
    r(b-2,h-4,5,5,9);r(b-1,h-3,3,3,6);p(b,h-2,10)
    profil(x,y,a)
    if k==4
      # Reprendre à la main le cimier, la paupière close et les
      # mèches de la barbe après la rotation au contact du sol.
      %w[
        .......00000
        .....00455430
        ....0089432870
        ...00987767660
        ..005a9876698700
        ..054338879708860009990
        .05443129a8709986089a98000
        005532100990898800898877980
        04543210086899800678606788760
        0aa42100986896007887067876660
        0553210096778607887067876600
        04553209770066789706787660
        0a43099703066799706787660
        0453308804420678766787660
        005320996543206667876660
        .0422007654421000666600
      ].each_with_index do |row,j|
        row.each_char.with_index{|ch,i|p(i+1,j+20,ch.hex) unless ch=='.'}
      end
    end
    # Le bras et le manche passent devant le plastron.
    sx=x+4;sy=[y+8,39].min
    gx=m-12;gy=[sy+4,41].min
    membre(sx,sy,gx,gy,4,0);membre(sx,sy,gx,gy,3,7)
    fil(sx,sy-2,gx,gy-2,9)
    marteau(gx,gy,m,n)
    fil(gx+3,gy,m-4,n,9) if k>=2
    epauliere(sx,sy)
    piece(:fist,gx-3,gy-3)
    self
  end
end
