require 'json'

# Les deux moteurs lisent les mêmes gravures de profil. L'espace laisse
# apparaître le plan arrière et l'indice zéro fournit le contour opaque.
module Armure
  KIT=JSON.parse(File.read(File.join(__dir__,'../animations/forge/kit.json')),symbolize_names:true)
  PROFIL=JSON.parse(File.read(File.join(__dir__,'../animations/hybrid/profil.json')),symbolize_names:true)
  PROFIL.each{|nom,lignes|KIT[nom]=lignes.map{|l|l.tr('.',' ')}}
  def piece(nom,x,y,retard=0)
    lignes=KIT.fetch(nom)
    lignes.each_with_index do |ligne,j|
      dx=(retard*j.to_f/(lignes.size-1)).round
      ligne.each_char.with_index { |c,i| p(x+i+dx,y+j,c.hex) unless c==' ' }
    end
  end

  def visage(sx,sy,gris,retard,cligne)
    return super if gris
    x=sx+2;y=[sy-6,12-(@hausse||0)].max
    piece(:casque,x-11,y-11)
    r(x+1,y+1,4,2,7) if cligne
    piece(:barbe,x-10,y+7,retard.clamp(-3,3))
  end

  def epauliere(x,y)
    piece(:epaule,x-6,y-4)
  end

  # Chaque colonne suit l'inclinaison donnée par la semelle du mouvement.
  def soleret(x,y,pente=0,loin=false)
    KIT[:boot].each_with_index do |row,j|
      row.each_char.with_index do |c,i|
        next if c==' '
        dy=(pente*(i-1).clamp(0,8)/8.0).round-[pente,0].max
        color=c.hex
        p(x+i-4,y+j-6+dy,loin && color>1 ? color-1 : color)
      end
    end
  end

  def marteau(gx,gy,hx,hy)
    a=Math.atan2(hy-gy,hx-gx)
    u=Math.cos(a);v=Math.sin(a)
    tx=gx-(u*5).round;ty=gy-(v*5).round
    membre(tx,ty,hx,hy,1,0);fil(tx,ty,hx,hy,8)
    # Biseau plus court quand le fer passe près du haut du cadre.
    bord=[hy+(@hausse||0)-1,hx-1,62-hx,5].min
    (-5..5).each do |j|
      (-5..5).each do |i|
        next if j.abs>bord
        w=(i*u+j*v).round.abs;l=(j*u-i*v).round.abs
        next if l>5 || w>3 || l+w>7
        haut=i+j<0
        c=if w==3 || l==5 || l+w==7 then 0
          elsif l==4 then haut ? 10 : 5
          elsif l==3 then haut ? 3 : 1
          elsif w==2 then haut ? 5 : 3
          elsif w.zero? then haut ? 9 : 7
          else haut ? 4 : 2
          end
        p(hx+i,hy+j,c)
      end
    end
    p(hx,hy,10)
    [u,v]
  end
end
