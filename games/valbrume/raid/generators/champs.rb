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
  t=Toile.new(64,16,0)
  rng=Random.new(204)
  # Pavés de schiste. Décaler les joints, tailler les arêtes exposées
  # à la lumière du ciel et assombrir la tranche sous les bottes.
  [[0,0,[8,5,11,7,9,10,6,8]],[-6,4,[15,9,16,13,11]],
   [3,10,[17,13,22,12]]].each do |x,y,largeurs|
    largeurs.each do |w|
      h=y==0 ? 4 : 6
      haut,face,flanc,bas=case y
      when 0 then [13,12,11,10]
      when 4 then [12,11,10,1]
      else [4,2,1,0]
      end
      b=rng.rand(1..3)
      (w-1).times do |i|
        u=(x+i)%64
        bord=i==0 || i==w-2
        e=(i==b && w>9) ? 1 : 0
        t.p(u,y+e,i<b ? face : haut) unless bord
        t.p(u,y+1,bord || e==1 ? flanc : face)
        t.p(u,y+2,i==0 || rng.rand(4)==0 ? flanc : face)
        next if h==4
        t.p(u,y+3,rng.rand(5)==0 ? face : flanc)
        t.p(u,y+4,i>1 && i<w-3 ? flanc : bas)
        t.p(u,y+5,bas) unless bord
      end
      t.p((x+b+1)%64,y,14) if y==0
      x+=w
    end
  end
  [1,15,34,41,57].each do |x|
    5.times do
      u=x+rng.rand(-1..3)
      v=rng.rand(10..15)
      t.fil(u,15,u-1,v,7)
      t.p(u-1,v,8)
    end
  end
  # Deux périodes et un groupe de garde pour la lecture décalée.
  boucle=Toile.new(144,16)
  t.l.each_with_index{|l,y|boucle.l[y]=l+l+l.take(16)}
  boucle
end

File.open('out/champs.dat','wb'){|f|champs.export(f);chemin.export(f)}
