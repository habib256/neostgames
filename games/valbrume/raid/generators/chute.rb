require_relative '../../animations/apply'
require_relative '../../mouvements/combat'
require_relative '../../mouvements/gobelin'

# Les deux combattants battent des jambes en sens opposé. La barbe et
# le ruban changent de direction au sommet du saut.
class Cabriole < Forgeron
  def pose(k,vert)
    extend PlansGobelin if vert
    phase=k<2 ? 0 : (k-2)*Math::PI/4
    bal=(Math.sin(phase)*5).round
    b=30+(Math.cos(phase)*2).round
    y=k==0 ? 33 : 29
    x=b+(bal/3)
    v=y-8
    [1,-1].each do |d|
      u=b+d*(8+bal)
      pied=y+12-((1+d*Math.cos(phase))*4).round
      genou=b+d*8+bal/2
      h=[y+5,pied-6].min
      if vert
        plan(d>0 ? :farKnee : :nearKnee,genou,h,-4-d)
        pivot(d>0 ? :farFoot : :nearFoot,u,pied,-4-d+bal*d/3.0)
      end
      [3,2].each do |r|
        membre(b,y,genou,h,r,r==3 ? 0 : 3)
        membre(genou,h,u,pied,r,r==3 ? 0 : vert ? 13 : 7)
      end
      r(u-3,pied-2,7,5,0);r(u-2,pied-2,5,3,6)
      r(u-3,pied-3,7,1,8)
      u-=3 if d<0
      r(u-2,pied,8,4,0);r(u-1,pied,6,2,2);r(u+1,pied,3,1,5)
      p(genou,h-1,5)
      # Les mains ouvertes au-dessus des épaulières dessinent un V.
      j=x+d*(k==0 ? 18 : 13)+bal/2
      t=k==0 ? 20 : 6+(d*bal/2).abs
      ex=x+d*12;ey=v-4+d*bal/2
      if vert
        plan(d>0 ? :rightElbow : :leftElbow,ex,ey,-2)
        pivot(d>0 ? :rightHand : :leftHand,j,t,d*bal)
      end
      [3,2].each do |r|
        membre(x+d*5,v,ex,ey,r,r==3 ? 0 : 3)
        membre(ex,ey,j,t,r,r==3 ? 0 : vert ? 13 : 7)
      end
      disque(j,t,3,0);disque(j,t,2,vert ? 14 : 8)
      [-2,0,2].each do |a|
        fil(j+a,t,j+a,t-4+a.abs/2,0)
        p(j+a,t-3+a.abs/2,vert ? 15 : 9)
      end
      disque(x+d*7,v,5,0);disque(x+d*7,v,4,3)
      r(x+d*7-3,v-2,6,1,5);r(x+d*7-3,v+2,7,1,2)
      p(x+d*7,v,9)
    end
    plan(:hip,b,y,0) if vert
    membre(b,y-2,x,v,7,0);membre(b,y-2,x,v,6,vert ? 6 : 2)
    r(b-7,y-3,15,4,0);r(b-6,y-2,13,1,7);r(b-1,y-3,4,3,9);p(b,y-2,6)
    if vert
      plan(:head,x,v-7,1)
      masque=Gobelin.new
      masque.tete(32,v-7,k,false,(bal/2.0).truncate,-bal,bal/3)
      masque.l.each_with_index{|l,j|l.each_with_index{|c,i|p(x+32-i,j,c) if c>=0}}
      r(x+3,v-9,3,3,10);p(x+4,v-8,0)
      r(x+2,v-3,6,4,0);r(x+3,v-1,4,1,11);p(x+3,v-3,10)
    else
      visage(x-1,v,false,-bal/2,false)
      r(x+3,v-8,3,3,10);p(x+4,v-7,0)
      disque(x+5,v-1,3,0);r(x+4,v,3,1,11);r(x+4,v-3,2,1,10)
    end
    if k<2
      plan(:stars,x,13,7) if vert
      [-1,1].each do |d|
        3.times do |i|
          u=x+d*(19+k*3); h=13+7*i
          fil(u,h,u+d*5,h+i*3-3,9);p(u,h,10)
        end
      end
    end
    self
  end
end

# À chaque pose et orientation, ne parcourir que les blocs opaques
# ou partiellement couverts. Les adresses écran croissent jusqu'au bas.
blocs={}
poses=[]
[false,true].each do |vert|
  encres=vert ? [0,1,2,3,5,6,10,11,12,13,14,15,7,8,9,14] : [0,1,2,3,4,5,10,11,12,13,6,12,7,8,8,14]
  verts=Gobelin.hybride(10.times.map{|k|Cabriole.new.pose(k,true)}) if vert
  10.times do |k|
    lignes=ValbrumeEdits.pixels('Death tumble',k) unless vert
    lignes ||= vert ? verts[k].l : Cabriole.new.pose(k,false).l
    flux=[]
    lignes.each_with_index do |l,y|
      ligne=l.map{|v|v<0 ? -1 : encres[v]}
      ligne.each_slice(16).with_index do |b,x|
        next if b.all?(&:negative?)
        adr=blocs[b] ||= blocs.size*20
        flux << y*160+x*8 << adr
      end
    end
    poses << (flux << -1).pack('n*')
  end
end
offset=poses.size*2
index=poses.map{|pose|origine=offset; offset+=pose.bytesize; origine}
raise 'Death bank overflow' if offset>32767 || blocs.size*20>32767
File.binwrite('out/chute.dat',index.pack('n*')+poses.join)
File.open('out/chute.blc','wb') do |f|
  blocs.each_key do |b|
    [b,b.reverse].each do |ligne|
      f.write((-1..3).map{|j|ligne.reduce(0){|m,v|m*2+(v<0 ? 0 : j<0 ? 1 : v[j])}}.pack('n5'))
    end
  end
end
# Origine verticale et battement des bottes à chaque top de jeu.
File.binwrite('out/envol.dat',44.times.flat_map do |n|
  t=[n-3,0].max
  y=140-5*t+(t*t*0.163).round
  # Même parabole pour les victimes. Le héros avance une seule fois
  # dans ses poses de face, sans revenir au décollage pendant la chute.
  hero=[0,3,6,9,13,17,21,25,29,33].count{|debut|n>=debut}-1
  [y*160,hero*256+(n<4 ? n/2 : 2+(t/2)%8)]
end.pack('n*'))
