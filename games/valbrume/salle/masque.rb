# Clef de voûte du roi de la mine. La couronne et les anneaux prennent
# la lumière des torches, la pierre garde ses reflets bleus.
class Toile
  def masque_roi(cx,y)
    pierre=[0,1,2,2,3,3,4,4,5,10]
    bronze=[0,6,6,7,7,8,8,9,9,10]
    # Les éclats de burin sont déterministes, même si la porte se déplace.
    taille=lambda do |u,v,n,gamme|
      grain=(u*53+v*37+u*v*3)%41
      n-=2 if grain<3
      n+=1 if grain==8 || (u+v).odd? && n%1>0.52
      p(cx+u,y+v,gamme[n.floor.clamp(0,9)])
    end
    bosse=lambda do |u,v,a,b,gamme,lumiere|
      (-b..b).each do |j|
        (-a..a).each do |i|
          dx=i.to_f/a;dy=j.to_f/b
          q=1-dx*dx-dy*dy
          next if q<0
          n=3+4*Math.sqrt(q)-2*dx-3.7*dy+lumiere
          taille.call(u+i,v+j,q<0.09 ? 0 : n,gamme)
        end
      end
    end
    bosse.call(0,34,32,25,pierre,-3)
    bosse.call(0,41,23,24,pierre,-3)
    [-1,1].each do |s|
      # Boucles aux tempes et tresses serties de bagues en bronze.
      4.times do |i|
        bosse.call(s*(28-i),24+i*6,7,8,pierre,-2)
        bosse.call(s*28,26+i*6,3,5,pierre,0)
      end
      7.times do |i|
        u=s*(23-i/3);v=31+i*4
        bosse.call(u,v,6,4,pierre,-2)
        4.times do |j|
          fil(cx+u-3,y+v+j-3,cx+u+3,y+v+j,[0,4,3,2][j])
          fil(cx+u+3,y+v+j-3,cx+u-3,y+v+j,[0,5,3,2][j]) if i.odd?
        end
      end
      [34,52].each do |v|
        u=cx+s*(v==34 ? 23 : 21)
        [0,9,7,8,6,0].each_with_index{|c,j|r(u-5,y+v+j,11,1,c)}
        r(u-3,y+v+1,2,3,9);p(u-3,y+v+1,10)
      end
      4.downto(0) do |a|
        19.times do |j|
          u=s*(a*4+1+Math.sin(j*0.45+a)*1.5-a*j/18.0).round
          v=45+j-a
          rad=j>15 ? 2 : 3
          (-rad..rad).each{|i|taille.call(u+i,v,7-(i+1).abs*2-j/10.0,pierre)}
        end
      end
    end
    bosse.call(0,27,23,20,pierre,0)
    [-1,1].each do |s|
      bosse.call(s*13,34,9,6,pierre,-1)
      bosse.call(s*10,28,8,5,pierre,-6)
      # Orbites creusées et sourcils anguleux.
      18.times do |i|
        u=cx+s*(2+i);v=y+27-i/3
        [0,2,3,5,4,3,1,0].each_with_index{|c,j|p(u,v+j-5,c)}
        p(u,v-2,10) if i%7==2
        next unless i.between?(4,12)
        p(u,v+3,0);p(u,v+4,14);p(u,v+5,13)
        p(u,v+4,15) if i.between?(6,9)
      end
      # Chaque moitié de moustache se recourbe vers la joue.
      6.downto(0) do |m|
        19.times do |i|
          v=39+m+i/3-([i-13,0].max**2)/7
          u=s*(i+1)
          taille.call(u,v,[0,8,6,4,6,3,0][m],pierre)
        end
      end
      bosse.call(s*6,37,5,3,pierre,-1)
      r(cx+s*6-1,y+38,3,2,0)
    end
    bosse.call(0,30,4,9,pierre,0)
    bosse.call(0,35,7,5,pierre,1)
    r(cx-4,y+34,4,1,10)
    r(cx-5,y+45,11,2,0);r(cx-3,y+47,7,1,4)
    # Diadème à cinq pointes. Les arêtes des pans sont polies à gauche.
    (-26..26).each do |i|
      a=i.abs
      haut=[a+2,5+(a-13).abs,6+(a-26).abs].min
      bas=16+a/7
      (haut..bas).each do |j|
        n=j==haut ? 0 : j==haut+1 ? 9 : 6-(i%13)/3
        taille.call(i,j,n,bronze)
      end
      [0,9,6,7,8,6,0].each_with_index{|c,j|p(cx+i,y+bas+j-4,c)}
      p(cx+i,y+bas-3,10) if a%6<3
    end
    [-22,-12,12,22].each{|u|bosse.call(u,15+u.abs/7,2,2,bronze,1)}
    (-9..9).each do |j|
      a=9-j.abs
      (-a..a).each do |i|
        c=[0,9,7,6,0][a-i.abs] || (i+j<0 ? 15 : i<0 ? 14 : 13)
        p(cx+i,y+9+j,c)
      end
    end
    p(cx-1,y+7,10)
    self
  end
end
