# Portrait à demi-largeur. Le casque et les mèches sont réfléchis sur
# le ST. La pièce de cuir, ses clous et la sangle sont posés ensuite.
def odin
  t=Toile.new(48,80)
  # Les primitives de Toile bouclent aux bords. Découper explicitement
  # les facettes au milieu du nez pour ne pas déborder dans les ailes.
  pan=lambda do |c,*xy|
    v=xy.each_slice(2).to_a
    ys=v.map(&:last)
    (ys.min..ys.max).each do |y|
      xs=(v+[v.first]).each_cons(2).flat_map do |(a,b),(x,h)|
        next [] unless y.between?(*[b,h].minmax)
        h==b ? [a,x] : [a+(x-a)*(y-b)/(h-b)]
      end
      l,r=xs.minmax
      t.r(l,y,r-l+1,1,c)
    end
  end
  # Crinière de tempête. Les mèches lointaines découpent les épaules.
  pan.call(0,18,24,47,19,47,72,18,62,3,56,11,45)
  [[0,50],[2,57],[8,63],[15,66],[21,70]].each_with_index do |(x,y),i|
    a=16+3*i
    pan.call(0,a,30,x+9,y-9,x,y,x+12,y-2,a+7,49)
    pan.call(3,a,34,x+8,y-6,x+2,y-1,x+13,y-5,a+4,48)
    pan.call(5,a,37,x+11,y-9,x+5,y-3,x+12,y-7)
    t.fil(x+9,y-7,x+5,y-3,6)
  end
  # Trois rémiges à arête claire, enchâssées dans le cimier.
  [[0,1,18],[1,15,24],[4,28,30]].each do |x,y,b|
    pan.call(0,x,y,x+10,y+7,25,b,23,b+12,x+6,y+14,x+2,y+7)
    pan.call(4,x+2,y+4,10,y+8,24,b+1,22,b+8,x+6,y+12)
    pan.call(5,x+2,y+4,x+10,y+8,24,b+1,21,b+4,x+7,y+9)
    pan.call(6,x+2,y+4,x+10,y+8,23,b+1,13,y+11,x+7,y+8)
    pan.call(2,x+6,y+11,21,b+5,23,b+10,x+8,y+13)
    t.fil(x+8,y+11,21,b+5,3)
  end
  # Calotte de fer bleui, cannelures et jonc d'or.
  pan.call(0,17,29,20,16,27,8,36,4,47,2,47,44,21,45)
  pan.call(3,19,27,22,16,29,9,38,5,47,4,47,25)
  pan.call(4,21,23,25,15,31,9,40,6,36,15,35,23)
  pan.call(5,22,20,28,12,36,8,29,14,26,20)
  t.fil(26,13,31,9,6)
  pan.call(2,31,21,35,12,40,7,37,18,37,22)
  pan.call(0,18,20,34,19,47,23,47,32,28,26,17,29)
  pan.call(12,19,21,34,20,47,24,47,30,30,25,18,27)
  pan.call(13,20,21,34,20,46,24,45,27,32,24,19,25)
  t.fil(21,21,33,20,6)
  t.fil(33,20,42,23,14)
  [25,32,38].each do |x|
    y=x==38 ? 24 : 23
    t.disque(x,y,1,10)
    t.p(x,y-1,6)
  end
  # Fer de lance central et pierre sertie.
  pan.call(0,37,16,44,3,47,0,47,33,34,17)
  pan.call(12,36,17,44,7,47,2,47,30)
  pan.call(13,36,17,45,9,47,3,47,27)
  pan.call(6,38,16,45,8,47,3,43,12)
  pan.call(10,40,17,47,7,47,27)
  pan.call(8,41,17,47,10,47,24)
  pan.call(9,42,17,47,11,47,17)
  t.fil(43,17,47,12,6)
  t.fil(45,18,47,21,5)
  # Barbe de givre, en plans superposés. Resserrement sous la bouche.
  pan.call(0,20,34,47,38,47,79,34,73,28,62,19,55)
  [[23,42,17,59],[29,43,22,65],[34,47,30,71],[40,51,39,76],[45,53,47,79]].each do |a,b,x,y|
    pan.call(0,a-4,b,a+2,b-2,[47,a+5].min,b+9,x,y,x-5,y-8)
    pan.call(3,a-3,b,a+1,b,[47,a+3].min,b+9,x,y-2,x-3,y-9)
    pan.call(5,a-2,b+2,a+1,b+3,x,y-4,x-2,y-10)
    t.fil(a-1,b+4,x-1,y-8,6)
    t.fil(a+2,b+4,[x+1,47].min,y-7,4)
  end
  # Visage sculpté pixel par pixel. Arcade cassée, orbite sombre,
  # pommette au soleil, narine et lèvres derrière la moustache.
  face=%w[
    001110000000001111100000
    011122332111100011110000
    011455555554321001111000
    014666666666655431011100
    013345556666666655321100
    012222334455566666542100
    011000000122345566654110
    010001111100012344655210
    0100bcddccbb000012344210
    010abbb0000000000012211c
    010ab0066669955000000bcc
    010ab000566696666500bcdd
    010abc0000045996500abcd6
    010bccbba00000000aabcdd6
    010bcdddccbbbaaaabc0cdd6
    010bcdddddcccbabcc0bcdd6
    010abccddccbbabcc0abcd66
    011abbbcccbaabc00abccd66
    0111abbaaaaabc0abccddddd
    01110baabcddcc0a000bccdd
    021110abbccba00000000abb
    022110000000123443210000
    022210012345666666665432
    032211355666666655566666
    043345666666554333345556
    045666665544321000122344
    056666554432100abbb00001
    06665544321000bcccccbbba
    065544321000011000000000
    055443210001244444333222
    054332100124555666666555
    043321012455666555445666
    032210124566554333223445
  ]
  face.each_with_index do |row,y|
    raise row unless row.size==24
    row.chars.each_with_index{|c,x|t.p(x+24,y+25,c.hex)}
  end
  # Moustaches relevées, tresses latérales et anneaux d'or.
  pan.call(1,13,46,23,50,33,48,38,49,26,60,17,55)
  pan.call(4,16,49,24,51,32,49,37,49,26,57,20,54)
  pan.call(6,17,49,24,51,33,48,30,51,24,53)
  t.fil(23,55,33,51,5)
  [28,42].each do |x|
    y=x==28 ? 61 : 66
    [0,14,13,12,0].each_with_index{|c,i|t.r(x-3,y+i,7,1,c)}
    t.r(x-2,y+2,2,2,6)
  end
  # Protège-joue et broche d'or.
  pan.call(0,17,26,26,23,27,39,19,48,18,34)
  pan.call(12,19,29,25,25,25,39,20,45)
  pan.call(13,21,31,24,29,24,38,20,44)
  t.fil(24,30,24,38,6)
  [7,6,5,4,3,2].zip([0,12,13,10,3,9]).each{|r,c|t.disque(20,25,r,c)}
  t.fil(15,24,19,20,6)
  t.fil(18,25,20,23,6)
  t
end

def cache_oeil
  cuir=Toile.new(32,18)
  8.times do |y|
    x=22-y
    cuir.r(x-2,y,4,1,0)
    cuir.p(x-1,y,11)
    cuir.p(x,y,12)
  end
  9.times do |x|
    y=16-x/2
    cuir.r(x,y-1,1,3,0)
    cuir.p(x,y,11)
  end
  %w[
    ....000000000....
    ..00cbbaaaabcc0..
    .0dcb11111111bd0.
    .0b12222221111b0.
    .0a12221111111a0.
    .0a1211111111100.
    .0a1111111111a0..
    .00b11111111a00..
    ..00ba1111ab00...
    ...000bbbb000....
    .....000000......
  ].each_with_index do |row,y|
    raise row unless row.size==17
    row.chars.each_with_index{|c,x|cuir.p(x+5,y+5,c.hex) unless c=='.'}
  end
  cuir
end

def forge_sort(masse)
  File.open('out/marteau.dat','wb') do |f|
    # Le marteau de frappe est rangé à demi-échelle.
    fer=Toile.new(48,38)
    38.times{|y|48.times{|x|fer.p(x,y,masse.l[2*y][2*x])}}
    fer.export(f,true)
    odin.export(f,true)
    cache_oeil.export(f,true)
    # Huit silhouettes tournent autour du centre de gravité du fer.
    8.times do |i|
      a=i*Math::PI/4
      32.times do |y|
        bits=32.times.map do |x|
          u=((x-15.5)*Math.cos(a)+(y-15.5)*Math.sin(a)).round
          v=((y-15.5)*Math.cos(a)-(x-15.5)*Math.sin(a)).round
          manche=u.abs<=2 && v.between?(-12,1) || u.abs<=3 && v.between?(-13,-11)
          tete=v.between?(0,10) && u.abs<=(v==0 || v==10 ? 9 : 11)
          rune=(u.abs+(v-5).abs==4 || u.abs==7 && v.between?(2,8))
          (manche || tete) && !rune ? 1 : 0
        end
        f.write([bits.join].pack('B*'))
      end
    end
    raise 'Storm asset size mismatch' unless f.pos==1140+2400+360+1024
  end
end
