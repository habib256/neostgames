require_relative 'assaut'

class Brasiers < Assaillant
  # Bassin, épaule et centre de la boule entre les deux paumes.
  RUNE=[
    [27,31,29,22,42,23],[25,32,27,23,39,26],
    [23,34,24,24,35,28],[22,35,22,25,32,29],
    [21,36,21,26,32,29],[21,35,20,25,32,28],
    [20,36,19,26,31,29],[20,35,19,25,31,28],
    [24,36,25,26,37,27],[30,34,33,24,46,24],
    [34,33,38,23,53,22],[34,33,37,23,53,22],
    [31,34,33,24,49,23],[28,34,30,24,44,25],
    [26,33,28,23,41,26],[26,32,28,22,40,25]
  ]
  def sort(k)
    bx,by,sx,sy,x,y=RUNE[k]
    appui(bx,by,38+[0,k-7,4].sort[1],43,true)
    appui(bx,by,15,43,false)
    marteau(bx-5,by-4,bx-14,by-16)
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    piece(:buckle,bx-7,by-3)
    visage(sx,sy,false,0,false)
    [-1,1].each do |s|
      u=x-3;v=y+s*(k<3 ? 4 : 6)
      ex=(sx+u)/2-2;ey=sy+5+s*4
      membre(sx,sy,ex,ey,4,0);membre(ex,ey,u,v,3,0)
      membre(ex,ey,u,v,2,7);fil(ex,ey-2,u,v-2,9)
      poing(u,v)
    end
    epauliere(sx-3,sy)
    if k.between?(1,9)
      coeur(x,y,[0,1,2,3,4,5,6,6,6,6][k],k)
    elsif k.between?(10,12)
      [-1,1].each{|s|fil(x-5,y+s*4,57,y+s*8,10)}
    end
    self
  end
  def coeur(x,y,a,k)
    disque(x,y,a,15);disque(x,y,a-1,5)
    disque(x+1,y,[a-2,0].max,10)
    6.times do |j|
      angle=(j+k*0.28)*Math::PI/3
      p(x+((a+2)*Math.cos(angle)).round,y+((a+1)*Math.sin(angle)).round,10)
    end
  end
end
BRAISE=16.times.map{|k|Brasiers.new.sort(k)}

# Trois groupes affichés, avec les mêmes décalages que pour le héros.
def export_orbes
  orbes=Hybrid.render('orb',Array.new(8){Toile.new(32,16)})
  File.open('out/orbes.dat','wb') do |f|
    2.times do |sens|
      orbes.each do |t|
        t.l.each do |l|
          pixels=sens==1 ? l.reverse : l
          (-1..3).each do |plan|
            mots=pixels.each_slice(16).map{|b|b.reduce(0){|m,c|m*2+(c<0 ? 0 : (plan<0 ? 1 : c[plan]))}}
            f.write([0,*mots,0,0,0].pack('n6'))
          end
        end
      end
    end
  end
end
