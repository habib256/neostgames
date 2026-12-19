# Le maître de la montagne. Reliefs de bronze patiné et d’acier bleui.
# Éclairage rasant en haut à gauche, contre-jour des fourneaux en bas.
class Toile
  BRONZE=[0,1,6,6,7,7,8,8,9,10]
  ACIER=[0,0,1,2,2,3,3,4,5,10]
  ARGENT=[0,1,2,2,3,3,4,4,5,10]
  def burin(x,y,n,pal)
    grain=((x*43+y*17+x*y*11)%37)
    n+=1 if (x+y).odd? && n-n.floor>0.42
    n-=2 if grain<2
    n+=1 if grain==25
    p(x,y,pal[n.floor.clamp(0,9)])
  end

  def relief(cx,cy,a,b,pal,lum=0)
    (-b..b).each do |j|
      (-a..a).each do |i|
        u=i.to_f/a;v=j.to_f/b
        q=1-u*u-v*v
        next if q<0
        n=3+lum+3*Math.sqrt(q)-u*2-v*3.4
        n=0 if q<0.08
        n=6 if q.between?(0.09,0.17) && v>0.3
        burin(cx+i,cy+j,n,pal)
      end
    end
  end

  # Ciselures en relief suivant une courbe, avec un filet clair au sommet.
  def meche(x,y,u,v,a,b,rayon,pal,lum=0)
    30.times do |j|
      t=j/29.0
      i=((1-t)**2*x+2*t*(1-t)*u+t*t*a).round
      k=((1-t)**2*y+2*t*(1-t)*v+t*t*b).round
      r=[1,(rayon*(1-t**3)).round].max
      (-r..r).each do |dx|
        (-r..r).each do |dy|
          next if dx*dx+dy*dy>r*r
          # L’éclairage dépend de la distance à l’axe de la mèche.
          vx=(1-t)*(u-x)+t*(a-u)
          vy=(1-t)*(v-y)+t*(b-v)
          d=(vx*dy-vy*dx)/(r*[Math.hypot(vx,vy),1].max)
          n=7.7-5*d*d+d+lum-1.7*t
          burin(i+dx,k+dy,d.abs>0.91 ? 0 : n,pal)
        end
      end
    end
  end

  def sceau(cx,cy,r)
    [0,8,9,6,0,3,2,1].each_with_index{|c,i|disque(cx,cy,r-i,c)}
    12.times do |i|
      a=i*Math::PI/6
      x=cx+((r-3)*Math.cos(a)).round;y=cy+((r-3)*Math.sin(a)).round
      disque(x,y,1,6);p(x,y-1,10)
    end
    # Marteau enchâssé dans un losange.
    [-1,1].each do |s|
      fil(cx,cy-12,cx+s*11,cy,7)
      fil(cx,cy+12,cx+s*11,cy,7)
    end
    r(cx-2,cy-1,5,10,0);r(cx-1,cy,3,9,7);r(cx-1,cy,1,8,9)
    r(cx-8,cy-6,17,7,0);r(cx-7,cy-5,15,4,8);r(cx-7,cy-5,15,1,10)
    [-7,6].each{|i|r(cx+i,cy-6,2,7,7);p(cx+i,cy-6,9)}
  end
end

def colosse(largeur)
  t=Toile.new(largeur,100)
  t.instance_eval do
    m=w/2
    bronze=Toile::BRONZE;acier=Toile::ACIER;argent=Toile::ARGENT
    # Épaules massives, col taillé à facettes et fibules de la guilde.
    relief(m,95,m-2,53,acier,-1)
    [-1,1].each do |s|
      u=m+s*(m-31)
      relief(u,85,31,34,bronze)
      relief(u,86,28,32,acier)
      5.times do |i|
        v=m+s*(m-51+i*9)
        fil(v,61,v+s*5,68,1);fil(v,60,v+s*5,67,4)
      end
      sceau(u,84,21)
      7.times do |j|
        x=m+s*(33+j*3);y=54+j*7
        relief(x,y,7,6,bronze,-1)
        disque(x,y,2,1)
      end
    end
    # Masse de la chevelure et de la barbe, puis boucles séparées.
    relief(m,57,44,50,acier,-2)
    [-1,1].each do |s|
      6.times do |j|
        meche(m+s*(29+j),26+j*4,m+s*(52-j),46+j*4,m+s*(42+j),54+j*5,6,acier)
      end
      6.downto(0) do |j|
        meche(m+s*(4+j*5),55,m+s*(6+j*6),78,m+s*(1+j*4),104-j*2,6,argent,-0.6)
      end
    end
    # Boîte crânienne et front de bronze. Bandeau de roi sans cornes.
    relief(m,38,34,37,bronze)
    [-1,1].each do |s|
      relief(m+s*34,42,6,10,bronze,-1)
      relief(m+s*34,53,4,5,bronze)
      disque(m+s*34,53,1,1)
      relief(m+s*19,46,15,11,bronze,-0.5)
      relief(m+s*19,49,12,6,bronze,-1.2)
      32.times do |i|
        y=12+i*i/145
        [0,9,7,6,2,2,3,2,6,8,0].each_with_index{|c,k|p(m+s*i,y+k,c)}
        p(m+s*i,y+1,10) if i%7<3
        p(m+s*i,y+5,9) if i%5==1
        p(m+s*i,y+11,6)
      end
      [12,23,31].each{|i|clou(m+s*i,17+i*i/145)}
    end
    # Rubis à pans coupés.
    (-10..10).each do |j|
      a=10-j.abs
      (-a..a).each do |i|
        c=case a-i.abs
        when 0 then 0
        when 1 then j<0 ? 10 : 8
        when 2 then 7
        when 3 then 0
        else i+j<0 ? 11 : 6
        end
        p(m+i,15+j,c)
      end
    end
    r(m-2,12,3,2,10)
    [-1,1].each do |s|
      # Orbites profondes, rides puis arcades très épaisses.
      relief(m+s*15,37,13,7,bronze,-5)
      15.times do |i|
        x=m+s*(8+i);y=39-i/4
        r(x,y-2,1,5,0)
        r(x,y,1,2,11) if i.between?(2,11)
        p(x,y,10) if i.between?(5,7)
        p(x,y+3,8) if i.between?(2,10)
      end
      3.times{|i|fil(m+s*23,38+i*2,m+s*30,36+i*3,6)}
      3.times do |i|
        meche(m+s*7,33-i*2,m+s*17,28-i*2,m+s*(32-i*2),28+i,4,argent,i==0 ? -1 : 0)
      end
      # Tresses latérales et bagues martelées.
      6.times do |i|
        x=m+s*32;y=57+i*6
        meche(x-5,y,x-5,y+4,x+4,y+9,4,argent)
        meche(x+5,y+1,x+4,y+5,x-3,y+9,4,argent)
      end
      [0,9,7,8,8,6,9,0].each_with_index{|c,i|r(m+s*32-8,79+i,17,1,c)}
      clou(m+s*32,82)
    end
    # Lèvre et moustache retroussée.
    relief(m,65,13,6,bronze,-3)
    r(m-8,63,17,3,0);r(m-5,67,11,1,8)
    [-1,1].each do |s|
      4.times do |i|
        meche(m+s*5,59-i*2,m+s*(19+i),62-i*3,m+s*27,71-i*4,5,argent,0.5)
      end
      meche(m+s*24,64,m+s*33,66,m+s*28,53,3,argent)
    end
    # Nez épaté, ailes et narines bien détachés de la moustache.
    relief(m,40,7,14,bronze)
    [-1,1].each{|s|relief(m+s*9,50,7,6,bronze)}
    relief(m,49,11,10,bronze,0.4)
    [-1,1].each do |s|
      disque(m+s*10,53,2,0)
      fil(m+s*9,55,m+s*14,53,6)
    end
    r(m-4,44,4,2,10)
    # Torsades gravées, avec les deux brins alternativement au-dessus.
    [m-32,m+32,m].each do |x|
      haut=x==m ? 72 : 58
      (haut...(x==m ? 98 : 79)).each do |j|
        largeur=x==m ? 6 : 7
        (-largeur..largeur).each do |i|
          v=(j-haut+(i.abs*0.65).floor+(i<0 ? 3 : 0))%6
          n=[1,4,7,8,6,3][v]-(i.abs*0.38)
          burin(x+i,j,n,argent)
        end
      end
    end
    [0,9,7,8,6,0].each_with_index{|c,i|r(m-7,91+i,15,1,c)}
    clou(m,93)
  end
  t
end
largeur=Integer(ENV.fetch('COLOSSE','192'))
raise 'Width must be 128, 144, 160, 176 or 192' unless (128..192).step(16).include?(largeur)
File.open('out/colosse.bin','wb'){|f|colosse(largeur).decalages(f)}
File.write('out/colosse.i',"Groupes equ #{1+largeur/16}\n")
