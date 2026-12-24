# Deux profondeurs d'eau. Les reflets sont semés d'une ligne à l'autre :
# groupés en traînées verticales, ils se coupaient entre deux plans qui
# défilent à des vitesses différentes. La surface n'emploie ni le vert des gobelins ni le feu.
def clapot(t,haut,rng,lune)
  t.r(0,haut,t.w,t.h-haut,7)
  (haut...t.h).each do |y|
    (y.even? ? 17 : 10).times do
      x=rng.rand(t.w)
      t.r(x,y,rng.rand(2..17),1,[0,1,1,2,2,3].sample(random:rng))
    end
    [[lune,[3,4,4,5]],[34,[11,12,13]],[199,[10,11,12]]].each do |centre,tons|
      next if rng.rand(4).zero?
      n=rng.rand(3..16)
      x=(centre+rng.rand(-9..9)-n/2+157*y)%t.w
      t.r(x,y,n,1,tons.sample(random:rng))
      t.r(x+3,y,3,1,tons.last) if n>10
    end
  end
end

# Les mâts et les haubans laissent voir les remparts à travers le
# masque. Les coques passent en partie sous la ligne d'eau opaque.
def rade(nuit)
  ciel=morceau('royaumes',0,258,1536,252,320,92,nuit)
  fond=StringIO.new(''.b)
  ciel.export(fond)
  File.binwrite('out/port.ciel',fond.string[0,68*160])
  t=Toile.new(256,32)
  clapot(t,16,Random.new(771),166)
  [[17,15,1],[118,11,4],[214,19,2]].each_with_index do |(x,l,y),n|
    t.fil(x-l,16,x,y+1,1)
    t.fil(x+1,y+1,x+l-1,15,0)
    t.r(x-1,y,2,16-y,0)
    t.r(x,y+1,1,14-y,11)
    t.fil(x+1,y,x+7,y+1,12)
    t.r(x+1,y+1,4,1,11)
    if n!=1
      # Toile carguée et brassée de biais à la vergue.
      t.fil(x-9,y+6,x+9,y+3,0)
      t.fil(x-7,y+7,x+7,y+5,2)
      t.fil(x-7,y+6,x+7,y+4,4)
    end
    t.r(x-l-1,15,2*l+3,2,0)
    [11,10,1,0].each_with_index{|c,i|t.r(x-l+2*i,16+i,l*2-4*i,1,c)}
    t.r(x-l+2,15,l*2-4,1,12)
    t.p(x-l+4,15,14)
    t.r(x-10,13,6,2,1)
    t.r(x-11,12,8,1,0)
    t.r(x-9,13,2,1,13)
    t.fil(x+l-2,16,x+l+3,12,0)
    t.r(x-l+4,20,l+1,1,3)
    t.r(x+2,21,l-5,1,2)
  end
  raise 'Clipped mast' unless t.l.first.all?(&:negative?)
  File.open('out/flotte.dat','wb'){|f|ecrit_pignons(f,t,fond.string,1)}
end

# Les deux frises de la visite utilisent exactement les mêmes pas et
# caches que dans les champs. On peut ainsi revoir le port sans lire
# PORT.PAK, y compris au retour d'une partie.
def frise_du_quai(proche)
  t=Toile.new(256,proche ? 24 : 30)
  rng=Random.new(107)
  unless proche
    clapot(t,6,rng,133)
    16.times do |i|
      x=i*16+rng.rand(-6..6)
      y=rng.rand(1..5)
      t.r(x,y,rng.rand(4..19),1,[2,3,4,11].sample(random:rng))
      t.r(x+3,y+1,rng.rand(4..11),1,1)
      t.r(x+1,5,16,1,2) if i.odd?
    end
    return [t,6]
  end
  # Demi-madriers, entretoises, ferrures et cordages à claire-voie.
  [2,1,7,0,1,7,0,1,0,10,12,11,10,1,0,10].each_with_index{|c,i|t.r(0,8+i,256,1,c)}
  68.times{|i|t.r(rng.rand(256),rng.rand(8..15),rng.rand(2..11),1,i%3==0 ? 3 : 2)}
  [12,66,156,215].each_with_index do |x,i|
    d=[54,90,59,53][i]
    d.times do |j|
      y=4+j*(d-j)*22/(d*d)
      t.p(x+j,y+1,0)
      t.p(x+j,y,j%3==0 ? 10 : 11)
    end
    t.r(x-5,2,11,19,0)
    t.r(x-4,3,9,16,10)
    t.r(x-3,3,2,16,11)
    t.r(x-2,12,1,6,12)
    t.r(x-5,1,11,4,1)
    t.r(x-4,1,9,1,4)
    t.r(x-3,1,3,1,5)
    t.r(x-4,3,7,1,2)
    [6,8,10].each do |y|
      t.r(x-5,y,11,2,0)
      t.r(x-4,y,9,1,11)
      t.r(x-3,y,3,1,12)
    end
    t.r(x-5,16,11,2,1)
    t.r(x-4,16,7,1,2)
    t.p(x,16,5)
  end
  [t,8]
end
