# Une pose articule les deux jambes, le torse et les deux bras.
# Les extrémités suivent des trajectoires distinctes selon le geste.
class Forgeron
  def botte(x,y,bx,by,loin)
    j=(x+bx)/2+3
    v=(y-4+by)/2-1
    membre(bx,by,j,v,3,0);membre(j,v,x,y-3,3,0)
    membre(bx,by,j,v,2,loin ? 1 : 3);membre(j,v,x,y-3,2,6)
    r(x-3,y-3,9,4,0);r(x-2,y-2,7,2,2);r(x-2,y-5,5,1,8)
    r(j-1,v-1,4,2,loin ? 2 : 4)
  end
  def manche(sx,sy,gx,gy,loin)
    ex=(sx+gx)/2-3;ey=(sy+gy)/2+4
    membre(sx,sy,ex,ey,3,0);membre(ex,ey,gx,gy,3,0)
    membre(ex,ey,gx,gy,2,loin ? 6 : 7)
    fil(ex,ey-1,gx,gy-1,8)
    disque(gx,gy,3,0);r(gx-1,gy-1,4,3,7);r(gx-1,gy-1,3,1,9)
    return if loin
    disque(sx,sy,5,0);disque(sx,sy,4,3)
    r(sx-2,sy-3,5,1,5);r(sx-4,sy+1,9,2,2);p(sx,sy,9)
  end
  def aventure(n,k)
    a=k*Math::PI/8
    q=(2*Math.sin(a)).round
    l=(3*Math.cos(a)).round
    bx=28;by=31
    pieds=[[21,43],[34,43]]
    bras=[[39,29],[25,32]]
    inclinaison=1
    case n
    when 0 # Impulsion, suspension et amorti du saut.
      by=[31,33,36,33,29,26,25,25,25,25,26,29,33,36,34,32][k]
      h=[0,0,0,0,2,6,9,11,11,9,6,2,0,0,0,0][k]
      pieds=[[21-h/3,43-h],[34+h/3,43-h-h/3]]
      inclinaison=(by-27)/2
      bras=[[41+q,by-1-h],[19+l,by-1-h]]
    when 1 # Se baisser en gardant les deux pieds au sol.
      v=(4-4*Math.cos(a)).round
      by+=v;bx-=v/3;inclinaison=1+v/2
      bras=[[41+q,by-3],[28+v+l,by-2]]
    when 2 # Alternance des mains et des pieds sur les barreaux.
      by=30+(Math.cos(2*a)*2).round
      inclinaison=3
      pieds=[[31,39+2*q],[35,39-2*q]]
      bras=[[42,14-3*q],[39,14+3*q]]
    when 3 # Souffle et regard autour de soi.
      by+=q;inclinaison+=l/2
      bras=[[39,by-2],[24+l,by+2]]
    when 4 # Éclairer la galerie.
      by+=q/2;inclinaison=2+l/2
      bras=[[44+l,by-4+q],[23-q,by-1]]
    when 5 # Lever le marteau en signe de victoire.
      v=[0,2,6,10,14,16,15,14,15,16,15,13,9,5,2,0][k]
      by+=q/2;inclinaison=2-v/4
      bras=[[40,by-3-v],[19,by-4-v]]
    end
    sx=bx+inclinaison;sy=by-9
    botte(*pieds[1],bx,by,true);botte(*pieds[0],bx,by,false)
    manche(sx+3,sy,*bras[0],true)
    membre(bx,by-3,sx,sy,7,0);membre(bx,by-3,sx,sy,6,2)
    r(bx-7,by-3,16,4,0);r(bx-6,by-2,14,1,7)
    r(bx+4,by-3,3,3,9);p(bx+5,by-2,6)
    visage(sx,sy,false,l/2,k==11)
    if n==4
      x,y=bras[0]
      r(x-1,y-10,3,16,0);r(x,y-10,1,16,8)
      [0,8,7].each_with_index{|c,j|r(x-4+j,y-11+j,9-j*2,1,c)}
      9.times do |i|
        t=x+((i/3.0)*Math.sin(i*0.4+a*3)).round
        d=(9-i)/2
        r(t-d,y-12-i,2*d+1,1,11)
        r(t-d+1,y-12-i,2*d-1,1,9) if d>0
        p(t,y-12-i,10) if i<5
      end
      3.times{|i|p(x-5+i*3,y-15-(k+i*5)%8,9)}
    elsif n==5
      x,y=bras[1]
      marteau(x,y,15+q,[y-9,6].max)
    end
    manche(sx-3,sy,*bras[1],false)
    self
  end
end
