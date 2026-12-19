# Le château appartient au ciel. Quatre pages en reçoivent une copie
# au démarrage. Les quatre bandes du bas gardent leur propre vitesse.
def route(ciel,monts,bois,fort,nuage,bourg,pont,rive,pierre,vasque)
  horizon=Toile.new(320,104,2)
  [[ciel,0,0],[monts,0,52],[bois,0,80],[nuage,12,7],[nuage,192,28],
   [nuage,268,13],[nuage,-64,36],[fort,114,8]].each do |t,x,y|
    t.l.each_with_index do |ligne,j|
      ligne.each_with_index do |c,i|
        horizon.p(x+i,y+j,c) if c>=0 && (x+i).between?(0,319)
      end
    end
  end
  # Les sapins au pied du château font la transition derrière les toits.
  320.times do |x|
    h=78+(3*Math.cos(x*0.17)).round+rand(3)
    horizon.r(x,h,1,84-h,7)
    horizon.p(x,h,8)
  end
  # Deux encres exclusives. La lumière chaude des vitres varie
  # indépendamment des éclats froids qui courent sur le canal.
  [horizon,bourg,pont,rive,pierre].each do |t|
    t.l.each{|l|l.map!{|c|c==9 ? 8 : c==15 ? 12 : c}}
  end
  95.times{|i|horizon.foret(rand(320),83,rand(4..12),7,8)}
  [163,169,175].each{|x|horizon.r(x,39,1,3,15)}
  horizon.r(169,67,3,4,15)
  File.open('out/horizon.dat','wb'){|f|horizon.l.slice!(84..);horizon.export(f)}
  File.binwrite('out/route.pal',PALETTE.map(&:hex).pack('n*'))
  File.open('out/torche.dat','wb'){|f|vasque.decalages(f)}
  bourg.l.each_with_index do |l,y|
    l.each_with_index do |c,x|
      if c<0
        l[x]=y<4 ? 7 : bois.l[[y,19].min][x]
      elsif c==14 && l[x-1]==10 && (x+y/4)%3!=0
        l[x]=15
      end
    end
  end
  # Un reflet dessiné dans la pierre remplace les ondulations calculées.
  arches=Toile.new(128,46,7)
  28.times{|y|arches.l[y]=pont.l[y]}
  18.times do |y|
    ligne=pont.l[27-y].rotate([0,1,0,-1,2,-1][y%6])
    arches.l[y+28]=ligne.each_with_index.map do |c,x|
      y.even? && (x+y)%3!=0 ? 7 : [0,1,1,2,3,4,4,7,7,7,1,2,3,4,5,7][c]
    end
  end
  26.times{|i|arches.r(rand(128),29+rand(16),rand(1..5),1,9)}
  {'village'=>[bourg,320],'arches-route'=>[arches,64],
   'berges'=>[rive,320],'rempart'=>[pierre,64]}.each do |nom,(t,raccord)|
    largeur=nom=='rempart' ? 128 : t.w
    File.open("out/#{nom}.dat",'wb') do |f|
      trame=Toile.new(largeur+raccord,t.h)
      16.times do |phase|
        t.h.times{|y|trame.l[y]=(t.l[y].take(largeur).rotate(phase)*3).take(largeur+raccord)}
        trame.export(f)
      end
    end
  end
end
