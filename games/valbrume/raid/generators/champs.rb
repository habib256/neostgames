# Les champs au pied de la ville, entre le blason et le chemin de terre.
require_relative 'vallee'

def champs
  t=Toile.new(320,104,3)
  rng=Random.new(841)
  # Reprendre la vallée avant la maison et les arbres du premier plan.
  ciel=vallee(horizon: :ciel)
  ville=vallee(horizon: :ville)
  48.times do |y|
    v=14+y*2
    320.times do |x|
      u=x<132 ? x*200/132 : 200+(x-132)*120/188
      t.p(x,y,ciel.l[v][u])
    end
    # La ville est plus petite et centrée sur la route qui y mène.
    96.times do |i|
      u=191+i*4/3
      t.p(119+i,y,ville.l[v][u]) if ville.l[v][u]>=0
    end
  end
  # Parcelles en perspective. Des haies suivent les courbes des collines.
  [[44,9,8],[50,13,12],[57,9,8],[65,12,11],[74,8,7]].each_with_index do |(h,c,ombre),n|
    320.times do |x|
      y=h+(Math.sin(x*0.024+n*2)*4).round
      t.r(x,y,1,104-y,c)
      t.r(x,y,1,rng.rand(1..3),ombre)
      2.times{t.r(x,y+rng.rand(3..10),rng.rand(1..4),1,ombre) if rng.rand(4)==0}
    end
  end
  # Sentier sinueux vers les remparts et cyprès des limites de parcelle.
  31.times do |i|
    x=166+(Math.sin(i*0.25)*i*1.9).round
    t.r(x,45+i,3+i/2,1,11)
    t.r(x+1,45+i,1+i/2,1,14)
  end
  [11,28,34,56,85,91,224,234,258,278,297,305].each do |x|
    y=61+rng.rand(9)
    h=rng.rand(6..16)
    t.r(x,y-h,2,h,10)
    (h-2).times do |j|
      w=[j/3,3].min
      t.r(x-w,y-h+j,2*w+1,1,7)
      t.r(x-w,y-h+j,w,1,8)
    end
    t.r(x-5,y,9,1,8)
  end
  # Herbes sombres et épis éclairés derrière les coureurs.
  320.times do |x|
    y=77+(Math.sin(x*0.06)*2).round+rng.rand(6)
    t.r(x,y,1,104-y,7)
    2.times do
      a=rng.rand(84..103)
      t.fil(x,a,x+rng.rand(-2..2),a-rng.rand(1..5),8)
    end
    next unless rng.rand(4)==0
    a=rng.rand(82..99)
    t.fil(x,a+4,x+1,a,9)
    t.r(x,a,2,1,[13,14,9].sample(random:rng))
  end
  t
end

def chemin
  t=Toile.new(64,16,12)
  rng=Random.new(204)
  [[0,14],[1,13],[5,11],[10,10],[13,7]].each do |y,c|
    t.r(0,y,64,16-y,c)
    15.times{t.r(rng.rand(64),y+rng.rand(1..3),rng.rand(1..6),1,[c,12].sample(random:rng))}
  end
  27.times do
    x=rng.rand(64)
    t.fil(x,15,x-1,rng.rand(9..14),8)
    t.p(x,14,9)
  end
  # Deux périodes et un groupe de garde pour la lecture décalée.
  boucle=Toile.new(144,16)
  t.l.each_with_index{|l,y|boucle.l[y]=l+l+l.take(16)}
  boucle
end

File.open('out/champs.dat','wb'){|f|champs.export(f);chemin.export(f)}
