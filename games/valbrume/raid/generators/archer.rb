require_relative '../../mouvements/archer'
require_relative 'poudre'

# Le tireur partage la tête et les articulations des sabreurs, sans arme
# de mêlée. Le carquois et l'arc restent visibles pendant les huit pas.
poses=ArcherGobelin::TIR.each_index.map{|k|ArcherGobelin.new.bande(k)}
poses+=8.times.map{|i|ArcherGobelin.new.bande(0,2*i)}
tir=Gobelin.hybride(poses)
encres=[0,1,2,3,5,6,10,11,12,13,14,15,7,8,9,14]
blocs={Array.new(16,-1)=>0}
lignes={}
index=tir.flat_map do |pose|
  pose.l.map do |ligne|
    ids=ligne.each_slice(16).map{|pixels|blocs[pixels] ||= blocs.size*10}
    lignes[ids] ||= lignes.size*8
  end
end
raise 'Invalid archer cycle' unless index.size==20*48
File.binwrite('out/archer.idx',index.pack('n*')+lignes.keys.flatten.pack('n*'))

# Trait tendu, puis rotation autour de son centre de gravité après le
# choc. La pointe et l'empennage conservent leur distance sur la corde
# et en vol. L'arc échappé des mains accompagne la chute du tireur.
traits=10.times.map do |i|
  t=Toile.new(64,32)
  a=-i*Math::PI/6
  dx=(13*Math.cos(a)).round
  dy=(13*Math.sin(a)).round
  t.membre(32-dx,16-dy,32+dx,16+dy,1,0)
  t.fil(32-dx,16-dy,32+dx,16+dy,9)
  [-1,1].each do |s|
    t.fil(32-dx,16-dy,32-2*dx/3+s*dy/6,16-2*dy/3-s*dx/6,10)
    t.fil(32+2*dx/3,16+2*dy/3,32+dx+s*dy/6,16+dy-s*dx/6,11)
  end
  t.p(32-dx,16-dy,10)
  t
end
4.times do |i|
  t=Toile.new(64,48)
  a=i*Math::PI/4
  xy=lambda{|x,y|[32+(x*Math.cos(a)-y*Math.sin(a)).round,24+(x*Math.sin(a)+y*Math.cos(a)).round]}
  t.fil(*xy.call(3,-16),*xy.call(3,16),5)
  [-1,1].each do |s|
    [[1,0],[0,9]].each do |r,c|
      t.membre(*xy.call(-4,0),*xy.call(-2,s*9),r,c)
      t.membre(*xy.call(-2,s*9),*xy.call(3,s*16),r,c)
    end
    t.disque(*xy.call(3,s*16),1,10)
  end
  traits << t
end
# Même casque et mêmes lunettes que le lanceur en jeu.
casque=Artificier.new
casque.lunettes(32,14)
traits << casque
listes=traits.map do |pose|
  flux=[]
  pose.l.each_with_index do |l,y|
    l.each_slice(16).with_index do |pixels,x|
      next if pixels.all?(&:negative?)
      flux << 160*y+x*8 << 2*(blocs[pixels] ||= blocs.size*10)
    end
  end
  [*flux,-1].pack('n*')
end
pos=listes.size*2
index=listes.map{|s|debut=pos;pos+=s.size;debut}
raise 'Archer bank overflow' if pos>32767 || blocs.size*20>32767
File.binwrite('out/traits.idx',index.pack('n*')+listes.join)
File.open('out/archer.blc','wb') do |f|
  blocs.each_key do |bloc|
    [bloc,bloc.reverse].each do |l|
      f.write((-1..3).map{|j|l.reduce(0){|m,v|m*2+(v<0 ? 0 : j<0 ? 1 : encres[v][j])}}.pack('n5'))
    end
  end
end
tireurs=Poudre.acteurs(tir,blocs,encres)
Poudre.effets(encres)

# Pour le premier disque, borner le cache privé au pire décalage d'une
# pose du tireur. Le miroir présente la même suite de tailles à l'envers.
maximum=tireurs.map do |pose|
  silhouettes=pose.l.map{|l|l.reduce(0){|m,v|m*2+(v<0 ? 0 : 1)}}
  16.times.map do |dx|
    silhouettes.sum do |m|
      ligne=m<<(16-dx)
      5.times.count{|i|ligne[16*i,16]!=0}
    end
  end.max
end.max
raise 'Invalid archer cache' unless maximum.between?(1,240)
File.write('out/cachearc.i',"GroupesArc equ #{maximum}\n")
# Le binaire de développement commun aux deux épisodes emprunte encore
# les dernières poses du titre pendant la partie.
place=File.size('out/horde.dat')-File.binread('out/fuite.idx').unpack1('N')%65536
raise 'Insufficient archer scratch space' if place<48*5*14+2
if ENV['APERCU_ARCHER']
  pal=File.binread('out/route.pal').unpack('n*').map{|v|[8,4,0].map{|s|((v>>s)&7)*36}.pack('C*')}
  File.open(ENV['APERCU_ARCHER'],'wb') do |f|
    f.write("P6\n256 240\n255\n")
    tir.each_slice(4){|g|48.times{|y|g.each{|t|t.l[y].each{|v|f.write(pal[v<0 ? 4 : encres[v]])}}}}
  end
end
