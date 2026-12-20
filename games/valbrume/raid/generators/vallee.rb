require_relative '../../../../assets/valbrume/nain'

# Le versant habité regarde l'est. Préserver une bande de prés sans
# détails trop clairs derrière les personnages entre les deux rives.
def vallee(horizon: nil)
  t=Toile.new(320,200,0)
  rng=Random.new(1546)
  # Contrairement aux décors en boucle, écrêter les objets du bord.
  def t.p(x,y,c)
    @l[y][x]=c if x.between?(0,319) && y.between?(12,177)
  end
  poly=lambda do |c,*pts|
    points=pts.each_slice(2).to_a
    first,last=points.map(&:last).minmax
    first.upto(last) do |y|
      xs=(points+[points.first]).each_cons(2).map do |(x,a),(u,b)|
        x+(y-a)*(u-x)/(b-a) if y>=[a,b].min && y<[a,b].max
      end
      xs.compact.sort.each_slice(2){|x,u|t.r(x,y,u-x+1,1,c)}
    end
  end
  # Ciel poudré, bancs de nuages aux bords dorés.
  [[12,3],[32,4],[49,13],[60,14]].each do |y,c|
    t.r(0,y,320,112-y,c)
    65.times{t.r(rng.rand(320),y-rng.rand(1..5),rng.rand(1..7),1,c)}
  end
  t.disque(179,57,20,14);t.disque(179,57,17,6)
  [[139,34],[205,49],[89,51],[301,28],[265,38]].each do |x,y|
    7.times do
      a=x+rng.rand(-23..23);b=rng.rand(3..8)
      t.disque(a,y-b/2,b,5);t.disque(a+1,y-b/2+2,b,14)
    end
    t.r(x-30,y,62,3,14);t.r(x-42,y+5,66,1,14)
  end
  # Dents neigeuses, arêtes éclairées et pierriers en contre-jour.
  [[88,25],[133,51],[118,41],[204,62],[281,51],[318,33]].each do |x,y|
    poly[4,x-58,y+57,x-21,y+19,x-14,y+16,x,y,x+12,y+13,x+15,y+14,x+55,y+57]
    poly[3,x-51,y+57,x-22,y+21,x,y,x-5,y+18,x-16,y+26,x-23,y+40]
    poly[5,x,y,x+12,y+13,x+15,y+14,x+45,y+47,x+7,y+20,x+9,y+29]
    poly[6,x,y,x+11,y+12,x+15,y+14,x+23,y+24,x+11,y+16,x+9,y+18,x+3,y+8,x,y+13,x-2,y+7,x-11,y+13]
    40.times do
      z=rng.rand(-25..25);a=y+z.abs+rng.rand(5..18)
      t.fil(x+z,a,x+z+(z<0 ? -3 : 3),a+5,[3,4,5].sample(random:rng))
    end
  end
  [4,3,8].each_with_index do |c,i|
    320.times do |x|
      y=(90+i*10-0.18*(x-175).abs+4*Math.sin(x*0.07+i*3)).round-rng.rand(4)
      t.r(x,y,1,144-y,c)
    end
  end
  # L'eau s'élargit en méandres vers la vallée.
  t.r(0,108,320,51,9)
  430.times{t.r(rng.rand(320),rng.rand(106..147),rng.rand(2..7),1,8)}
  39.times do |i|
    x=180-i/2+(Math.sin(i*0.19)*(10+i/2)).round
    w=3+i/2
    t.r(x-w,95+i,2*w,1,3)
    t.r(x-w+2,95+i,w+rng.rand(w),1,4)
    t.r(x-w+rng.rand(w),95+i,w/2,1,i.even? ? 14 : 5)
    t.r(x+w,95+i,6,1,8)
  end
  return t if horizon==:ciel
  t.l.each{|row|row.fill(-1)} if horizon==:ville
  # Valbrume, palais et trois quartiers en terrasses.
  poly[2,184,99,215,73,276,66,320,71,320,116,253,110,211,105]
  170.times do
    x=rng.rand(212..319);y=rng.rand(80..103)
    t.fil(x,y,x-2,y+6,[1,3,8].sample(random:rng))
  end
  tour=lambda do |x,y,w,h,haut|
    t.r(x-w,y,2*w+1,h,1);t.r(x-w+1,y,w,h-1,5)
    t.r(x-w+1,y,2,h-1,14);t.r(x+1,y,w-1,h-1,3)
    (y+3).step(y+h-3,6) do |z|
      t.r(x-w+2,z,1,3,1);t.r(x,z,1,3,1);t.r(x+2,z,1,2,13)
      t.r(x-w+1,z+4,w,1,4)
    end
    if haut>0
      poly[1,x-w-2,y+1,x,y-haut-2,x+w+2,y+1]
      poly[11,x-w,y,x,y-haut,x+w,y]
      poly[12,x-w,y,x,y-haut,x,y]
      t.fil(x-w,y-1,x,y-haut-1,13)
      t.r(x-w-1,y,2*w+3,1,1)
      if haut>=15
        t.r(x,y-haut-8,1,8,2);t.r(x+1,y-haut-8,7,3,15)
        t.r(x+6,y-haut-7,5,1,12)
      end
    else
      (x-w).step(x+w,3){|u|t.r(u,y-2,2,2,5)}
    end
  end
  [[238,60,5,21,13],[264,55,5,26,17],[252,44,6,34,16],
   [246,61,4,16,10],[277,69,5,14,9],[222,67,4,15,10]].each{|a|tour[*a]}
  [[217,78,13],[202,90,16]].each do |x,y,n|
    n.times do |i|
      a=x+i*7
      tour[a,y-rng.rand(3..8),3,10,rng.rand(4..8)]
    end
    t.r(x,y,n*7,6,2);t.r(x,y,n*7,1,5)
    x.step(x+n*7,4){|a|t.r(a,y-1,2,2,4)}
    x.step(x+n*7,23){|a|tour[a,y-5,4,12,0]}
  end
  return t if horizon==:ville
  # Grand viaduc, au fond de la combe.
  123.step(211,14) do |x|
    t.r(x,106,3,10,2);t.r(x,106,1,9,5)
    4.times{|i|t.r(x-4+i,105+i,11-2*i,1,2)}
  end
  t.r(123,106,91,2,2)
  123.step(211,14) do |x|
    3.times{|i|t.r(x-2+i,108+i,7-2*i,1,2)}
  end
  t.r(122,104,91,1,5);t.r(122,105,91,1,1)
  pin=lambda do |x,y,h,c,d|
    t.r(x,y-h,2,h,1)
    3.step(h-2,3) do |i|
      w=i/4+1
      poly[c,x,y-h+i-6,x+w,y-h+i+2,x+1,y-h+i,x-w,y-h+i+2]
      t.fil(x+1,y-h+i-2,x+w,y-h+i+1,d)
    end
  end
  46.times do |i|
    x=i<23 ? rng.rand(70..139) : rng.rand(242..324)
    pin[x,124+rng.rand(7),rng.rand(10..30),7,8]
  end
  t.r(0,133,320,45,8)
  96.times do
    x=rng.rand(320);y=rng.rand(131..138)
    t.disque(x,y,rng.rand(2..6),8)
  end
  # Paroi de schiste et épaulements de pierre.
  poly[1,0,0,49,0,57,27,73,39,76,58,98,80,89,101,106,115,91,143,0,158]
  125.times do
    y=rng.rand(13..134);x=rng.rand(0..[43+y/2,89].min)
    w=rng.rand(5..16);h=rng.rand(6..22)
    poly[2,x-w,y,x-5,y-4,x,y,x-3,y+h,x-w,y+h-5]
    poly[3,x-6,y-4,x,y,x-3,y+h,x-4,y+2,x-w,y]
    t.fil(x-5,y-4,x,y,4)
  end
  pin[102,140,53,7,9];pin[91,134,41,1,8];pin[122,143,37,7,9]
  pin[312,146,69,7,9];pin[296,145,44,1,8]
  # Touches de lumière rasante et bouquets sur le talus.
  126.times do
    x=rng.rand(107..310);y=rng.rand(136..157)
    t.fil(x,y,x+2,y-2,9)
    t.fil(x,y,x-1,y-2,7)
    t.r(x-3,y+1,4,1,7)
    t.p(x+2,y-2,[5,13,15].sample(random:rng)) if rng.rand(5)==0
  end
  # Refuge dans le roc. Faîte de bronze, œil de bœuf, gros claveaux.
  t.r(7,95,84,52,1);t.r(9,99,80,46,10)
  8.times do |j|
    y=101+j*5
    (10+j%2*4).step(81,9) do |x|
      t.r(x,y,8,4,2);t.r(x,y,8,1,3);t.p(x,y,4)
    end
  end
  poly[1,2,102,39,72,55,67,96,102]
  poly[11,14,100,55,72,88,100]
  4.times do |i|
    t.fil(5,101-i,54,71-i,[0,11,12,13][i])
    t.fil(54,71-i,95,102-i,[0,11,12,14][i])
  end
  5.times do |i|
    t.r(49-i*7,77+i*5,12+i*13,1,10)
    t.r(49-i*7,78+i*5,12+i*13,1,12)
  end
  # La façade ouverte laisse voir la pièce où Bram commence sa journée.
  [0,12,13,10,14,13].each_with_index{|c,i|t.disque(55,86,8-i,c)}
  t.r(51,86,9,1,11);t.r(55,82,1,9,11)
  t.r(16,98,68,47,0)
  8.times do |j|
    y=101+j*5
    t.r(19,y,62,4,10);t.r(19,y,62,1,11)
    t.r(22+j%3*16,y+1,12,1,11)
  end
  [14,77].each do |x|
    t.r(x,99,7,46,1);t.r(x+1,99,4,45,11);t.r(x+1,99,1,45,13)
    [102,137].each{|y|t.r(x-1,y,9,4,2);t.r(x-1,y,9,1,5);t.p(x+3,y+1,14)}
  end
  t.r(12,97,73,4,10);t.r(12,97,73,1,13)
  # Lanterne suspendue et feu dans la cheminée.
  t.r(29,101,1,8,1)
  [10,11,12,13,14].each_with_index{|c,i|t.disque(29,113,8-i,c)}
  [108,117].each{|y|t.r(25,y,9,2,1)}
  t.r(28,110,2,6,6)
  t.r(60,121,16,19,2);t.r(58,120,19,3,3);t.r(58,120,19,1,5)
  t.r(62,125,12,14,0)
  [5,9,6].each_with_index do |h,i|
    x=64+i*4
    poly[15,x-3,139,x,138-h,x+3,139]
    t.r(x-1,141-h,2,h-2,14)
  end
  t.r(20,140,57,5,11);t.r(20,143,57,1,13)
  3.times{|i|t.r(21-i*2,144+i*3,56+i*4,3,2);t.r(21-i*2,144+i*3,56+i*4,1,5)}
  poly[12,34,153,80,153,159,165,49,165]
  t.r(0,158,320,10,12);t.r(0,158,320,1,13)
  240.times do
    x=rng.rand(320);y=rng.rand(159..167)
    t.r(x,y,rng.rand(1..5),1,[11,13].sample(random:rng))
  end
  # Buissons du premier plan, myosotis et coquelicots.
  330.times do |i|
    x=rng.rand(320);y=rng.rand(169..178)
    if i<128
      x=i<72 ? rng.rand(-4..31) : rng.rand(78..108)
      y=rng.rand(140..152)
    end
    t.disque(x,y,4,7)
    t.disque(x,y-2,3,8)
    t.fil(x-3,y-3,x,y-5,9)
    next unless rng.rand(5)==0
    t.disque(x,y-5,1,[6,15,13].sample(random:rng));t.p(x,y-5,14)
  end
  t
end
